`timescale 1ns / 1ps

module VIP_Histogram_Get(

    input 	wire 			clk 		,  //时钟信号
	input	wire 			rst_n 		,  //低电平复位信号
	input 	wire 			cam_href	,  //行同步信号
	input	wire 			cam_vsync	,  //场同步信号
	input	wire 			cam_valid	,  //像素数据有效信号
	input 	wire 	[7:0]	cam_gray 	,  //灰度数据

	output 	wire 			po_histo_vld,  //输出数据有效信号
	output 	wire 	[31:0]	po_histo_data  //输出直方图统计结果.
    );
    
//==================================================================
//parameter define
//==================================================================
parameter   IMG_WIDTH   =   10'd640 ;   //图像宽度
parameter   IMG_HEIGHT  =   10'd480 ;   //图像高度
parameter   GRAY_LEVEL  =   9'd256 ;   //图像灰度级

parameter   IDLE 		 =   4'b0001;//空闲状态
parameter   CLEAR		 =   4'b0010;//清空RAM中数据状态
parameter   CALCULATE   =   4'b0100;//统计图像直方图状态
parameter   GET_HISTO   =   4'b1000;//输出直方图
    
//==========================================
//内部信号
//==========================================
reg 	[3:0]	state 		     ;//状态寄存器


//==========================================
//清空RAM阶段
//==========================================
reg 	[7:0]	cnt_clear 	;
wire			add_cnt_clear;
wire 			end_cnt_clear;
reg 			clear_flag	;//清空RAM指示信号

//==========================================
//统计直方图阶段
//==========================================
reg 	[9:0]	cnt_row 	;
wire 			add_cnt_row ;
wire 			end_cnt_row	;

reg 			cam_valid_dly0;//数据有效延时信号
reg 			cam_valid_dly1;//数据有效延时信号
reg 	[7:0]	cam_gray_dly0 ;//有效数据延时
reg 	[7:0]	cam_gray_dly1 ;//有效数据延时
reg 	[31:0]	cal_pixle	;//相同的像素统计值
reg 	[31:0]	cal_value 	;//写入RAM的统计值
reg 			cal_value_vld;//写入RAM数据有效信号
reg 			cal_one_row_done	;//统计一行图像数据结束
wire 	[7:0]	cal_wr_ram_addr;//统计状态下写RAM的地址
wire 	[7:0]	cal_rd_ram_addr;//统计状态下读RAM的地址

//==========================================
//读出数据阶段
//==========================================
reg 			get_data_flag 	;
reg 	[7:0]	cnt_get 		;
wire 			add_cnt_get 	;
wire 			end_cnt_get 	;
reg 			histo_data_vld 	;
wire 	[31:0]	histo_data 		;

//==========================================
//Block RAM 相关信号
//==========================================
reg 			wr_ram_en 	;//写RAM使能信号
reg 	[7:0]	wr_ram_addr	;//写RAM地址
reg 	[31:0]	wr_ram_data ;//写入RAM的数据
reg  	[7:0]	rd_ram_addr ;//读RAM的地址
wire	[31:0]	rd_ram_data	;//从RAM中读出的数据

//==========================================
//对场同步信号延时两个时钟周期，用于确定上升沿和下降沿
//上升沿是进入清空状态的标志位
//==========================================
reg 	[1:0]	cam_vsync_dly    ;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cam_vsync_dly   <=  2'd0;
    else
        cam_vsync_dly   <=  {cam_vsync_dly[0],cam_vsync};
end

//=========================================================================
//during the clear state
//=========================================================================
//在清空状态时，wr_ram_en = clear_flag 
assign  add_cnt_clear = (state == CLEAR) && (wr_ram_en == 1'b1)       ;
assign  end_cnt_clear = add_cnt_clear && (cnt_clear == GRAY_LEVEL - 1);

//---------clear_flag(写使能信号)-----------------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        clear_flag  <=  1'b0;
    else if(state == CLEAR) begin
        if(end_cnt_clear == 1'b1) 
            clear_flag  <=  1'b0;
        else
            clear_flag  <=  1'b1;
    end
    else
        clear_flag  <=  1'b0;
end

//---------cnt_clear(写地址信号)-----------------------
//用于清空RAM的计数器，目的就是清空256个地址的数据
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cnt_clear   <=  8'd0;
    else if(add_cnt_clear) begin
        if(end_cnt_clear)
            cnt_clear   <=  8'd0;
        else
            cnt_clear   <=  cnt_clear + 1'b1;
    end
    else
        cnt_clear   <=  8'd0;
end

//=========================================================================
//during the calculate state
//=========================================================================
assign cal_wr_ram_addr  =   cam_gray_dly1;  //写入数据RAM的地址，写入数据落后于cam_valid信号2个时钟周期
assign cal_rd_ram_addr  =   cam_gray     ;  //读出数据RAM的地址
//对输入的灰度数据和数据有效信号延时2拍,主要是为了比较相邻的像素灰度值是否相同
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cam_valid_dly0  <=  1'b0            ;
        cam_valid_dly1  <=  1'b0            ;
        cam_gray_dly0   <=  8'd0            ;
        cam_gray_dly1   <=  8'd0            ;  
    end else begin
        cam_valid_dly0  <=  cam_valid       ;
        cam_valid_dly1  <=  cam_valid_dly0  ;
        cam_gray_dly0   <=  cam_gray        ;
        cam_gray_dly1   <=  cam_gray_dly0   ;
    end
end

//-------------cal_pixle-----------------计算相邻且相等的像素灰度值个数
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cal_pixle   <=  32'd1;  //初始值设置为1
    else if((state == CALCULATE) && (cam_valid_dly0 == 1'b1)) begin
        //从第2个像素灰度值开始进行比较，相邻两个像素点的灰度值不同，统计值回到1
        if(cam_gray != cam_gray_dly0)
            cal_pixle   <=  32'd1;
        //当像素数据有效信号拉低时，清空计数个数,cal_pixle和cam_valid_dly0信号都落后于cam_valid信号一个时钟周期，保持同步
        else if(cam_valid == 1'b0)
            cal_pixle   <=  32'd1;
        //相邻两个像素灰度值相同
        else if(cam_gray == cam_gray_dly0)
            cal_pixle   <=  cal_pixle + 1'b1;
    end
    else 
        cal_pixle   <=  32'd1;
end

//-------------cal_value-----------------将cal_pixle写入RAM地址
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cal_value       <=  32'd0;  //落后于cam_valid信号2个时钟周期，与写地址保持同步
        cal_value_vld   <=  1'b0;   //落后于cam_valid信号2个时钟周期，与写地址保持同步
    end
    else if(state == CALCULATE) begin
        //相邻两个像素灰度值不同时，就将当前统计值结果写入
        if((cam_gray != cam_gray_dly0) && (cam_valid_dly0 == 1'b1)) begin
            //从RAM中读出的数据，有一拍的延时，这里保证了数据对齐
            cal_value       <=  rd_ram_data + cal_pixle;
            cal_value_vld   <=  1'b1;   //该有效信号仅仅是指示在什么时候写入数据，并不等同于cam_valid_dly0
        end
        //当检测到cam_valid信号下降沿时，把当前结果写入RAM中
        else if((cam_valid == 1'b0) && (cam_valid_dly0 == 1'b1)) begin
            cal_value       <=  rd_ram_data + cal_pixle;                         
            cal_value_vld   <=  1'b1;   //该有效信号仅仅是指示在什么时候写入数据，并不等同于cam_valid_dly0
        end
        else begin
            cal_value       <=  32'd0;
            cal_value_vld   <=  1'b0; 
        end
     end
     else begin
        cal_value       <=  32'd0;
        cal_value_vld   <=  1'b0;
     end
end

//----------cal_one_row_done-----------------------------------------
//表明当cam_valid信号有效期间的像素灰度值已经统计完毕，检测到valid下降沿时，表明一行已经统计完成
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) 
        cal_one_row_done    <=  1'b0;
    else if((state == CALCULATE) && (cam_valid == 1'b0) && (cam_valid_dly0 == 1'b1)) 
        cal_one_row_done    <=  1'b1;
    else
        cal_one_row_done    <=  1'b0;
end

//---------cnt_row---------------------------------------------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cnt_row <=  8'd0;
    else if(add_cnt_row) begin
        if(end_cnt_row)
            cnt_row <=  8'd0;
        else
            cnt_row <=  cnt_row + 1'b1;
    end
end

assign add_cnt_row = (cal_one_row_done == 1'b1);    //计算有多少个行结束信号
assign end_cnt_row = add_cnt_row && cnt_row == IMG_HEIGHT - 1;

//=========================================================================
//during the getting histogram data state                                               
//=========================================================================
//--------------------get_data_flag----------------------------------该信号在获取直方图统计值期间一直有效
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        get_data_flag   <=  1'b0;
    else if(state == GET_HISTO) begin
        if(end_cnt_get == 1'b1) 
            get_data_flag   <=  1'b0;
        else
            get_data_flag   <=  1'b1;
    end
    else
         get_data_flag   <=  1'b0;
end

//-----------------cnt_get-------------------------------------------作为读取RAM数据的地址
assign add_cnt_get = (get_data_flag == 1'b1);
assign end_cnt_get = add_cnt_get && (cnt_get == GRAY_LEVEL - 1);

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cnt_get <=  8'd0;
    else if(add_cnt_get) begin
        if(end_cnt_get)
            cnt_get <=  8'd0;
        else
            cnt_get <=  cnt_get + 1'b1;
    end
    else
        cnt_get <=  8'd0;
end

//-----------histo_data_vld--------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        histo_data_vld  <= 1'b0;
    else
        histo_data_vld  <= get_data_flag;   //数据落后于地址一个时钟周期，因此将有效信号也延迟1个时钟周期
end

assign histo_data = (histo_data_vld)? rd_ram_data : 32'd0;

//------------------state machine describe---------------------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        state   <=  IDLE;
    else begin
        case(state)
            IDLE: begin
                    //当检测到场同步信号的下降沿时，进入清空RAM状态，若是用上升沿，清空RAM的操作还没完成，就要往里面写数据
                    if(cam_vsync_dly[0] == 1'b0 && cam_vsync_dly[1] == 1'b1)
                        state   <=  CLEAR       ;
                    else
                        state   <= IDLE         ;
                   end
             
            CLEAR: begin
                   //当前RAM中的数据已经清空时，进入统计状态
                    if(end_cnt_clear == 1'b1)
                        state   <=   CALCULATE  ;
                    else
                        state   <=  CLEAR       ;
                    end
                   
            CALCULATE: begin
                    //当一帧图像统计完成后，进入输出直方图数据的状态
                    if(end_cnt_row == 1'b1)
                        state   <=  GET_HISTO   ;
                    else
                        state   <=   CALCULATE  ;
                    end
                    
            GET_HISTO: begin
                    //将RAM中的直方图数据全部读出
                    if(end_cnt_get == 1'b1)
                        state   <= IDLE         ;
                    else
                        state   <=  GET_HISTO   ; 
                    end
                    
             default:   state   <= IDLE         ;
        endcase
    end
end

//******************************************************************
//此为伪双口RAM,A端口写入数据，B端口可以读出数据，端口选择总是使能，
//暂时选择的是Read_first模式，会先读再写，读取地址中的旧数据
//wea = 1时，为写使能有效
//******************************************************************

histogram_ram histogram_ram_inst(
  .rdclock(clk),    // input wire clka
  .wren(wr_ram_en),      // input wire [0 : 0] wea
  .wraddress(wr_ram_addr),  // input wire [7 : 0] addra
  .data(wr_ram_data),    // input wire [31 : 0] dina
  .wrclock(clk),    // input wire clkb
  .rdaddress(rd_ram_addr),  // input wire [7 : 0] addrb
  .q(rd_ram_data)  // output wire [31 : 0] doutb
); 



//---------------wr_ram_addr,wr_ram_data,wr_ram_en----------------
always @ (*) begin
    if(state == CLEAR) begin
        wr_ram_addr = cnt_clear;
        wr_ram_en   = clear_flag;
        wr_ram_data = 32'd0;
    end
    else if(state == CALCULATE) begin
        wr_ram_addr = cal_wr_ram_addr;
        wr_ram_en   = cal_value_vld;
        wr_ram_data = cal_value;
    end
    else begin
        wr_ram_addr = 8'd0;
        wr_ram_en   = 1'b0;
        wr_ram_data = 32'd0;
    end
end

//-------------rd_ram_addr------------------------------------------
always @ (*) begin
    if(state == CALCULATE) 
        rd_ram_addr = cal_rd_ram_addr;
    else if(state == GET_HISTO) 
        rd_ram_addr = cnt_get;
    else
        rd_ram_addr = 8'd0;
end
   
assign po_histo_data = (histo_data_vld) ? histo_data : 32'd0;
assign po_histo_vld = histo_data_vld;

endmodule
