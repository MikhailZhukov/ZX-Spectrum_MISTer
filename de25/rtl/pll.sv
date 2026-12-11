// SPDX-License-Identifier: GPL-3.0-or-later
// DE25-Nano: ZX-Spectrum's `pll` wrapper around de25_pll_core (de25/core_mhz: 112 56 112@3348ps).
// outclk_0 = clk_sys (112 MHz), outclk_1 = clk_56 (56 MHz), outclk_2 = SDRAM_CLK at +135 deg.
//
// Reference and reset follow de25/CLAUDE.md ("A core's PLL at an HVIO site takes PLL_REFCLK"):
// PLL_REFCLK (clk_br) runs from user mode so the I/O manager calibrates and locks the IOPLL;
// starting from gated CLK_50M with the por counter left this PLL running unlocked (locked = 0).
// The IOPLL site has a dedicated route to one clock gate, so only clk_sys (the HPS link's clock)
// is gated until FABRIC_CTRL.RELEASE (opened on CLK_50M's second edge); clk_56 only feeds the core's
// video pipeline (the shell's scanlines stay in rst_vid) and outclk_2 drives the SDRAM pins, where
// the controller powers up driving CMD_NOP.

`default_nettype none

module pll
(
	input  wire refclk,     // emu's PLL_REFCLK (clk_br: V16 from user mode)
	input  wire rst,        // emu's PLL_REFRST (rst_pllddr)
	input  wire clk_fab,    // emu's CLK_50M: its first edges are the fabric's release
	output wire outclk_0,
	output wire outclk_1,
	output wire outclk_2,
	output wire locked
);

wire raw_0;
de25_pll_core pll_core(
	.refclk(refclk),
	.rst(rst),
	.outclk_0(raw_0),
	.outclk_1(outclk_1),
	.outclk_2(outclk_2),
	.locked(locked)
);

reg [1:0] rel = 2'b00;
always @(posedge clk_fab) rel <= {rel[0], 1'b1};

de25_clkgate gate_sys(.inclk(raw_0), .ena(rel[1]), .outclk(outclk_0));

endmodule

`default_nettype wire
