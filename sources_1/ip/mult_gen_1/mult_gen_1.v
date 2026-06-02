// ============================================================
// FileName: C:/project_test/ov5640_project_test.srcs/sources_1/ip/mult_gen_1/mult_gen_1.v
// Megafunction Name(s):
// 			altsquare
// #DSP
// ============================================================
module  mult_gen_1 (
	ena,
	clock,
	dataa,
	result);

	input	ena;
	input	clock;
	input	[39:0]  dataa;
	output	[63:0]  result;

	wire	[63:0]	sub_wire0;
	wire	[63:0]	result = sub_wire0;

	altsquare	altsquare_component (
				.aclr (1'b0),
				.ena (ena),
				.clock (clock),
				.data (dataa),
				.result (sub_wire0));

	defparam
		altsquare_component.lpm_type = "ALTSQUARE",
		altsquare_component.representation = "UNSIGNED",
		altsquare_component.pipeline = 1,
		altsquare_component.data_width = 40,
		altsquare_component.result_alignment = "MSB",
		altsquare_component.result_width = 64;
endmodule
