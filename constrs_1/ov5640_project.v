module ov5640_project_test(
    input           I_sys_clk   ,    // 系统时钟
    input           I_rst_n     ,    // 系统复位，低电平有效
    //input           [15:0]rd_data,
   // input           key_frame   ,
   // input           key_vip     ,
    input           mode_1,
    input [1:0]     key_data,
    // 摄像头
    input           I_cam_pclk  ,    // cmos 数据像素时钟
    input           I_cam_vsync ,    // cmos 场同步信号
    input           I_cam_href  ,    // cmos 行同步信号
    input   [7:0]   I_cam_data  ,    // cmos 数据
    output          O_cam_xclk  ,    // cmos 驱动时钟
    output          O_cam_rst_n ,    // cmos 复位信号
    output          O_cam_pwdn  ,    // cmos 电源信号
    output          O_cam_scl   ,    // cmos scl信号
    inout           O_cam_sda   ,    // cmos sda信号
    // SDRAM    
    output          O_sdram_clk  ,    // SDRAM 驱动时钟
    output          O_sdram_cke  ,    // SDRAM 时钟使能信号
    output          O_sdram_cs_n ,    // SDRAM 片选信号
    output          O_sdram_ras_n,   // SDRAM 行选信号
    output          O_sdram_cas_n,   // SDRAM 列选信号
    output          O_sdram_we_n ,    // SDRAM 写使能信号
    output  [1 :0]  O_sdram_bank ,    // SDRAM Bank地址线
    output  [12:0]  O_sdram_addr , /// SDRAM 地址总线
    inout   [15:0]  IO_sdram_dq  ,   // SDRAM 数据总线		
    
    // VGA
    output          O_vga_clk,
    output          O_vga_hs,
    output          O_vga_vs,
    output  [15:0]  O_vga_data,
  // output          data_re0q,
    //uart_top
    output  wire    O_uart_txd,
    input           I_uart_rxd,

    output  [3:0]   led


);                                  
	


    parameter   H_CMOS_DISP   = 13'd640 ; //CMOS分辨率--列
    parameter   V_CMOS_DISP   = 13'd480 ; //CMOS分辨率--行
    parameter   TOTAL_H_PIXEL = 13'd1800;//CMOS分辨率--行	
    parameter   TOTAL_V_PIXEL = 13'd1000;
    parameter   Y_ADDR_ST     = 13'd255 ;
    parameter   Y_ADDR_END    = 13'd1695;
    wire  [11:0]Vv;
    wire  [11:0]Hh;

    reg  [1:0]  vsync_r;

    wire        rst_n;
    wire        key_frame ;
    wire        key_vip;
    wire        clk_50m;
    wire        clk_100m;
    wire        clk_48m;
    wire        clk_24m;
    wire        clk_25m;
    wire        clk_75m;
    wire        clk_100m_180shift;
    wire        clk_62_5m;
    wire        clk_96m;  
    wire        locked;
	wire [15:0]pixel_data;
	wire [15:0]image_datain;
    
    wire        sys_init_done;
    wire        cam_init_done;
    wire        sdram_init_done;
    
    wire        rd_en   ;
    wire [15:0] rd_data ;

    wire        out_vsync;
    wire        cmos_frame_vsync;
    wire        cmos_frame_href;
    wire        cmos_frame_valid;
    wire  [15:0] cmos_frame_data;
    wire        post_frame_vsync;
    wire        post_frame_href;
    wire        post_frame_valid;

    wire        ram_rden;
    wire [9:0]  rd_addr ;
   // VGA显示接口
	wire     [10:0]        h_cnt  ;
    wire     [10:0]        v_cnt  ;
    wire                   vga_de ;      //VGA 数据输入使能
    wire        dataValid;
    wire [7:0]  data_display;
    wire        vsync_update;
    wire        up_date;
    wire [15:0] vga_rgb;
