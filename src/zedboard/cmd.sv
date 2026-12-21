`timescale 1ns / 1ps
// Odczyt komend z Uartlite (STAT 0x08, RX 0x00); 'r'/'g'/'b' wypelnia BRAM kolorem
module cmd #(parameter int N_WORDS = 38400)(
    input  logic        clk, rst,
    input  logic        uart_arready, uart_rvalid, bram_awready, bram_wready, bram_bvalid,
    input  logic [31:0] uart_rdata,
    output logic        uart_arvalid, uart_rready, bram_awvalid, bram_wvalid, bram_bready,
    output logic [15:0] uart_araddr,
    output logic [31:0] bram_awaddr, bram_wdata
);
    enum logic [1:0] {STAT, RX, FILL} st;
    assign uart_araddr = (st == RX) ? 16'h0 : 16'h8;
    assign uart_rready = 1'b1;
    assign bram_bready = 1'b1;

    always_ff @(posedge clk) begin
        if (uart_arvalid && uart_arready) uart_arvalid <= 1'b0;
        if (bram_awvalid && bram_awready) bram_awvalid <= 1'b0;
        if (bram_wvalid  && bram_wready)  bram_wvalid  <= 1'b0;

        if (rst) begin
            st <= STAT; uart_arvalid <= 1'b1; bram_awvalid <= 1'b0; bram_wvalid <= 1'b0;
        end else case (st)
            STAT: if (uart_rvalid) begin                 // bit0 = jest bajt w RX FIFO
                st <= uart_rdata[0] ? RX : STAT;
                uart_arvalid <= 1'b1;
            end
            RX: if (uart_rvalid) begin
                bram_awaddr <= '0;
                st <= FILL; bram_awvalid <= 1'b1; bram_wvalid <= 1'b1;
                case (uart_rdata[7:0])
                    "r":     bram_wdata <= 32'h3FF03F66;
                    "g":     bram_wdata <= 32'hAD1AAD2A;
                    "b":     bram_wdata <= 32'h207620F0;
                    default: begin                       // inny znak: ignoruj
                        st <= STAT; uart_arvalid <= 1'b1;
                        bram_awvalid <= 1'b0; bram_wvalid <= 1'b0;
                    end
                endcase
            end
            FILL: if (bram_bvalid) begin
                if (bram_awaddr == 4*(N_WORDS-1)) begin
                    st <= STAT; uart_arvalid <= 1'b1;
                end else begin
                    bram_awaddr <= bram_awaddr + 4;
                    bram_awvalid <= 1'b1; bram_wvalid <= 1'b1;
                end
            end
        endcase
    end
endmodule
