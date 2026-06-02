// ============================================================
// FileName: C:/project_test/ov5640_project_test.srcs/sources_1/ip/mult_gen_2/mult_gen_2.v
// Megafunction Name(s):
// 			lpm_mult
// #DSP
// ============================================================
module  mult_gen_2 (
	clken,
	clock,
	dataa,
	datab,
	result);

	input	clken;
	input	clock;
	input	[63:0]  dataa;
	input	[63:0]  datab;
	output	[127:0]  result;

	wire	[127:0]	sub_wire0;
	wire	[127:0]	result = sub_wire0;

	lpm_mult	lpm_mult_component (
				.aclr (1'b0),
				.clken (clken),
				.clock (clock),
				.dataa (dataa),
				.datab (datab),
				.result (sub_wire0),
				.sum (1'b0));

	defparam
		lpm_mult_component.lpm_hint = "MAXIMIZE_SPEED=5",
		lpm_mult_component.lpm_pipeline = 1,
		lpm_mult_component.lpm_representation = "UNSIGNED",
		lpm_mult_component.lpm_type = "LPM_MULT",
		lpm_mult_component.lpm_widtha = 64,
		lpm_mult_component.lpm_widthb = 64,
		lpm_mult_component.lpm_widthp = 128,
		lpm_mult_component.lpm_widths = 1;
endmodule
