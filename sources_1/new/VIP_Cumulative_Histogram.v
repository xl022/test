`timescale 1ns / 1ps

//**********************************************************************************
//该模块有两个功能：1、统计累积直方图；2、统计累积灰度图；3、求阈值
//**********************************************************************************
module VIP_Cumulative_Histogram(
    input               clk,
    input               rst_n,
    input               per_histogram_valid,        //输入直方图有效信号
    input   [31:0]      per_histogram_data,          //输入直方图数据
    output  [7:0]       gresh_data

    );
    
//==================================================================
//parameter define
//==================================================================  
parameter   GRAY_LEVEL  =   9'd256 ;   //图像灰度级
parameter   IDLE        =   4'b0001;   //空闲状态
parameter   CUMULATIVE  =   4'b0010;   //统计状态
parameter   COMPUTE     =   4'b0100;   //计算过程，通过前一帧直方图数据得到阈值
parameter   CLEAR       =   4'b1000;   //清空状态

//==================================================================
//内部信号
//==================================================================
reg 	[3:0]	state 		     ;//状态寄存器

//==================================================================
//清空状态所需控制和指示信号
//==================================================================
reg 	[7:0]	cnt_clear 	;  //作为清空阶段的写地址信号
reg 			clear_flag	; //作为清空阶段的写使能信号
wire			add_cnt_clear;
wire 			end_cnt_clear;

//==================================================================
//统计状态所需控制和指示信号
//==================================================================
reg [7:0]  cumulative_data_cnt;
reg [31:0] cumulative_data;             //统计累积直方图数据
reg [31:0] gray_data;             //统计累积灰度图数据
reg [7:0]  cumulative_gray_cnt;

reg        add_cnt_cumulative;
wire       end_cnt_cumulative;
wire       end_cnt_gray;

//==================================================================
//计算阈值状态所需控制和指示信号
//首先将RAM中的数据读出来，需要wea\ena\addr,读行为在什么时候终止呢？
//根据公式，由于分母不能为0，所以当前K级的累积直方图等于255级的累积直方图时，终止读行为
//==================================================================
reg         compute_flag;       //作为计算开始的信号
reg         compute_flag_dly;
reg         compute_flag_dly1;
reg [7:0]   cnt_compute;        //作为PORT A端口的地址
reg [31:0]  compute_his_sub;    //用来存储累积直方图的差值
reg [31:0]  compute_gray_sub;   //用来存储累积灰度图的差值
wire        add_cnt_compute;
wire        end_cnt_compute;
reg [31:0]  his_ram_douta_dly;
reg [31:0]  gray_ram_douta_dly;

//==================================================================
//存储累计直方图数据的RAM相关信号
//==================================================================
//port A的控制和数据信号
reg             his_ram_ena;
reg             his_ram_wea;
reg     [7:0]   his_ram_addra;
reg     [31:0]  his_ram_dina;
wire    [31:0]  his_ram_douta;

//port B的控制和数据信号
reg             his_ram_enb;
reg             his_ram_web;
reg     [7:0]   his_ram_addrb;
reg     [31:0]  his_ram_dinb;
wire    [31:0]  his_ram_doutb;

//==================================================================
//存储累计灰度图数据的RAM相关信号
//==================================================================
//port A的控制和数据信号
reg             gray_ram_ena;
reg             gray_ram_wea;
reg     [7:0]   gray_ram_addra;
reg     [31:0]  gray_ram_dina;
wire    [31:0]  gray_ram_douta;

//port B的控制和数据信号
reg             gray_ram_enb;
reg             gray_ram_web;
reg     [7:0]   gray_ram_addrb;
reg     [31:0]  gray_ram_dinb;
wire    [31:0]  gray_ram_doutb;

//==================================================================
//数据有效信号延时1个时钟周期，通过上升沿判断有效数据到来，进入统计状态
//对数据也延时一个时钟周期，用作统计累积直方图数据
//==================================================================
reg         per_histogram_valid_dly;
reg [31:0]  per_histogram_data_dly;

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        per_histogram_valid_dly <=  1'b0;  
        per_histogram_data_dly  <=  32'd0;
    end
    else begin
        per_histogram_valid_dly <=  per_histogram_valid;
        per_histogram_data_dly  <=  per_histogram_data;
    end
end

//==================================================================
//during the CUMULATIVE state
//==================================================================
assign  end_cnt_cumulative = (cumulative_data_cnt == GRAY_LEVEL - 8'd1);
assign  end_cnt_gray       = (cumulative_gray_cnt == GRAY_LEVEL - 8'd1);
//add_cnt_cumulative信号落后valid信号两个时钟周期,在统计完的第一个数据时拉高，直至统计完最后一个数据时拉低，因此可以作为写使能信号
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        add_cnt_cumulative  <=  1'b0;
    end
    else if(state == CUMULATIVE) begin
        if(end_cnt_cumulative)
            add_cnt_cumulative  <=  1'b0;
        else
            add_cnt_cumulative  <=  1'b1;
    end
    else
        add_cnt_cumulative  <=  1'b0;
end

//对前K个灰度数目值进行累加，作为累积直方图统计模块RAM的数据
//cumulative_data落后于per_histogram_data两个时钟周期
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        cumulative_data <=  32'd0;
        gray_data       <=  32'd0;
    end
    else if(state == CUMULATIVE) begin
        if(end_cnt_cumulative) begin
            cumulative_data <=  32'd0; 
            gray_data       <=  32'd0; 
        end
        else begin
            cumulative_data <=  cumulative_data + per_histogram_data_dly;  
            gray_data       <=  gray_data + per_histogram_data_dly * cumulative_gray_cnt;     
        end     
    end 
    else begin
        cumulative_data <=  32'd0;   
        gray_data       <=  32'd0;
    end       
end

//计数已经统计的数目,作为累积直方图统计模块RAM的地址
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) 
        cumulative_data_cnt <=  8'd0;   
    else if(add_cnt_cumulative) begin
        if(end_cnt_cumulative) 
            cumulative_data_cnt <=  8'd0;
       else 
            cumulative_data_cnt <=  cumulative_data_cnt +8'd1;       
    end
    else 
        cumulative_data_cnt <=  8'd0;      
end

//计数器,作为累积灰度图的因子
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cumulative_gray_cnt <=  8'd0;
    else if(state == CUMULATIVE) begin
        if(end_cnt_gray)
            cumulative_gray_cnt <=  8'd0;
        else      
            cumulative_gray_cnt <= cumulative_gray_cnt + 8'd1;
    end
    else
        cumulative_gray_cnt <=  8'd0;
end

//==================================================================
//during the COMPUTE state
//==================================================================
assign  add_cnt_compute = (state == COMPUTE) && (compute_flag == 1'b1)      ;
assign  end_cnt_compute = add_cnt_compute && (cnt_compute == GRAY_LEVEL - 1);
//---------compute_flag(读使能信号)-----------------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        compute_flag  <=  1'b0;
    else if(state == COMPUTE) begin
        if(end_cnt_compute == 1'b1) 
            compute_flag  <=  1'b0;
        else
            compute_flag  <=  1'b1;
    end
    else
        compute_flag  <=  1'b0;
end

//---------cnt_compute(读地址信号)-----------------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        cnt_compute   <=  8'd0;
    else if(add_cnt_compute) begin
        if(end_cnt_compute)
            cnt_compute   <=  8'd0;
        else
            cnt_compute   <=  cnt_compute + 1'b1;
    end
    else
        cnt_compute  <=  8'd0;
end

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        compute_flag_dly    <= 1'b0;
        compute_flag_dly1   <= 1'b0;
        his_ram_douta_dly   <=  32'd0;
        gray_ram_douta_dly  <=  32'd0;
    end
    else begin
        compute_flag_dly    <= compute_flag;        //compute_flag_dly1用来指示累积直方图的差值是否有效
        compute_flag_dly1   <= compute_flag_dly;
        his_ram_douta_dly   <= his_ram_douta;
        gray_ram_douta_dly  <=  gray_ram_douta;
    end
end

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        compute_his_sub <= 32'd0;
        compute_gray_sub<= 32'd0;
    end
    else if(compute_flag_dly) begin  //用来指示his_ram_doutb\his_ram_douta是否是有效值
        compute_his_sub <= his_ram_doutb - his_ram_douta;
        compute_gray_sub<= gray_ram_doutb - gray_ram_douta;
    end   
    else begin
        compute_his_sub <= 32'd0;
        compute_gray_sub<= 32'd0;
    end
end

//以上过程得到了计算类间方差所需的四个因子：his_ram_douta_dly、gray_ram_douta_dly、compute_his_sub、compute_gray_sub
//在计算类间方差的过程中，需要注意的是compute_his_sub作为分母，不能为0
//step1:先计算his_ram_douta_dly与compute_his_sub的乘积
wire [63:0]  mul_data0; //输出当前灰度级的累积直方图与剩余累积直方图的乘积结果
reg         div_data0_valid;    //除法结果有效的标志位
wire [39:0]  div_data0; //输出当前灰度级的累积灰度与累积直方图的除法结果
wire         div_data1_valid;    //除法结果有效的标志位
wire [39:0]  div_data1; //输出当前灰度级的剩余累积灰度与剩余累积直方图的除法结果

//乘法IP核，输出延迟于输入1个时钟周期
mult_gen_0 mul_inst0(
  .clock(clk),  // input wire CLK
  .dataa(his_ram_douta_dly),      // input wire [31 : 0] A
  .datab(compute_his_sub),      // input wire [31 : 0] B
  .clken(compute_flag_dly1),    // input wire CE
  .result(mul_data0)      // output wire [63 : 0] P
);
reg div_data0_valid_0;
reg div_data0_valid_1;
reg div_data0_valid_2;
reg div_data0_valid_3;
reg div_data0_valid_4;
reg div_data0_valid_5;
reg div_data0_valid_6;

always@(posedge clk or negedge rst_n)begin
    if(!rst_n)begin
        div_data0_valid_0<=1'b0;
        div_data0_valid_1<=1'b0;
        div_data0_valid_2<=1'b0;
        div_data0_valid_3<=1'b0;
        div_data0_valid_4<=1'b0;
        div_data0_valid_5<=1'b0;
        div_data0_valid_6<=1'b0;
        div_data0_valid<=1'b0;
    end else begin
        div_data0_valid_0<=compute_flag_dly1;
        div_data0_valid_1<=div_data0_valid_0;
        div_data0_valid_2<=div_data0_valid_1;
        div_data0_valid_3<=div_data0_valid_2;
        div_data0_valid_4<=div_data0_valid_3;
        div_data0_valid_5<=div_data0_valid_4;
        div_data0_valid_6<=div_data0_valid_5;
        div_data0_valid<=div_data0_valid_6;
    end
end
      
//除法IP核，输出延迟于输入8个时钟周期
div_gen_0 div_inst0(
  .clock(clk),                                      // input wire aclk
  .clken(compute_flag_dly1),    
  .denom(his_ram_douta_dly),      // input wire [31 : 0] s_axis_divisor_tdata，除数
  .numer({gray_ram_douta_dly,8'b0}),    // input wire [31 : 0] s_axis_dividend_tdata，被除数
  .quotient(div_data0)            // output wire [63 : 0] m_axis_dout_tdata
);

div_gen_0 div_inst1(
  .clock(clk),                                      // input wire aclk
  .clken(compute_flag_dly1),    // 除数有效信号
  .denom(compute_his_sub),      // input wire [31 : 0] s_axis_divisor_tdata
  .numer({compute_gray_sub,8'b0}),    // input wire [31 : 0] s_axis_dividend_tdata
  .quotient(div_data1)            // output wire [63 : 0] m_axis_dout_tdata
);

//step2:计算差值平方，然后取整,消耗1个时钟周期
reg [39:0] sub_data;   //取绝对值
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        sub_data    <=  40'd0;
    else if(div_data0_valid) begin
        if(div_data0 >= div_data1)
            sub_data    <=  div_data0 - div_data1;
        else if(div_data0 < div_data1)
            sub_data    <=  div_data1 - div_data0;
        else
            sub_data    <=  sub_data;
    end
    else
        sub_data    <=  40'd0;
end

//同时对有效信号也延时1个时钟周期
reg div_data0_valid_dly;
always @ (posedge clk or negedge rst_n)  begin
    if(!rst_n)
        div_data0_valid_dly <= 1'b0;
    else
        div_data0_valid_dly <= div_data0_valid;
end

//step3:计算绝对差的平方结果
wire    [63:0]  mul_data1;  //输出绝对差的平方结果
mult_gen_1 mul_inst1(
  .clock(clk),  // input wire CLK
  .dataa(sub_data),      // input wire [39 : 0] A
  .ena(div_data0_valid_dly),    // input wire CE
  .result(mul_data1)      // output wire [63 : 0] P
);

//step4:计算最大类间方差
reg         div_data0_valid_dly1;
reg [63:0]  mul_data0_dly;
reg [63:0]  mul_data0_dly1;
reg [63:0]  mul_data0_dly2;
reg [63:0]  mul_data0_dly3;
reg [63:0]  mul_data0_dly4;
reg [63:0]  mul_data0_dly5;
reg [63:0]  mul_data0_dly6;
reg [63:0]  mul_data0_dly7;
reg [63:0]  mul_data0_dly8;
always @ (posedge clk or negedge rst_n)  begin
    if(!rst_n) begin
        div_data0_valid_dly1 <= 1'b0;
        mul_data0_dly        <= 64'd0; 
        mul_data0_dly1       <= 64'd0;
        mul_data0_dly2       <=64'd0;
        mul_data0_dly3       <=64'd0;
        mul_data0_dly4       <=64'd0;
        mul_data0_dly5       <=64'd0;
        mul_data0_dly6       <=64'd0;
        mul_data0_dly7       <=64'd0;
        mul_data0_dly8       <=64'd0;
    end
    else begin
        div_data0_valid_dly1 <= div_data0_valid_dly;
        mul_data0_dly        <= mul_data0;
        mul_data0_dly1       <= mul_data0_dly;
        mul_data0_dly2       <=mul_data0_dly1;
        mul_data0_dly3       <=mul_data0_dly2;
        mul_data0_dly4       <=mul_data0_dly3;
        mul_data0_dly5       <=mul_data0_dly4;
        mul_data0_dly6       <=mul_data0_dly5;
        mul_data0_dly7       <=mul_data0_dly6;
        mul_data0_dly8       <=mul_data0_dly7;
    end
end

wire [127:0] mul_data3;
mult_gen_2 mult_gen_inst3(
  .clock(clk),  // input wire CLK
  .dataa(mul_data0_dly8),      // input wire [64 : 0] A
  .datab(mul_data1),      // input wire [63 : 0] B
  .clken(div_data0_valid_dly1),    // input wire CE
  .result(mul_data3)      // output wire [95 : 0] P    出来的数据就是计算好的类间方差结果，根据MATLAB仿真可以看出是一个波峰的形状，先递增，再递减
);

//step5:将计算好的类间方差数据延时1拍，做到当前值与前一个值做比较，若是大于前一个值，则加1，直到停止加1为止
reg [127:0]  mul_data3_dly;
reg         div_data0_valid_dly2;
reg         div_data0_valid_dly3;
always @ (posedge clk or negedge rst_n)  begin
    if(!rst_n) begin
        mul_data3_dly <= 128'd0;
        div_data0_valid_dly2    <=  1'b0;
    end
    else begin
        mul_data3_dly <= mul_data3;  
        div_data0_valid_dly2    <=  div_data0_valid_dly1;       
    end
end

always @ (posedge clk or negedge rst_n) begin
    if(!rst_n) 
        div_data0_valid_dly3    <= 1'b0;
    else if(div_data0_valid_dly1 == 1'b1 && div_data0_valid_dly2 == 1'b0)
        div_data0_valid_dly3    <= 1'b1;
    else if(mul_data3 == 128'd0 && mul_data3_dly > 128'd0)
        div_data0_valid_dly3    <= 1'b0;
    else
        div_data0_valid_dly3    <= div_data0_valid_dly3;
end

//存放阈值
reg   [7:0]    max_cnt;
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        max_cnt <=  8'd0;
    else if(div_data0_valid_dly3) begin
        if(mul_data3 >= mul_data3_dly)
            max_cnt <=  max_cnt + 1'b1;
        else 
            max_cnt <=  max_cnt;
    end
    else if(div_data0_valid_dly1 == 1'b1 && div_data0_valid_dly2 == 1'b0)
        max_cnt <=  8'd0;
    else
        max_cnt <=  max_cnt;
end

assign gresh_data = max_cnt;

//==================================================================
//during the CLEAR state
//==================================================================
//在清空状态时，wr_ram_en = clear_flag 
assign  add_cnt_clear = (state == CLEAR) && (clear_flag == 1'b1)      ;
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

//------------------state machine describe---------------------------
always @ (posedge clk or negedge rst_n) begin
    if(!rst_n)
        state   <=  IDLE;
    else begin
        case(state)
            IDLE: begin
                    //检测到直方图数据有效信号上升沿时，进入累计状态，获得累计直方图和灰度统计
                    if((per_histogram_valid == 1'b1) && (per_histogram_valid_dly == 1'b0))
                        state   <=  CUMULATIVE;
                    else
                        state   <=  IDLE;
                  end
                  
            CUMULATIVE:begin
                    //统计完成时，进入计算方差最小模块
                    if(end_cnt_cumulative)
                        state   <=  COMPUTE;
                    else
                        state   <=  CUMULATIVE;
                   end
                   
            COMPUTE: begin
                    //将统计的数据读出后，清零RAM
                    if(end_cnt_compute)
                        state   <=  CLEAR       ;
                    else
                        state   <=  COMPUTE;
                    end
             
            CLEAR:begin
                    //当前RAM中的数据已经清空时，进入统计状态
                    if(end_cnt_clear == 1'b1)
                        state   <=   IDLE  ;
                    else
                        state   <=  CLEAR       ;
                   end 
             
             default: state   <=   IDLE  ;
        endcase
    end
end

//use truth dual port ram to cumulative histogram data   
m4k_histogram histogram_data_inst(
  .clock_a(clk),    // input wire clka
  .enable_a(his_ram_ena),      // input wire ena
  .wren_a(his_ram_wea),      // input wire [0 : 0] wea
  .address_a(his_ram_addra),  // input wire [7 : 0] addra
  .data_a(his_ram_dina),    // input wire [31 : 0] dina
  .q_a(his_ram_douta),  // output wire [31 : 0] douta
  .clock_b(clk),    // input wire clkb
  .enable_b(his_ram_enb),      // input wire enb
  .wren_b(his_ram_web),      // input wire [0 : 0] web
  .address_b(his_ram_addrb),  // input wire [7 : 0] addrb
  .data_b(his_ram_dinb),    // input wire [31 : 0] dinb
  .q_b(his_ram_doutb)  // output wire [31 : 0] doutb
);

//use truth dual port ram to cumulative gray data 
m4k_histogram gray_data_inst(
  .clock_a(clk),    // input wire clka
  .enable_a(gray_ram_ena),      // input wire ena
  .wren_a(gray_ram_wea),      // input wire [0 : 0] wea
  .address_a(gray_ram_addra),  // input wire [7 : 0] addra
  .data_a(gray_ram_dina),    // input wire [31 : 0] dina
  .q_a(gray_ram_douta),  // output wire [31 : 0] douta
  .clock_b(clk),    // input wire clkb
  .enable_b(gray_ram_enb),      // input wire enb
  .wren_b(gray_ram_web),      // input wire [0 : 0] web
  .address_b(gray_ram_addrb),  // input wire [7 : 0] addrb
  .data_b(gray_ram_dinb),    // input wire [31 : 0] dinb
  .q_b(gray_ram_doutb)  // output wire [31 : 0] doutb
);

//==================================================================
//清空状态：仅使用RAM的PORT_A端口往地址里面写0
//统计状态：使用RAM的PORT_A端口往地址里面写统计好的数据，使用PORT_B端口来读取数据
//计算阈值状态：将RAM的PORT A端口和PORT B端口都作为读端口，PORT A口从地址0开始读，PORT B口一直读取地址255上的数据，然后二者开始相减比较
//空闲状态：让所有端口都停用
//==================================================================
//---------------wr_ram_addr,wr_ram_data,wr_ram_en----------------
always @ (*) begin
    if(state == CLEAR) begin
        his_ram_ena = clear_flag;      
        his_ram_wea = clear_flag;      
        his_ram_addra = cnt_clear;   
        his_ram_dina = 32'd0;  
        
        his_ram_enb = 1'b0;          
        his_ram_web = 1'b0;          
        his_ram_addrb = 8'd0;        
        his_ram_dinb = 32'd0;    
          
        gray_ram_ena = clear_flag;  
        gray_ram_wea = clear_flag;  
        gray_ram_addra = cnt_clear; 
        gray_ram_dina = 32'd0;   
        
        gray_ram_enb = 1'b0;          
        gray_ram_web = 1'b0;          
        gray_ram_addrb = 8'd0;        
        gray_ram_dinb = 32'd0;                
    end
    else if(state == CUMULATIVE) begin
        his_ram_ena = add_cnt_cumulative;
        his_ram_wea = add_cnt_cumulative;
        his_ram_addra = cumulative_data_cnt;
        his_ram_dina = cumulative_data;  
               
        his_ram_enb = add_cnt_cumulative;          
        his_ram_web = ~add_cnt_cumulative;          
        his_ram_addrb = cumulative_data_cnt;   
        
        gray_ram_ena = add_cnt_cumulative;    
        gray_ram_wea = add_cnt_cumulative;    
        gray_ram_addra = cumulative_data_cnt; 
        gray_ram_dina = gray_data;    
                
        gray_ram_enb = add_cnt_cumulative;     
        gray_ram_web = ~add_cnt_cumulative;    
        gray_ram_addrb = cumulative_data_cnt;           
    end
    else if(state == COMPUTE) begin
        his_ram_ena = compute_flag;
        his_ram_wea = ~compute_flag;
        his_ram_addra = cnt_compute;
        his_ram_dina = 32'd0;  
               
        his_ram_enb = compute_flag;          
        his_ram_web = ~compute_flag;          
        his_ram_addrb = 8'd255;   
        
        gray_ram_ena = compute_flag;
        gray_ram_wea = ~compute_flag;
        gray_ram_addra = cnt_compute;
        gray_ram_dina = 32'd0; 
        
           
        gray_ram_enb = compute_flag;          
        gray_ram_web = ~compute_flag;          
        gray_ram_addrb = 8'd255;       
    end
    else begin
        his_ram_ena = 1'b0;  
        his_ram_wea = 1'b0;  
        his_ram_addra = 8'd0; 
        his_ram_dina = 32'd0;   
        his_ram_enb = 1'b0;          
        his_ram_web = 1'b0;          
        his_ram_addrb = 8'd0;        
        his_ram_dinb = 32'd0;              
        
        gray_ram_ena = 1'b0;       
        gray_ram_wea = 1'b0;       
        gray_ram_addra = 8'd0;     
        gray_ram_dina = 32'd0;     
        gray_ram_enb = 1'b0;       
        gray_ram_web = 1'b0;       
        gray_ram_addrb = 8'd0;     
        gray_ram_dinb = 32'd0;                   
    end
end

endmodule
