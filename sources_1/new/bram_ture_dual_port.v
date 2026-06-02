`timescale 1ns / 1ps

module bram_ture_dual_port
#(
    parameter C_ADDR_WIDTH  = 8,
    parameter C_DATA_WIDTH  = 32 
)(
    input  wire                     clka    ,
    input  wire                     ena     ,   
    input  wire                     wea     ,
    input  wire [C_ADDR_WIDTH-1:0]  addra   ,
    input  wire [C_DATA_WIDTH-1:0]  dina    ,
    output reg  [C_DATA_WIDTH-1:0]  douta   ,
    
    input  wire                     clkb    ,
    input  wire                     enb     ,   
    input  wire                     web     ,
    input  wire [C_ADDR_WIDTH-1:0]  addrb   ,
    input  wire [C_DATA_WIDTH-1:0]  dinb    ,
    output reg  [C_DATA_WIDTH-1:0]  doutb   
);

// 深度计算
localparam C_MEM_SIZE = (1 << C_ADDR_WIDTH);

// 强制指定使用 Block RAM 资源
(* ram_style = "block" *) reg [C_DATA_WIDTH-1:0] mem [0:C_MEM_SIZE-1];

//----------------------------------------------------------------------
// Port A: 建议采用 "Write First" 或 "Read First" 的标准写法
// 下面是标准的 Read First 模式，最容易被综合器识别
//----------------------------------------------------------------------
always @(posedge clka)
begin
    if(ena) begin
        if(wea)
            mem[addra] <= dina;
        douta <= mem[addra]; // 这样写通常会被综合为 BRAM 的读输出寄存器
    end
end

//----------------------------------------------------------------------
// Port B
//----------------------------------------------------------------------
always @(posedge clkb)
begin
    if(enb) begin
        if(web)
            mem[addrb] <= dinb;
        doutb <= mem[addrb];
    end
end

endmodule