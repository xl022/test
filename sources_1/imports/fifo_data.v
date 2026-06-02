`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-23-2026 20:46:07
// Design Name:
// Module Name: fifo_data
// Project Name:
// Target Devices:
// Tool Versions:
// Description:
//
// Dependencies:
//
// Revision:
// Additional Comments:
//
//////////////////////////////////////////////////////////////////////////////////
module fifo_data
(
    input                   wr_clk,
    input                   rd_clk,
    input                   rst,
    input                   wr_en,
    input                   rd_en,
    input [23:0]            data_in,
    input wire [11:0]       Vv,
    input wire [11:0]       Hh,
    input                   vsync_p,
    

    output [23:0]           data_out,
    output reg              fifo_in_req,

    output reg              start_disp,             ///fifo enough then start display

    output wire             prog_empty_o,
    output wire             prog_full_o,
    output wire             full_o,
    output wire             empty_o         
);

// wire prog_empty_o;
// wire prog_full_o;
// wire full_o;
// wire empty_o;
wire [14:0]wr_datacount_o;
wire [14:0]rd_datacount_o;
reg [1:0]state;
parameter IDLE = 2'b00;
parameter WRITE_IN = 2'b01;
parameter READ_OUT = 2'b10;
parameter WRITE_READY = 2'b11;

// always @(posedge wr_clk or posedge rst) begin
//     if(rst) begin
//         state <= IDLE;
//         fifo_in_req <= 1'b0;
//         start_disp <= 0;
//     end
//     else if(wr_datacount_o <= 15'd6144 && state != WRITE_READY)begin
//         state <= WRITE_READY;
//     end
//     else if(wr_datacount_o <= 15'd20480 && (state == WRITE_READY || state == WRITE_IN))begin
//         state <= WRITE_IN;
//         fifo_in_req <= 1'b1;
//     end 
//     else if(wr_datacount_o >= 15'd20480 || (state == READ_OUT && rd_datacount_o >= 15'd6144))begin
//         state <= READ_OUT;
//         fifo_in_req <= 1'b0;
//         start_disp <= 1;
//     end
// end

reg [14:0]line;
always @(posedge wr_clk or negedge rst) begin
    if(!rst)begin
        line <= 15'd16384;
    end
    else begin
        case ({Hh[11],Hh[10],Vv[10],Vv[9]})
            4'b0000: line <= 15'd24576;
            4'b0001: line <= 15'd20480;
            4'b0010: line <= 15'd16384;
            4'b0100: line <= 15'd24576;
            4'b0101: line <= 15'd16384;
            4'b0110: line <= 15'd9216;
            4'b1000: line <= 15'd24576;
            4'b1001: line <= 15'd9216;
            4'b1010: line <= 15'd5120;
            default: line <= 15'd16384;
        endcase
    end
end

/*always @(posedge wr_clk or negedge rst) begin
    if(!rst) begin
        fifo_in_req <= 1'b0;
        start_disp <= 0;
    end
    else if(wr_datacount_o <= line)begin//d12288
        fifo_in_req <= 1'b1;
        start_disp <= start_disp;
    end
    else if(wr_datacount_o > line+1)begin//d12288

        fifo_in_req <= 1'b0;
        start_disp <= 1;
    end
end
*/


// 🌟 1. 锁存 start_disp：只要水位达标一次，永久唤醒 VGA，绝不中途断开，消灭抖动！
    reg start_disp_latch;
    always @(posedge wr_clk or negedge rst) begin
        if(!rst) begin
            start_disp_latch <= 1'b0;
        end else if(wr_datacount_o > line + 1) begin
            start_disp_latch <= 1'b1;
        end
    end
    always @(*) start_disp = start_disp_latch;

    // 🌟 2. 正常的水位控制与换帧触发
    always @(posedge wr_clk or negedge rst) begin
        if(!rst) begin
            fifo_in_req <= 1'b0;
        end
        else if (vsync_p) begin        // 收到场同步脉冲，通知前级开工
            fifo_in_req <= 1'b1;
        end
        else if(wr_datacount_o <= line) begin
            fifo_in_req <= 1'b1;
        end
        else if(wr_datacount_o > line + 1) begin
            fifo_in_req <= 1'b0;
        end
    end
//     if(rst) begin
//     end
//     else begin
//         case(state):
//             IDLE:begin
//             end
//             WRITE_IN:begin
//                 fifo_in <= 1'b1;
//             end
//             WRITE_READY:begin
//             end
//             READ_OUT:begin
//             end
//         endcase
//     end
// end
fifo_5 u_fifo_5(
        .wrclk(wr_clk),
        .rdclk(rd_clk),
        .aclr(~rst | vsync_p),  // 【致命一击】：场同步到来时，物理清空 FIFO 残留！
        .wrreq(wr_en),
        .rdreq(rd_en),
        .data(data_in),
        .q(data_out),
        .wrfull(full_o),
        .rdempty(empty_o),
        .wrusedw(wr_datacount_o),
        .rdusedw(rd_datacount_o)
    );
endmodule
