`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-11-2026 21:57:02
// Design Name:
// Module Name: vga_display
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

/*
module vga_display(
    input              vga_clk  ,
    input              rst_n    ,
    input              key_frame,
    input      [15:0]  data_in  ,
    input      [7 :0]  data_image,
    input      [10:0]  pixel_xpos,
    input      [10:0]  pixel_ypos,
    output reg [15:0]  data_out
    );
/*
    parameter   FRAME_LEFT    = 10'd256;
    parameter   FRAME_RIGHT   = 10'd384;
    parameter   FRAME_TOP     = 10'd2;
    parameter   FRAME_BOTTOM  = 10'd130;
    parameter   FRAME_WIDE    = 10'd2;*/
/*
    // 720p下的新参数
// 比例：水平 1280/640 = 2倍，垂直 720/480 = 1.5倍
    parameter   FRAME_LEFT    = 10'd512;    // 256×2 = 512
    parameter   FRAME_RIGHT   = 10'd768;    // 384×2 = 768
    parameter   FRAME_TOP     = 10'd3;      // 2×1.5 = 3
    parameter   FRAME_BOTTOM  = 10'd195;    // 130×1.5 = 195
    parameter   FRAME_WIDE    = 10'd2;
    
    wire    [15:0]  zoom_image;
    wire            frame_change;

    reg             frame_en;

    assign zoom_image = {data_image[7:3],data_image[7:2],data_image[7:3]};

    ajxd ajxd(
        .clk            (vga_clk),
        .rst_n          (rst_n),
        .key            (key_frame),
        .press_flag     (frame_change)
    );

    always @(posedge vga_clk or negedge rst_n) begin
        if (!rst_n) begin
            frame_en<=1'b0;
        end
        else if (frame_change) begin
            frame_en<=!frame_en;
        end
    end

    always @(posedge vga_clk or negedge rst_n) begin
        if (!rst_n) begin
            data_out<=16'd0;
        end
        else if (frame_en) begin
            if (((pixel_xpos>=FRAME_LEFT)&&(pixel_xpos<FRAME_LEFT+FRAME_WIDE)&&(pixel_ypos>=FRAME_TOP)&&(pixel_ypos<FRAME_BOTTOM))
                ||((pixel_xpos>=FRAME_RIGHT-FRAME_WIDE)&&(pixel_xpos<FRAME_RIGHT)&&(pixel_ypos>=FRAME_TOP)&&(pixel_ypos<FRAME_BOTTOM))
                ||((pixel_ypos>=FRAME_TOP)&&(pixel_ypos<FRAME_TOP+FRAME_WIDE)&&(pixel_xpos>=FRAME_LEFT)&&(pixel_xpos<FRAME_RIGHT))
                ||((pixel_ypos>=FRAME_BOTTOM-FRAME_WIDE)&&(pixel_ypos<FRAME_BOTTOM)&&(pixel_xpos>=FRAME_LEFT)&&(pixel_xpos<FRAME_RIGHT))) begin
                data_out<=16'hf800;
            end
            /*else if ((pixel_xpos>=606)&(pixel_xpos<638) & (pixel_ypos>=446)&(pixel_ypos<478)) begin
                data_out<=zoom_image;
            end*/
   /*         else if ((pixel_xpos>=1248)&(pixel_xpos<1280) & (pixel_ypos>=688)&(pixel_ypos<720)) begin
                data_out<=zoom_image;
                end
            else begin
                data_out<=data_in;
            end
        end
        else begin
            if ((pixel_xpos>=606)&(pixel_xpos<638) & (pixel_ypos>=446)&(pixel_ypos<478)) begin
                data_out<=zoom_image;
            end
            else begin
                data_out<=data_in;
            end
        end
    end

endmodule
*/
module vga_display(
    input                   clk,
    input                   rst_n,
    input           [11:0]  lcd_x,
    input           [11:0]  lcd_y,
    input           [11:0]  hcnt,
    input           [11:0]  vcnt,
    input           [15:0]  dina,      // 来自存储器的像素数据
    input           [3:0]   out_a,     // 当前模式
    input           [11:0]  x_min, x_max, y_min, y_max, // 框坐标
    input                  disp_en,
    output    reg   [15:0]  lcd_data                    
);


wire  [11:0]lcd_x_0;
wire  [11:0]lcd_y_0;

assign lcd_x_0= (lcd_x>>1);
assign lcd_y_0 = (lcd_y * 24'd683) >> 10;
always @(*) begin
    // 逻辑：如果是 Mode 7 且在边界线上 -> 红框
    // 否则：如果在有效显示区 -> 显示 dina
    // 否则：黑色
    if(out_a == 4'd7 && (
        (lcd_y_0 == y_min && lcd_x_0 >= x_min && lcd_x_0 <= x_max) ||
        (lcd_y_0 == y_max && lcd_x_0 >= x_min && lcd_x_0 <= x_max) ||
        (lcd_x_0 == x_min && lcd_y_0 >= y_min && lcd_y_0 <= y_max) ||
        (lcd_x_0 == x_max && lcd_y_0 >= y_min && lcd_y_0 <= y_max)
    )) 
        lcd_data <= 16'b11111_000000_00000;
    else if(disp_en)
        lcd_data <= dina;
    else
        lcd_data <= 16'd0;
end


endmodule