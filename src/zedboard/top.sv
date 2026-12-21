`timescale 1ns / 1ps
// LD0 = locked, LD1 = ADV skonfigurowany, BTNC = reset

module top (
    input  wire         GCLK,
    input  wire         BTNC,

    output logic        LD0,
    output logic        LD1,

    output wire         HD_CLK,
    output logic [15:0] HD_D,
    output logic        HD_DE,
    output logic        HD_HSYNC,
    output logic        HD_VSYNC,
    input  wire         HD_INT,
    inout  wire         HD_SCL,
    inout  wire         HD_SDA
);

    // Zegary
    logic clk_pix, locked;

    clock_video #(
        .CLK_IN_HZ (100_000_000),
        .W         (640),
        .H         (480),
        .HZ        (60)
    ) u_clock (
        .clk_in  (GCLK),
        .rst     (BTNC),
        .clk_pix (clk_pix),
        .hd_clk  (HD_CLK),
        .locked  (locked)
    );

    // Reset w domenie 100 MHz
    (* ASYNC_REG = "TRUE" *) logic [1:0] rst100_sync = 2'b11;
    always_ff @(posedge GCLK or posedge BTNC)
        if (BTNC) rst100_sync <= 2'b11;
        else      rst100_sync <= {rst100_sync[0], 1'b0};
    wire rst_100 = rst100_sync[1];

    // Konfiguracja ADV7511
    logic cfg_done, cfg_error;
    logic [11:0] width, height;
    logic edid_valid;
    
    trans_conf #(
        .initial_delay_value (2_000_000),
        .TIMEOUT_CYCLES      (25_000_000)
    ) u_conf (
        .clk        (GCLK),
        .rst        (rst_100),
        .done       (cfg_done),
        .error      (cfg_error),
        .sda        (HD_SDA),
        .scl        (HD_SCL),
        .width      (width),
        .height     (height),
        .edid_valid (edid_valid)
    );
    // Reset w domenie pikseli
    wire rst_pix_async = BTNC | ~locked | ~cfg_done;
    (* ASYNC_REG = "TRUE" *) logic [1:0] rstpix_sync = 2'b11;
    always_ff @(posedge clk_pix or posedge rst_pix_async)
        if (rst_pix_async) rstpix_sync <= 2'b11;
        else               rstpix_sync <= {rstpix_sync[0], 1'b0};
    wire rst_pix = rstpix_sync[1];

    // Pamiec obrazu: AXI (port A) + video (port B)
    logic [31:0] mem_byte_addr;
    logic [31:0] mem_rd_data;
    logic        mem_rd_en;

    logic [18:0] bram_addr;
    logic [31:0] bram_din, bram_dout;
    logic [3:0]  bram_we;
    logic        bram_en, bram_clk;

    axi_sys_wrapper u_axi_sys (
        .clk                (GCLK),
        .rstn               (~rst_100),

        .BRAM_PORTA_addr    (bram_addr),
        .BRAM_PORTA_clk     (bram_clk),
        .BRAM_PORTA_din     (bram_din),
        .BRAM_PORTA_dout    (bram_dout),
        .BRAM_PORTA_en      (bram_en),
        .BRAM_PORTA_rst     (),
        .BRAM_PORTA_we      (bram_we),

        // AXI nieuzywane: valid/ready = 0, reszta niepodlaczona
        .S_AXI_BRAM_arvalid (1'b0),
        .S_AXI_BRAM_awvalid (1'b0),
        .S_AXI_BRAM_wvalid  (1'b0),
        .S_AXI_BRAM_bready  (1'b0),
        .S_AXI_BRAM_rready  (1'b0),
        .S_AXI_UART_arvalid (1'b0),
        .S_AXI_UART_awvalid (1'b0),
        .S_AXI_UART_wvalid  (1'b0),
        .S_AXI_UART_bready  (1'b0),
        .S_AXI_UART_rready  (1'b0),
        .UART_rxd           (1'b1)  // idle
    );

    video_ram u_ram (
        .a_clk  (bram_clk),
        .a_en   (bram_en),
        .a_we   (bram_we),
        .a_addr (32'(bram_addr)),
        .a_din  (bram_din),
        .a_dout (bram_dout),
        .b_clk  (clk_pix),
        .b_en   (mem_rd_en),
        .b_addr (mem_byte_addr),
        .b_dout (mem_rd_data)
    );

    // Generator obrazu
    logic [15:0] vid_d;
    logic        vid_de, vid_hs, vid_vs;

    video_gen #(
        .IMG_W (320),
        .IMG_H (240)
    ) u_video (
        .vclk          (clk_pix),
        .rst           (rst_pix),
        .mem_rd_en     (mem_rd_en),
        .mem_rd_addr   (),
        .mem_byte_addr (mem_byte_addr),
        .mem_rd_data   (mem_rd_data),
        .hd_d          (vid_d),
        .hd_de         (vid_de),
        .hd_hsync      (vid_hs),
        .hd_vsync      (vid_vs)
    );

    // Wyjscia rejestrowane w IOB
    (* IOB = "TRUE" *) logic [15:0] hd_d_q;
    (* IOB = "TRUE" *) logic        hd_de_q, hd_hs_q, hd_vs_q;

    always_ff @(posedge clk_pix) begin
        hd_d_q  <= vid_d;
        hd_de_q <= vid_de;
        hd_hs_q <= vid_hs;
        hd_vs_q <= vid_vs;
    end

    assign HD_D = {hd_d_q[7:0], hd_d_q[15:8]};
    assign HD_DE    = hd_de_q;
    assign HD_HSYNC = hd_hs_q;
    assign HD_VSYNC = hd_vs_q;

    // Diody
    assign LD0 = locked;
    assign LD1 = edid_valid;
endmodule
