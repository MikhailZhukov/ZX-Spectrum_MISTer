// SPDX-License-Identifier: GPL-3.0-or-later
// DE25-Nano (Agilex 5): 256 KiB on-chip boot ROM (128 x M20K) preloaded into SDRAM at 0x150000.
`default_nettype none

module boot_rom_a5 (
	input  wire        clk,
	input  wire [17:0] addr,
	output reg  [7:0]  q
);
	(* ramstyle = "M20K", ram_init_file = "rtl/boot_rom.mif" *) reg [7:0] rom [0:262143];
	always @(posedge clk) begin
		q <= rom[addr];
	end
endmodule

`default_nettype wire
