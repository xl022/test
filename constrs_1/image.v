`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-11-2026 20:39:05
// Design Name:
// Module Name: image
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


module image(                  
    input           vga_clk,        //VGA驱动时钟    
    input           rst_n,      //复位信号  
	input   [15:0]  data_in,        //数据输入
	input   [3:0]   vip_choose,
	input           vga_hs,         //VGA 行同步信号
    input           vga_vs,         //VGA 场同步信号
	input [10:0]    h_cnt,
	input [10:0]    v_cnt,
	input           vga_de,
	input [10:0]    pixel_xpos,
	input [10:0]    pixel_ypos,
	output [15:0]   image_data
);

 //-----------------第一部分-----------------
    //RGB转YCbCr
    wire                  ycbcr_vsync;
    wire                  ycbcr_hsync;
    wire                  ycbcr_de   ;
    wire   [ 7:0]         img_y      ;
    wire   [ 7:0]         img_cb     ;
    wire   [ 7:0]         img_cr     ;
    wire   [ 7:0]         img_y1      ;
    wire   [ 7:0]         img_cb1     ;
    wire   [ 7:0]         img_cr1     ;
    wire   [ 7:0]         img_y2      ;
    wire   [ 7:0]         img_cb2     ;
    wire   [ 7:0]         img_cr2     ;
    wire                  ycbcr_vsync1;
    wire                  ycbcr_hsync1;
    wire                  ycbcr_de1   ;
    //Sobel边缘检测
    wire                  sobel_vsync;
    wire                  sobel_hsync;
    wire                  sobel_de   ;
    wire                  sobel_bit  ;
    //二值化
    wire                  binarization_vsync;
    wire                  binarization_hsync;
    wire                  binarization_de   ;
    wire                  binarization_bit  ;
    //二值化
    wire                  binarization_vsync2;
    wire                  binarization_hsync2;
    wire                  binarization_de2   ;
    wire                  binarization_bit2  ;
    //二值化
    wire                  binarization_vsync3;
    wire                  binarization_hsync3;
    wire                  binarization_de3   ;
    wire                  binarization_bit3  ;
    //二值化
    wire                  binarization_vsync4;
    wire                  binarization_hsync4;
    wire                  binarization_de4   ;
    wire                  binarization_bit4  ;
    //二值化
    wire                  binarization_vsync5;
    wire                  binarization_hsync5;
    wire                  binarization_de5   ;
    wire                  binarization_bit5  ;
    //二值化
    wire                  binarization_vsync6;
    wire                  binarization_hsync6;
    wire                  binarization_de6   ;
    wire                  binarization_bit6  ;
    //二值化
    wire                  binarization_vsync7;
    wire                  binarization_hsync7;
    wire                  binarization_de7   ;
    wire                  binarization_bit7  ;
    //腐蚀
    wire                  erosion_vsync;
    wire                  erosion_hsync;
    wire                  erosion_de   ;
    wire                  erosion_bit  ;
    //膨胀
    wire                  dilation_vsync;
    wire                  dilation_hsync;
    wire                  dilation_de   ;
    wire                  dilation_bit  ;
    //膨胀2
    wire                  dilation_vsync2;
    wire                  dilation_hsync2;
    wire                  dilation_de2   ;
    wire                  dilation_bit2  ;
    //中值滤波1
    wire                  median1_vsync;
    wire                  median1_hsync;
    wire                  median1_de   ;
    wire                  median1_bit  ;

    //中值滤波2
    wire                  median2_vsync;
    wire                  median2_hsync;
    wire                  median2_de   ;
    wire                  median2_bit  ;
    //中值滤波3
    wire                  median3_vsync;
    wire                  median3_hsync;
    wire                  median3_de   ;
    wire                  median3_bit  ;
    //中值滤波4
    wire                  median4_vsync;
    wire                  median4_hsync;
    wire                  median4_de   ;
    wire                  median4_bit  ;
    //中值滤波5
    wire                  median5_vsync;
    wire                  median5_hsync;
    wire                  median5_de   ;
    wire                  median5_bit  ;
    //中值滤波6
    wire                  median6_vsync;
    wire                  median6_hsync;
    wire                  median6_de   ;
    wire                  median6_bit  ;
    //中值滤波7
    wire                  median7_vsync;
    wire                  median7_hsync;
    wire                  median7_de   ;
    wire                  median7_bit  ;
    //中值滤波8
    wire                  median8_vsync;
    wire                  median8_hsync;
    wire                  median8_de   ;
    wire                  median8_bit  ;
    //腐蚀2
    wire                  erosion_vsync2;
    wire                  erosion_hsync2;
    wire                  erosion_de2   ;
    wire                  erosion_bit2  ;
    //腐蚀3
    wire                  erosion_vsync3;
    wire                  erosion_hsync3;
    wire                  erosion_de3   ;
    wire                  erosion_bit3  ;
    //膨胀3
    wire                  dilation_vsync3;
    wire                  dilation_hsync3;
    wire                  dilation_de3   ;
    wire                  dilation_bit3  ;
    //腐蚀4
    wire                  erosion_vsync4;
    wire                  erosion_hsync4;
    wire                  erosion_de4   ;
    wire                  erosion_bit4  ;
    //腐蚀5
    wire                  erosion_vsync5;
    wire                  erosion_hsync5;
    wire                  erosion_de5   ;
    wire                  erosion_bit5  ;
    //腐蚀6
    wire                  erosion_vsync6;
    wire                  erosion_hsync6;
    wire                  erosion_de6   ;
    wire                  erosion_bit6  ;
    //腐蚀7
    wire                  erosion_vsync7;
    wire                  erosion_hsync7;
    wire                  erosion_de7   ;
    wire                  erosion_bit7  ;
    //膨胀4
    wire                  dilation_vsync4;
    wire                  dilation_hsync4;
    wire                  dilation_de4   ;
    wire                  dilation_bit4  ;
    //膨胀5
    wire                  dilation_vsync5;
    wire                  dilation_hsync5;
    wire                  dilation_de5   ;
    wire                  dilation_bit5  ;
    //膨胀6
    wire                  dilation_vsync6;
    wire                  dilation_hsync6;
    wire                  dilation_de6   ;
    wire                  dilation_bit6  ;
    //膨胀7
    wire                  dilation_vsync7;
    wire                  dilation_hsync7;
    wire                  dilation_de7   ;
    wire                  dilation_bit7  ;
    //腐蚀8
    wire                  erosion_vsync8;
    wire                  erosion_hsync8;
    wire                  erosion_de8   ;
    wire                  erosion_bit8  ;
    //腐蚀9
    wire                  erosion_vsync9;
    wire                  erosion_hsync9;
    wire                  erosion_de9   ;
    wire                  erosion_bit9  ;
    //膨胀8
    wire                  dilation_vsync8;
    wire                  dilation_hsync8;
    wire                  dilation_de8   ;
    wire                  dilation_bit8  ;
    //膨胀9
    wire                  dilation_vsync9;
    wire                  dilation_hsync9;
    wire                  dilation_de9   ;
    wire                  dilation_bit9  ;
    //膨胀10
    wire                  dilation_vsync10;
    wire                  dilation_hsync10;
    wire                  dilation_de10   ;
    wire                  dilation_bit10  ;
    //膨胀11
    wire                  dilation_vsync11;
    wire                  dilation_hsync11;
    wire                  dilation_de11   ;
    wire                  dilation_bit11  ;
    //腐蚀10
    wire                  erosion_vsync10;
    wire                  erosion_hsync10;
    wire                  erosion_de10   ;
    wire                  erosion_bit10  ;
    //腐蚀11
    wire                  erosion_vsync11;
    wire                  erosion_hsync11;
    wire                  erosion_de11   ;
    wire                  erosion_bit11  ;
    wire                  en_line;
    wire                  en_zi;
    wire                  en_zi1;
    wire                  en_line1;
    wire                  en_zi2;
    wire                  en_line2;
    wire                  en_zi3;
    wire                  en_line3;
    wire    [15:0]        video_rgb;
    wire    [15:0]        video_rgb1;
    wire    [15:0]        video_rgb2;
    wire    [15:0]        video_rgb3;
 //RGB转YCbCr模块
    rgb2yuv u1_rgb2yuv(
        //module clock
        .clk             (vga_clk    ),            // 时钟信号
        .rst_n           (rst_n ),            // 复位信号（低有效）
        //图像处理前的数据接口
        .pre_frame_vsync (vga_vs),    // vsync信号
        .pre_frame_hsync (vga_hs),    // href信号
        .pre_frame_de    (vga_de   ),    // data enable信号
        .img_red         ({data_in[15:11],3'b000} ),
        .img_green       ({data_in[10:5 ],2'b00} ),
        .img_blue        ({data_in[ 4:0 ],3'b000} ),
        //图像处理后的数据接口
        .post_frame_vsync(ycbcr_vsync),   // vsync信号
        .post_frame_hsync(ycbcr_hsync),   // href信号
        .post_frame_de   (ycbcr_de   ),   // data enable信号
        .img_y           (img_y ),
        .img_cb          (img_cb),
        .img_cr          (img_cr),
        .rgb_data(rgbdata_1)
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u41_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (rst_n  ),               //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (ycbcr_vsync   ),    //Prepared Image data vsync valid signal
        .per_frame_href    (ycbcr_hsync   ),    //Prepared Image data href vaild  signal
        .per_frame_clken   (ycbcr_de      ),    //Prepared Image data output/capture enable clock
        .per_img_Y         (img_y), //Prepared Image brightness input
        .pre_rgbdata(rgbdata_1),
        .post_rgbdata(post_rgbdata1),
        //Image data has been processd
        .post_frame_vsync  (median4_vsync), //Processed Image data vsync valid signal
        .post_frame_href   (median4_hsync), //Processed Image data href vaild  signal
        .post_frame_clken  (median4_de   ), //Processed Image data output/capture enable clock
        .post_img_Y        (img_y1  )   //Processed Image brightness input
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u42_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (rst_n  ),               //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (ycbcr_vsync   ),    //Prepared Image data vsync valid signal
        .per_frame_href    (ycbcr_hsync   ),    //Prepared Image data href vaild  signal
        .per_frame_clken   (ycbcr_de      ),    //Prepared Image data output/capture enable clock
        .per_img_Y         (img_cb),    //Prepared Image brightness input
        
        //Image data has been processd
        .post_frame_vsync  (),  //Processed Image data vsync valid signal
        .post_frame_href   (),  //Processed Image data href vaild  signal
        .post_frame_clken  (   ),   //Processed Image data output/capture enable clock
        .post_img_Y        (img_cb1  )  //Processed Image brightness input
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u43_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (rst_n ),                //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (ycbcr_vsync   ),    //Prepared Image data vsync valid signal
        .per_frame_href    (ycbcr_hsync   ),    //Prepared Image data href vaild  signal
        .per_frame_clken   (ycbcr_de      ),    //Prepared Image data output/capture enable clock
        .per_img_Y         (img_cr),    //Prepared Image brightness input
        
        //Image data has been processd
        .post_frame_vsync  (),  //Processed Image data vsync valid signal
        .post_frame_href   (),  //Processed Image data href vaild  signal
        .post_frame_clken  (   ),   //Processed Image data output/capture enable clock
        .post_img_Y        (img_cr1  )  //Processed Image brightness input
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u44_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (rst_n  ),               //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (median4_vsync   ),  //Prepared Image data vsync valid signal
        .per_frame_href    (median4_hsync   ),  //Prepared Image data href vaild  signal
        .per_frame_clken   (median4_de      ),  //Prepared Image data output/capture enable clock
        .per_img_Y         (img_y1),    //Prepared Image brightness input
        //Image data has been processd
        .post_frame_vsync  (median5_vsync), //Processed Image data vsync valid signal
        .post_frame_href   (median5_hsync), //Processed Image data href vaild  signal
        .post_frame_clken  (median5_de   ), //Processed Image data output/capture enable clock
        .post_img_Y        (img_y2  )   //Processed Image brightness input
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u45_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (rst_n  ),               //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (median4_vsync   ),  //Prepared Image data vsync valid signal
        .per_frame_href    (median4_hsync   ),  //Prepared Image data href vaild  signal
        .per_frame_clken   (median4_de      ),  //Prepared Image data output/capture enable clock
        .per_img_Y         (img_cb1),   //Prepared Image brightness input
        
        //Image data has been processd
        .post_frame_vsync  (),  //Processed Image data vsync valid signal
        .post_frame_href   (),  //Processed Image data href vaild  signal
        .post_frame_clken  (   ),   //Processed Image data output/capture enable clock
        .post_img_Y        (img_cb2  )  //Processed Image brightness input
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u46_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (rst_n ),                //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (median4_vsync   ),  //Prepared Image data vsync valid signal
        .per_frame_href    (median4_hsync   ),  //Prepared Image data href vaild  signal
        .per_frame_clken   (median4_de      ),  //Prepared Image data output/capture enable clock
        .per_img_Y         (img_cr1),   //Prepared Image brightness input
        
        //Image data has been processd
        .post_frame_vsync  (),  //Processed Image data vsync valid signal
        .post_frame_href   (),  //Processed Image data href vaild  signal
        .post_frame_clken  (   ),   //Processed Image data output/capture enable clock
        .post_img_Y        (img_cr2  )  //Processed Image brightness input
    );

    //二值化
    binarization u1_binarization(//人脸
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   ( ~vip_choose[1]),   // 复位信号（低有效）

        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync),    
        .post_frame_href   (binarization_hsync),    
        .post_frame_clken  (binarization_de   ),    
        .post_img_Bit      (binarization_bit  )     

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

    binarization2 u2_binarization(//口罩
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[1]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync2),   
        .post_frame_href   (binarization_hsync2),   
        .post_frame_clken  (binarization_de2   ),   
        .post_img_Bit      (binarization_bit2  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

    binarization111 u3_binarization(//黄色
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[0]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync3),   
        .post_frame_href   (binarization_hsync3),   
        .post_frame_clken  (binarization_de3   ),   
        .post_img_Bit      (binarization_bit3  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

    binarization12 u4_binarization(//橙色
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[0]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync4),   
        .post_frame_href   (binarization_hsync4),   
        .post_frame_clken  (binarization_de4   ),   
        .post_img_Bit      (binarization_bit4  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

    binarization13 u5_binarization(//红色
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[0]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync5),   
        .post_frame_href   (binarization_hsync5),   
        .post_frame_clken  (binarization_de5   ),   
        .post_img_Bit      (binarization_bit5  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );
	
	 binarization14 u6_binarization(//绿色
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[0]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync6),   
        .post_frame_href   (binarization_hsync6),   
        .post_frame_clken  (binarization_de6   ),   
        .post_img_Bit      (binarization_bit6  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

    binarization1111 u7_binarization(//手势 
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[2]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync7),   
        .post_frame_href   (binarization_hsync7),   
        .post_frame_clken  (binarization_de7   ),   
        .post_img_Bit      (binarization_bit7  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

    binarization11115 u8_binarization(//手势 
        .clk     (vga_clk    ),   // 时钟信号
        .rst_n   (~vip_choose[3]  ),   // 复位信号（低有效）
        .per_frame_vsync   (median5_vsync),
        .per_frame_href    (median5_hsync), 
        .per_frame_clken   (median5_de  ),
        .per_img_Y         (img_y2     ),       
        .per_img_cb        (img_cb2     ),
        .per_img_cr        (img_cr2     ),
        .post_frame_vsync  (binarization_vsync8),   
        .post_frame_href   (binarization_hsync8),   
        .post_frame_clken  (binarization_de8   ),   
        .post_img_Bit      (binarization_bit8  )        

        //.Binary_Threshold  (8'd150)//这个阈值的设置非常重要
    );

/////////////////////////////////////////////////////////////////////////////////////////////////////边缘检测

    //腐蚀
    erosion  u181_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[3] ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync8), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync8), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de8   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit8  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync10),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync10),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de10   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit10  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //膨胀
    VIP_Bit_Dilation_Detector  u181_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[3] ),              //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync10   ),    //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync10   ),    //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de10     ), //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit10     ),    //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync10),   //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync10),   //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de10   ),   //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit10  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );


    //腐蚀
    erosion  u291_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[3] ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (dilation_vsync10), //Prepared Image data vsync valid signal
        .pre_frame_href    (dilation_hsync10), //Prepared Image data href vaild  signal
        .pre_frame_clken   (dilation_de10   ), //Prepared Image data output/capture enable clock
        .pre_bit       (dilation_bit10  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync11),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync11),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de11   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit11  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //膨胀
    VIP_Bit_Dilation_Detector  u291_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[3] ),              //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync11   ),    //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync11   ),    //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de11     ), //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit11     ),    //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync11),   //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync11),   //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de11   ),   //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit11  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    Sobel_Edge_Detector #(
        .SOBEL_THRESHOLD   (13'd6400) //Sobel 阈值
    ) u1_Sobel_Edge_Detector (
        //global clock
        .clk               (vga_clk    ),              //cmos video pixel clock
        .rst_n             (~vip_choose[3]  ),                //global reset
        //Image data prepred to be processd
        .per_frame_vsync  (dilation_vsync11   ),    //Prepared Image data vsync valid signal
        .per_frame_href   (dilation_hsync11   ),    //Prepared Image data href vaild  signal
        .per_frame_clken  (dilation_de11      ),    //Prepared Image data output/capture enable clock
        .per_img_y        ({8{dilation_bit11}}),    //Prepared Image brightness input  
        //Image data has been processd
        .post_frame_vsync (sobel_vsync),    //Processed Image data vsync valid signal
        .post_frame_href  (sobel_hsync),    //Processed Image data href vaild  signal
        .post_frame_clken (sobel_de   ),    //Processed Image data output/capture enable clock
        .post_img_bit     (sobel_bit  )     //Processed Image Bit flag outout(1: Value, 0 inValid)
    );
//////////////////////////////////////////////////////////////////////////////////////////////////////边缘检测over

/////////////////////////////////////////////////////////////////////////////////////////////////////人脸中口罩
    //腐蚀3,口罩
    erosion  u3_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[1]  ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync2), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync2), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de2   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit2  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync3),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync3),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de3   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit3  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //膨胀3,口罩
    VIP_Bit_Dilation_Detector  u3_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[1]  ),             //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync3   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync3   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de3     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit3     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync3),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync3),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de3   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit3  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );
///////////////////////////////////////////////////////////////////////////////////////////////////////////////口罩over


///////////////////////////////////////////////////////////////////////////////////////////////////////////////水果
///////////////////////////////////////////////////////////////////////////////////////////////////////////////腐蚀
    erosion  u311_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[0]   ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync3), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync3), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de3   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit3  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync4),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync4),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de4   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit4  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    erosion  u312_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[0]  ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync4), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync4), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de4   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit4  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync5),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync5),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de5   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit5  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    erosion  u313_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[0]   ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync5), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync5), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de5   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit5  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync6),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync6),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de6   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit6  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    erosion  u314_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[0]   ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync6), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync6), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de6   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit6  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync7),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync7),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de7   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit7  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

//////////////////////////////////////////////////////////////////////////////////////////////////////////////膨胀
VIP_Bit_Dilation_Detector  u311_VIP_Bit_Dilation_Detector(
        //global clock                                                                    
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[0]  ),             //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync4   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync4   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de4     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit4     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync4),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync4),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de4   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit4  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    VIP_Bit_Dilation_Detector  u312_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[0]  ),             //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync5   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync5   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de5     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit5     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync5),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync5),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de5   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit5  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    VIP_Bit_Dilation_Detector  u313_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[0]   ),                //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync6   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync6   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de6     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit6     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync6),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync6),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de6   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit6  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    VIP_Bit_Dilation_Detector  u314_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[0]   ),                //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync7   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync7   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de7     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit7     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync7),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync7),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de7   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit7  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

/////////////////////////////////////////////////////////////////////////////////////////////////////////////水果over


///////////////////////////////////////////////////////////////////////////////////////////////////////////////////手势
    //腐蚀
    erosion  u18_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[2] ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync7), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync7), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de7   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit7  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync8),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync8),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de8   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit8  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //膨胀
    VIP_Bit_Dilation_Detector  u18_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[2] ),              //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync8   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync8   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de8     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit8     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync8),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync8),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de8   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit8  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );


    //腐蚀
    erosion  u29_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[2] ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (dilation_vsync8), //Prepared Image data vsync valid signal
        .pre_frame_href    (dilation_hsync8), //Prepared Image data href vaild  signal
        .pre_frame_clken   (dilation_de8   ), //Prepared Image data output/capture enable clock
        .pre_bit       (dilation_bit8  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync9),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync9),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de9   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit9  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //膨胀
    VIP_Bit_Dilation_Detector  u29_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[2] ),              //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync9   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync9   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de9     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit9     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync9),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync9),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de9   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit9  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

//
    /*
     //Sobel边缘检测
    Sobel_Edge_Detector #(
        .SOBEL_THRESHOLD   (13'd6400) //Sobel 阈值
    ) u1_Sobel_Edge_Detector (
        //global clock
        .clk               (vga_clk    ),              //cmos video pixel clock
        .rst_n             (~vip_choose[2]  ),                //global reset
        //Image data prepred to be processd
        .per_frame_vsync  (vga_vs   ),    //Prepared Image data vsync valid signal
        .per_frame_href   (vga_hs   ),    //Prepared Image data href vaild  signal
        .per_frame_clken  (vga_de      ),    //Prepared Image data output/capture enable clock
        .per_img_y        ({8{dilation_bit9}}),    //Prepared Image brightness input  
        //Image data has been processd
        .post_frame_vsync (sobel_vsync),    //Processed Image data vsync valid signal
        .post_frame_href  (sobel_hsync),    //Processed Image data href vaild  signal
        .post_frame_clken (sobel_de   ),    //Processed Image data output/capture enable clock
        .post_img_bit     (sobel_bit  )     //Processed Image Bit flag outout(1: Value, 0 inValid)
    );
    */

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////手势over

///////////////////////////////////////////////////////////////////////////////////////////////////////////////////人脸
    //腐蚀
    erosion  u1_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[1] ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (binarization_vsync), //Prepared Image data vsync valid signal
        .pre_frame_href    (binarization_hsync), //Prepared Image data href vaild  signal
        .pre_frame_clken   (binarization_de   ), //Prepared Image data output/capture enable clock
        .pre_bit       (binarization_bit  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
            .pre_rgbdata(post_rgbdata2),
        .post_rgbdata(post_rgbdata3),
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u5_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (~vip_choose[1]  ),             //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (erosion_vsync   ),  //Prepared Image data vsync valid signal
        .per_frame_href    (erosion_hsync   ),  //Prepared Image data href vaild  signal
        .per_frame_clken   (erosion_de      ),  //Prepared Image data output/capture enable clock
        .per_img_Y         ({8{erosion_bit}}),  //Prepared Image brightness input
            .pre_rgbdata(post_rgbdata3),
        .post_rgbdata(post_rgbdata4),
        //Image data has been processd
        .post_frame_vsync  (median2_vsync), //Processed Image data vsync valid signal
        .post_frame_href   (median2_hsync), //Processed Image data href vaild  signal
        .post_frame_clken  (median2_de   ), //Processed Image data output/capture enable clock
        .post_img_Y        (median2_bit  )  //Processed Image brightness input
    );

    //膨胀
    VIP_Bit_Dilation_Detector  u1_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[1] ),              //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (median2_vsync   ),  //Prepared Image data vsync valid signal
        .pre_frame_href    (median2_hsync   ),  //Prepared Image data href vaild  signal
        .pre_frame_clken   (median2_de     ),   //Prepared Image data output/capture enable clock
        .pre_bit       (median2_bit     ),  //Prepared Image Bit flag outout(1: Value, 0:inValid)
            .pre_rgbdata(post_rgbdata4),
        .post_rgbdata(post_rgbdata5),
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync), //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync), //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de   ), //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //中值滤波去除噪点
    VIP_Gray_Median_Filter # (
        .IMG_HDISP(10'd640),    //640*480
        .IMG_VDISP(10'd480)
    )u3_Gray_Median_Filter(
        //global clock
        .clk   (vga_clk    ),               //100MHz
        .rst_n (~vip_choose[1] ),              //global reset

        //Image data prepred to be processd
        .per_frame_vsync   (dilation_vsync   ), //Prepared Image data vsync valid signal
        .per_frame_href    (dilation_hsync   ), //Prepared Image data href vaild  signal
        .per_frame_clken   (dilation_de      ), //Prepared Image data output/capture enable clock
        .per_img_Y         ({8{dilation_bit}}), //Prepared Image brightness input
            .pre_rgbdata(post_rgbdata5),
        .post_rgbdata(post_rgbdata6),
        //Image data has been processd
        .post_frame_vsync  (median3_vsync), //Processed Image data vsync valid signal
        .post_frame_href   (median3_hsync), //Processed Image data href vaild  signal
        .post_frame_clken  (median3_de   ), //Processed Image data output/capture enable clock
        .post_img_Y        (median3_bit  )  //Processed Image brightness input
    );

    //腐蚀
    erosion  u2_VIP_Bit_Erosion_Detector(
        //Global Clock
        .clk     (vga_clk    ),   //cmos video pixel clock
        .rst_n   (~vip_choose[1]  ),   //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (median3_vsync), //Prepared Image data vsync valid signal
        .pre_frame_href    (median3_hsync), //Prepared Image data href vaild  signal
        .pre_frame_clken   (median3_de   ), //Prepared Image data output/capture enable clock
        .pre_bit       (median3_bit  ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
            .pre_rgbdata(post_rgbdata6),
        .post_rgbdata(post_rgbdata7),
        //Image data has been processd
        .pos_frame_vsync  (erosion_vsync2),    //Processed Image data vsync valid signal
        .pos_frame_href   (erosion_hsync2),    //Processed Image data href vaild  signal
        .pos_frame_clken  (erosion_de2   ),    //Processed Image data output/capture enable clock
        .pos_bit      (erosion_bit2  )     //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

    //膨胀
    VIP_Bit_Dilation_Detector  u2_VIP_Bit_Dilation_Detector(
        //global clock
        .clk   (vga_clk    ),               //cmos video pixel clock
        .rst_n (~vip_choose[1] ),              //global reset

        //Image data prepred to be processd
        .pre_frame_vsync   (erosion_vsync2   ), //Prepared Image data vsync valid signal
        .pre_frame_href    (erosion_hsync2   ), //Prepared Image data href vaild  signal
        .pre_frame_clken   (erosion_de2     ),  //Prepared Image data output/capture enable clock
        .pre_bit       (erosion_bit2     ), //Prepared Image Bit flag outout(1: Value, 0:inValid)
            .pre_rgbdata(post_rgbdata7),
        .post_rgbdata(post_rgbdata8),
        //Image data has been processd
        .pos_frame_vsync  (dilation_vsync2),    //Processed Image data vsync valid signal
        .pos_frame_href   (dilation_hsync2),    //Processed Image data href vaild  signal
        .pos_frame_clken  (dilation_de2   ),    //Processed Image data output/capture enable clock
        .pos_bit       (dilation_bit2  )   //Processed Image Bit flag outout(1: Value, 0:inValid)
    );

//////////////////////////////////////////////////////////////////////////////////////////////////////////////////人脸over
    catch catch (//人脸
        .video_clk(vga_clk), 
        .rst_n(~vip_choose[1]), 
        .active_x1(pixel_xpos), 
        .active_y1(pixel_ypos), 
        .cnt_h(h_cnt),
        .cnt_v(v_cnt),
        .sobel_bit(dilation_bit2),//median3_bit
        .en_zi(en_zi),//生成检测框线（en_line）
        .en_line(en_line),
        .ycbcr_cb(img_cb2), 
        .ycbcr_cr(img_cr2),
        .ycbcr_y(img_y2),
        .dilation_bit3(dilation_bit3)
        //.en_zi1(en_zi1),//生成检测框线（en_line）
        //.en_line1(en_line1)
    //  .flga_en(flga_en)
    );
        
////////////////////////////////////////////////////////////////////////////////////////////////////////////////

    catch1 catch11 (//水果
        .video_clk(vga_clk), 
        .rst_n(~vip_choose[0] ), 
        .active_x1(pixel_xpos), 
        .active_y1(pixel_ypos), 
        .ycbcr_cb(img_cb1), 
        .ycbcr_cr(img_cr1),
        .cnt_h(h_cnt),
        .cnt_v(v_cnt),
        .dilation1(dilation_bit4),
        .dilation2(dilation_bit5),
        .dilation3(dilation_bit6),
        .dilation4(dilation_bit7),
        //.cb_low(cb_low), 
        //.cb_high(cb_high), 
        //.cr_low(cr_low), 
        //.cr_high(cr_high), 
        .en_zi(en_zi1),//生成检测框线（en_line）
        .en_line(en_line1),
        .ycbcr_y(img_y2)
        //  .flga_en(flga_en)
    );
    ////////////////////////////////////////////////////////////////////////////////////////////////////////////////
      
    catch11 catch111 (//手势
        .video_clk(vga_clk), 
        .rst_n(~vip_choose[2]), 
        .active_x1(pixel_xpos), 
        .active_y1(pixel_ypos), 
        .cnt_h(h_cnt),
        .cnt_v(v_cnt),
        .sobel_bit(dilation_bit9),//median3_bit
        .en_zi(en_zi2),//生成检测框线（en_line）
        .en_line(en_line2),
        .ycbcr_cb(img_cb2), 
        .ycbcr_cr(img_cr2),
        .ycbcr_y(img_y2)
        //.dilation_bit3(dilation_bit3)
        //.en_zi1(en_zi1),//生成检测框线（en_line）
        //.en_line1(en_line1)
        //.flga_en(flga_en)
    );
    
    /////////////////////////////////////////////////////////////////////////////
    catch111 catch1111 (//手势
        .video_clk(vga_clk), 
        .rst_n(~vip_choose[3]), 
        .active_x1(pixel_xpos), 
        .active_y1(pixel_ypos), 
        .cnt_h(h_cnt),
        .cnt_v(v_cnt),
        .sobel_bit(dilation_bit11),//median3_bit
        .en_zi(en_zi3),//生成检测框线（en_line）
        .en_line(en_line3),
        .ycbcr_cb(img_cb2), 
        .ycbcr_cr(img_cr2),
        .ycbcr_y(img_y2)
        //.dilation_bit3(dilation_bit3)
        //.en_zi1(en_zi1),//生成检测框线（en_line）
        //.en_line1(en_line1)
        //.flga_en(flga_en)
    );
	 //RGB565数据输出
    assign image_data = vga_de ? (vip_choose[0]?(vip_choose[1]?(vip_choose[2]?(vip_choose[3]?video_rgb : video_rgb3): video_rgb2): video_rgb):video_rgb1):16'd0;

    //人脸，led1
    assign video_rgb[15:11] = en_zi ?0:(en_line?5'b11111:data_in[15:11]);//输出图像或者分割1
    assign video_rgb[10:5] = en_zi ?0:(en_line?6'b111111:data_in[10:5]);
    assign video_rgb[4:0] = en_zi ?5'b11111:(en_line?0:data_in[4:0]);  //框有点歪

    //水果，led0
    assign video_rgb1[15:11] = en_zi1 ?0:(en_line1?5'b11111:data_in[15:11]);//输出图像或者分割1
    assign video_rgb1[10:5] = en_zi1 ?0:(en_line1?6'b111111:data_in[10:5]);
    assign video_rgb1[4:0] = en_zi1 ?5'b11111:(en_line1?0:data_in[4:0]);  //框有点歪

    //手势，led2

    assign video_rgb2[15:11] = en_zi2 ?0:(en_line2?5'b11111:data_in[15:11]);//输出图像或者分割1
    assign video_rgb2[10:5] = en_zi2 ?0:(en_line2?6'b111111:data_in[10:5]);
    assign video_rgb2[4:0] = en_zi2 ?5'b11111:(en_line2?0:data_in[4:0]);  //框有点歪

    //缺陷，led3
   assign video_rgb3[15:11] = en_zi3 ?5'b11111:(en_line3?5'b11111:(dilation_bit11 ? 5'b11111 : 5'b00000));//?0?8?0?1?0?6?0?2?0?1?0?4?0?3?0?9?0?3ò?0?9?0?8·?0?0?0?0?0?61
   assign video_rgb3[10:5] = en_zi3 ?6'b111111:(en_line3?0:(dilation_bit11 ? 6'b111111 : 6'b000000));
   assign video_rgb3[4:0] = en_zi3 ?0:(en_line3?0:(dilation_bit11 ? 5'b11111 : 5'b00000));  //?0?7ò?0?7?0?4?0?8?0?0?0?1á
endmodule

