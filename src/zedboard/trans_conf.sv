`timescale 1ns / 1ps

module trans_conf #(
    parameter int initial_delay_value = 5,
    parameter int unsigned TIMEOUT_CYCLES = 100_000_000
) (
    input  logic clk,
    input  logic rst,
    output logic done,
    output logic error,
    inout  wire  sda,
    inout  wire  scl,

    output logic [11:0] width,
    output logic [11:0] height,
    output logic        edid_valid
);

    localparam logic [6:0] MAIN_ADDR = 7'h39;
    localparam logic [6:0] EDID_ADDR = 7'h3F;
    localparam logic [5:0] LAST_CFG  = 6'd42;
    localparam int DW = initial_delay_value > 0 ? $clog2(initial_delay_value+1) : 1;
    localparam int TW = TIMEOUT_CYCLES > 1 ? $clog2(TIMEOUT_CYCLES) : 1;
    localparam logic [TW-1:0] TIMEOUT_LAST = TW'(TIMEOUT_CYCLES - 1);

    typedef enum logic [3:0] {
        InitialDelay, StartTransaction, WaitForEndTransaction,
        CheckEDID, WaitEDID, ReadEDID, WaitReadEDID, DecodeEDID, Stop
    } state_t;
    state_t state;

    logic [DW-1:0] delay_count;
    logic [TW-1:0] elapsed;
    logic [5:0] transaction_counter;
    logic [6:0] edid_counter;
    logic [15:0] cfg_word;
    logic [6:0] slave_addr;
    logic [7:0] reg_addr, wdata, rdata;
    logic wvalid, rw, rvalid, busy, i2c_error;

    always_comb begin
        case (transaction_counter)
            6'd0:  cfg_word = 16'hD6_C0;
            6'd1:  cfg_word = 16'h41_10;

            6'd2:  cfg_word = 16'h98_03;
            6'd3:  cfg_word = 16'h9A_E0;
            6'd4:  cfg_word = 16'h9C_30;
            6'd5:  cfg_word = 16'h9D_61;
            6'd6:  cfg_word = 16'hA2_A4;
            6'd7:  cfg_word = 16'hA3_A4;
            6'd8:  cfg_word = 16'hE0_D0;
            6'd9:  cfg_word = 16'hF9_00;
            6'd10: cfg_word = 16'h55_02;

            6'd11: cfg_word = 16'h15_01;
            6'd12: cfg_word = 16'h16_38;
            6'd13: cfg_word = 16'h17_00;
            6'd14: cfg_word = 16'h48_08;
            6'd15: cfg_word = 16'hBA_60;
            6'd16: cfg_word = 16'hD0_0C;

            6'd17: cfg_word = 16'h1A_24;
            6'd18: cfg_word = 16'h18_C7;
            6'd19: cfg_word = 16'h19_34;
            6'd20: cfg_word = 16'h1B_AD;
            6'd21: cfg_word = 16'h1C_00;
            6'd22: cfg_word = 16'h1D_00;
            6'd23: cfg_word = 16'h1E_1C;
            6'd24: cfg_word = 16'h1F_1B;
            6'd25: cfg_word = 16'h20_1D;
            6'd26: cfg_word = 16'h21_DC;
            6'd27: cfg_word = 16'h22_04;
            6'd28: cfg_word = 16'h23_AD;
            6'd29: cfg_word = 16'h24_1F;
            6'd30: cfg_word = 16'h25_24;
            6'd31: cfg_word = 16'h26_01;
            6'd32: cfg_word = 16'h27_35;
            6'd33: cfg_word = 16'h28_00;
            6'd34: cfg_word = 16'h29_00;
            6'd35: cfg_word = 16'h2A_04;
            6'd36: cfg_word = 16'h2B_AD;
            6'd37: cfg_word = 16'h2C_08;
            6'd38: cfg_word = 16'h2D_7C;
            6'd39: cfg_word = 16'h2E_1B;
            6'd40: cfg_word = 16'h2F_77;
            6'd41: cfg_word = 16'h1A_04;

            6'd42: cfg_word = 16'hAF_14;
            default: cfg_word = 16'h0000;
        endcase
    end

    always_comb begin
        slave_addr = MAIN_ADDR;
        reg_addr   = cfg_word[15:8];
        wdata      = cfg_word[7:0];
        rw         = 1'b0;
        case (state)
            // ADV7511 sam pobiera EDID z monitora. Bit 2 rejestru 0x96 sygnalizuje gotowosc bufora.
            CheckEDID, WaitEDID: begin
                rw       = 1'b1;
                reg_addr = 8'h96;
            end
            ReadEDID, WaitReadEDID: begin
                rw         = 1'b1;
                slave_addr = EDID_ADDR;
                reg_addr   = {1'b0, edid_counter};
            end
            default: ;
        endcase
    end

    wire timed_out = (elapsed == TIMEOUT_LAST);
    // wvalid uruchamia takze odczyt. Kierunek transakcji wybiera rw.
    assign wvalid = !rst && !busy && !timed_out &&
                    (state == StartTransaction || state == CheckEDID || state == ReadEDID);

    i2c_master master_inst (
        .clk(clk), .rst(rst), .wvalid(wvalid), .rw(rw),
        .slave_addr(slave_addr), .reg_addr(reg_addr), .wdata(wdata),
        .rdata(rdata), .rvalid(rvalid), .busy(busy), .error(i2c_error),
        .sda(sda), .scl(scl)
    );

    // rvalid pojawia sie przed koncem NACK i STOP. Zachowujemy bajt do chwili, gdy busy opadnie.
    logic [7:0] received_data;
    logic have_data;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            received_data <= '0;
            have_data     <= 1'b0;
        end else if (wvalid) begin
            have_data <= 1'b0;
        end else if (rvalid) begin
            received_data <= rdata;
            have_data     <= 1'b1;
        end
    end
    wire [7:0] data_byte = rvalid ? rdata : received_data;
    wire read_failed = i2c_error || !(have_data || rvalid);

    logic [7:0] checksum;
    logic header_ok, version_ok, rev14, preferred, interlaced;
    logic [11:0] width_q, height_q;
    logic has_timing;
    // W EDID 1.4 pierwszy DTD opisuje tryb preferowany. W starszych wersjach sprawdzamy bit 1 bajtu 24.
    wire valid_dtd = header_ok && version_ok && (rev14 || preferred) &&
                     (checksum == 8'h00) && !interlaced && has_timing &&
                     (width_q != 0) && (height_q != 0);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            checksum   <= '0;
            header_ok  <= 1'b1;
            version_ok <= 1'b0;
            rev14      <= 1'b0;
            preferred  <= 1'b0;
            interlaced <= 1'b0;
            width_q    <= '0;
            height_q   <= '0;
            has_timing <= 1'b0;
        end else if (state == WaitReadEDID && !busy && !read_failed && !timed_out) begin
            checksum <= checksum + data_byte;
            case (edid_counter)
                0,7:         if (data_byte != 8'h00) header_ok <= 1'b0;
                1,2,3,4,5,6: if (data_byte != 8'hFF) header_ok <= 1'b0;
                18: version_ok <= (data_byte == 8'd1);
                19: rev14      <= (data_byte >= 8'd4);
                24: preferred  <= data_byte[1];
                // Zerowy zegar w bajtach 54 i 55 oznacza, ze deskryptor nie opisuje trybu wideo.
                54,55: if (data_byte != 0) has_timing <= 1'b1;
                // Starsze 4 bity wymiarow sa w bitach [7:4] bajtow 58 i 61. Bity [3:0] koduja wygaszanie.
                56: width_q[7:0]   <= data_byte;
                58: width_q[11:8]  <= data_byte[7:4];
                59: height_q[7:0]  <= data_byte;
                61: height_q[11:8] <= data_byte[7:4];
                71: interlaced <= data_byte[7];
                default: ;
            endcase
        end
    end

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state               <= InitialDelay;
            delay_count         <= DW'(initial_delay_value);
            elapsed             <= '0;
            transaction_counter <= '0;
            edid_counter        <= '0;
            done                <= 1'b0;
            error               <= 1'b0;
            edid_valid          <= 1'b0;
            width               <= '0;
            height              <= '0;
        end else if (state == InitialDelay) begin
            if (delay_count != 0)
                delay_count <= delay_count - 1'b1;
            else
                state <= StartTransaction;
        end else if (state != Stop) begin
            if (timed_out) begin
                if (!done) error <= 1'b1;
                state <= Stop;
            end else begin
                elapsed <= elapsed + 1'b1;
                case (state)
                    StartTransaction: if (wvalid) state <= WaitForEndTransaction;

                    WaitForEndTransaction: if (!busy) begin
                        if (i2c_error) error <= 1'b1;
                        if (transaction_counter == LAST_CFG) begin
                            // done zwalnia reset generatora obrazu. Rozdzielczosc jest gotowa dopiero przy edid_valid.
                            done    <= 1'b1;
                            elapsed <= '0;
                            if (error || i2c_error) state <= Stop;
                            else state <= CheckEDID;
                        end else begin
                            transaction_counter <= transaction_counter + 1'b1;
                            state <= StartTransaction;
                        end
                    end

                    CheckEDID: if (wvalid) state <= WaitEDID;

                    WaitEDID: if (!busy) begin
                        if (read_failed) state <= Stop;
                        else if (data_byte[2]) state <= ReadEDID;
                        else state <= CheckEDID;
                    end

                    ReadEDID: if (wvalid) state <= WaitReadEDID;

                    WaitReadEDID: if (!busy) begin
                        if (read_failed) begin
                            state <= Stop;
                        end else if (edid_counter == 7'd127) begin
                            state <= DecodeEDID;
                        end else begin
                            edid_counter <= edid_counter + 1'b1;
                            state <= ReadEDID;
                        end
                    end

                    // Dopiero w tym takcie suma modulo 256 uwzglednia ostatni bajt bloku EDID.
                    DecodeEDID: begin
                        if (valid_dtd) begin
                            width      <= width_q;
                            height     <= height_q;
                            edid_valid <= 1'b1;
                        end
                        state <= Stop;
                    end

                    default: begin
                        error      <= 1'b1;
                        state      <= Stop;
                    end
                endcase
            end
        end
    end
endmodule
