`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 05-29-2026 19:31:29
// Design Name:
// Module Name: bilinear_interpolation_toal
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

module bilinear_interpolation_toal(
    input         clk_25m,
    input         clk_75m,
    input         rst_n_25m,
    input         rst_n_75m,
    input         rst_n,
    input         data_vs,
    input         data_hs,
    input  [23:0] data_rgb,
    input         rd_en,
    input         O_vga_vs,
    input         mode_1,         // 新增：按键输入

    output        fifo_in_req_0,
    output        start_disp,
    output [23:0] data_out,
    output reg [12:0] hreal,      // 修改：直接声明为 output reg
    output reg [12:0] vreal,      // 修改：直接声明为 output reg
    output [1:0]  mode_out        // 新增：输出给顶层 vga_top 使用的 mode
);


wire        mode_0;
reg         mode_0_reserve;
reg [1:0]   mode;

reg         O_vga_vs_reseve;
reg         bilinear_vsync_reserve;
wire        bilinear_vsync;
wire        bilinear_href;
wire [7:0]  bilinear_gray_0;
wire [7:0]  bilinear_gray_1;
wire [7:0]  bilinear_gray_2;

reg  [11:0] c_dst_img_width_0;
reg  [11:0] c_dst_img_height_0;
wire [11:0] C_DST_IMG_WIDTH;
wire [11:0] C_DST_IMG_HEIGHT;



// 将 mode 赋值给输出端口
assign mode_out = mode;





//75m时钟打拍
reg vga_vs_75m_d1, vga_vs_75m_d2;
always @(posedge clk_75m or negedge rst_n_75m) begin
    if(!rst_n_75m) begin
        vga_vs_75m_d1 <= 1'b0;
        vga_vs_75m_d2 <= 1'b0;
    end else begin
        vga_vs_75m_d1 <= O_vga_vs;
        vga_vs_75m_d2 <= vga_vs_75m_d1;
    end
end
// 提取跳变沿 (新一帧消隐期的开始)
wire vga_frame_start_75m = (vga_vs_75m_d1 && !vga_vs_75m_d2);

//下降沿
 assign O_vga_vs_neg =((~O_vga_vs_reseve)||(O_vga_vs));
 assign bilinear_vsync_neg=((~bilinear_vsync_reserve)||(bilinear_vsync));


always @(posedge clk_75m or negedge rst_n)begin
    if(!rst_n)begin
        O_vga_vs_reseve<=1'd0;
        bilinear_vsync_reserve<=1'd0;
    end
    else begin
        O_vga_vs_reseve <=O_vga_vs;
        bilinear_vsync_reserve <=bilinear_vsync;

        end
end


bilinear_interpolation bilinear_interpolation_inst1
(
    .clk_in1         (clk_25m),
    .clk_in2         (clk_75m),
    //.rst_n           (rst_n ),
    .rst_n_1          (rst_n_25m),
    .rst_n           (rst_n_75m)   , 
    .rst_n_2         (rst_n),
    //  Image data prepared to be processed
    .per_img_vsync   (data_vs),       //  Prepared Image data vsync valid signal
    .per_img_href    (data_hs),       //  Prepared Image data href vaild  signal
    .per_img_gray    (data_rgb[23:16]  ),       //  Prepared Image brightness input
    
    //  Image data has been processed
    .post_img_vsync  (bilinear_vsync ),       //  processed Image data vsync valid signal
    .post_img_href   (bilinear_href  ),       //  processed Image data href vaild  signal
    .post_img_gray   (bilinear_gray_0),        //  processed Image brightness output
    .out_model(1'b1),
    .c_dst_img_width  (c_dst_img_width_0 ),
    .c_dst_img_height (c_dst_img_height_0),
    .C_DST_IMG_WIDTH  (C_DST_IMG_WIDTH),
    .C_DST_IMG_HEIGHT (C_DST_IMG_HEIGHT)
);


bilinear_interpolation bilinear_interpolation_inst2
(
    .clk_in1         (clk_25m),
    .clk_in2         (clk_75m),
    //.rst_n           (rst_n ),
    .rst_n           (rst_n_75m)   , 
    .rst_n_1          (rst_n_25m),
    .rst_n_2         (rst_n),
    //  Image data prepared to be processed
    .per_img_vsync   (data_vs),       //  Prepared Image data vsync valid signal
    .per_img_href    (data_hs),       //  Prepared Image data href vaild  signal
    .per_img_gray    (data_rgb[15:8]  ),       //  Prepared Image brightness input
    
    //  Image data has been processed
    .post_img_vsync  (),       //  processed Image data vsync valid signal
    .post_img_href   (),       //  processed Image data href vaild  signal
    .post_img_gray   (bilinear_gray_1),        //  processed Image brightness output
    .out_model(1'b1),
    .c_dst_img_width  (c_dst_img_width_0),
    .c_dst_img_height (c_dst_img_height_0),
    .C_DST_IMG_WIDTH  (),
    .C_DST_IMG_HEIGHT ()
);
bilinear_interpolation bilinear_interpolation_inst3
(
    .clk_in1         (clk_25m),
    .clk_in2         (clk_75m),
    //.rst_n           (rst_n ),
    .rst_n           (rst_n_75m)   , 
    .rst_n_1          (rst_n_25m),
    .rst_n_2         (rst_n),
    //  Image data prepared to be processed
    .per_img_vsync   (data_vs),       //  Prepared Image data vsync valid signal
    .per_img_href    (data_hs),       //  Prepared Image data href vaild  signal
    .per_img_gray    (data_rgb[7:0]  ),       //  Prepared Image brightness input
    
    //  Image data has been processed
    .post_img_vsync  (),       //  processed Image data vsync valid signal
    .post_img_href   (),       //  processed Image data href vaild  signal
    .post_img_gray   (bilinear_gray_2),        //  processed Image brightness output
    .out_model(1'b1),
    .c_dst_img_width  (c_dst_img_width_0    ),
    .c_dst_img_height (c_dst_img_height_0),
    .C_DST_IMG_WIDTH  ( ),
    .C_DST_IMG_HEIGHT ()
);








//按键控制
 xiaodou u_xiaodou(
	.clk     (clk_75m) ,
	.rst_n   (rst_n_75m) ,
    //.rst_n           (rst_n), 
	.key_in  (mode_1) ,
	.key_flag(mode_0)
 );
always@(posedge clk_75m or negedge rst_n)begin
    if(!rst_n)begin
        mode_0_reserve<=1'b0;
        mode <=2'b0;
    end
    else begin
        mode_0_reserve<=mode_0;
        if(mode<2'd3)begin
            if((mode_0_reserve==1'b1)&&(mode_0==1'b0))begin
                    mode <= mode +1'b1;
        end 
        end else mode <=2'b0;
    end
end





always @(posedge clk_75m or negedge rst_n) begin
    if(!rst_n) begin
        c_dst_img_width_0  <= 12'd1280;
        c_dst_img_height_0 <= 12'd720;
        
    end 
    else if(mode == 1'd0) begin
        c_dst_img_width_0  <= 12'd1280;
        c_dst_img_height_0 <= 12'd720;
    end 
    else if(mode == 1'd1) begin
        if((!bilinear_vsync_neg)&& (c_dst_img_width_0>=12'd1280||c_dst_img_height_0>=12'd720)) begin // 仅在场信号有效时改变一次
                c_dst_img_width_0  <= 12'd800;
                c_dst_img_height_0 <= 12'd480;
          
            end 
            else if((!bilinear_vsync_neg)&& (c_dst_img_width_0<12'd1280||c_dst_img_height_0<12'd720))begin 
                c_dst_img_width_0  <= c_dst_img_width_0 + 12'd2;
                c_dst_img_height_0 <= c_dst_img_height_0 + 12'd1;
            
            end
        end
end




//比例打拍
reg [12:0]bf_hreal; 
reg [12:0]bf_vreal; 


	always @(posedge clk_75m or negedge rst_n) begin//write frame next
		if(!rst_n)begin
			hreal    <= 12'd1280;
			vreal    <= 12'd720;
			bf_hreal <= 12'd1280;
			bf_vreal <= 12'd720;
		end else begin
			if(!O_vga_vs_neg)begin//write frame next
				hreal <=C_DST_IMG_WIDTH;
				vreal <= C_DST_IMG_HEIGHT;
				bf_hreal <= hreal;
				bf_vreal <= vreal;
			end
		end
	end	

 fifo_data u_fifo_data(
.wr_clk              (clk_75m)   ,
.rd_clk              (clk_75m)   ,
//.rst               (rst_n_0 ),
.vsync_p             (vga_frame_start_75m),
.rst                 (rst_n_75m)   , 
.wr_en               (bilinear_href  && bilinear_vsync) ,// 写入使能：插值后的HSYNC有效
.rd_en               (rd_en)   ,// 读取使能：来自VGA的请求
.data_in             ({bilinear_gray_0,bilinear_gray_1,bilinear_gray_2})   ,
.Vv                  (bf_vreal)   ,
.Hh                  (bf_hreal)   ,
.data_out            (data_out)   ,
.fifo_in_req         (fifo_in_req_0)   ,// 输出：控制data_loader
.start_disp          (start_disp)   ,   // 输出：开始显示  
.prog_empty_o        ()   ,
.prog_full_o         ()   ,
.full_o              ()   ,
.empty_o             ()
 );

endmodule
