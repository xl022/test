module bnn
(
	input wire [255:0] layer_i,

	input wire [143:0] weights_i_0,
	input wire [63:0] threshold_i_0,
	input wire [31:0] sign_i_0,
	input wire [4607:0] weights_i_1,
	input wire [255:0] threshold_i_1,
	input wire [63:0] sign_i_1,
	input wire [13823:0] weights_i_2,
	input wire [431:0] threshold_i_2,
	input wire [95:0] sign_i_2,
	input wire [12287:0] weights_i_4,
	input wire [511:0] threshold_i_4,
	input wire [127:0] sign_i_4,
	input wire [255:0] weights_i_5,

	output wire [27:0] layer_o
);

wire [1023:0] olayer_0;
wire [511:0] olayer_1;
wire [191:0] olayer_2;
wire [191:0] olayer_3;
wire [63:0] olayer_4;

bconv_layer #(
	.ISIZE_W (16), .ISIZE_H (16), .ISIZE_FEAT (1),
	.OSIZE_W (8), .OSIZE_H (8), .OSIZE_FEAT (16),
	.CONV_KW (3), .CONV_SW (1), .CONV_PW (1),
	.CONV_KH (3), .CONV_SH (1), .CONV_PH (1),
	.POOL_SW (2), .POOL_PW (2), .POOL_SH (2), .POOL_PH (2),
	.N_RECFIELDS (256), .LENGHT_RECFIELDS (9), .N_BITCONV (4)
) binConvLayer_0 (
	.layer_i (layer_i),
	.weights_i (weights_i_0),
	.threshold_i (threshold_i_0),
	.sign_i (sign_i_0),
	.layer_o (olayer_0)
);

bconv_layer #(
	.ISIZE_W (8), .ISIZE_H (8), .ISIZE_FEAT (16),
	.OSIZE_W (4), .OSIZE_H (4), .OSIZE_FEAT (32),
	.CONV_KW (3), .CONV_SW (1), .CONV_PW (1),
	.CONV_KH (3), .CONV_SH (1), .CONV_PH (1),
	.POOL_SW (2), .POOL_PW (2), .POOL_SH (2), .POOL_PH (2),
	.N_RECFIELDS (64), .LENGHT_RECFIELDS (144), .N_BITCONV (8)
) binConvLayer_1 (
	.layer_i (olayer_0),
	.weights_i (weights_i_1),
	.threshold_i (threshold_i_1),
	.sign_i (sign_i_1),
	.layer_o (olayer_1)
);

bconv_layer #(
	.ISIZE_W (4), .ISIZE_H (4), .ISIZE_FEAT (32),
	.OSIZE_W (2), .OSIZE_H (2), .OSIZE_FEAT (48),
	.CONV_KW (3), .CONV_SW (1), .CONV_PW (1),
	.CONV_KH (3), .CONV_SH (1), .CONV_PH (1),
	.POOL_SW (2), .POOL_PW (2), .POOL_SH (2), .POOL_PH (2),
	.N_RECFIELDS (16), .LENGHT_RECFIELDS (288), .N_BITCONV (9)
) binConvLayer_2 (
	.layer_i (olayer_1),
	.weights_i (weights_i_2),
	.threshold_i (threshold_i_2),
	.sign_i (sign_i_2),
	.layer_o (olayer_2)
);

bview_layer #(
	.ISIZE_W (2), .ISIZE_H (2), .ISIZE_FEAT (48), .OSIZE_FEAT (192)
) binViewLayer_3 (
	.layer_i (olayer_2),
	.layer_o (olayer_3)
);

blin_layer #(
	.ISIZE_FEAT (192), .OSIZE_FEAT (64), .N_BITCONV (8)
) binLinLayer_4 (
	.layer_i (olayer_3),
	.weights_i (weights_i_4),
	.threshold_i (threshold_i_4),
	.sign_i (sign_i_4),
	.layer_o (olayer_4)
);

blast_layer #(
	.ISIZE_FEAT (64), .OSIZE_FEAT (4), .N_BITCONV (7)
) binLastLayer5 (
	.layer_i (olayer_4),
	.weights_i (weights_i_5),
	.layer_o (layer_o)
);

endmodule
