module blast_layer 
#(
	parameter ISIZE_FEAT 		= 2,
	parameter OSIZE_FEAT 		= 2,
	parameter N_BITCONV			= 2
)(
	input wire [ISIZE_FEAT-1:0] layer_i, 
	input wire [(OSIZE_FEAT*ISIZE_FEAT)-1:0] weights_i, 
	output wire [(OSIZE_FEAT*N_BITCONV)-1:0] layer_o 
);

	genvar k;

	wire [(OSIZE_FEAT*ISIZE_FEAT)-1:0] inpXnored; 
	
	for(k=0; k<OSIZE_FEAT; k=k+1)
	begin
		assign inpXnored[k*ISIZE_FEAT +: ISIZE_FEAT] = ~(layer_i ^ weights_i[k*ISIZE_FEAT +: ISIZE_FEAT]);
		
		popcnt_hw #(
			.INPUT_WIDTH(ISIZE_FEAT),
			.OUTPUT_WIDTH(N_BITCONV)
		) popcnt_i (
			.data_in(inpXnored[k*ISIZE_FEAT +: ISIZE_FEAT]),
			.data_out(layer_o[k*N_BITCONV +: N_BITCONV])
		);
	end

endmodule
