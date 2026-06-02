`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 04-16-2026 21:49:34
// Design Name:
// Module Name: VIP_Bit_Dilation_Detector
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


module VIP_Bit_Dilation_Detector(
    //system signals
    clk     ,
    rst_n   ,
    //vga input
    I_vga_vs,
    I_vga_hs,
    I_vga_de,
    I_vga_data,
    //vga output
    O_vga_vs,
    O_vga_hs,
    O_vga_de,
    O_dilate_data

    );
/**********input**********/
input clk;
input rst_n;

input I_vga_vs;
input I_vga_hs;
input I_vga_de;
input [7:0]I_vga_data;
/**********output**********/
output O_vga_vs;
output O_vga_hs;
output O_vga_de;

output O_dilate_data;

/************************parameter*********************/

parameter Dilate_limit = 1 ;//5     �������� / ��ֵ�˲�	ȥ��������
/**********reg**********/

reg  [3:0] sum_matrix;
reg  [1:0] sum_matrix_row1;
reg  [1:0] sum_matrix_row2;
reg  [1:0] sum_matrix_row3;

/**********wire**********/
wire [7:0]matrix_p11;
wire [7:0]matrix_p12;
wire [7:0]matrix_p13;
wire [7:0]matrix_p21;
wire [7:0]matrix_p22;
wire [7:0]matrix_p23;
wire [7:0]matrix_p31;
wire [7:0]matrix_p32;
wire [7:0]matrix_p33;

wire      matrix_hs ;
wire      matrix_vs ;
wire      matrix_de ;


/*********reg***********/


reg       dilate_data_r ;
reg [2:0] vga_hs_r  ;
reg [2:0] vga_vs_r  ;
reg [2:0] vga_de_r  ;


always @(posedge clk , negedge rst_n) begin
    if(!rst_n)begin
        sum_matrix_row1  <=  0  ;
        sum_matrix_row2  <=  0  ;
        sum_matrix_row3  <=  0  ;
    
    end else begin 
        sum_matrix_row1  <=  matrix_p11 + matrix_p12 + matrix_p13  ;
        sum_matrix_row2  <=  matrix_p21 + matrix_p22 + matrix_p23  ;
        sum_matrix_row3  <=  matrix_p31 + matrix_p32 + matrix_p33  ;
    end
end

always @(posedge clk , negedge rst_n) begin
    if(!rst_n)
        sum_matrix  <= 0    ;
    else 
        sum_matrix  <= sum_matrix_row3 + sum_matrix_row2 + sum_matrix_row1  ;
end

always @(posedge clk , negedge rst_n) begin
    if(!rst_n)
        dilate_data_r   <=  0   ;
    else 
        dilate_data_r   <=  (sum_matrix >=Dilate_limit)?1:0;
end

always @(posedge clk , negedge rst_n) begin
    if(!rst_n)begin
        vga_hs_r <= 0   ;
        vga_vs_r <= 0   ;
        vga_de_r <= 0   ; 
    end else begin
        vga_hs_r <= {vga_hs_r[1:0],matrix_hs}    ;
        vga_vs_r <= {vga_vs_r[1:0],matrix_vs}    ;
        vga_de_r <= {vga_de_r[1:0],matrix_de}    ;
    end       
end

/*************************** assign ******************************/
assign O_dilate_data = (vga_de_r[2])?dilate_data_r :0  ;
assign O_vga_vs      = vga_vs_r[2]      ;
assign O_vga_hs      = vga_hs_r[2]      ;
assign O_vga_de      = vga_de_r[2]      ;



matrix_generate_3x3_1bit u_morph_matrix_generate_3x3_1bit(
    .clk                            (clk     )     ,
    .rst_n                          (rst_n   )     ,
    .per_frame_vsync                (I_vga_vs)     ,
    .per_frame_href                 (I_vga_hs)     ,
    .per_frame_clken                (I_vga_de)     ,   
    .per_img_y                      (I_vga_data)   ,
    .matrix_frame_vsync             (matrix_vs)    ,
    .matrix_frame_href              (matrix_hs)    ,
    .matrix_frame_clken             (matrix_de)    ,  
    .matrix_p11                     (matrix_p11)   ,
    .matrix_p12                     (matrix_p12)   ,
    .matrix_p13                     (matrix_p13)   ,
    .matrix_p21                     (matrix_p21)   ,
    .matrix_p22                     (matrix_p22)   ,
    .matrix_p23                     (matrix_p23)   ,
    .matrix_p31                     (matrix_p31)   ,
    .matrix_p32                     (matrix_p32)   ,
    .matrix_p33                     (matrix_p33)
);







endmodule
