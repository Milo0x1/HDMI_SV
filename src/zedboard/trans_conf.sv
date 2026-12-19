`timescale 1ns / 1ps
module trans_conf #(parameter int initial_delay_value = 5)(
    input  logic clk,
    input  logic rst,

    output logic done,
    output logic error,

    inout  wire  sda,
    inout  wire  scl
);
    logic busy;
    logic last_transaction;
    logic wvalid;
    logic rw;

    logic [6:0] slave_addr;
    logic [7:0] reg_addr;
    logic [7:0] wdata;
    logic [7:0] rdata;

    logic rvalid;
    logic i2c_error;

    localparam int bc = $clog2(initial_delay_value + 1);
    logic [bc-1:0] initial_delay_counter;
    enum logic [1:0] {InitialDelay, StartTransaction, WaitForEndTransaction, Stop} state;

    localparam int TRANSACTION_COUNT = 43;
    logic [$clog2(TRANSACTION_COUNT)-1:0] transaction_counter;

    always_comb begin
        case (transaction_counter)
            // --- zasilanie i HPD ---
            6'd0:  {reg_addr, wdata} = {8'hD6, 8'hC0};
            6'd1:  {reg_addr, wdata} = {8'h41, 8'h10};

            // --- rejestry "fixed": wymagane wartosci po kazdym wlaczeniu ---
            6'd2:  {reg_addr, wdata} = {8'h98, 8'h03};
            6'd3:  {reg_addr, wdata} = {8'h9A, 8'hE0};
            6'd4:  {reg_addr, wdata} = {8'h9C, 8'h30};
            6'd5:  {reg_addr, wdata} = {8'h9D, 8'h61};
            6'd6:  {reg_addr, wdata} = {8'hA2, 8'hA4};
            6'd7:  {reg_addr, wdata} = {8'hA3, 8'hA4};
            6'd8:  {reg_addr, wdata} = {8'hE0, 8'hD0};
            6'd9:  {reg_addr, wdata} = {8'hF9, 8'h00};
            6'd10: {reg_addr, wdata} = {8'h55, 8'h02}; // jak w sterowniku Linuksa

            // --- format wejscia ---
            6'd11: {reg_addr, wdata} = {8'h15, 8'h01};
            6'd12: {reg_addr, wdata} = {8'h16, 8'h38};
            6'd13: {reg_addr, wdata} = {8'h17, 8'h00};
            6'd14: {reg_addr, wdata} = {8'h48, 8'h08};
            6'd15: {reg_addr, wdata} = {8'hBA, 8'h60};
            6'd16: {reg_addr, wdata} = {8'hD0, 8'h0C};

            // --- CSC YCbCr (BT.709, zakres 16-235) -> RGB ---
            6'd17: {reg_addr, wdata} = {8'h1A, 8'h24};
            6'd18: {reg_addr, wdata} = {8'h18, 8'hC7}; // A1 = 0x0734
            6'd19: {reg_addr, wdata} = {8'h19, 8'h34};
            6'd20: {reg_addr, wdata} = {8'h1B, 8'hAD};
            6'd21: {reg_addr, wdata} = {8'h1C, 8'h00}; // A3 = 0x0000
            6'd22: {reg_addr, wdata} = {8'h1D, 8'h00};
            6'd23: {reg_addr, wdata} = {8'h1E, 8'h1C}; // A4 = 0x1C1B
            6'd24: {reg_addr, wdata} = {8'h1F, 8'h1B};
            6'd25: {reg_addr, wdata} = {8'h20, 8'h1D}; // B1 = 0x1DDC
            6'd26: {reg_addr, wdata} = {8'h21, 8'hDC};
            6'd27: {reg_addr, wdata} = {8'h22, 8'h04}; // B2 = 0x04AD
            6'd28: {reg_addr, wdata} = {8'h23, 8'hAD};
            6'd29: {reg_addr, wdata} = {8'h24, 8'h1F}; // B3 = 0x1F24
            6'd30: {reg_addr, wdata} = {8'h25, 8'h24};
            6'd31: {reg_addr, wdata} = {8'h26, 8'h01}; // B4 = 0x0135
            6'd32: {reg_addr, wdata} = {8'h27, 8'h35};
            6'd33: {reg_addr, wdata} = {8'h28, 8'h00}; // C1 = 0x0000
            6'd34: {reg_addr, wdata} = {8'h29, 8'h00};
            6'd35: {reg_addr, wdata} = {8'h2A, 8'h04}; // C2 = 0x04AD
            6'd36: {reg_addr, wdata} = {8'h2B, 8'hAD};
            6'd37: {reg_addr, wdata} = {8'h2C, 8'h08}; // C3 = 0x087C
            6'd38: {reg_addr, wdata} = {8'h2D, 8'h7C};
            6'd39: {reg_addr, wdata} = {8'h2E, 8'h1B}; // C4 = 0x1B77
            6'd40: {reg_addr, wdata} = {8'h2F, 8'h77};
            6'd41: {reg_addr, wdata} = {8'h1A, 8'h04};

            // --- tryb wyjscia ---
            6'd42: {reg_addr, wdata} = {8'hAF, 8'h14};

            default: {reg_addr, wdata} = {8'hAF, 8'h14};
        endcase
    end

    assign last_transaction = (transaction_counter == TRANSACTION_COUNT - 1);

    assign slave_addr = 7'h39;
    assign rw         = 1'b0;
    assign wvalid     = (state == StartTransaction);
    assign done       = (state == Stop);

    i2c_master master_inst (
        .clk        (clk),
        .rst        (rst),
        .wvalid     (wvalid),
        .rw         (rw),
        .slave_addr (slave_addr),
        .reg_addr   (reg_addr),
        .wdata      (wdata),
        .rdata      (rdata),
        .rvalid     (rvalid),
        .busy       (busy),
        .error      (i2c_error),
        .sda        (sda),
        .scl        (scl)
    );

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            state <= InitialDelay;
            initial_delay_counter <= bc'(initial_delay_value);
            transaction_counter <= '0;
            error <= 1'b0;
        end
        else begin
            case (state)
                InitialDelay: begin
                    if (initial_delay_counter != 0)
                        initial_delay_counter <= initial_delay_counter - 1'b1;
                    else
                        state <= StartTransaction;
                end
                StartTransaction: begin
                    state <= WaitForEndTransaction;
                end
                WaitForEndTransaction: begin
                    if (!busy) begin
                        if (i2c_error)
                            error <= 1'b1;
                        if (last_transaction)
                            state <= Stop;
                        else begin
                            transaction_counter <= transaction_counter + 1'b1;
                            state <= StartTransaction;
                        end
                    end
                end
                Stop: begin
                end
                default: state <= InitialDelay;
            endcase
        end
    end
endmodule
