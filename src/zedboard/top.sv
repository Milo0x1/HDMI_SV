`timescale 1ns / 1ps
// LD0 = locked, LD1 = edid_valid, BTNC = reset toru HDMI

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
    inout  wire         HD_SDA,

    inout  wire [14:0]  DDR_addr,
    inout  wire [2:0]   DDR_ba,
    inout  wire         DDR_cas_n,
    inout  wire         DDR_ck_n,
    inout  wire         DDR_ck_p,
    inout  wire         DDR_cke,
    inout  wire         DDR_cs_n,
    inout  wire [3:0]   DDR_dm,
    inout  wire [31:0]  DDR_dq,
    inout  wire [3:0]   DDR_dqs_n,
    inout  wire [3:0]   DDR_dqs_p,
    inout  wire         DDR_odt,
    inout  wire         DDR_ras_n,
    inout  wire         DDR_reset_n,
    inout  wire         DDR_we_n,

    inout  wire         FIXED_IO_ddr_vrn,
    inout  wire         FIXED_IO_ddr_vrp,
    inout  wire [53:0]  FIXED_IO_mio,
    inout  wire         FIXED_IO_ps_clk,
    inout  wire         FIXED_IO_ps_porb,
    inout  wire         FIXED_IO_ps_srstb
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

    // AXI4-Lite: oba wrappery korzystaja z zegara i resetu z PS.
    wire        axi_clk;
    wire [0:0]  axi_rstn;

    wire [31:0] axi_awaddr;
    wire [2:0]  axi_awprot;
    wire        axi_awvalid, axi_awready;
    wire [31:0] axi_wdata;
    wire [3:0]  axi_wstrb;
    wire        axi_wvalid, axi_wready;
    wire [1:0]  axi_bresp;
    wire        axi_bvalid, axi_bready;

    wire [31:0] axi_araddr;
    wire [2:0]  axi_arprot;
    wire        axi_arvalid, axi_arready;
    wire [31:0] axi_rdata;
    wire [1:0]  axi_rresp;
    wire        axi_rvalid, axi_rready;

    processor_wrapper u_processor (
        .DDR_addr           (DDR_addr),
        .DDR_ba             (DDR_ba),
        .DDR_cas_n          (DDR_cas_n),
        .DDR_ck_n           (DDR_ck_n),
        .DDR_ck_p           (DDR_ck_p),
        .DDR_cke            (DDR_cke),
        .DDR_cs_n           (DDR_cs_n),
        .DDR_dm             (DDR_dm),
        .DDR_dq             (DDR_dq),
        .DDR_dqs_n          (DDR_dqs_n),
        .DDR_dqs_p          (DDR_dqs_p),
        .DDR_odt            (DDR_odt),
        .DDR_ras_n          (DDR_ras_n),
        .DDR_reset_n        (DDR_reset_n),
        .DDR_we_n           (DDR_we_n),

        .FIXED_IO_ddr_vrn   (FIXED_IO_ddr_vrn),
        .FIXED_IO_ddr_vrp   (FIXED_IO_ddr_vrp),
        .FIXED_IO_mio       (FIXED_IO_mio),
        .FIXED_IO_ps_clk    (FIXED_IO_ps_clk),
        .FIXED_IO_ps_porb   (FIXED_IO_ps_porb),
        .FIXED_IO_ps_srstb  (FIXED_IO_ps_srstb),

        .clk                (axi_clk),
        .rstn               (axi_rstn),

        .M_AXI_BRAM_awaddr  (axi_awaddr),
        .M_AXI_BRAM_awprot  (axi_awprot),
        .M_AXI_BRAM_awvalid (axi_awvalid),
        .M_AXI_BRAM_awready (axi_awready),

        .M_AXI_BRAM_wdata   (axi_wdata),
        .M_AXI_BRAM_wstrb   (axi_wstrb),
        .M_AXI_BRAM_wvalid  (axi_wvalid),
        .M_AXI_BRAM_wready  (axi_wready),

        .M_AXI_BRAM_bresp   (axi_bresp),
        .M_AXI_BRAM_bvalid  (axi_bvalid),
        .M_AXI_BRAM_bready  (axi_bready),

        .M_AXI_BRAM_araddr  (axi_araddr),
        .M_AXI_BRAM_arprot  (axi_arprot),
        .M_AXI_BRAM_arvalid (axi_arvalid),
        .M_AXI_BRAM_arready (axi_arready),

        .M_AXI_BRAM_rdata   (axi_rdata),
        .M_AXI_BRAM_rresp   (axi_rresp),
        .M_AXI_BRAM_rvalid  (axi_rvalid),
        .M_AXI_BRAM_rready  (axi_rready)
    );

    // Pamiec obrazu: AXI (port A) + video (port B)
    logic [31:0] mem_byte_addr;
    logic [31:0] mem_rd_data;
    logic        mem_rd_en;

    logic [18:0] bram_addr;
    logic [31:0] bram_din, bram_dout;
    logic [3:0]  bram_we;
    logic        bram_en, bram_clk;

    axi_sys_wrapper u_axi_sys (
        .clk                (axi_clk),
        .rstn               (axi_rstn[0]),

        .BRAM_PORTA_addr    (bram_addr),
        .BRAM_PORTA_clk     (bram_clk),
        .BRAM_PORTA_din     (bram_din),
        .BRAM_PORTA_dout    (bram_dout),
        .BRAM_PORTA_en      (bram_en),
        .BRAM_PORTA_rst     (),
        .BRAM_PORTA_we      (bram_we),

        // Dla okna 512 KiB od 0x40000000 bity [18:0] to lokalny adres bajtowy.
        .S_AXI_BRAM_awaddr  (axi_awaddr[18:0]),
        .S_AXI_BRAM_awprot  (axi_awprot),
        .S_AXI_BRAM_awvalid (axi_awvalid),
        .S_AXI_BRAM_awready (axi_awready),

        .S_AXI_BRAM_wdata   (axi_wdata),
        .S_AXI_BRAM_wstrb   (axi_wstrb),
        .S_AXI_BRAM_wvalid  (axi_wvalid),
        .S_AXI_BRAM_wready  (axi_wready),

        .S_AXI_BRAM_bresp   (axi_bresp),
        .S_AXI_BRAM_bvalid  (axi_bvalid),
        .S_AXI_BRAM_bready  (axi_bready),

        .S_AXI_BRAM_araddr  (axi_araddr[18:0]),
        .S_AXI_BRAM_arprot  (axi_arprot),
        .S_AXI_BRAM_arvalid (axi_arvalid),
        .S_AXI_BRAM_arready (axi_arready),

        .S_AXI_BRAM_rdata   (axi_rdata),
        .S_AXI_BRAM_rresp   (axi_rresp),
        .S_AXI_BRAM_rvalid  (axi_rvalid),
        .S_AXI_BRAM_rready  (axi_rready),

        // AXI UART nieuzywane, wejscia w stanie spoczynku
        .S_AXI_UART_araddr  (4'b0),
        .S_AXI_UART_arready (),
        .S_AXI_UART_arvalid (1'b0),
        .S_AXI_UART_awaddr  (4'b0),
        .S_AXI_UART_awready (),
        .S_AXI_UART_awvalid (1'b0),
        .S_AXI_UART_bready  (1'b0),
        .S_AXI_UART_bresp   (),
        .S_AXI_UART_bvalid  (),
        .S_AXI_UART_rdata   (),
        .S_AXI_UART_rready  (1'b0),
        .S_AXI_UART_rresp   (),
        .S_AXI_UART_rvalid  (),
        .S_AXI_UART_wdata   (32'b0),
        .S_AXI_UART_wready  (),
        .S_AXI_UART_wstrb   (4'b0),
        .S_AXI_UART_wvalid  (1'b0),
        .UART_rxd           (1'b1),  // idle
        .UART_txd           ()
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

    assign HD_D     = {hd_d_q[7:0], hd_d_q[15:8]};
    assign HD_DE    = hd_de_q;
    assign HD_HSYNC = hd_hs_q;
    assign HD_VSYNC = hd_vs_q;

    // Diody
    assign LD0 = locked;
    assign LD1 = edid_valid;
endmodule
