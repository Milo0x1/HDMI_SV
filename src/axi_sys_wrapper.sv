//Copyright 1986-2022 Xilinx, Inc. All Rights Reserved.
//Copyright 2022-2025 Advanced Micro Devices, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2025.2 (lin64) Build 6299465 Fri Nov 14 12:34:56 MST 2025
//Date        : Sat Dec  5 20:04:21 2026
//Host        : milo-lap running 64-bit Manjaro Linux
//Command     : generate_target axi_sys_wrapper.bd
//Design      : axi_sys_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module axi_sys_wrapper
   (BRAM_VIDEO_addr,
    BRAM_VIDEO_clk,
    BRAM_VIDEO_din,
    BRAM_VIDEO_dout,
    BRAM_VIDEO_en,
    BRAM_VIDEO_rst,
    BRAM_VIDEO_we,
    S_AXI_BRAM_araddr,
    S_AXI_BRAM_arprot,
    S_AXI_BRAM_arready,
    S_AXI_BRAM_arvalid,
    S_AXI_BRAM_awaddr,
    S_AXI_BRAM_awprot,
    S_AXI_BRAM_awready,
    S_AXI_BRAM_awvalid,
    S_AXI_BRAM_bready,
    S_AXI_BRAM_bresp,
    S_AXI_BRAM_bvalid,
    S_AXI_BRAM_rdata,
    S_AXI_BRAM_rready,
    S_AXI_BRAM_rresp,
    S_AXI_BRAM_rvalid,
    S_AXI_BRAM_wdata,
    S_AXI_BRAM_wready,
    S_AXI_BRAM_wstrb,
    S_AXI_BRAM_wvalid,
    S_AXI_UART_araddr,
    S_AXI_UART_arready,
    S_AXI_UART_arvalid,
    S_AXI_UART_awaddr,
    S_AXI_UART_awready,
    S_AXI_UART_awvalid,
    S_AXI_UART_bready,
    S_AXI_UART_bresp,
    S_AXI_UART_bvalid,
    S_AXI_UART_rdata,
    S_AXI_UART_rready,
    S_AXI_UART_rresp,
    S_AXI_UART_rvalid,
    S_AXI_UART_wdata,
    S_AXI_UART_wready,
    S_AXI_UART_wstrb,
    S_AXI_UART_wvalid,
    UART_rxd,
    UART_txd,
    clk,
    rstn);
  input [31:0]BRAM_VIDEO_addr;
  input BRAM_VIDEO_clk;
  input [31:0]BRAM_VIDEO_din;
  output [31:0]BRAM_VIDEO_dout;
  input BRAM_VIDEO_en;
  input BRAM_VIDEO_rst;
  input [3:0]BRAM_VIDEO_we;
  input [17:0]S_AXI_BRAM_araddr;
  input [2:0]S_AXI_BRAM_arprot;
  output S_AXI_BRAM_arready;
  input S_AXI_BRAM_arvalid;
  input [17:0]S_AXI_BRAM_awaddr;
  input [2:0]S_AXI_BRAM_awprot;
  output S_AXI_BRAM_awready;
  input S_AXI_BRAM_awvalid;
  input S_AXI_BRAM_bready;
  output [1:0]S_AXI_BRAM_bresp;
  output S_AXI_BRAM_bvalid;
  output [31:0]S_AXI_BRAM_rdata;
  input S_AXI_BRAM_rready;
  output [1:0]S_AXI_BRAM_rresp;
  output S_AXI_BRAM_rvalid;
  input [31:0]S_AXI_BRAM_wdata;
  output S_AXI_BRAM_wready;
  input [3:0]S_AXI_BRAM_wstrb;
  input S_AXI_BRAM_wvalid;
  input [3:0]S_AXI_UART_araddr;
  output S_AXI_UART_arready;
  input S_AXI_UART_arvalid;
  input [3:0]S_AXI_UART_awaddr;
  output S_AXI_UART_awready;
  input S_AXI_UART_awvalid;
  input S_AXI_UART_bready;
  output [1:0]S_AXI_UART_bresp;
  output S_AXI_UART_bvalid;
  output [31:0]S_AXI_UART_rdata;
  input S_AXI_UART_rready;
  output [1:0]S_AXI_UART_rresp;
  output S_AXI_UART_rvalid;
  input [31:0]S_AXI_UART_wdata;
  output S_AXI_UART_wready;
  input [3:0]S_AXI_UART_wstrb;
  input S_AXI_UART_wvalid;
  input UART_rxd;
  output UART_txd;
  input clk;
  input rstn;

  wire [31:0]BRAM_VIDEO_addr;
  wire BRAM_VIDEO_clk;
  wire [31:0]BRAM_VIDEO_din;
  wire [31:0]BRAM_VIDEO_dout;
  wire BRAM_VIDEO_en;
  wire BRAM_VIDEO_rst;
  wire [3:0]BRAM_VIDEO_we;
  wire [17:0]S_AXI_BRAM_araddr;
  wire [2:0]S_AXI_BRAM_arprot;
  wire S_AXI_BRAM_arready;
  wire S_AXI_BRAM_arvalid;
  wire [17:0]S_AXI_BRAM_awaddr;
  wire [2:0]S_AXI_BRAM_awprot;
  wire S_AXI_BRAM_awready;
  wire S_AXI_BRAM_awvalid;
  wire S_AXI_BRAM_bready;
  wire [1:0]S_AXI_BRAM_bresp;
  wire S_AXI_BRAM_bvalid;
  wire [31:0]S_AXI_BRAM_rdata;
  wire S_AXI_BRAM_rready;
  wire [1:0]S_AXI_BRAM_rresp;
  wire S_AXI_BRAM_rvalid;
  wire [31:0]S_AXI_BRAM_wdata;
  wire S_AXI_BRAM_wready;
  wire [3:0]S_AXI_BRAM_wstrb;
  wire S_AXI_BRAM_wvalid;
  wire [3:0]S_AXI_UART_araddr;
  wire S_AXI_UART_arready;
  wire S_AXI_UART_arvalid;
  wire [3:0]S_AXI_UART_awaddr;
  wire S_AXI_UART_awready;
  wire S_AXI_UART_awvalid;
  wire S_AXI_UART_bready;
  wire [1:0]S_AXI_UART_bresp;
  wire S_AXI_UART_bvalid;
  wire [31:0]S_AXI_UART_rdata;
  wire S_AXI_UART_rready;
  wire [1:0]S_AXI_UART_rresp;
  wire S_AXI_UART_rvalid;
  wire [31:0]S_AXI_UART_wdata;
  wire S_AXI_UART_wready;
  wire [3:0]S_AXI_UART_wstrb;
  wire S_AXI_UART_wvalid;
  wire UART_rxd;
  wire UART_txd;
  wire clk;
  wire rstn;

  axi_sys axi_sys_i
       (.BRAM_VIDEO_addr(BRAM_VIDEO_addr),
        .BRAM_VIDEO_clk(BRAM_VIDEO_clk),
        .BRAM_VIDEO_din(BRAM_VIDEO_din),
        .BRAM_VIDEO_dout(BRAM_VIDEO_dout),
        .BRAM_VIDEO_en(BRAM_VIDEO_en),
        .BRAM_VIDEO_rst(BRAM_VIDEO_rst),
        .BRAM_VIDEO_we(BRAM_VIDEO_we),
        .S_AXI_BRAM_araddr(S_AXI_BRAM_araddr),
        .S_AXI_BRAM_arprot(S_AXI_BRAM_arprot),
        .S_AXI_BRAM_arready(S_AXI_BRAM_arready),
        .S_AXI_BRAM_arvalid(S_AXI_BRAM_arvalid),
        .S_AXI_BRAM_awaddr(S_AXI_BRAM_awaddr),
        .S_AXI_BRAM_awprot(S_AXI_BRAM_awprot),
        .S_AXI_BRAM_awready(S_AXI_BRAM_awready),
        .S_AXI_BRAM_awvalid(S_AXI_BRAM_awvalid),
        .S_AXI_BRAM_bready(S_AXI_BRAM_bready),
        .S_AXI_BRAM_bresp(S_AXI_BRAM_bresp),
        .S_AXI_BRAM_bvalid(S_AXI_BRAM_bvalid),
        .S_AXI_BRAM_rdata(S_AXI_BRAM_rdata),
        .S_AXI_BRAM_rready(S_AXI_BRAM_rready),
        .S_AXI_BRAM_rresp(S_AXI_BRAM_rresp),
        .S_AXI_BRAM_rvalid(S_AXI_BRAM_rvalid),
        .S_AXI_BRAM_wdata(S_AXI_BRAM_wdata),
        .S_AXI_BRAM_wready(S_AXI_BRAM_wready),
        .S_AXI_BRAM_wstrb(S_AXI_BRAM_wstrb),
        .S_AXI_BRAM_wvalid(S_AXI_BRAM_wvalid),
        .S_AXI_UART_araddr(S_AXI_UART_araddr),
        .S_AXI_UART_arready(S_AXI_UART_arready),
        .S_AXI_UART_arvalid(S_AXI_UART_arvalid),
        .S_AXI_UART_awaddr(S_AXI_UART_awaddr),
        .S_AXI_UART_awready(S_AXI_UART_awready),
        .S_AXI_UART_awvalid(S_AXI_UART_awvalid),
        .S_AXI_UART_bready(S_AXI_UART_bready),
        .S_AXI_UART_bresp(S_AXI_UART_bresp),
        .S_AXI_UART_bvalid(S_AXI_UART_bvalid),
        .S_AXI_UART_rdata(S_AXI_UART_rdata),
        .S_AXI_UART_rready(S_AXI_UART_rready),
        .S_AXI_UART_rresp(S_AXI_UART_rresp),
        .S_AXI_UART_rvalid(S_AXI_UART_rvalid),
        .S_AXI_UART_wdata(S_AXI_UART_wdata),
        .S_AXI_UART_wready(S_AXI_UART_wready),
        .S_AXI_UART_wstrb(S_AXI_UART_wstrb),
        .S_AXI_UART_wvalid(S_AXI_UART_wvalid),
        .UART_rxd(UART_rxd),
        .UART_txd(UART_txd),
        .clk(clk),
        .rstn(rstn));
endmodule
