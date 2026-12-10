// SPDX-License-Identifier: GPL-3.0-or-later
// DE25-Nano (Agilex 5): drop-in replacement for rtl/dpram.v (Cyclone V altsyncram BIDIR_DUAL_PORT).
// Inferred single-clock true dual-port RAM with write-first read-during-write and optional .mif init,
// matching the altsyncram parameters used by ZX-Spectrum (vram, gs, savestate_dev, snap_loader).

module dpram #(
	parameter DATAWIDTH = 8,
	parameter ADDRWIDTH = 8,
	parameter NUMWORDS = 1 << ADDRWIDTH,
	parameter MEM_INIT_FILE = ""
) (
	input  wire                 clock,
	input  wire [ADDRWIDTH-1:0] address_a,
	input  wire [DATAWIDTH-1:0] data_a,
	input  wire                 wren_a,
	output reg  [DATAWIDTH-1:0] q_a,
	input  wire [ADDRWIDTH-1:0] address_b,
	input  wire [DATAWIDTH-1:0] data_b,
	input  wire                 wren_b,
	output reg  [DATAWIDTH-1:0] q_b
);

generate
if (MEM_INIT_FILE != "") begin : g_init
	(* ramstyle = "M20K, no_rw_check", ram_init_file = MEM_INIT_FILE *) reg [DATAWIDTH-1:0] mem [0:NUMWORDS-1];
	always @(posedge clock) begin
		if (wren_a) begin
			mem[address_a] <= data_a;
			q_a <= data_a;
		end else q_a <= mem[address_a];
	end
	always @(posedge clock) begin
		if (wren_b) begin
			mem[address_b] <= data_b;
			q_b <= data_b;
		end else q_b <= mem[address_b];
	end
end else begin : g_noinit
	(* ramstyle = "M20K, no_rw_check" *) reg [DATAWIDTH-1:0] mem [0:NUMWORDS-1];
	always @(posedge clock) begin
		if (wren_a) begin
			mem[address_a] <= data_a;
			q_a <= data_a;
		end else q_a <= mem[address_a];
	end
	always @(posedge clock) begin
		if (wren_b) begin
			mem[address_b] <= data_b;
			q_b <= data_b;
		end else q_b <= mem[address_b];
	end
end
endgenerate

endmodule
