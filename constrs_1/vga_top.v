`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-11-2026 20:38:54
// Design Name:
// Module Name: vga_top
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


module vga_top(
    input           mode,
    input           vga_clk,        //VGA����ʱ��    
    //input           clk_25m,        //ϵͳʱ��
    input           sys_rst_n,      //��λ�ź�  
    input           sys_init_done, 
    input   [11:0]C_DST_IMG_WIDTH ,
    input   [11:0]C_DST_IMG_HEIGHT,
    input   [15:0]  data_in,        //��������  
    input   [7:0]   data_image,
    input   [3:0]   vip_choose,
    input           key_frame,
	input   [15:0]  image_datain,
    input   [11:0]  x_min,
    input   [11:0]  x_max,
    input   [11:0]  y_min,
    input   [11:0]  y_max,    
    input   [3:0]   out_a,  
    //input           start_disp,
    //vga�ӿ�  

    output          vga_hs,         //VGA ��ͬ���ź�
    output          vga_vs,         //VGA ��ͬ���ź�
    output          vga_hs_0,       //VGA ����ʹ���ź�
    output     reg      vga_vs_0,       //VGA ����ʹ���ź�
    
    output          out_vsync,      //VGA���ź� 
    output          data_req,       //������������
    output          ram_rden,
    output reg[9 :0]rd_addr,
	output    [10:0]h_cnt,
	output    [10:0]v_cnt,
	output          vga_de,
	output [10:0]   pixel_xpos,
	output [10:0]   pixel_ypos,
	output [15:0]   pixel_data,
    output wire [15:0]   vga_rgb         //VGA RGB��ɫ����
   
);

    //wire define
    //wire  [10:0]  pixel_xpos;           //���ص������
    //wire  [10:0]  pixel_ypos;           //���ص�������        
    wire  [10:0]  h_disp;               //vga��ˮƽ�ֱ���
    wire  [10:0]  v_disp; 
    wire disp_en;
    //wire  [15:0]  vga_rgb;            //vga����ֱ�ֱ���      
    //wire  [15:0]  pixel_data;
	 wire [15:0]vga_rgb_0;
     assign vga_rgb =vga_rgb_0;
    //assign ram_rden = (pixel_xpos>=604)&(pixel_xpos<636) & (pixel_ypos>=446)&(pixel_ypos<478);
    assign ram_rden = (pixel_xpos>=1248)&(pixel_xpos<1280) & 
                  (pixel_ypos>=688)&(pixel_ypos<720);
    always @(posedge vga_clk or negedge sys_rst_n) begin
        if (!sys_rst_n) begin
            rd_addr<=10'd0;
        end
        else if (out_vsync) begin
            rd_addr<=10'd0;
        end
        else begin
            if (ram_rden) begin
                rd_addr<=rd_addr+1'b1;
            end
            else begin
                rd_addr<=rd_addr;
            end
        end
    end

    //vga����ģ��
    vga_dri vga_dri(           
        .vga_clk        (vga_clk),    
        .rst_n          (sys_rst_n && sys_init_done ),  
        .start_disp (sys_init_done),
        .vga_hs         (vga_hs),       
        .vga_vs         (vga_vs),      
        .vga_rgb        (vga_rgb_0),
        .mode           (mode),

        .pixel_data     (pixel_data),
        .vip_choose     (vip_choose), 
        .data_req       (data_req),
        .out_vsync      (out_vsync),
        .pixel_xpos     (pixel_xpos),
		.h_cnt          (h_cnt),
		.v_cnt          (v_cnt),
		.vga_de         (vga_de),
        .pixel_ypos     (pixel_ypos),
        .C_DST_IMG_WIDTH (C_DST_IMG_WIDTH ),
        .C_DST_IMG_HEIGHT(C_DST_IMG_HEIGHT)
    ); 
reg [11:0] x_min_lock, x_max_lock, y_min_lock, y_max_lock;

always @(posedge vga_clk ) begin
        vga_vs_0<=vga_vs;
    if (vga_vs_0 && (!vga_vs)) begin // 利用场同步信号作为更新触发
        x_min_lock <= x_min;
        x_max_lock <= x_max;
        y_min_lock <= y_min;
        y_max_lock <= y_max;
    end
end
    vga_display vga_display(
        .clk    (vga_clk),
        .rst_n      (sys_rst_n && sys_init_done ),
        //.key_frame  (key_frame),
        .dina    (data_in),
        //.data_image (data_image),
        .lcd_x (pixel_xpos),
        .lcd_y (pixel_ypos),
        .lcd_data   (pixel_data),
        .hcnt(h_cnt),   
        .vcnt(v_cnt),
        .x_min(x_min_lock),
        .x_max(x_max_lock),
        .y_min(y_min_lock),
        .y_max(y_max_lock),
        .out_a(out_a),
        .disp_en(data_req)
    );


          
                  
               
endmodule 