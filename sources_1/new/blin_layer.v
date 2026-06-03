module blin_layer 
#(
	parameter ISIZE_FEAT 		= 2,
	parameter OSIZE_FEAT 		= 2,
	parameter N_BITCONV			= 2
)(
	input wire [ISIZE_FEAT-1:0] layer_i, 
	input wire [(OSIZE_FEAT*ISIZE_FEAT)-1:0] weights_i, 
	input wire [(OSIZE_FEAT*N_BITCONV)-1:0] threshold_i, 
	input wire [(OSIZE_FEAT*2)-1:0] sign_i, 
	output wire [OSIZE_FEAT-1:0] layer_o 
);

	genvar k;

	wire [(OSIZE_FEAT*ISIZE_FEAT)-1:0] inpXnored; 
	wire [(OSIZE_FEAT*N_BITCONV)-1:0] outpPopCnt; 
	
	for(k=0; k<OSIZE_FEAT; k=k+1)
	begin
		assign inpXnored[k*ISIZE_FEAT +: ISIZE_FEAT] = ~(layer_i ^ weights_i[k*ISIZE_FEAT +: ISIZE_FEAT]);
		
		popcnt_hw #(
			.INPUT_WIDTH(ISIZE_FEAT),
			.OUTPUT_WIDTH(N_BITCONV)
		) popcnt_i (
			.data_in(inpXnored[k*ISIZE_FEAT +: ISIZE_FEAT]),
			.data_out(outpPopCnt[k*N_BITCONV +: N_BITCONV])
		);
		
		assign layer_o[OSIZE_FEAT-1-k] = 
			((sign_i[k*2 +: 2] == 2'b00) && (outpPopCnt[k*N_BITCONV +: N_BITCONV] <= threshold_i[k*N_BITCONV +: N_BITCONV]))? 1'b1 : 
			((sign_i[k*2 +: 2] == 2'b01) && (outpPopCnt[k*N_BITCONV +: N_BITCONV] >= threshold_i[k*N_BITCONV +: N_BITCONV]))? 1'b1 : 
			 (sign_i[k*2 +: 2] == 2'b10)? 1'b1 : 
			 (sign_i[k*2 +: 2] == 2'b11)? 1'b0 : 1'b0 ;
	end

endmodule
