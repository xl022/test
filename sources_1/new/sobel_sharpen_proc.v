`timescale 1ns / 1ps
module laplacian(
input            clk     ,
input            rst_n   ,
input  [7:0]     i_pixel ,
input            i_vsync ,
input            i_hsync ,
input            i_valid ,
//----------------------------
output [7:0]    o_pixel  ,
output          o_hsync  ,
output          o_vsync  ,
output          o_valid   
    );
    
    wire [7:0]   a0,a1,a2 ;
    wire [7:0]   b0,b1,b2 ;
    wire [7:0]   c0,c1,c2 ;
    
    reg [2:0]   o_hsync_r;
    reg [2:0]   o_vsync_r;
    reg [2:0]   o_valid_r;
    
    wire    template3x3_hsync;
    wire    template3x3_vsync;
    wire    template3x3_valid;
    
    reg [11:0]  sum;//255*4+符号位
    reg [7:0]   pixel_reg0,pixel_reg1;
    reg [11:0]  temp0;
    wire [10:0] temp1;
    //-------卷积----------------
    always @(posedge clk) begin
        if(!rst_n)begin
            sum <= 0; 
        end
        else begin
            sum <= (b1<<2) - a1 - b0 - b2 - c1; 
        end
    end
    
    always @(posedge clk)begin
        if(!rst_n)begin
            pixel_reg0 <= 0;
            pixel_reg1 <= 0;
        end
        else begin
            pixel_reg0 <= i_pixel;
            pixel_reg1 <= pixel_reg0;
        end
    end
    
    //------------------------------
    always @(posedge clk)begin
        if(!rst_n)begin
            temp0 <= 0;
        end
        else begin
            temp0 <= pixel_reg1 + sum;
        end
    end
    //-----判断正负-------------------------
    assign temp1 = ((temp0[11]) ? 11'd0 : temp0[10:0]);
    //----判断溢出------------------------------------
    assign  o_pixel = ((temp1[8])?8'hff:temp1[7:0]);
    
    
    
    //----------------------------------
    always @(posedge clk) begin
        if(!rst_n)begin
            o_hsync_r <= 0;
            o_vsync_r <= 0;
            o_valid_r <= 0;
        end
        else begin
            o_hsync_r <= {o_hsync_r[1:0],i_hsync};
            o_vsync_r <= {o_vsync_r[1:0],i_vsync};
            o_valid_r <= {o_valid_r[1:0],i_valid};
        end
    end
    
    assign o_hsync = o_hsync_r[2];
    assign o_vsync = o_vsync_r[2];
    assign o_valid = o_valid_r[2];
    
    
    
template3x3 template3x3_u(
.clk     (clk),
.rst_n   (rst_n),
.i_pixel (i_pixel),
.i_vsync (i_vsync),
.i_hsync (i_hsync),
.i_valid (i_valid),
.a0(a0),.a1(a1),.a2 (a2),
.b0(b0),.b1(b1),.b2 (b2),
.c0(c0),.c1(c1),.c2 (c2),
.o_hsync  (template3x3_hsync),
.o_vsync  (template3x3_vsync),
.o_valid  (template3x3_valid) 
    );
    
endmodule