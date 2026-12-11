// SPDX-License-Identifier: GPL-3.0-or-later
// DE25-Nano: ZX-Spectrum's `pll` wrapper around de25_pll_core (de25/core_mhz: 112 56 112@3348ps).
// outclk_0 = clk_sys (112 MHz), outclk_1 = clk_56 (56 MHz), outclk_2 = SDRAM_CLK at +135 deg.
//
// Bottom-edge IO96B site (IOPLL_X63_Y0_N91): takes CLK_50M (gated until the fabric release) and holds
// the IOPLL in reset with `por` until 15 reference cycles after the release (de25/CLAUDE.md, Clocks).

`default_nettype none

module pll
(
	input  wire refclk,
	input  wire rst,
	output wire outclk_0,
	output wire outclk_1,
	output wire outclk_2,
	output wire locked
);

reg [3:0] por = 4'hF;
always @(posedge refclk) if (por != 4'd0) por <= por - 4'd1;

de25_pll_core pll_core(
	.refclk(refclk),
	.rst(rst | (por != 4'd0)),
	.outclk_0(outclk_0),
	.outclk_1(outclk_1),
	.outclk_2(outclk_2),
	.locked(locked)
);

endmodule

`default_nettype wire
