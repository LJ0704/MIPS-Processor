/*
@Description : Data Memory with memory-mapped I/O (MMIO)
					The data memory has a single read/write port. If the write enable,
					WE, is 1, it writes data WD into address A on the rising edge of the
					clock (gated by the clock enable, ce). If the write enable is 0, it
					reads address A onto RD.

					Memory map (word = A[9:2]):
					  word   0 -  63 : general-purpose RAM
					  word        64 : read  SW[9:0]        (0x100)
					  word        65 : read  debounced btn (0x104)
					  word        66 : read  free-running counter (0x108)
					  word        67 : write LEDR[9:0]      (0x10C)
					  word        68 : write HEX[23:0]      (0x110)
					  word  69 - 255 : general-purpose RAM

@Author : Likhita Jonnakuti
@Date : 11/17/2026
@Reference :Text Book
*/


module data_memory(
	input  wire        clock,    // rising edge
	input  wire        ce,       // clock enable
	input  wire        WE,       // When 0, Reads address A onto RD. When 1, writes WD into address A
	input  wire [31:0] WD,
	input  wire [31:0] A,
	input  wire [9:0]  sw,       // switch inputs
	input  wire        btn,      // debounced button input
	input  wire [31:0] counter,  // counter
	output wire [31:0] RD,
	output reg  [9:0]  ledr,     // LED output register
	output reg  [23:0] hex       // seven-segment output register
);

	// 1KB of data memory (256 x 32 / 8)
	reg [31:0] memory [0:255];

	wire [7:0] word = A[9:2];

	// Read data from memory or the memory mapped registers
	always @(*) begin
        if (word == 8'd64)
            RD = {22'd0, sw};
        else if (word == 8'd65)
            RD = {31'd0, btn};
        else if (word == 8'd66)
            RD = counter;
        else
            RD = memory[word];
    end

	always @ (posedge clock)
		if (ce && WE) begin
			if (word == 8'd67) 
				ledr <= WD[9:0];
			else if (word == 8'd68) 
				hex  <= WD[23:0];
			else if (word < 8'd64 || word > 8'd68)
				memory[word] <= WD;
		end

endmodule