//ycber转换接口
    wire ycb_vga_hs;
    wire ycb_vga_vs;

    wire post_vga_hs ;
    wire post_vga_vs ;
    wire post_vga_de ;
    wire [10:0]post_i_x_pos;
    wire [10:0]post_i_y_pos;
    wire O_vga_vs_neg;
    
    wire  [7:0] img_y ;
    wire [7:0] img_cb;
    wire [7:0] img_cr;
    wire  bilinear_vsync_neg;
    //equal_algo接口
    wire [7:0] equal_algo_r ;
    wire [7:0] equal_algo_g ;
    wire [7:0] equal_algo_b ;


	wire  [10:0]  pixel_xpos;           //像素点横坐标
    wire  [10:0]  pixel_ypos;           //像素点纵坐标  
	wire [15:0]image_data;
    wire  [3:0] vip_choose;
    wire rst_n_0;
    reg O_vga_vs_reseve;
    //wire rst_n_1;
    //assign rst_n_1 =rst_n_0&& sys_init_done;

   //图像缩放接口
    wire  bilinear_vsync;
    wire  bilinear_href ;
    wire [7:0] bilinear_gray ;
    wire locked_0;
  
    wire fifo_in_req_0;
    wire data_en;
    wire uart_rx_done ;


    wire data_hs; 
    wire data_vs; 
    wire [23:0]data_rgb;
  


	(*keep*)wire [23:0]dout_image;
	(*keep*)wire [7:0]outdatayolo;
	
	wire clk_125m;
	//wire global_rst_n = locked;
    reg  bilinear_vsync_reserve;
    assign vsync_update = (vsync_r==2'b01);

    assign rst_n = I_rst_n & locked;
    assign rst_n_0= I_rst_n &locked_0;
   
    assign sys_init_done = sdram_init_done & cam_init_done;
    
    assign O_cam_xclk = clk_24m;

    assign O_vga_clk =  clk_25m;

    assign led = sys_init_done ? 4'b0000 : 4'b1111;
    assign O_vga_vs_neg =((~O_vga_vs_reseve)||(O_vga_vs));
    assign bilinear_vsync_neg=((~bilinear_vsync_reserve)||(bilinear_vsync));

    always @(posedge clk_96m or negedge rst_n) begin
        if (!rst_n) begin
            vsync_r<=2'd0;
        end
        else begin
            vsync_r<={vsync_r[0],I_cam_vsync};
        end
    end

    update update(
        .clk    (clk_48m),
        .rst_n  (rst_n),
        .vsync  (I_cam_vsync),
        .up_date(up_date)
    );

    key_choose key_choose(
        .clk(clk_50m),
        .rst_n(rst_n),
        .key_vip(key_vip),
        .vip_choose(vip_choose)
    );

    // pll
    pll pll(
        .areset (~I_rst_n),
        .inclk0 (I_sys_clk),
        .c0     (clk_50m),
        .c1     (clk_100m),
        .c2     (clk_48m),
        .c3     (clk_24m),
        .c4     (clk_25m),
        .locked (locked)
    );
    pll_1 pll_1_inst(
	.areset (~I_rst_n),
	.inclk0 (I_sys_clk),
	.c0     (clk_75m),
    .c1     (clk_100m_180shift),
    .locked (locked_0)
    );

    pll_2 pll_2(
	.areset (~I_rst_n ),
	.inclk0 (I_cam_pclk),
	.c0     (clk_96m)

    );
	localparam RGB = 0;
	localparam JPEG = 1;
	
	parameter IMAGE_WIDTH  = 640; //图片宽度
	parameter IMAGE_HEIGHT = 480; //图片高度(≤720)
	parameter IMAGE_FLIP   = 0;   //0：不翻转，1：上下翻转
	parameter IMAGE_MIRROR = 0;   //0：不镜像，1：左右镜像
	wire o_h_sync ; 
    wire o_v_sync ; 
    wire o_data_en;
    wire [7:0]post_img_red  ;
    wire [7:0]post_img_green;
    wire [7:0]post_img_blue ;
    wire        out_img_Bit;
    wire [15:0] mean_data = ~{16{out_img_Bit}};
  
    wire        out_img_Bit_prewitt;
    wire        wr_en_prewitt      ;
    wire   [7:0]out_img_Bit_median;
    wire        wr_en_median      ;
    wire        out_img_Bit_sobel;
    wire        wr_en_sobel      ;
    wire        out_img_sobel_erosion;
    wire        wr_en_sobel_erosion      ;
    wire        out_img_sobel_erosion2;
    wire        wr_en_sobel_erosion2      ;
    wire        out_img_sobel_erosion2_dilation;
    wire        wr_en_sobel_erosion2_dilation      ;
    wire			key_flag;
    wire	[1:0]	key_value;
    wire [3:0]out_a;
    wire    out_b;
    wire    show_clk;
    wire    [15:0]show_data;
    wire    [7:0] img_gray;
    wire    img_gray_clk;
    wire [15:0] img_gray_565={img_gray[7:3],img_gray[7:2],img_gray[7:3]};
    wire   [15:0] out_img_Bit_median_565 = {out_img_Bit_median[7:3],out_img_Bit_median[7:2],out_img_Bit_median[7:3]};
    wire   [7:0]Sobel_Threshold;
    wire  [11:0]x_min;
    wire  [11:0]x_max;
    wire  [11:0]y_min;
    wire  [11:0]y_max;
    // 1. 清理了旧的 mode 相关 reg，改为声明子模块的输出连线
    wire [12:0] hreal;
    wire [12:0] vreal;
    wire [23:0] data_out;
    wire        start_disp;

    // 2. 保留需要的跨时钟域复位寄存器
    reg rst_n_75m_d0;
    reg rst_n_75m;
    reg rst_n_25m_d0;
    reg rst_n_25m;

    // 3. 必须恢复的同步复位逻辑！！！
    wire raw_sys_rst_n = rst_n & sys_init_done;

    // 针对 75MHz 时钟域的同步复位
    always @(posedge clk_75m or negedge raw_sys_rst_n) begin
        if (!raw_sys_rst_n) begin
            rst_n_75m_d0 <= 1'b0;
            rst_n_75m    <= 1'b0;
        end else begin
            rst_n_75m_d0 <= 1'b1;
            rst_n_75m    <= rst_n_75m_d0; // 同步释放
        end
    end

    // 针对 25MHz 时钟域的同步复位
    always @(posedge clk_25m or negedge raw_sys_rst_n) begin
        if (!raw_sys_rst_n) begin
            rst_n_25m_d0 <= 1'b0;
            rst_n_25m    <= 1'b0;
        end else begin
            rst_n_25m_d0 <= 1'b1;
            rst_n_25m    <= rst_n_25m_d0; // 同步释放
        end
    end

    // =====================================================================
// 消除跨时钟域亚稳态：将 100MHz/50MHz 混合域的 init_done 同步到 96MHz 域
// =====================================================================
reg sys_init_done_96m_d0;
reg sys_init_done_96m_d1;

always @(posedge clk_96m or negedge I_rst_n) begin
    if (!I_rst_n) begin
        sys_init_done_96m_d0 <= 1'b0;
        sys_init_done_96m_d1 <= 1'b0;
    end else begin
        sys_init_done_96m_d0 <= sys_init_done;         // 第一拍：采样异步信号
        sys_init_done_96m_d1 <= sys_init_done_96m_d0;  // 第二拍：输出安全的同步信号
    end
end

  ov5640_dri ov5640_dri(
        .clk             (clk_50m   ),  //时钟
        .rst_n           (rst_n     ),  //复位信号,低电平有效
        //锟斤拷锟斤拷头锟接匡拷 
        .cam_pclk        (clk_96m),  //cmos 数据像素时钟
        .cam_vsync       (I_cam_vsync),  //cmos 场同步信号
        .cam_href        (I_cam_href),  //cmos 行同步信号
        .cam_data        (I_cam_data),  //cmos 数据  
        .cam_rst_n       (O_cam_rst_n),  //cmos 复位信号，低电平有效
        .cam_pwdn        (O_cam_pwdn),  //cmos 电源休眠模式选择信号
        .cam_scl         (O_cam_scl),  //cmos SCCB_SCL线
        .cam_sda         (O_cam_sda),  //cmos SCCB_SDA线			
        
        //摄像头分辨率配置接口
        .cmos_h_pixel    (H_CMOS_DISP),  //水平方向分辨率
        .cmos_v_pixel    (V_CMOS_DISP),  //垂直方向分辨率
        .total_h_pixel   (TOTAL_H_PIXEL),  //水平总像素大小
        .total_v_pixel   (TOTAL_V_PIXEL),  //垂直总像素大小
        .y_addr_st       (Y_ADDR_ST),
        .y_addr_end      (Y_ADDR_END),
        .capture_start   (sys_init_done_96m_d1),  //图像采集开始信号
        .cam_init_done   ( cam_init_done),  //摄像头初始化完成
        
        //用户接口
        .cmos_frame_vsync(cmos_frame_vsync),  //帧有效信号    
        .cmos_frame_href (cmos_frame_href ),  //行有效信号
        .cmos_frame_valid(cmos_frame_valid),  //数据有效使能信号
        .cmos_frame_data (cmos_frame_data)   //有效数据 		 
    );
    
// 新增：在系统时钟（50MHz）域下打两拍同步，并检测边沿
reg cmos_frame_vsync_sys_0;
reg cmos_frame_vsync_sys_1;

always@(posedge clk_96m or negedge I_rst_n) begin
    if(!I_rst_n) begin
        cmos_frame_vsync_sys_0 <= 1'b0;
        cmos_frame_vsync_sys_1 <= 1'b0;
    end else begin
        cmos_frame_vsync_sys_0 <= cmos_frame_vsync;
        cmos_frame_vsync_sys_1 <= cmos_frame_vsync_sys_0;
    end
end

Multiple_Choice_Selector u_Multiple_Choice_Selector(
    .in_a              (out_a),   
    .in_b              (out_b),              
    .in_a_clk          (cmos_frame_valid), //cmos_frame_valid
    .in_b_clk          (img_gray_clk),  //wr_en   out_img_Bit
    .in_c_clk          (wr_en_median),  //wr_en_prewitt
    .in_d_clk          (wr_en_sobel),  
    .in_e_clk          (wr_en_prewitt), 
    .in_f_clk          (wr_en_sobel_erosion), 
    .in_g_clk          (wr_en_sobel_erosion2),
    .in_h_clk          (wr_en_sobel_erosion2_dilation),
    .in_a_data         (cmos_frame_data ),  //cmos_frame_data       
    .in_b_data         (img_gray_565),  
    .in_c_data         (out_img_Bit_median_565), //out_img_Bit_prewitt
    .in_d_data         (out_img_Bit_sobel), 
    .in_e_data         (out_img_Bit_prewitt), 
    .in_f_data         (out_img_sobel_erosion),
    .in_g_data         (out_img_sobel_erosion2),
    .in_h_data         (out_img_sobel_erosion2_dilation),
    .out_clk           (show_clk),         
    .out_data          (show_data)        
    );  




    key
 #(
	.KEY_WIDTH	(2)
)
u_key
(
	//global
	.clk				(clk_96m),
	.rst_n				(rst_n),
	
	//key interface
	.key_data			(key_data),		
	
	//user interface
	.key_flag			(key_flag),
	.key_value			(key_value)	
);



