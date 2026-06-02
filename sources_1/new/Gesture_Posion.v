//****************************************Copyright (c)***********************************//                            
//----------------------------------------------------------------------------------------
// File name:          Gesture_Posion
// Last modified Date:  2021/6/10 11:28:58
// Last Version:        V1.0
// Descriptions:        sobel
//----------------------------------------------------------------------------------------
// Created by:          emb_hh
// Created date:        2021/6/10 11:28:58
// Version:             V1.0
// Descriptions:        Gesture_Posion 手势追踪画出手势框图
//
//----------------------------------------------------------------------------------------
//****************************************************************************************//
`timescale      1ns/1ns


module Gesture_Posion(
    input           clk,
    input           rst_n,
    input           per_frame_vsync,
    input           per_frame_href,
    input           per_frame_clken,
    input           per_img_Bit,
    output          post_frame_vsync,
    output          post_frame_href,
    output          post_frame_clken,
    output  reg [11:0]  x_min,
    output  reg [11:0]  x_max,
    output  reg [11:0]  y_min,
    output  reg [11:0]  y_max,

    output   reg      en   , 
    //input 			[11:0]	lcd_x,
	//input 			[11:0]	lcd_y,
    output     [7:0]      post_img,
    output   reg      move_right,
    output   reg      move_left,
    output   reg      move_up,
    output   reg      move_down

    );

//parameter   ROW_CNT = 16;   //just test
//parameter   COL_CNT = 4;    //just test
parameter   ROW_CNT = 640;
parameter   COL_CNT = 480;
reg     [19:0]  oDATA_length_xmin;
reg     [19:0]  oDATA_length_xmax;
reg     [19:0]  oDATA_length_ymin;
reg     [19:0]  oDATA_length_ymax;
reg     [11:0]  cnt_x;
reg     [11:0]  cnt_y;
wire    row_flag;
 reg [11:0]  x_min_r;
 reg [11:0]  x_max_r;
 reg [11:0]  y_min_r;
 reg [11:0]  y_max_r;

wire flag ;//开始本帧数据
assign flag = (cnt_x == 1 && cnt_y == 1)? 1'b1:1'b0;

wire valid_area = (cnt_x > 12'd50) && (cnt_x < ROW_CNT - 12'd50) && (cnt_y > 12'd50) && (cnt_y < COL_CNT - 12'd50);
//-------------------------------------------------------
//cnt_x lag 1clk
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        cnt_x <= 0;
    end
    else if(per_frame_clken && cnt_x == ROW_CNT - 1)
        cnt_x <= 0;
    else if(per_frame_clken)begin
        cnt_x <= cnt_x + 1'b1;
    end
    else 
        cnt_x <= cnt_x;
end
assign  row_flag = (per_frame_clken && cnt_x == ROW_CNT - 1'b1)? 1'b1:1'b0;
//cnt_y
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        cnt_y <= 0;
    end
    else if(row_flag  &&  cnt_y == COL_CNT - 1'b1)
        cnt_y <= 0;
    else if(row_flag)begin
        cnt_y <= cnt_y + 1'b1;
    end
    else 
        cnt_y <= cnt_y;
end

//-------------------------------------------------------
//x_min lag 2clk
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        x_min_r <= ROW_CNT;
        oDATA_length_xmin<=0;
    end
    else if(flag)
    begin
        x_min_r <= ROW_CNT;
        oDATA_length_xmin<=0;
    end
    else if(per_frame_clken && valid_area && per_img_Bit == 1 && x_min_r > cnt_x)
    begin
        x_min_r <= cnt_x;
        oDATA_length_xmin<=oDATA_length_xmin+1;
    end
    else 
        x_min_r <= x_min_r;
end
//x_max
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        x_max_r <= 0;
        oDATA_length_xmax<=0;
    end
    else if(flag)
    begin
        x_max_r <= 0;
        oDATA_length_xmax<=0;
    end
    else if(per_frame_clken &&  valid_area && per_img_Bit == 1 && x_max_r < cnt_x)
    begin
        x_max_r <= cnt_x;
        oDATA_length_xmax<=oDATA_length_xmax+1;
    end
    else 
        x_max_r <= x_max_r;
end
//y_min
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        y_min_r <= COL_CNT;
        oDATA_length_ymin<=0;
    end
    else if(flag)
    begin
        y_min_r <= COL_CNT;
        oDATA_length_ymin<=0;
    end
    else if(per_frame_clken && valid_area && per_img_Bit == 1 && y_min_r > cnt_y)
    begin
        y_min_r <= cnt_y;
        oDATA_length_ymin<=oDATA_length_ymin+1;
        end
    else 
        y_min_r <= y_min_r;
end
//y_max
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        y_max_r <= 0;
        oDATA_length_ymax<=0;
    end
    else if(flag)
    begin
        y_max_r <= 0;
        oDATA_length_ymax<=0;
    end
    
    else if(per_frame_clken && valid_area && per_img_Bit == 1 && y_max_r < cnt_y)
    begin
        y_max_r <= cnt_y;
        oDATA_length_ymax<=oDATA_length_ymax+1;
        end
    else 
        y_max_r <= y_max_r;
end
always @(posedge clk or negedge rst_n)begin
    if(rst_n == 1'b0)begin
        x_min <= ROW_CNT;
        en<=0;
    end
    else if(per_frame_vsync)
    begin
           x_min<=x_min_r;
           y_min<=y_min_r;
           x_max<=x_max_r;
           y_max<=y_max_r;
         
       
           en<=1;
    end
    else if (flag)
    begin
           
            en<=0;
            end
   
        
      
end

// --- 1. 声明坐标变量 ---
wire [11:0] x_center_raw = (x_min + x_max) >> 1; // 原始跳动坐标
wire [11:0] y_center_raw = (y_min + y_max) >> 1;

reg [11:0] x_center_smooth; // 平滑后的坐标（内部使用）
reg [11:0] y_center_smooth;
reg [11:0] x_center_prev;   // 上一次判定时的坐标
reg [11:0] y_center_prev;
reg [5:0]  frame_cnt;

// --- 2. 核心修复1：平滑滤波必须【每一帧】都执行 ---
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        x_center_smooth <= 12'd320; // 初始化屏幕中心
        y_center_smooth <= 12'd240;
    end
    else if (per_frame_vsync) begin
        if ((x_max > x_min + 12'd20) && (y_max > y_min + 12'd20)) begin
            // 每一帧都把新产生的 raw 坐标融入到 smooth 中
            // 这里的 smooth 就像一个极其沉重的铁球，偶尔的噪点根本拉不动它
            x_center_smooth <= x_center_smooth - (x_center_smooth >> 3) + (x_center_raw >> 3);
            y_center_smooth <= y_center_smooth - (y_center_smooth >> 3) + (y_center_raw >> 3);
        end
    end
end

// --- 3. 核心修复2：方向判定必须拿【平滑后的坐标】来比较 ---
always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        frame_cnt     <= 6'd0;
        x_center_prev <= 12'd320;
        y_center_prev <= 12'd240;
        move_up       <= 1'b0;
        move_down     <= 1'b0;
        move_left     <= 1'b0;
        move_right    <= 1'b0;
    end
    else if (per_frame_vsync) begin 
        if (frame_cnt >= 6'd60) begin // 依然是 60 帧判定一次
            frame_cnt <= 6'd0;
            
            // 注意！这里全换成了 x_center_smooth 去和 prev 比较！
            if ((x_max > x_min + 12'd20) && (y_max > y_min + 12'd20)) begin
                
                // --- 左右移动判定 ---
                if (x_center_smooth > x_center_prev + 12'd30) begin
                    move_right <= 1'b1; move_left  <= 1'b0;
                end
                else if (x_center_prev > x_center_smooth + 12'd30) begin
                    move_left  <= 1'b1; move_right <= 1'b0;
                end
                else begin
                    move_left  <= 1'b0; move_right <= 1'b0;
                end

                // --- 上下移动判定 ---
                if (y_center_prev > y_center_smooth + 12'd30) begin 
                    move_up    <= 1'b1; move_down  <= 1'b0;
                end
                else if (y_center_smooth > y_center_prev + 12'd30) begin 
                    move_down  <= 1'b1; move_up    <= 1'b0;
                end
                else begin
                    move_down  <= 1'b0; move_up    <= 1'b0;
                end

                // 判定结束后，更新历史坐标点为当前的“平滑坐标”
                x_center_prev <= x_center_smooth;
                y_center_prev <= y_center_smooth;
            end
        end else begin
            frame_cnt <= frame_cnt + 1'b1;
            // 非判定帧拉低使能，形成单脉冲（或按你的需求保持也可，建议拉低）
            move_up    <= 1'b0;
            move_down  <= 1'b0;
            move_left  <= 1'b0;
            move_right <= 1'b0;
        end
    end
end

//lag 3clk
/*
reg [15:0]  post_img_r;

*/

//---------------------------------------------
//pre_frame_clken, pre_frame_href, pre_frame_vsync,lag 3clk

reg 	[3:0] 	per_frame_clken_r;
reg 	[3:0] 	per_frame_href_r;
reg 	[3:0] 	per_frame_vsync_r;
reg     [3:0]   per_img_r;

always @(posedge clk or negedge rst_n)
begin
	if(!rst_n)begin
		per_frame_clken_r <= 4'b0;
		per_frame_href_r <=  4'b0;
		per_frame_vsync_r <= 4'b0;
        per_img_r <= 0;
	end	
	else begin
		per_frame_clken_r <= {per_frame_clken_r [2:0], per_frame_clken};
		per_frame_href_r  <= {per_frame_href_r  [2:0],per_frame_href};
		per_frame_vsync_r <= {per_frame_vsync_r [2:0],per_frame_vsync};
        per_img_r <= {per_img_r[2:0],per_img_Bit};
	end
end

assign post_frame_clken = per_frame_clken;
assign post_frame_href  = per_frame_href;
assign post_frame_vsync = per_frame_vsync_r [0];

assign post_img  = post_frame_href? {8{per_img_Bit}}: 1'b0;

endmodule 
