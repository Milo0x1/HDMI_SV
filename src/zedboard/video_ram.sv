`timescale 1ns / 1ps
// Pamiec obrazu: true dual port, inicjalizowana z pliku przy bitstreamie
// Port A: AXI BRAM Ctrl (100 MHz, zapis z UART), adres w bajtach
// Port B: video_gen (clk_pix, tylko odczyt), adres w bajtach
module video_ram #(
    parameter int    WORDS = 65536,       // 256 KB / 4 (obraz 320x240 = 150 KB)
    parameter string FILE  = "image.mem"
)(
    input  logic        a_clk,
    input  logic        a_en,
    input  logic [3:0]  a_we,
    input  logic [31:0] a_addr,
    input  logic [31:0] a_din,
    output logic [31:0] a_dout,

    input  logic        b_clk,
    input  logic        b_en,
    input  logic [31:0] b_addr,
    output logic [31:0] b_dout
);
    localparam int AW = $clog2(WORDS);

    (* ram_style = "block" *) logic [31:0] mem [0:WORDS-1];
    initial $readmemh(FILE, mem);

    wire [AW-1:0] a_word = a_addr[AW+1:2];
    wire [AW-1:0] b_word = b_addr[AW+1:2];

    always_ff @(posedge a_clk)
        if (a_en) begin
            for (int i = 0; i < 4; i++)
                if (a_we[i]) mem[a_word][8*i +: 8] <= a_din[8*i +: 8];
            a_dout <= mem[a_word];
        end

    always_ff @(posedge b_clk)
        if (b_en) b_dout <= mem[b_word];
endmodule
