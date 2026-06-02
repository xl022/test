`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-11-2026 20:43:34
// Design Name:
// Module Name: key_choose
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


module key_choose(
    clk,              // 开发板上输入时钟: 50Mhz
    rst_n,            // 开发板上输入复位按键
    key_vip,          // 输入按键信号(KEY1~KEY4)
    vip_choose,       // 用于控制算法
    flag_key          //4位标志位，指示哪些按键被按下（下降沿触发，高电平有效）
);

    input               clk; 
    input               rst_n;
    input               key_vip;
    output [3:0]        vip_choose;
    output wire [2:0]   flag_key;
    //寄存器定义
    reg [19:0] count;
    reg [2:0] key_scan; //按键扫描值KEY

    //===========================================================================
    // 采样按键值，20ms扫描一次,采样频率小于按键毛刺频率，相当于滤除掉了高频毛刺信号。
    //===========================================================================
    always @(posedge clk or negedge rst_n)     //检测时钟的上升沿和复位的下降沿
    begin
       if(!rst_n)                //复位信号低有效
          count <= 20'd0;        //计数器清0
       else
          begin
             if(count ==20'd999_999)   //20ms扫描一次按键,20ms计数(50M/50-1=999_999)
                begin
                   count <= 20'b0;     //计数器计到20ms，计数器清零
                   key_scan <= {2'b0,key_vip}; //采样按键输入电平
                end
             else
                count <= count + 20'b1; //计数器加1
         end
    end
    //===========================================================================
    // 按键信号锁存一个时钟节拍
    //===========================================================================
    reg [2:0] key_scan_r;
    always @(posedge clk)
        key_scan_r <= key_scan;       
        
    assign  flag_key = key_scan_r[2:0] & (~key_scan[2:0]);  //当检测到按键有下降沿变化时，代表该按键被按下，按键有效 
    reg [2:0]cnt_key;

    always@(posedge clk or negedge rst_n)begin
        if(!rst_n)
            cnt_key<=3'd0;
        else if(cnt_key==3'd5)
            cnt_key<=3'd0;
        else if(flag_key[0] )
            cnt_key<=cnt_key+1'd1;
        else
            cnt_key<=cnt_key;
        end
    //===========================================================================
    // LED灯控制,按键按下时,相关的LED输出翻转
    //===========================================================================
    reg [3:0] temp_choose;

    always @ (posedge clk or negedge rst_n)      //检测时钟的上升沿和复位的下降沿
    begin
        if (!rst_n)                 //复位信号低有效
             temp_choose <= 4'b1111;   //LED灯控制信号输出为低, LED灯灭
        else
               begin      
                if ( cnt_key==3'd1 ) 
                 temp_choose <= 4'b1110;   //按键KEY1值变化时，LED1将做亮灭翻转
                 else if ( cnt_key==3'd2 ) 
                 temp_choose <= 4'b1101;   //按键KEY2值变化时，LED2将做亮灭翻转
                 else if ( cnt_key==3'd3 ) 
                 temp_choose <= 4'b1011;   //按键KEY3值变化时，LED3将做亮灭翻转
                  else if ( cnt_key==3'd4 ) 
                 temp_choose <= 4'b0111;   //按键KEY4值变化时，LED4将做亮灭翻转
             end
    end

     assign vip_choose[0] = temp_choose[0];
     assign vip_choose[1] = temp_choose[1];
     assign vip_choose[2] = temp_choose[2];
     assign vip_choose[3] = temp_choose[3];

endmodule
