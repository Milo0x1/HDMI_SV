    `timescale 1ns / 1ps
    //////////////////////////////////////////////////////////////////////////////////
    // Company: 
    // Engineer: 
    // 
    // Create Date: 05.12.2026 11:50:12
    // Design Name: 
    // Module Name: trans_conf
    // Project Name: 
    // Target Devices: 
    // Tool Versions: 
    // Description: 
    // 
    // Dependencies: 
    // 
    // Revision:
    // Revision 0.01 - File Created
    // Additional Comments:
    // 
    //////////////////////////////////////////////////////////////////////////////////


    module trans_conf #(parameter initial_delay_value = 5)(
        input clk,
        input rst,

        output done,
    
        inout sda,
        inout scl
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
    logic error;

    localparam bc = $clog2(initial_delay_value+1);
    logic [bc-1 : 0] initial_delay_counter;
    enum logic [1:0] {InitialDelay, StartTransaction, WaitForEndTransaction, Stop} state;


    localparam TRANSACTION_COUNT = 16;
    logic [$clog2(TRANSACTION_COUNT)-1:0] transaction_counter;
    assign last_transaction = (transaction_counter == TRANSACTION_COUNT - 1);

    assign slave_addr = 7'h39;
    assign rw         = 1'b0;
    assign wvalid = (state == StartTransaction);
    assign done   = (state == Stop);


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
        .error      (error),
        .sda        (sda),
        .scl        (scl)
    );
    always_ff @(posedge clk, posedge rst) begin
        if(rst) begin
            state <= InitialDelay;
            initial_delay_counter <= initial_delay_value;
            transaction_counter <= '0;
        end
        else begin
            case (state)
                InitialDelay: begin
                    if(initial_delay_counter != 0)
                        initial_delay_counter <= initial_delay_counter - 1'b1; 
                    else 
                        state <= StartTransaction;
                end
                StartTransaction: begin
                    state <= WaitForEndTransaction;
                end
                WaitForEndTransaction: begin
                    if (!busy) begin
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
            endcase
        end
    end
    endmodule
