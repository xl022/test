module popcnt_hw
#(
	parameter INPUT_WIDTH 	= 144,
	parameter OUTPUT_WIDTH = 8
)(
	input [INPUT_WIDTH-1:0] data_in,
	output reg [OUTPUT_WIDTH-1:0] data_out
);

	integer idx;
	always @(*)
	begin
	  data_out = {OUTPUT_WIDTH{1'b0}};
	  for (idx = 0; idx < INPUT_WIDTH; idx = idx + 1) begin
	    data_out = data_out + data_in[idx];
	  end
	end

endmodule
