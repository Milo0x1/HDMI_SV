`timescale 1ns/1ps
// parameter t_vsu = 1.8, t_vhld = 1.3 - do ustawienia w xdc
module video_gen#(
    parameter int unsigned H_ACTIVE = 1280, // 1280 px/linie
    parameter int unsigned H_FRONT = 110, // przerwa od obrazu do impulsu hsync
    parameter int unsigned H_SYNC = 40, // długość impulsu hsync
    parameter int unsigned H_BACK = 220, // koniec impulsu -> początek kolejnej linii
    parameter int unsigned V_ACTIVE = 720, // liczba generowanych linii w klatce
    parameter int unsigned V_FRONT  = 5, // od obrazu do vsyncd
    parameter int unsigned V_SYNC   = 5, // vsync
    parameter int unsigned V_BACK   = 20, // liczba linii od konca vsync do poczatku kolejnego obrazu
    parameter bit H_SYNC_POSITIVE = 1'b1, // polaryzacja hsync 
    parameter bit V_SYNC_POSITIVE = 1'b1, // polaryzacja vsync
    localparam int unsigned FRAME_WORDS = H_ACTIVE * V_ACTIVE, // ile pikseli z klatki trzeba przechowac
    localparam int unsigned ADDR_WIDTH = FRAME_WORDS > 1 ? $clog2(FRAME_WORDS) : 1 // szerokosc adresu tego slowa
)(
    input logic vclk, // video clock
    input logic rst, // reset

    output logic                  mem_rd_en, // sygnał zezwolenia na odczyt
    output logic [ADDR_WIDTH-1:0] mem_rd_addr, // adres żądanego słowa
    input  logic [15:0]           mem_rd_data, // zwrócone 16-bitowe słowo


    output logic [15:0]           hd_d, // dane piksela
    output logic                  hd_de, // data enable - na 1 hd_d jest widoczne, na 0 trwa wygaszanie
    output logic                  hd_hsync, // impuls hsync
    output logic                  hd_vsync // impuls vsync
);


    localparam int unsigned H_TOTAL = H_ACTIVE + H_FRONT + H_SYNC + H_BACK;
    localparam int unsigned V_TOTAL = V_ACTIVE + V_FRONT + V_SYNC + V_BACK;
    localparam int unsigned H_WIDTH = H_TOTAL > 1 ? $clog2(H_TOTAL) : 1;
    localparam int unsigned V_WIDTH = V_TOTAL > 1 ? $clog2(V_TOTAL) : 1;

    logic [H_WIDTH-1:0] x;
    logic [V_WIDTH-1:0] y;
    logic hsync_window, vsync_window;

    assign mem_rd_en = !rst && (x < H_ACTIVE) && (y < V_ACTIVE);
    assign hsync_window = (x >= H_ACTIVE + H_FRONT) && (x < H_ACTIVE + H_FRONT + H_SYNC); //czy trwa hsync
    assign vsync_window = (y >= V_ACTIVE + V_FRONT) && (y < V_ACTIVE + V_FRONT + V_SYNC); // czy trwa vsync

    assign hd_d = hd_de ? mem_rd_data : 16'h0000;

     always_ff @(posedge vclk) begin
        if (rst) begin
            x           <= '0;
            y           <= '0;
            mem_rd_addr <= '0;
            hd_de       <= 1'b0;
            hd_hsync    <= !H_SYNC_POSITIVE;
            hd_vsync    <= !V_SYNC_POSITIVE;
        end else begin
            hd_de    <= mem_rd_en;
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
            if (mem_rd_en) begin
                if (mem_rd_addr == FRAME_WORDS - 1)
                    mem_rd_addr <= '0;
                else
                    mem_rd_addr <= mem_rd_addr + 1'b1;
            end
        end
    end



endmodule