`timescale 1ns / 1ps

`default_nettype none

module clock_video
    import video_modes_pkg::*;
#(
    parameter int CLK_IN_HZ = 100_000_000,
    parameter int W = 1280,
    parameter int H = 720,
    parameter int HZ = 60
)(
    input wire clk_in,
    input wire rst,
    output logic clk_pix,
    output logic hd_clk,
    output logic locked
);

    localparam timing_t T = get_timing(W, H, HZ);
    localparam int F_PIX_HZ = T.f_pix;
    localparam logic [31:0] CFG = mmcm_calc(CLK_IN_HZ, F_PIX_HZ);

    localparam int DIV = CFG[31:24];
    localparam int M8 = CFG[23:12];
    localparam int O8 = CFG[11:0];
    localparam real MULT = M8 / 8.0;
    localparam real ODIV = O8 / 8.0;
    localparam real TIN = 1.0e9 / CLK_IN_HZ;

    if (T.h_act == 0) begin : g_err_mode
        $error("clock_video: unsupported video mode %0dx%0d@%0d", W, H, HZ);
    end
    else if (CFG == 0) begin : g_err_mmcm
        $error("clock_video:  cannot generate %0d Hz z %0d Hz", F_PIX_HZ, CLK_IN_HZ);
    end

    wire clkfb, clk_mmcm;

    MMCME2_BASE #(
        .BANDWIDTH("OPTIMIZED"),
        .CLKIN1_PERIOD(TIN),
        .DIVCLK_DIVIDE(DIV),
        .CLKFBOUT_MULT_F(MULT),
        .CLKOUT0_DIVIDE_F(ODIV)
    ) u_mmcm (
        .CLKIN1(clk_in),
        .CLKFBIN(clkfb),
        .CLKFBOUT(clkfb),
        .CLKOUT0(clk_mmcm),
        .LOCKED(locked),
        .PWRDWN(1'b0),
        .RST(rst)

    );

    BUFG u_bufg (.I(clk_mmcm), .O(clk_pix));

    ODDR #(.DDR_CLK_EDGE("SAME_EDGE")) u_oddr (
        .Q(hd_clk),
        .C(clk_pix),
        .CE(1'b1),
        .D1(1'b1),
        .D2(1'b0),
        .R(1'b0),
        .S(1'b0)
    );

endmodule

`default_nettype wire

