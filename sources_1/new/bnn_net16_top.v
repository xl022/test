module bnn_net16_top
(
    input wire [255:0] layer_i,
    output wire [27:0] layer_o
);

    wire [143:0] weights_0;
    wire [63:0] threshold_0;
    wire [31:0] sign_0;
    wire [4607:0] weights_1;
    wire [255:0] threshold_1;
    wire [63:0] sign_1;
    wire [13823:0] weights_2;
    wire [431:0] threshold_2;
    wire [95:0] sign_2;
    wire [12287:0] weights_4;
    wire [511:0] threshold_4;
    wire [127:0] sign_4;
    wire [255:0] weights_5;

    bnn bnn_i
    (
        .layer_i(layer_i),
        .weights_i_0(weights_0),
        .threshold_i_0(threshold_0),
        .sign_i_0(sign_0),
        .weights_i_1(weights_1),
        .threshold_i_1(threshold_1),
        .sign_i_1(sign_1),
        .weights_i_2(weights_2),
        .threshold_i_2(threshold_2),
        .sign_i_2(sign_2),
        .weights_i_4(weights_4),
        .threshold_i_4(threshold_4),
        .sign_i_4(sign_4),
        .weights_i_5(weights_5),
        .layer_o(layer_o)
    );

    parameters parameters_i
    (
        .weight_o_0(weights_0),
        .threshold_o_0(threshold_0),
        .sign_o_0(sign_0),
        .weight_o_1(weights_1),
        .threshold_o_1(threshold_1),
        .sign_o_1(sign_1),
        .weight_o_2(weights_2),
        .threshold_o_2(threshold_2),
        .sign_o_2(sign_2),
        .weight_o_4(weights_4),
        .threshold_o_4(threshold_4),
        .sign_o_4(sign_4),
        .weight_o_5(weights_5)
    );

endmodule
