module bconv_layer 
#(
	parameter ISIZE_W 			= 64,
	parameter ISIZE_H 			= 64,
	parameter ISIZE_FEAT 		=  1,
	parameter OSIZE_W 			= 32,
	parameter OSIZE_H 			= 32,
	parameter OSIZE_FEAT 		=  2,
	parameter CONV_KW 			=  3,
	parameter CONV_SW 			=  2,
	parameter CONV_PW 			=  1,
	parameter CONV_KH 			=  3,
	parameter CONV_SH 			=  2,
	parameter CONV_PH 			=  1,
	parameter POOL_SW 			=  2,
	parameter POOL_PW 			=  2,
	parameter POOL_SH 			=  2,
	parameter POOL_PH 			=  2,
	parameter N_RECFIELDS		= 3969,
	parameter LENGHT_RECFIELDS 	= 9,
	parameter N_BITCONV			= 4
)(
	input wire [(ISIZE_FEAT*ISIZE_W*ISIZE_H)-1:0] layer_i, 
	input wire [(OSIZE_FEAT*ISIZE_FEAT*CONV_KW*CONV_KH)-1:0] weights_i, 
	input wire [(OSIZE_FEAT*N_BITCONV)-1:0] threshold_i, 
	input wire [(OSIZE_FEAT*2)-1:0] sign_i, 
	output wire [(OSIZE_FEAT*OSIZE_W*OSIZE_H)-1:0] layer_o 
);

	genvar i, j, k, ic, ik;

	localparam ISIZE_W_PAD = ISIZE_W + 2*CONV_PW;
	localparam ISIZE_H_PAD = ISIZE_H + 2*CONV_PH;
	localparam ISIZE_W_CONV = ((ISIZE_W_PAD - CONV_KW) / CONV_SW) + 1;
	localparam ISIZE_H_CONV = ((ISIZE_H_PAD - CONV_KH) / CONV_SH) + 1;
	localparam FEAT_STRIDE_PAD = ISIZE_W_PAD * ISIZE_H_PAD;
	localparam FEAT_STRIDE_IO = ISIZE_W * ISIZE_H;
	localparam FEAT_STRIDE_W = ISIZE_FEAT * CONV_KW * CONV_KH;

	// Padding
	wire [(ISIZE_FEAT*ISIZE_W_PAD*ISIZE_H_PAD)-1:0] inpLayerPadded;

	for(k=0; k<ISIZE_FEAT; k=k+1)
	begin
		for(i=0; i<ISIZE_W_PAD; i=i+1)
		begin
			for(j=0; j<ISIZE_H_PAD; j=j+1)
			begin
				if(i >= CONV_PW && i < ISIZE_W_PAD-CONV_PW && j >= CONV_PH && j < ISIZE_H_PAD-CONV_PH)
					assign inpLayerPadded[k*FEAT_STRIDE_PAD + i*ISIZE_H_PAD + j] =
					       layer_i[k*FEAT_STRIDE_IO + (i-CONV_PW)*ISIZE_H + (j-CONV_PH)];
				else
					assign inpLayerPadded[k*FEAT_STRIDE_PAD + i*ISIZE_H_PAD + j] = 1'b0;
			end
		end
	end

	// Convolution
	wire [(OSIZE_FEAT*N_RECFIELDS*LENGHT_RECFIELDS)-1:0] receptField;
	wire [(OSIZE_FEAT*N_RECFIELDS*LENGHT_RECFIELDS)-1:0] inpXnored;
	wire [(OSIZE_FEAT*N_RECFIELDS*N_BITCONV)-1:0] outpPopCnt;
	wire [(OSIZE_FEAT*N_RECFIELDS)-1:0] outpPopCntBin;

	for(k=0; k<OSIZE_FEAT; k=k+1)
	begin
		for(i=0; i<ISIZE_W_PAD-CONV_KW+1; i=i+CONV_SW)
		begin
			for(j=0; j<ISIZE_H_PAD-CONV_KH+1; j=j+CONV_SH)
			begin
				localparam rf_idx_base = (i/CONV_SW)*(ISIZE_H_CONV) + (j/CONV_SH);
				
				for(ic=0; ic<ISIZE_FEAT; ic=ic+1)
				begin
					for(ik=0; ik<CONV_KW; ik=ik+1)
					begin
						assign receptField[
							k*N_RECFIELDS*LENGHT_RECFIELDS +
							rf_idx_base*LENGHT_RECFIELDS +
							ic*CONV_KW*CONV_KH +
							ik*CONV_KH +: CONV_KH
						] = inpLayerPadded[
							ic*FEAT_STRIDE_PAD +
							(i+ik)*ISIZE_H_PAD +
							j +: CONV_KH
						];
					end
				end
				
				assign inpXnored[
					k*N_RECFIELDS*LENGHT_RECFIELDS +
					rf_idx_base*LENGHT_RECFIELDS +: LENGHT_RECFIELDS
				] = ~(receptField[
					k*N_RECFIELDS*LENGHT_RECFIELDS +
					rf_idx_base*LENGHT_RECFIELDS +: LENGHT_RECFIELDS
				] ^ weights_i[
					k*FEAT_STRIDE_W +: LENGHT_RECFIELDS
				]);
				
				popcnt_hw #(
					.INPUT_WIDTH(LENGHT_RECFIELDS),
					.OUTPUT_WIDTH(N_BITCONV)
				) popcnt_i (
					.data_in(inpXnored[
						k*N_RECFIELDS*LENGHT_RECFIELDS +
						rf_idx_base*LENGHT_RECFIELDS +: LENGHT_RECFIELDS
					]),
					.data_out(outpPopCnt[
						k*N_RECFIELDS*N_BITCONV +
						rf_idx_base*N_BITCONV +: N_BITCONV
					])
				);
				
				assign outpPopCntBin[k*N_RECFIELDS + rf_idx_base] =
					((sign_i[k*2 +: 2] == 2'b00) && (outpPopCnt[
						k*N_RECFIELDS*N_BITCONV +
						rf_idx_base*N_BITCONV +: N_BITCONV
					] <= threshold_i[k*N_BITCONV +: N_BITCONV]))? 1'b1 :
					((sign_i[k*2 +: 2] == 2'b01) && (outpPopCnt[
						k*N_RECFIELDS*N_BITCONV +
						rf_idx_base*N_BITCONV +: N_BITCONV
					] >= threshold_i[k*N_BITCONV +: N_BITCONV]))? 1'b1 :
					 (sign_i[k*2 +: 2] == 2'b10)? 1'b1 :
					 (sign_i[k*2 +: 2] == 2'b11)? 1'b0 : 1'b0;
			end
		end
	end

	// Pooling
	for(k=0; k<OSIZE_FEAT; k=k+1)
	begin
		for(i=0; i<OSIZE_W; i=i+1)
		begin
			for(j=0; j<OSIZE_H; j=j+1)
			begin
				assign layer_o[k*OSIZE_W*OSIZE_H + i*OSIZE_H + j] =
					(outpPopCntBin[k*N_RECFIELDS + j*POOL_PH+0+(i*POOL_PW+0)*ISIZE_H_CONV] ||
					 outpPopCntBin[k*N_RECFIELDS + j*POOL_PH+1+(i*POOL_PW+0)*ISIZE_H_CONV] ||
					 outpPopCntBin[k*N_RECFIELDS + j*POOL_PH+0+(i*POOL_PW+1)*ISIZE_H_CONV] ||
					 outpPopCntBin[k*N_RECFIELDS + j*POOL_PH+1+(i*POOL_PW+1)*ISIZE_H_CONV]) ? 1'b1 : 1'b0;
			end
		end
	end

endmodule
