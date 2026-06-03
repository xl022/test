module bview_layer 
#(
	parameter ISIZE_W 			= 64,
	parameter ISIZE_H 			= 64,
	parameter ISIZE_FEAT 		= 1,
	parameter OSIZE_FEAT 		= 4096
)(
	input wire [(ISIZE_FEAT*ISIZE_W*ISIZE_H)-1:0] layer_i, 
	output wire [OSIZE_FEAT-1:0] layer_o 
);

	genvar i, k;
	localparam SPATIAL_SIZE = ISIZE_W * ISIZE_H;

	for(k=0; k<ISIZE_FEAT; k=k+1)
	begin
		for(i=0; i<ISIZE_W; i=i+1)
		begin
			assign layer_o[k*SPATIAL_SIZE + i*ISIZE_W +: ISIZE_W] = 
			       layer_i[(ISIZE_FEAT-1-k)*ISIZE_W*ISIZE_H + i*ISIZE_H +: ISIZE_H];
		end
	end

endmodule
