`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-18-2026 21:07:16
// Design Name:
// Module Name: image_rotate_top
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


module image_rotate_top (
    // 系统接口
    input  wire        clk_25m,          // 25MHz 像素时钟
    input  wire        rst_n,            // 全局复位，低有效

    // 与SDRAM读FIFO的接口
    input  wire [15:0] fifo_rd_data,     // 来自SDRAM的像素数据
    output wire        fifo_rd_req,      // 读FIFO请求（替代原rd_en）

    // 帧同步信号（来自摄像头）
    input  wire        frame_vsync,      // 每帧开始脉冲（例如cmos_frame_vsync）

    // 来自VGA模块的扫描坐标
    input  wire [9:0]  vga_hcnt,         // VGA列坐标 (h_cnt)
    input  wire [9:0]  vga_vcnt,         // VGA行坐标 (v_cnt)

    // 按键输入（用于切换角度）
    input  wire        key_angle,        // 例如 key_vip

    // 输出给VGA模块的像素数据
    output wire [15:0] vga_pixel_rot     // 旋转后的像素（送 image_datain）
);
// 内部信号
wire [18:0] bram_wr_addr, bram_rd_addr;
wire [15:0] bram_wr_data, bram_rd_data;
wire        bram_wr_en;
reg  [1:0]  angle_reg;
wire [1:0]  angle;

// 角度控制（按键切换）
always @(posedge clk_25m or negedge rst_n) begin
    if (!rst_n)
        angle_reg <= 2'b00;
    else if (key_angle)begin
        case (angle_reg)
            2'b00: angle_reg <= 2'b01;
            2'b01: angle_reg <= 2'b10;
            2'b10: angle_reg <= 2'b11;
            2'b11: angle_reg <= 2'b00;
        endcase
        angle_reg <= angle_reg + 1'd1;
    end
end
assign angle = angle_reg;

// BRAM写入控制器
bram_writer u_writer (
    .clk_25m      (clk_25m),
    .rst_n        (rst_n),
    .fifo_rd_data (fifo_rd_data),
    .fifo_rd_req  (fifo_rd_req),
    .frame_vsync  (frame_vsync),
    .bram_wr_addr (bram_wr_addr),
    .bram_wr_en   (bram_wr_en),
    .bram_wr_data (bram_wr_data)
);

// 双口BRAM
bram_16x307200 u_bram (
    .clka   (clk_25m),
    .wea    (bram_wr_en),
    .addra  (bram_wr_addr),
    .dina   (bram_wr_data),
    .clkb   (clk_25m),
    .addrb  (bram_rd_addr),
    .doutb  (bram_rd_data)
);

// 旋转核心
image_rotate u_rotate (
    .clk_25m      (clk_25m),
    .rst_n        (rst_n),
    .x_cnt        (vga_hcnt),
    .y_cnt        (vga_vcnt),
    .angle        (angle),
    .bram_rd_data (bram_rd_data),
    .bram_rd_addr (bram_rd_addr),
    .vga_pixel    (vga_pixel_rot),
    .vga_valid    ()          // 暂不连接
);

endmodule

