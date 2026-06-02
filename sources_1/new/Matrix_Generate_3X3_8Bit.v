`timescale 1ns / 1ps
module template3x3#(
                    parameter   HSYNC = 640    ,
                                VSYNC = 480 
)(
input            clk     ,
input            rst_n   ,
input  [7:0]     i_pixel ,
input            i_vsync ,
input            i_hsync ,
input            i_valid ,
//----------------------------
output reg [7:0]   a0,a1,a2 ,
output reg [7:0]   b0,b1,b2 ,
output reg [7:0]   c0,c1,c2 ,
output  reg        o_hsync  ,
output  reg        o_vsync  ,
output  reg        o_valid   
    );
    
    reg [15:0]  cnt_line0;
    reg [15:0]  cnt_line1;
    
    wire        fifo0_rd_en;
    wire [7:0]  fifo0_rd_data;
    
    wire        fifo1_rd_en;
    wire [7:0]  fifo1_rd_data;
    
    assign fifo0_rd_en = (cnt_line0 >= HSYNC-1  && i_valid);   //存完一行图像数据 ，并且新的一行图像数据来了
    assign fifo1_rd_en = (cnt_line1 >= HSYNC-1  && i_valid);   //存完一行图像数据 ，并且新的一行图像数据来了
    
    always @(posedge clk)begin
        if(!rst_n)
            cnt_line0 <= 0;
        else if(i_valid)begin
            if(cnt_line0 == HSYNC-1)     //存完一行图像数据
                cnt_line0 <= cnt_line0;
            else
                cnt_line0 <= cnt_line0+1;
        end
    end
 
    always @(posedge clk)begin
        if(!rst_n)
            cnt_line1 <= 0;
        else if(fifo0_rd_en)begin
            if(cnt_line1 == HSYNC-1)
                cnt_line1 <= cnt_line1;
            else
                cnt_line1 <= cnt_line1+1;
        end
    end
 
 
    always @(posedge clk)begin
        if(!rst_n)begin
            a0 <= 0;
            a1 <= 0;
            a2 <= 0;
            b0 <= 0;
            b1 <= 0;
            b2 <= 0;
            c0 <= 0;
            c1 <= 0;
            c2 <= 0;
        end
       else begin
            a0 <= a1;
            a1 <= a2;
            a2 <= fifo1_rd_data;
            b0 <= b1;
            b1 <= b2;
            b2 <= fifo0_rd_data;
            c0 <= c1;        
            c1 <= c2;        
            c2 <= i_pixel;   
        end
    end
 
    always @(posedge clk)begin
        o_vsync <= i_vsync;
        o_hsync <= i_hsync;
        o_valid <= i_valid;
    end
 
    sync_fifo u2_sync_fifo (
      .clock (clk),      // input wire clk
      .sclr(~rst_n),    // input wire srst
      .data (i_pixel),      // input wire [7 : 0] din
      .wrreq(i_valid),  // input wire wr_en
      .rdreq(fifo0_rd_en),  // input wire rd_en
      .q(fifo0_rd_data)    // output wire [7 : 0] dout
      
    );
 

    sync_fifo u1_sync_fifo (
      .clock(clk),      // input wire clk
      .sclr (~rst_n),    // input wire srst
      .data(fifo0_rd_data),      // input wire [7 : 0] din
      .wrreq (fifo0_rd_en),  // input wire wr_en
      .rdreq (fifo1_rd_en),  // input wire rd_en
      .q(fifo1_rd_data)    // output wire [7 : 0] dout
    );
    
    
endmodule