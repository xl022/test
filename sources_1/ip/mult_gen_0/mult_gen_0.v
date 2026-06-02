// ============================================================
// FileName: C:/project_test/ov5640_project_test.srcs/sources_1/ip/mult_gen_0/mult_gen_0.v
// Megafunction Name(s):
// 			lpm_mult
// #DSP
// ============================================================
module  mult_gen_0 (
	clken,
	clock,
	dataa,
	datab,
	result);

	input	clken;
	input	clock;
	input	[31:0]  dataa;
	input	[31:0]  datab;
	output	[63:0]  result;

	wire	[63:0]	sub_wire0;
	wire	[63:0]	result = sub_wire0;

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
		lpm_mult_component.lpm_widtha = 32,
		lpm_mult_component.lpm_widthb = 32,
		lpm_mult_component.lpm_widthp = 64,
		lpm_mult_component.lpm_widths = 1;
endmodule
