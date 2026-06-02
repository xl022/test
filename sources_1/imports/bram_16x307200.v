module bram_16x307200 (
    input  wire        clka,
    input  wire        wea,
    input  wire [18:0] addra,
    input  wire [15:0] dina,
    input  wire        clkb,
    input  wire [18:0] addrb,
    output wire [15:0] doutb
);
    reg [15:0] mem [0:307199];
    always @(posedge clka) if (wea) mem[addra] <= dina;
    assign doutb = mem[addrb];
endmodule