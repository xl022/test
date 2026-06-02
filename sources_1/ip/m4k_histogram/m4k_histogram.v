//#M4K
module m4k_histogram (
    clock_a,
    clock_b,
    enable_a,
    enable_b,
    data_a,
    data_b,
    address_a,
    address_b,
    wren_a,
    wren_b,
    q_a,
    q_b);

    input	  clock_a;
    input	  clock_b;
    input	[31:0]  data_a;
    input	[31:0]  data_b;
    input	[7:0]  address_b;
    input	[7:0]  address_a;
    input	  enable_a;
    input	  enable_b;
    input	  wren_a;
    input	  wren_b;
    output	[31:0]  q_a;
    output	[31:0]  q_b;

    wire [31:0] sub_wire0;
    wire [31:0] sub_wire1;
    wire [31:0] q_a = sub_wire0[31:0];
    wire [31:0] q_b = sub_wire1[31:0];

    altsyncram	altsyncram_component (
                .wren_a (wren_a),
                .wren_b (wren_b),
                .clock0 (clock_a),
                .clock1 (clock_b),
                .address_a (address_a),
                .address_b (address_b),
                .data_a (data_a),
                .data_b (data_b),
                .q_a (sub_wire0),
                .q_b (sub_wire1),
                .aclr0 (1'b0),
                .aclr1 (1'b0),
                .addressstall_a (1'b0),
                .addressstall_b (1'b0),
                .byteena_a (1'b1),
                .byteena_b (1'b1),
                .clocken0 (enable_a),
                .clocken1 (enable_b),
                .clocken2 (1'b1),
                .clocken3 (1'b1),
                .eccstatus (),
                .rden_a (1'b1),
                .rden_b (1'b1)
);

    defparam
        altsyncram_component.address_aclr_a = "NONE",
        altsyncram_component.address_aclr_b = "NONE",
        altsyncram_component.address_reg_b = "CLOCK1",
        altsyncram_component.indata_aclr_a = "NONE",
        altsyncram_component.indata_aclr_b = "NONE",
        altsyncram_component.indata_reg_b = "CLOCK1",
        altsyncram_component.intended_device_family = "Stratix",
        altsyncram_component.lpm_type = "altsyncram",
        altsyncram_component.numwords_a = 256,
        altsyncram_component.numwords_b = 256,
        altsyncram_component.operation_mode = "BIDIR_DUAL_PORT",
        altsyncram_component.outdata_aclr_a = "NONE",
        altsyncram_component.outdata_aclr_b = "NONE",
        altsyncram_component.outdata_reg_a = "UNREGISTERED",
        altsyncram_component.outdata_reg_b = "UNREGISTERED",
        altsyncram_component.power_up_uninitialized = "FALSE",
        altsyncram_component.ram_block_type = "M4K",
        altsyncram_component.init_file_layout = "PORT_B",
        altsyncram_component.widthad_a = 8,
        altsyncram_component.widthad_b = 8,
        altsyncram_component.width_a = 32,
        altsyncram_component.width_b = 32,
        altsyncram_component.width_byteena_a = 1,
        altsyncram_component.init_file = "UNUSED",
        altsyncram_component.wrcontrol_aclr_a = "NONE",
        altsyncram_component.width_byteena_b = 1,
        altsyncram_component.wrcontrol_aclr_b = "NONE",
        altsyncram_component.wrcontrol_wraddress_reg_b = "CLOCK1";


endmodule
