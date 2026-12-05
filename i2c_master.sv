`timescale 1ns / 1ps


module i2c_master #(
    parameter CLK_FREQ = 100_000_000,
    parameter I2C_FREQ = 100_000
)(
    input  logic clk,
    input  logic rst,

    input  logic       wvalid,
    input  logic       rw,
    input  logic [6:0] slave_addr,
    input  logic [7:0] reg_addr,
    input  logic [7:0] wdata,

    output logic [7:0] rdata,
    output logic       rvalid,
    output logic       busy,
    output logic       error,

    inout wire sda,
    inout wire scl
);
logic shift_completed;
logic latched_ack, second_starting_frame;
logic latched_rw;
logic [6:0] latched_slave_addr;
logic [7:0] latched_reg_addr;
logic [7:0] latched_wdata;

enum logic [3:0] {
    Idle,
    SendStart,
    SendSlaveAddress,
    SendRW,
    ReceiveSlaveAddressAck,
    ReceiveData,
    SendDataNack,
    SendDataAddress,
    ReceiveDataAddressAck,
    SendData,
    ReceiveDataAck,
    SendStop
} state;

logic start_asserted;
logic start_scl_released;
logic start_hold;

logic stop_released;
logic stop_scl_released;

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        start_asserted     <= 1'b0;
        start_scl_released <= 1'b0;
        start_hold         <= 1'b0;

        stop_released      <= 1'b0;
        stop_scl_released  <= 1'b0;
    end
    else begin

        // START / Repeated START
        if (state != SendStart) begin
            start_asserted     <= 1'b0;
            start_scl_released <= 1'b0;
            start_hold         <= 1'b0;
        end
        else begin
            if (i2c_rising) begin
                start_scl_released <= 1'b1;

                if (start_asserted)
                    start_hold <= 1'b1;
            end

            if (i2c_falling && start_scl_released)
                start_asserted <= 1'b1;
        end

        // STOP
        if (state != SendStop) begin
            stop_released     <= 1'b0;
            stop_scl_released <= 1'b0;
        end
        else begin
            if (i2c_rising)
                stop_scl_released <= 1'b1;

            if (i2c_falling && stop_scl_released)
                stop_released <= 1'b1;
        end
    end
end

assign busy = (state != Idle);

logic [2:0] bit_counter;
logic bit_completed;
logic shifting;

logic i2c_clk;


clk_div #(
    .CLK_FREQ(CLK_FREQ),
    .OUT_FREQ(I2C_FREQ)
) clk_div_inst (
    .clk(clk),
    .rst(rst),
    .clk_out(i2c_clk),
    .sample_tick(sample_tick)
);

logic i2c_clk_prev;
logic i2c_rising;
logic i2c_falling;
logic sample_tick;

always_ff @(posedge clk or posedge rst) begin
    if (rst)
        i2c_clk_prev <= 1'b0;
    else
        i2c_clk_prev <= i2c_clk;
end

assign i2c_rising  = i2c_clk && !i2c_clk_prev;
assign i2c_falling = !i2c_clk && i2c_clk_prev;

assign bit_completed = i2c_falling;


assign shifting = (state == SendSlaveAddress) ||
                  (state == SendDataAddress)  ||
                  (state == SendData)         ||
                  (state == ReceiveData);

assign shift_completed =
    shifting && bit_completed &&
    ((state == SendSlaveAddress)
        ? (bit_counter == 3'd6)
        : (bit_counter == 3'd7));

always_ff @(posedge clk or posedge rst) begin
    if (rst)
        bit_counter <= '0;
    else if (!shifting || shift_completed)
        bit_counter <= '0;
    else if (bit_completed)
        bit_counter <= bit_counter + 1'b1;
end


always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        latched_rw         <= '0;
        latched_slave_addr <= '0;
        latched_reg_addr   <= '0;
        latched_wdata      <= '0;
    end
    else if (wvalid && !busy) begin
        latched_rw         <= rw;
        latched_slave_addr <= slave_addr;
        latched_reg_addr   <= reg_addr;
        latched_wdata      <= wdata;
    end
end

always_ff @(posedge clk or posedge rst) begin
    if (rst)
        second_starting_frame <= 1'b0;
    else if (state == Idle)
        second_starting_frame <= 1'b0;
    else if (state == ReceiveDataAddressAck &&
             bit_completed &&
             !latched_ack &&
             latched_rw)
        second_starting_frame <= 1'b1;
end

logic sda_drive_low;
logic scl_drive_low;

assign sda = sda_drive_low ? 1'b0 : 1'bz;
assign scl = scl_drive_low ? 1'b0 : 1'bz;
always_comb begin
    sda_drive_low = 1'b0;
    scl_drive_low = 1'b0;

    case (state)

        Idle: begin
            sda_drive_low = 1'b0;
            scl_drive_low = 1'b0;
        end

        SendStart: begin
            sda_drive_low = start_asserted;

            scl_drive_low = start_hold ||
                            (second_starting_frame &&
                            !start_scl_released);
        end

        SendSlaveAddress,
        SendRW,
        SendDataAddress,
        SendData: begin
            scl_drive_low = !i2c_clk;
            sda_drive_low = !tx_bit;
        end

        ReceiveSlaveAddressAck,
        ReceiveDataAddressAck,
        ReceiveDataAck,
        ReceiveData,
        SendDataNack: begin
            scl_drive_low = !i2c_clk;
            sda_drive_low = 1'b0;
        end

        SendStop: begin
            scl_drive_low = !stop_scl_released;
            sda_drive_low = !stop_released;
        end

        default: ;

    endcase
end


always_ff @(posedge clk or posedge rst) begin
    if (rst)
        latched_ack <= 1'b1;
    else if (sample_tick) begin
        case (state)
            ReceiveSlaveAddressAck,
            ReceiveDataAddressAck,
            ReceiveDataAck:
                latched_ack <= sda;

            default: ;
        endcase
    end
end

logic tx_bit;

always_comb begin
    tx_bit = 1'b1;

    case (state)
        SendSlaveAddress:
            tx_bit = latched_slave_addr[6 - bit_counter];

        SendRW:
            tx_bit = latched_rw && second_starting_frame;

        SendDataAddress:
            tx_bit = latched_reg_addr[7 - bit_counter];

        SendData:
            tx_bit = latched_wdata[7 - bit_counter];

        default:
            tx_bit = 1'b1;
    endcase
end


always_ff @(posedge clk or posedge rst) begin
    if (rst)
        rdata <= '0;
    else if (state == ReceiveData && sample_tick)
        rdata <= {rdata[6:0], sda};
end

always_ff @(posedge clk or posedge rst) begin
    if (rst)
        rvalid <= 1'b0;
    else
        rvalid <= (state == ReceiveData) &&
                  shift_completed;
end

always_ff @(posedge clk or posedge rst) begin
    if (rst)
        error <= 1'b0;
    else if (state == Idle && wvalid)
        error <= 1'b0;
    else if (bit_completed && latched_ack) begin
        case (state)
            ReceiveSlaveAddressAck,
            ReceiveDataAddressAck,
            ReceiveDataAck:
                error <= 1'b1;

            default: ;
        endcase
    end
end

always_ff @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= Idle;
    end
    else begin
        case (state)

            Idle:
                if (wvalid)
                    state <= SendStart;

            SendStart:
                if (i2c_falling && start_hold)
                    state <= SendSlaveAddress;

            SendSlaveAddress:
                if (shift_completed)
                    state <= SendRW;

            SendRW:
                if (bit_completed)
                    state <= ReceiveSlaveAddressAck;

            ReceiveSlaveAddressAck:
                if (bit_completed) begin
                    if (latched_ack)
                        state <= SendStop;
                    else
                        state <= second_starting_frame
                               ? ReceiveData
                               : SendDataAddress;
                end

            SendDataAddress:
                if (shift_completed)
                    state <= ReceiveDataAddressAck;

            ReceiveDataAddressAck:
                if (bit_completed) begin
                    if (latched_ack)
                        state <= SendStop;
                    else
                        state <= latched_rw
                               ? SendStart
                               : SendData;
                end

            SendData:
                if (shift_completed)
                    state <= ReceiveDataAck;

            ReceiveDataAck:
                if (bit_completed)
                    state <= SendStop;

            ReceiveData:
                if (shift_completed)
                    state <= SendDataNack;

            SendDataNack:
                if (bit_completed)
                    state <= SendStop;

            SendStop:
                if (i2c_falling && stop_released)
                    state <= Idle;

            default:
                state <= Idle;

        endcase
    end
end
endmodule
