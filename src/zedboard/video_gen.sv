`timescale 1ns/1ps
// parameter t_vsu = 1.8, t_vhld = 1.3 - do ustawienia w xdc
module video_gen#(
    // domyslnie 640x480@60 (zegar pikseli 25.175 MHz)
    parameter int unsigned H_ACTIVE = 640, // px/linie
    parameter int unsigned H_FRONT = 16, // przerwa od obrazu do impulsu hsync
    parameter int unsigned H_SYNC = 96, // długość impulsu hsync
    parameter int unsigned H_BACK = 48, // koniec impulsu -> początek kolejnej linii
    parameter int unsigned V_ACTIVE = 480, // liczba generowanych linii w klatce
    parameter int unsigned V_FRONT  = 10, // od obrazu do vsync
    parameter int unsigned V_SYNC   = 2, // vsync
    parameter int unsigned V_BACK   = 33, // liczba linii od konca vsync do poczatku kolejnego obrazu
    parameter bit H_SYNC_POSITIVE = 1'b0, // polaryzacja hsync (640x480: ujemna)
    parameter bit V_SYNC_POSITIVE = 1'b0, // polaryzacja vsync (640x480: ujemna)
    parameter int unsigned IMG_W = 320, // szerokosc obrazu w BRAM (parzysta)
    parameter int unsigned IMG_H = 240, // wysokosc obrazu w BRAM
    localparam int unsigned FRAME_WORDS = IMG_W * IMG_H, // ile pikseli obrazu jest w pamieci
    localparam int unsigned ADDR_WIDTH = FRAME_WORDS > 1 ? $clog2(FRAME_WORDS) : 1 // szerokosc adresu piksela
)(
    input logic vclk, // video clock
    input logic rst, // reset

    output logic                  mem_rd_en, // sygnał zezwolenia na odczyt
    output logic [ADDR_WIDTH-1:0] mem_rd_addr, // numer piksela w obrazie
    output logic [31:0]           mem_byte_addr, // adres w bajtach dla portu BRAM (slowo 32-bit = 2 piksele)
    input  logic [31:0]           mem_rd_data, // zwrócone 32-bitowe słowo: [15:0] piksel parzysty, [31:16] nieparzysty

    output logic [15:0]           hd_d, // dane piksela (YCbCr 4:2:2)
    output logic                  hd_de, // data enable - na 1 hd_d jest widoczne, na 0 trwa wygaszanie
    output logic                  hd_hsync, // impuls hsync
    output logic                  hd_vsync // impuls vsync
);

    localparam int unsigned H_TOTAL = H_ACTIVE + H_FRONT + H_SYNC + H_BACK;
    localparam int unsigned V_TOTAL = V_ACTIVE + V_FRONT + V_SYNC + V_BACK;
    localparam int unsigned H_WIDTH = H_TOTAL > 1 ? $clog2(H_TOTAL) : 1;
    localparam int unsigned V_WIDTH = V_TOTAL > 1 ? $clog2(V_TOTAL) : 1;

    localparam logic [15:0] BLACK = 16'h1080; // czarny w YCbCr: Y=0x10, Cb/Cr=0x80

    logic [H_WIDTH-1:0] x;
    logic [V_WIDTH-1:0] y;
    logic hsync_window, vsync_window;
    logic active; // widoczna czesc ekranu
    logic in_img; // piksel nalezy do obrazu z BRAM
    logic half_q; // opozniony bit 0 adresu: ktora polowka slowa
    logic img_q;  // opozniony in_img

    assign active    = (x < H_ACTIVE) && (y < V_ACTIVE);
    assign in_img    = (x < IMG_W) && (y < IMG_H);
    assign mem_rd_en = !rst && in_img;
    assign hsync_window = (x >= H_ACTIVE + H_FRONT) && (x < H_ACTIVE + H_FRONT + H_SYNC); //czy trwa hsync
    assign vsync_window = (y >= V_ACTIVE + V_FRONT) && (y < V_ACTIVE + V_FRONT + V_SYNC); // czy trwa vsync

    // numer piksela -> numer slowa (>>1) -> adres w bajtach (<<2)
    assign mem_byte_addr = 32'(mem_rd_addr >> 1) << 2;

    // dane z BRAM przychodza cykl po adresie, tak jak hd_de / half_q / img_q
    assign hd_d = !hd_de ? 16'h0000 :
                  !img_q ? BLACK :
                  (half_q ? mem_rd_data[31:16] : mem_rd_data[15:0]);

    always_ff @(posedge vclk) begin
        if (rst) begin
            x           <= '0;
            y           <= '0;
            mem_rd_addr <= '0;
            hd_de       <= 1'b0;
            half_q      <= 1'b0;
            img_q       <= 1'b0;
            hd_hsync    <= !H_SYNC_POSITIVE;
            hd_vsync    <= !V_SYNC_POSITIVE;
        end else begin
            hd_de    <= active;
            half_q   <= mem_rd_addr[0];
            img_q    <= in_img;
            hd_hsync <= H_SYNC_POSITIVE ? hsync_window : !hsync_window;
            hd_vsync <= V_SYNC_POSITIVE ? vsync_window : !vsync_window;

            if (x == H_TOTAL - 1) begin // przechodzi do nastepnej linii
                x <= '0;
                if (y == V_TOTAL - 1)
                    y <= '0;
                else
                    y <= y + 1'b1;
            end else begin
                x <= x + 1'b1;
            end
            if (mem_rd_en) begin // adres rosnie tylko wewnatrz obrazu
                if (mem_rd_addr == FRAME_WORDS - 1)
                    mem_rd_addr <= '0;
                else
                    mem_rd_addr <= mem_rd_addr + 1'b1;
            end
        end
    end

endmodule
