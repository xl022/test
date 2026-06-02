`timescale 1ns/1ps

module tb;

    // --- 输入信号定义 ---
    reg I_sys_clk;
    reg I_rst_n;
    reg [15:0] rd_data;
    reg mode_1;
    reg [1:0] key_data;
    
    // --- 输出信号定义 ---
    wire O_vga_clk;
    wire O_vga_hs;
    wire O_vga_vs;
    wire [15:0] O_vga_data;
    wire data_re0q;
    wire O_uart_txd;
    wire [3:0] led;

    // --- 顶层模块例化 ---
    ov5640_project_test uut (
        .I_sys_clk   (I_sys_clk),
        .I_rst_n     (I_rst_n),
        .rd_data     (rd_data),
        .mode_1      (mode_1),
        .key_data    (key_data),
        
        // 模拟摄像头接口置零
        .I_cam_pclk  (1'b0),
        .I_cam_vsync (1'b1),
        .I_cam_href  (1'b0),
        .I_cam_data  (8'h00),
        
        .O_cam_xclk  (),
        .O_cam_rst_n (),
        .O_cam_pwdn  (),
        .O_cam_scl   (),
        .O_cam_sda   (),
        
        // VGA / 数据接口
        .O_vga_clk   (O_vga_clk),
        .O_vga_hs    (O_vga_hs),
        .O_vga_vs    (O_vga_vs),
        .O_vga_data  (O_vga_data),
        .data_re0q   (data_re0q), 
        
        .O_uart_txd  (O_uart_txd),
        .I_uart_rxd  (1'b1),
        .led         (led)
    );

    // --- 系统时钟生成 (50MHz) ---
    initial begin
        I_sys_clk = 0;
        forever #10 I_sys_clk = ~I_sys_clk; // 20ns 周期
    end
    
    // --- 图像坐标与帧计数器 (基于 data_re0q 与 VGA 读取时钟) ---
    // data_re0q 对应有效像素数据请求，分辨率为 640 x 480
    reg [10:0] col_cnt = 0;
    reg [9:0]  row_cnt = 0;
    reg [7:0]  frame_cnt = 0;
    
    always @(posedge O_vga_clk) begin
        if (!I_rst_n) begin
            col_cnt   <= 0;
            row_cnt   <= 0;
            frame_cnt <= 0;
        end else if (data_re0q) begin
            // 收到取数请求时，像素坐标递增
            if (col_cnt < 639) begin
                col_cnt <= col_cnt + 1;
            end else begin
                col_cnt <= 0;
                if (row_cnt < 479) begin
                    row_cnt <= row_cnt + 1;
                end else begin
                    row_cnt <= 0;
                    frame_cnt <= frame_cnt + 1; // 一帧结束，帧计数+1
              
                end
            end
        end
    end
    
    // --- 动态产生两帧不同的测试图像 ---
    always @(posedge O_vga_clk) begin
        if (!I_rst_n) begin
            rd_data <= 16'h0000;
        end else if (data_re0q) begin
            // 【图像 1】: 第 0 帧和第 1 帧 -> 极高对比度（黑白）
            // 目的：让大津算法算出一个居中的阈值
            if (frame_cnt < 2) begin 
                if (col_cnt > 200 && col_cnt < 440 && row_cnt > 120 && row_cnt < 360)
                    rd_data <= 16'h0000; // 前景：纯黑
                else
                    rd_data <= 16'hFFFF; // 背景：纯白
            end 
            // 【图像 2】: 第 2 帧及以后 -> 低对比度（深灰浅灰）
            // 目的：强制亮暗直方图分布改变，凸显阈值 (gresh_data) 的自适应变化
            else begin 
                if (col_cnt > 200 && col_cnt < 440 && row_cnt > 120 && row_cnt < 360)
                    rd_data <= 16'h4208; // 前景：深灰
                else
                    rd_data <= 16'hCE59; // 背景：浅灰
            end
        end else begin
            // 非有效数据区域置黑
            rd_data <= 16'h0000;
        end
    end
    
    // --- 仿真主控制流 ---
    initial begin
        // 1. 信号复位
        I_rst_n = 0;
        mode_1  = 0;
        key_data = 2'b11;
        
        #200; 
        I_rst_n = 1;
       

        // 2. 直接运行 100 毫秒
        // 60Hz 刷新率下，一帧大约 16.6ms。100ms 足够跑完 5 到 6 帧。
        // 这足以让我们观察到第 1 帧到第 2 帧切换时，直方图统计算法的反应。
        #100_000_000; 
        
    
        $stop;
    end
    
endmodule