Mode_Choose u_Mode_Choose
(
	
	.clk                (clk_96m),  		//100MHz
	.rst_n              (rst_n),	//global reset
	
	
	.key_flag           (key_flag),		//key down flag
	.key_value          ({key_value,2'b0}),		//key control data
	.vsync_neg          (cmos_frame_vsync_sys_0 && !cmos_frame_vsync_sys_1),
	.out_a_0              (out_a),	//Sobel Grade output
    .out_b              (out_b),
);



    Sobel_Threshold_Adj	u_Sobel_Threshold_Adj
(
	//global clock
	.clk				(clk_96m),		//100MHz
	.rst_n				(rst_n),		//global reset
	
	//user interface
	.key_flag			(key_flag),			//key down flag
	.key_value			({key_value,2'b0}),		//key control data
	
	.Sobel_Grade		(Sobel_Grade),		//Sobel Grade output
	.Sobel_Threshold	(Sobel_Threshold)
);

wire move_left;
wire move_right;
wire move_down;
wire move_up;


ss_img_processor u_ss_img_processor(
    // 系统基础信号
    .clk                            (clk_96m),              // CMOS像素时钟（此处为96MHz）
    .rst_n                          (rst_n),                // 全局复位信号，低电平有效

    // 手势/目标位置检测结果输出（由 Gesture_Posion 模块计算）
    .x_min                          (x_min),                // 检测到的目标区域最小X坐标
    .x_max                          (x_max),                // 检测到的目标区域最大X坐标
    .y_min                          (y_min),                // 检测到的目标区域最小Y坐标
    .y_max                          (y_max),                // 检测到的目标区域最大Y坐标

    // 交互与控制
    .out_a                          (out_a),                // 按键控制数据，用于调节内部参数
    .Sobel_Threshold                (gresh_data),      // Sobel边缘检测的二值化阈值
    .Sobel_Threshold_0              (Sobel_Threshold),
    // 原始视频流输入（来自 OV5640 摄像头）
    .in_frame_vsync                 (cmos_frame_vsync),     // 输入帧同步信号
    .in_frame_href                  (cmos_frame_href),      // 输入行同步信号
    .in_frame_clken                 (cmos_frame_valid),     // 输入像素有效使能信号
    .in_img_Y                       (cmos_frame_data),      // 输入RGB565格式的图像原始数据

    // 1. 中值滤波后的中间结果（用于平滑图像，去除噪点）
    .post_frame_clken_median        (wr_en_median),         // 中值滤波后的像素使能（常作为写使能）
    .post_img_Y_median              (out_img_Bit_median),   // 中值滤波后的灰度图像数据（8位）

    // 2. Sobel 边缘检测后的结果
    .post_frame_clken_sobel         (wr_en_sobel),          // Sobel处理后的使能信号
    .post_img_Y_sobel               (out_img_Bit_sobel),    // Sobel处理后的二值化图像数据（1位：边缘/背景）

    // 3. 腐蚀（Erosion）处理后的结果（用于消除细小噪声点）
    .post_frame_clken_sobel_erosion (wr_en_sobel_erosion),  // 第一次腐蚀处理后的使能信号
    .post_img_Y_sobel_erosion       (out_img_sobel_erosion),// 第一次腐蚀后的图像数据

    // 4. 第二次腐蚀/处理后的结果
    .post_frame_clken_sobel_erosion2(wr_en_sobel_erosion2), // 第二次腐蚀后的使能信号
    .post_img_Y_sobel_erosion2      (out_img_sobel_erosion2),// 第二次腐蚀后的图像数据

    // 5. 膨胀（Dilation）处理后的结果（用于填补边缘裂缝，增强目标轮廓）
    .post_frame_clken_sobel_erosion2_dilation (wr_en_sobel_erosion2_dilation), // 膨胀后的使能信号
    .post_img_Y_sobel_erosion2_dilation       (out_img_sobel_erosion2_dilation),// 膨胀后的图像数据

    // 6. Prewitt 算子边缘检测结果（与Sobel并行的另一种算法）
    .out_frame_vsync_prewitt        (),                     // Prewitt帧同步（未挂载）
    .out_frame_href_prewitt         (),                     // Prewitt行同步（未挂载）
    .out_frame_clken_prewitt        (wr_en_prewitt),        // Prewitt使能信号
    .out_img_Bit_prewitt            (out_img_Bit_prewitt),  // Prewitt处理后的二值数据

    // 7. 最终流水线输出（通常是经过完整处理并叠加手势框后的图像）
    .out_frame_vsync                (),                     // 最终输出帧同步
    .out_frame_href                 (),                     // 最终输出行同步
    .out_frame_clken                (wr_en),                // 最终处理后的像素写使能
    .out_img_Bit                    (out_img_Bit),          // 最终处理后的图像像素（可能是手势框叠加后的数据）

    // 8. 灰度图直接输出（RGB转Y后的原始灰度）
    .out_img_imy                    (img_gray),             // 原始灰度图像数据（8位）
    .out_frame_clken_imy            (img_gray_clk),          // 原始灰度图像有效使能
    .move_left                      (move_left),
    .move_right                     (move_right),
    .move_down                      (move_down),
    .move_up                        (move_up)
);

	wire [1:0]O_sdram_dqm;



    // 2. 25MHz 域单周期脉冲 (用于清空 data_loader 和 SDRAM)
    reg vga_vs_25m_d1, vga_vs_25m_d2;
    always @(posedge clk_25m or negedge rst_n_25m) begin
        if(!rst_n_25m) begin
            vga_vs_25m_d1 <= 1'b0;
            vga_vs_25m_d2 <= 1'b0;
        end else begin
            vga_vs_25m_d1 <= O_vga_vs;
            vga_vs_25m_d2 <= vga_vs_25m_d1;
        end
    end
    wire vga_frame_start_25m = (vga_vs_25m_d1 && !vga_vs_25m_d2);
    // sdrams
    sdram_top sdram_top(
        .I_ref_clk              (clk_100m),  // sdram 控制器参考时钟拷
        .I_out_clk              (clk_100m_180shift),  // sdram 相位偏移驱动时钟斤拷
        .I_rst_n                (rst_n   ),    // 复位信号，低电平有效
         // 写部分
        .I_fifo_wr_clk          (clk_96m         ),  // 写fifo:写时钟
        .I_fifo_wr_req          (show_clk ),  // 写fifo:写使能
        .I_fifo_wr_data         (show_data)     , // 写fifo:写入的数据
        .I_fifo_wr_load         (~rst_n | (cmos_frame_vsync_sys_0 && !cmos_frame_vsync_sys_1) ),// ((cmos_frame_vsync)&&(!cmos_frame_vsync_0))), // 写fifo:清空		

        .I_wr_burst             (10'd512                    ), // 写数据突发长度
        .I_wr_saddr             (24'd0                      ), // 写数据起始位置
        .I_wr_eaddr             (V_CMOS_DISP*H_CMOS_DISP-1  ), // 写数据终止位置

         // 读部分
        .I_fifo_rd_clk          (clk_25m), // 读fifo:读时钟
        .I_fifo_rd_req          (data_re0q), // 读fifo:读使能
        .O_fifo_rd_data         (rd_data),// 读fifo:读出的数据
        .I_fifo_rd_load         (~rst_n | vga_frame_start_25m ),//((cmos_frame_vsync)&&(!cmos_frame_vsync_0) )), // 读fifo:读清空                          

        .I_rd_burst             (10'd512                    ), // 读数据突发长度
        .I_rd_saddr             (24'd0                      ), // 读数据起始位置
        .I_rd_eaddr             (V_CMOS_DISP*H_CMOS_DISP-1  ), // 读数据终止位置

        // 使锟杰端匡拷
        .I_sdram_rd_valid       (1'b1           ),     // SDRAM 读使能
        .I_sdram_pingpang_en    (1'b0           ),     // SDRAM 乒乓操作使能
        .O_sdram_init_done      (sdram_init_done),  // SDRAM 初始化完成标志	

        // SDRAM 芯片锟接匡拷
        .O_sdram_clk            (O_sdram_clk  ),    // SDRAM 驱动时钟
        .O_sdram_cke            (O_sdram_cke  ),    // SDRAM 时钟使能信号
        .O_sdram_cs_n           (O_sdram_cs_n ),   // SDRAM 片选信号
        .O_sdram_ras_n          (O_sdram_ras_n),  // SDRAM 行选信号
        .O_sdram_cas_n          (O_sdram_cas_n),  // SDRAM 列选信号
        .O_sdram_we_n           (O_sdram_we_n ),   // SDRAM 写使能信号
        .O_sdram_bank           (O_sdram_bank ),   // SDRAM Bank地址线
        .O_sdram_addr           (O_sdram_addr ),   // SDRAM 地址总线
        .IO_sdram_dq            (IO_sdram_dq  ),   // SDRAM 数据总线
        .O_sdram_dqm            (O_sdram_dqm  )    // SDRAM 数据掩码		
    );

data_loader  u_data_loader(
.clk             (clk_25m)   ,		
//.rst_n           (rst_n),   
.rst_n           (rst_n_25m)   ,  	
.frame_sync      (vga_frame_start_25m),
.fifo_in_req     (fifo_in_req_0)   , //输入：FIFO请求信号，控制何时开始输出时序
.data_hs         (data_hs   )   ,	
.data_vs         (data_vs   )   ,	
.data_en         (data_en   )   ,	
.data_rgb        (data_rgb  )   ,	
.data_re0q       (data_re0q )   ,	
.data_data	      ({rd_data[15:11],rd_data[13:11],rd_data[10:5 ],rd_data[6 : 5],rd_data[4 :0 ],rd_data[2 :0 ]})
);

rgb2ycbcr rgb2ycbcr(//RGB转YCbCr模锟斤拷
    .pclk               (clk_25m           ),
    .sys_rst_n          (rst_n             ),

    .rgb888_r           (data_rgb[23:16]), //  取出红色 8-bit
    .rgb888_g           (data_rgb[15:8 ]), //  取出绿色 8-bit
    .rgb888_b           (data_rgb[7 :0 ]), //  取出蓝色 8-bit

    .pre_video_hsync    (data_hs)                  ,
    .pre_video_vsync    (data_vs)                  ,
    .pre_video_de       (data_en )                   ,     

    .post_video_hsync   (post_vga_hs)               ,
    .post_video_vsync   (post_vga_vs)               ,
    .post_video_de      (post_vga_de)               , 
    .post_i_x_pos       (post_i_x_pos)              ,
    .post_i_y_pos       (post_i_y_pos)              ,
    .img_y              (img_y )                    ,
    .img_cb             (img_cb)                    ,
    .img_cr             (img_cr)                    
    );



    

  
wire post_vga_vs_0;
wire post_vga_hs_0;
wire post_vga_de_0;

reg [7:0]img_cb_0;
reg [7:0]img_cr_0;
reg [7:0]img_cb_1;
reg [7:0]img_cr_1;
reg [7:0]img_cb_2; 
reg [7:0]img_cr_2; 
reg [7:0]img_cb_3; 
reg [7:0]img_cr_3; 
always @(posedge clk_25m or negedge rst_n) begin
    if(!rst_n)begin
    img_cb_0    <=8'h80;
    img_cr_0    <=8'h80;
    img_cb_1    <=8'h80;
    img_cr_1    <=8'h80;
    end
    else begin
    img_cb_0     <=img_cb;
    img_cr_0     <=img_cr;
    img_cb_1     <=img_cb_0;
    img_cr_1     <=img_cr_0;
    img_cb_2     <=img_cb_1;    
    img_cr_2     <=img_cr_1;
    img_cb_3     <=img_cb_2;
    img_cr_3     <=img_cr_2;
    end
end


wire [7:0]pre_img_Y;
wire [7:0]pre_img_Y_0;
wire [7:0]dst_he_data_out;
//wire [7:0]post_img_red   ;
//wire [7:0]post_img_green ;
//wire [7:0]post_img_blue  ;
wire o_vsync; 
wire o_href ; 
wire o_de   ; 
wire [7:0]o_y_hdr ;
histgram_equ_ u_histgram_equ_ (
        .clk            (clk_25m)    ,
        .rst_n          (rst_n)    ,
        .pre_vsync      (post_vga_vs)    ,
        .pre_href       (post_vga_hs)    ,
        .pre_clken      (post_vga_de ) ,
        .pre_img_Y      (img_y)    ,
        .post_vsync     (post_vga_vs_0)    ,
        .post_href      (post_vga_hs_0)    ,
        .post_clken     (post_vga_de_0)    ,
        .post_img_Y     (dst_he_data_out)
);

Curve_Gamma_0p6 U_Curve_Gamma_0p6
(
   .Pre_Data      (dst_he_data_out)      ,
   .Post_Data     (pre_img_Y)  
);
Curve_Gamma_3p0 U_Curve_Gamma_3p0
(
   .Pre_Data      (dst_he_data_out)      ,
   .Post_Data     (pre_img_Y_0)  
);
hdr_fusion_mixer u_hdr_fusion_mixer(
.clk                 (clk_25m)       ,
.rst_n               (rst_n)       ,
.i_vsync             (post_vga_vs_0)       ,
.i_href              (post_vga_hs_0)       ,
.i_de                (post_vga_de_0)       ,
.i_y_orig            (dst_he_data_out)       ,  
.i_y_long            (pre_img_Y)       ,  
.i_y_short           (pre_img_Y_0)       , 
.o_vsync             (o_vsync )       ,
.o_href              (o_href  )       ,
.o_de                (o_de    )       ,
.o_y_hdr    (o_y_hdr )
);
//reg [1:0]mode=2'd0;
//reg mode_0_reserve;
//wire mode_0;
wire [7:0]i_y_8b   =   o_y_hdr      ;
wire [7:0]i_cb_8b  =   img_cb_3     ;
wire [7:0]i_cr_8b  =   img_cr_3     ;
wire i_h_sync      =   o_href       ;
wire i_v_sync      =   o_vsync      ;
wire i_data_en     =   o_de         ;
/*
xiaodou u_xiaodou(
	.clk     (clk_25m) ,
	//.rst_n   (rst_n && sys_init_done) ,
    .rst_n           (rst_n), 
	.key_in  (mode_1) ,
	.key_flag(mode_0)
 );
always@(posedge clk_25m or negedge rst_n)begin
    if(!rst_n)begin
        mode_0_reserve<=1'b0;
        mode <=2'b0;
    end
    else begin
        mode_0_reserve<=mode_0;
        if((mode_0_reserve==1'b1)&&(mode_0==1'b0))begin
            if(mode <2'd3)begin
                mode <= mode +1'b1;
            end
            else begin
            mode <=2'd0;
        end
        end
        else 
            mode <=mode;
    end
end
*/
/*
always@(posedge clk_25m or negedge rst_n)begin
    if(!rst_n)begin
        i_y_8b   <=0;
        i_cb_8b  <=0;
        i_cr_8b  <=0;
        i_h_sync <=0;
        i_v_sync <=0;
        i_data_en<=0;
    end else begin
        if(mode==2'd0 )begin
            i_y_8b   <=  o_y_hdr    ;
            i_cb_8b  <=  img_cb_3   ;
            i_cr_8b  <=  img_cr_3   ;   
            i_h_sync <=  o_href     ;
            i_v_sync <=  o_vsync    ;
            i_data_en<=  o_de       ;
        end else
        if(mode==2'd1)begin
            i_y_8b   <=  pre_img_Y;
            i_cb_8b  <=  img_cb_0;
            i_cr_8b  <=  img_cr_0;
            i_v_sync<=post_vga_vs_0;
            i_h_sync <=post_vga_hs_0;
            i_data_en<=post_vga_de_0;
        end else 
        if(mode==2'd2)begin
            i_y_8b   <=pre_img_Y_0;
            i_cb_8b  <=  img_cb_0;
            i_cr_8b  <=  img_cr_0;
            i_v_sync <=post_vga_vs_0;
            i_h_sync <=post_vga_hs_0;
            i_data_en<=post_vga_de_0;
        end else if(mode==2'd3)begin
            i_y_8b   <= dst_he_data_out;
            i_cb_8b  <= img_cb_0;
            i_cr_8b  <= img_cr_0;
            i_h_sync <= post_vga_hs_0;
            i_v_sync <= post_vga_vs_0;
            i_data_en<= post_vga_de_0;
        end else
        begin
            i_y_8b   <=  o_y_hdr  ;
            i_cb_8b  <=  img_cb_3 ;
            i_cr_8b  <=  img_cr_3 ;   
            i_h_sync <= o_href    ;
            i_v_sync <=  o_vsync ;
            i_data_en<=o_de      ;   
        end
    end 
end
*/

ycbcr_to_rgb u_ycbcr_to_rgb(
.clk              (clk_25m)   ,

.i_h_sync       (i_h_sync   )   ,
.i_v_sync       (i_v_sync   )   ,
.i_data_en      (i_data_en  )   ,
.i_y_8b         (i_y_8b     )    ,
.i_cb_8b        (i_cb_8b    )   ,
.i_cr_8b        (i_cr_8b    )   ,
.o_h_sync       (o_h_sync   )   ,
.o_v_sync       (o_v_sync   )   ,
.o_data_en      (o_data_en  )   ,
.o_r_8b     (post_img_red   )   ,
.o_g_8b     (post_img_green )   ,
.o_b_8b     (post_img_blue  )
);

/*
// 1. 定义一个在场同步期间更新的 mode 寄存器，防止画面撕裂

// =========================================================
// 1. 跨时钟域同步 (96MHz -> 25MHz) & 边沿检测
// =========================================================
reg [3:0] move_sync_0;
reg [3:0] move_sync_1;
reg [3:0] move_sync_2;

always @(posedge clk_25m or negedge rst_n) begin
    if(!rst_n) begin
        move_sync_0 <= 4'b0000;
        move_sync_1 <= 4'b0000;
        move_sync_2 <= 4'b0000;
    end else begin
        // 打两拍消除亚稳态
        move_sync_0 <= {move_up, move_down, move_left, move_right};
        move_sync_1 <= move_sync_0;
        // 打第三拍用于边沿检测
        move_sync_2 <= move_sync_1;
    end
end

// 提取上升沿脉冲（挥手一次，只产生一个时钟周期的有效高电平）
wire move_up_pulse    = move_sync_1[3] & ~move_sync_2[3];
wire move_down_pulse  = move_sync_1[2] & ~move_sync_2[2];
wire move_left_pulse  = move_sync_1[1] & ~move_sync_2[1];
wire move_right_pulse = move_sync_1[0] & ~move_sync_2[0];


// =========================================================
// 2. 建立带记忆功能的手势模式寄存器
// =========================================================
reg [1:0] gesture_mode;

always @(posedge clk_25m or negedge rst_n) begin
    if(!rst_n) begin
        gesture_mode <= 2'd0; // 默认在 HDR 融合模式
    end else 
    if(out_a==0)begin
        if (move_up_pulse)
            gesture_mode <= 2'd0;      // 向上挥手：切回原图 (HDR)
        else if (move_right_pulse)
            gesture_mode <= 2'd1;      // 向右挥手：提亮 (Gamma 0.6)
        else if (move_left_pulse)
            gesture_mode <= 2'd2;      // 向左挥手：压暗 (Gamma 3.0)
        else if (move_down_pulse)
            gesture_mode <= 2'd3;      // 向下挥手：直方图均衡
        // 如果没有挥手脉冲，gesture_mode 保持不变
    end
end


// =========================================================
// 3. 视频流通道切换（使用记忆寄存器 gesture_mode）
// =========================================================
always @(posedge clk_25m or negedge rst_n) begin
    if(!rst_n) begin
        i_y_8b   <= 8'd0;
        i_cb_8b  <= 8'h80;
        i_cr_8b  <= 8'h80;
        i_h_sync <= 1'b0;
        i_v_sync <= 1'b0;
        i_data_en<= 1'b0;
    end else begin
        case(gesture_mode) // 这里改用具有记忆功能的 gesture_mode
            2'd0: begin // HDR 融合路 (对应 move_up)
                i_y_8b   <= o_y_hdr;
                i_cb_8b  <= img_cb_3;
                i_cr_8b  <= img_cr_3;   
                i_h_sync <= o_href;
                i_v_sync <= o_vsync;
                i_data_en<= o_de;
            end
            2'd1: begin // Gamma 0.6 提亮路 (对应 move_right)
                i_y_8b   <= pre_img_Y;
                i_cb_8b  <= img_cb_0; 
                i_cr_8b  <= img_cr_0;
                i_h_sync <= post_vga_hs_0; 
                i_v_sync <= post_vga_vs_0; 
                i_data_en<= post_vga_de_0;
            end
            2'd2: begin // Gamma 3.0 压暗路 (对应 move_left)
                i_y_8b   <= pre_img_Y_0;
                i_cb_8b  <= img_cb_0;
                i_cr_8b  <= img_cr_0;
                i_h_sync <= post_vga_hs_0;
                i_v_sync <= post_vga_vs_0;
                i_data_en<= post_vga_de_0;
            end
            2'd3: begin // 均衡化 (对应 move_down)
                i_y_8b   <= dst_he_data_out;
                i_cb_8b  <= img_cb_0;
                i_cr_8b  <= img_cr_0;
                i_h_sync <= post_vga_hs_0;
                i_v_sync <= post_vga_vs_0;
                i_data_en<= post_vga_de_0;                                          
            end
            default: begin
            i_y_8b   <=i_y_8b   ;
            i_cb_8b  <=i_cb_8b  ;
            i_cr_8b  <=i_cr_8b  ;
            i_h_sync <=i_h_sync ;
            i_v_sync <=i_v_sync ;
            i_data_en<=i_data_en;
            end
        endcase
    end
end

ycbcr_to_rgb u_ycbcr_to_rgb(
.clk              (clk_25m)   ,

.i_h_sync       (i_h_sync )   ,
.i_v_sync       (i_v_sync   )   ,
.i_data_en      (i_data_en )   ,
.i_y_8b          (i_y_8b)    ,
.i_cb_8b         (i_cb_8b)   ,
.i_cr_8b         (i_cr_8b)   ,
.o_h_sync      (o_h_sync )   ,
.o_v_sync      (o_v_sync )   ,
.o_data_en     (o_data_en)   ,
.o_r_8b     (post_img_red   )   ,
.o_g_8b     (post_img_green )   ,
.o_b_8b     (post_img_blue  )
);



//wire o_h_sync ; 
//wire o_v_sync ; 
//wire o_data_en; 


*/

//ire data_hs; 
//ire data_vs; 

wire data_re0q ;
//wire [23:0]data_rgb;
/*

rgb2ycbcr rgb2ycbcr(
    .pclk               (clk_25m           ),
    .sys_rst_n          (rst_n             ),

    .rgb888_r           (data_rgb[23:16]),//rd_data[15:11]锟角猴拷色锟侥革拷5位锟斤拷rd_data[13:11]锟角猴拷色锟侥碉拷3位
    .rgb888_g           (data_rgb[15:8 ]),//rd_data[10:5]锟斤拷锟斤拷色锟侥革拷6位锟斤拷rd_data[6:5]锟斤拷锟斤拷色锟侥碉拷2位
    .rgb888_b           (data_rgb[7 :0 ]),//rd_data[4:0]锟斤拷锟斤拷色锟侥革拷5位锟斤拷rd_data[2:0]锟斤拷锟斤拷色锟侥碉拷3位

    .pre_video_hsync    (data_hs)                  ,
    .pre_video_vsync    (data_vs)                  ,
    .pre_video_de       (data_en)                   ,     

    .post_video_hsync   (post_vga_hs)               ,
    .post_video_vsync   (post_vga_vs)               ,
    .post_video_de      (post_vga_de)               , 
    .post_i_x_pos       (post_i_x_pos)              ,
    .post_i_y_pos       (post_i_y_pos)              ,
    .img_y              (img_y )                    ,
    .img_cb             (img_cb)                    ,
    .img_cr             (img_cr)                    
    );
    */
    /*
wire po_histo_vld ;
wire [31:0]po_histo_data;
wire  [7:0]gresh_data;//大津算法输出阈值
     VIP_Histogram_Get u_VIP_Histogram_Get(

    		.clk 		    (clk_25m)  ,  //时钟信号
			.rst_n 		    (rst_n)  ,  //低电平复位信号
			.cam_href	    (post_vga_hs)  ,  //行同步信号
			.cam_vsync	    (post_vga_vs)  ,  //场同步信号
			.cam_valid	    (post_vga_de)  ,  //像素数据有效信号
			.cam_gray 	    (img_y)  ,  //灰度数据

			.po_histo_vld   (po_histo_vld )  ,  //输出数据有效信号
			.po_histo_data  (po_histo_data)   //输出直方图统计结果.

    );

     VIP_Cumulative_Histogram u_VIP_Cumulative_Histogram(
            .clk                 (clk_25m)  ,
            .rst_n               (rst_n)  ,
            .per_histogram_valid (po_histo_vld)  ,        //输入直方图有效信号
            .per_histogram_data  (po_histo_data)  ,          //输入直方图数据
            .gresh_data          (gresh_data)
    );
    /*
// =========================================================================
// 1. 将 75MHz 的 mode 信号同步到 25MHz 时钟域，防止跨时钟域亚稳态
// =========================================================================
reg [1:0] mode_25m_d0;
reg [1:0] mode_25m_d1;

always @(posedge clk_25m or negedge rst_n_25m) begin
    if(!rst_n_25m) begin
        mode_25m_d0 <= 2'b0;
        mode_25m_d1 <= 2'b0;
    end else begin
        mode_25m_d0 <= mode;       // mode 是你在顶层用 75MHz 处理的按键
        mode_25m_d1 <= mode_25m_d0;
    end
end

// =========================================================================
// 2. 自建局部坐标系 (与 img_y 完美对齐)
// =========================================================================
reg [10:0] local_x;
reg [10:0] local_y;
reg        post_vga_de_d0;
reg        post_vga_vs_d0;

always @(posedge clk_25m or negedge rst_n_25m) begin
    if (!rst_n_25m) begin
        local_x <= 11'd0;
        local_y <= 11'd0;
        post_vga_de_d0 <= 1'b0;
        post_vga_vs_d0 <= 1'b0;
    end else begin
        // 打拍延迟，用于检测边沿
        post_vga_de_d0 <= post_vga_de;
        post_vga_vs_d0 <= post_vga_vs;

        // 检测场同步跳变 (无论拉高还是拉低，都意味着新的一帧开始了)
        if (post_vga_vs_d0 != post_vga_vs) begin
            local_x <= 11'd0;
            local_y <= 11'd0;
        end
        else begin
            // 当数据有效期间，X 坐标累加
            if (post_vga_de) begin
                local_x <= local_x + 1'b1;
            end
            // 当一行数据结束时 (DE 下降沿)，Y 坐标加1，X 清零
            else if (post_vga_de_d0 == 1'b1 && post_vga_de == 1'b0) begin
                local_x <= 11'd0;
                local_y <= local_y + 1'b1;
            end
        end
    end
end

// =========================================================================
// 3. 花纹生成逻辑 (使用我们自建的 local_x 和 local_y)
// =========================================================================
reg  [7:0] pattern_y;

always @(*) begin
    case(mode_25m_d1) 
        2'd1: begin // 1. 棋盘格花纹
            if (local_x[5] ^ local_y[5]) 
                pattern_y = 8'd200; // 亮块
            else 
                pattern_y = 8'd40;  // 暗块
        end
        
        2'd2: begin // 2. 水平渐变花纹
            pattern_y = local_x[7:0]; 
        end
        
        2'd3: begin // 3. 斜向条纹花纹
            if (local_x[5] + local_y[5]) 
                pattern_y = 8'd180;
            else 
                pattern_y = 8'd60;
        end
        
        default: pattern_y = 8'h00; // 默认黑色背景
    endcase
end

// =========================================================================
// 4. 背景替换核心逻辑
// =========================================================================
wire [7:0] final_y_to_display;

// 利用 OTSU 阈值进行替换判定
assign final_y_to_display = (img_y <= gresh_data) ? img_y : pattern_y;








wire [7:0] img_y_otsu;
assign img_y_otsu = (img_y >= gresh_data) ? 8'h00 : img_y;
   ycbcr_to_rgb u_ycbcr_to_rgb(
        .clk              (clk_25m)   ,

        .i_h_sync       (post_vga_hs)   ,
        .i_v_sync       (post_vga_vs  )   ,
        .i_data_en      (post_vga_de)   ,
        .i_y_8b          (final_y_to_display   )    ,
        .i_cb_8b         (img_cb )   ,
        .i_cr_8b         (img_cr  )   ,
        .o_h_sync      (o_h_sync )   ,
        .o_v_sync      (o_v_sync )   ,
        .o_data_en     (o_data_en)   ,
        .o_r_8b     (post_img_red   )   ,
        .o_g_8b     (post_img_green )   ,
        .o_b_8b     (post_img_blue  )
);
*/
/*
wire data_hs; 
wire data_vs; 

wire data_re0q ;
wire [23:0]data_rgb;
rgb2ycbcr rgb2ycbcr(
    .pclk               (clk_25m           ),
    .sys_rst_n          (rst_n             ),

    .rgb888_r           (data_rgb[23:16]),//rd_data[15:11]锟角猴拷色锟侥革拷5位锟斤拷rd_data[13:11]锟角猴拷色锟侥碉拷3位
    .rgb888_g           (data_rgb[15:8 ]),//rd_data[10:5]锟斤拷锟斤拷色锟侥革拷6位锟斤拷rd_data[6:5]锟斤拷锟斤拷色锟侥碉拷2位
    .rgb888_b           (data_rgb[7 :0 ]),//rd_data[4:0]锟斤拷锟斤拷色锟侥革拷5位锟斤拷rd_data[2:0]锟斤拷锟斤拷色锟侥碉拷3位

    .pre_video_hsync    (data_hs)                  ,
    .pre_video_vsync    (data_vs)                  ,
    .pre_video_de       (data_en)                   ,     

    .post_video_hsync   (post_vga_hs)               ,
    .post_video_vsync   (post_vga_vs)               ,
    .post_video_de      (post_vga_de)               , 
    .post_i_x_pos       (post_i_x_pos)              ,
    .post_i_y_pos       (post_i_y_pos)              ,
    .img_y              (img_y )                    ,
    .img_cb             (img_cb)                    ,
    .img_cr             (img_cr)                    
    );
wire [7:0]sharpen_red;
wire [7:0]sharpen_green;
wire [7:0]sharpen_blue;
wire [7:0]img_y_out;
wire sharpen_hsync;
wire sharpen_vsync;
wire sharpen_valid;
laplacian u_laplacian_0(
.clk    (clk_25m),
.rst_n  (rst_n && sys_init_done),
.i_pixel(img_y),
.i_vsync(post_vga_vs),
.i_hsync(post_vga_hs),
.i_valid(post_vga_de),

.o_pixel(img_y_out),
.o_hsync(sharpen_hsync),
.o_vsync(sharpen_vsync),
.o_valid(sharpen_valid)
);



// 延迟 4 拍
reg [7:0] cb_d0, cb_d1, cb_d2, cb_d3;
reg [7:0] cr_d0, cr_d1, cr_d2, cr_d3;

always @(posedge clk_25m or negedge rst_n) begin
    if(!rst_n) begin
        cb_d0 <= 8'h80; cb_d1 <= 8'h80; cb_d2 <= 8'h80; cb_d3 <= 8'h80;
        cr_d0 <= 8'h80; cr_d1 <= 8'h80; cr_d2 <= 8'h80; cr_d3 <= 8'h80;
    end
    else begin
        cb_d0 <= img_cb; // 初始的 Cb
        cb_d1 <= cb_d0;   // 延迟 1 拍
        cb_d2 <= cb_d1;   // 延迟 2 拍
        cb_d3 <= cb_d2;   // 延迟 3 拍

        cr_d0 <= img_cr; // 初始的 Cr
        cr_d1 <= cr_d0;   // 延迟 1 拍
        cr_d2 <= cr_d1;   // 延迟 2 拍
        cr_d3 <= cr_d2;   // 延迟 3 拍
    end
end


ycbcr_to_rgb u_ycbcr_to_rgb(
.clk              (clk_25m)   ,

.i_h_sync       (sharpen_hsync )   ,
.i_v_sync       (sharpen_vsync   )   ,
.i_data_en      (sharpen_valid )   ,
.i_y_8b          (img_y_out)    ,
.i_cb_8b         (cb_d3)   ,
.i_cr_8b         (cr_d3)   ,
.o_h_sync      (o_h_sync )   ,
.o_v_sync      (o_v_sync )   ,
.o_data_en     (o_data_en)   ,
.o_r_8b     (post_img_red   )   ,
.o_g_8b     (post_img_green )   ,
.o_b_8b     (post_img_blue  )
);
*/







wire [1:0] vga_mode; // 接回原本的 mode 信号给 vga_top 用

bilinear_interpolation_toal u_bilinear_interpolation_toal (
    .clk_25m       (clk_25m),
    .clk_75m       (clk_75m),
    .rst_n_25m     (rst_n_25m),
    .rst_n_75m     (rst_n_75m),
    .rst_n         (rst_n),
    .data_vs       (o_v_sync),
    .data_hs       (o_h_sync ),
    .data_rgb      ({post_img_red,post_img_green ,post_img_blue}),
    .rd_en         (rd_en),
    .O_vga_vs      (O_vga_vs),
    .mode_1        (mode_1),
    
    .fifo_in_req_0 (fifo_in_req_0),
    .start_disp    (start_disp),
    .data_out      (data_out),
    .hreal         (hreal),
    .vreal         (vreal),
    .mode_out      (vga_mode)
);

    uart_top uart_top(
        .sys_clk   (clk_50m)        , //外部 50MHz 时钟
        .sys_rst_n (rst_n )          , //系外部复位信号，低有效
        .bilinear_gray (), //计费使能信号
        //UART 端口
        .uart_rxd (I_uart_rxd)     , //UART 接收端口
        .uart_txd (O_uart_txd)    , //UART 发送端口	
        .uart_rx_done (uart_rx_done )
 );
    vga_top vga_top(
        .mode           (vga_mode),
        .vga_clk        (clk_75m    ),     //VGA驱动时钟    
        .sys_rst_n      (rst_n_0 ),     //复位信号  	
        .sys_init_done  (start_disp     ),
        //.data_in  ({post_img_red[7:3],post_img_green[7:2],post_img_blue[7:3]}) ,
        .data_in        ({data_out[23:19],data_out[15:10],data_out[7:3]}),      
        //.data_in        ({bilinear_gray_0[7:3], bilinear_gray_1[7:2] ,bilinear_gray_2[7:3]}),
        .data_image     (data_display   ),
        .vip_choose     (vip_choose     ),
        .key_frame      (key_frame      ),
    //vga接口  
        
        .C_DST_IMG_WIDTH (hreal ),
        .C_DST_IMG_HEIGHT(vreal),
        .vga_hs         (O_vga_hs       ),   //VGA 行同步信号
        .vga_vs         (O_vga_vs       ),   //VGA 场同步信号
        .out_vsync      (out_vsync      ),   //VGA场信号 
        .data_req       (rd_en        ),     //请求数据输入	
        .ram_rden       (ram_rden       ),
        .rd_addr        (rd_addr        ),
		.h_cnt          (h_cnt          ),
		.v_cnt          (v_cnt          ),
		.vga_de         (vga_de         ),
		.pixel_data     (pixel_data     ),
        .x_min          (x_min),
        .x_max          (x_max),
        .y_min          (y_min),
        .y_max          (y_max ), 
        .out_a          (out_a ), 
        //.image_datain   (rd_data),
        //.image_datain   ({post_img_red[7:3],post_img_green[7:2],post_img_blue[7:3]}),
		.image_datain   ({data_out[23:19],data_out[15:10],data_out[7:3]}),//bilinear_gray[7:3], bilinear_gray[7:2] ,bilinear_gray[7:3]}),      //VGA锟斤拷示锟斤拷锟斤拷{equal_algo_r[7:3],equal_algo_g[7:2],equal_algo_b[7:3]}  
        //.image_datain   ({img_y[7:3],img_y[7:2],img_y[7:3]}),
		.pixel_xpos     (pixel_xpos     ),
		.pixel_ypos     (pixel_ypos     ),
        .vga_rgb        (vga_rgb      )    //VGA RGB颜色数据
    );
assign O_vga_data = vga_rgb; 
assign ycb_vga_hs = O_vga_hs;
assign ycb_vga_vs = O_vga_vs ;
endmodule
