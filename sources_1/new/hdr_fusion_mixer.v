`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 04-12-2026 22:06:16
// Design Name:
// Module Name: hdr_fusion_mixer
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

`timescale 1ns / 1ps
/**
 * 模块功能：基于 Sigmoid 权重的双路 Gamma 融合
 * 延迟说明：3 拍延迟 (Pipeline = 3)
 */
module hdr_fusion_mixer(
    input  wire         clk,
    input  wire         rst_n,
    
    // 同步信号输入
    input  wire         i_vsync,
    input  wire         i_href,
    input  wire         i_de,
    
    // 三路数据输入
    input  wire [7:0]   i_y_orig,   // 原始亮度 (用于计算权重)
    input  wire [7:0]   i_y_long,   // 外部输入: Gamma 0.6 提亮路
    input  wire [7:0]   i_y_short,  // 外部输入: Gamma 3.0 压暗路
    
    // 同步信号输出
    output reg          o_vsync,
    output reg          o_href,
    output reg          o_de,
    output reg  [7:0]   o_y_hdr     // 融合后的 HDR 亮度
);

    //-------------------------------------------------------
    // 第一级流水线：权重查询 (Latency: 1)
    //-------------------------------------------------------
    reg [7:0] w_val;
    reg  [7:0] y_long_d1, y_short_d1;
    reg        vs_d1, hs_d1, de_d1;

    // 例化 Python 生成的权重表
   /* hdr_weight_table u_weight_lut (
        .addr (i_y_orig),
        .w_out(w_val)
    );*/
    always @(posedge clk ) begin
        if(!rst_n)
        w_val <=8'h0;
        else begin
    case(i_y_orig)
        8'h00 : w_val = 8'h86;
        8'h01 : w_val = 8'h86;
        8'h02 : w_val = 8'h85;
        8'h03 : w_val = 8'h85;
        8'h04 : w_val = 8'h85;
        8'h05 : w_val = 8'h85;
        8'h06 : w_val = 8'h84;
        8'h07 : w_val = 8'h84;
        8'h08 : w_val = 8'h84;
        8'h09 : w_val = 8'h84;
        8'h0A : w_val = 8'h83;
        8'h0B : w_val = 8'h83;
        8'h0C : w_val = 8'h83;
        8'h0D : w_val = 8'h83;
        8'h0E : w_val = 8'h82;
        8'h0F : w_val = 8'h82;
        8'h10 : w_val = 8'h82;
        8'h11 : w_val = 8'h82;
        8'h12 : w_val = 8'h81;
        8'h13 : w_val = 8'h81;
        8'h14 : w_val = 8'h81;
        8'h15 : w_val = 8'h81;
        8'h16 : w_val = 8'h80;
        8'h17 : w_val = 8'h80;
        8'h18 : w_val = 8'h80;
        8'h19 : w_val = 8'h80;
        8'h1A : w_val = 8'h7F;
        8'h1B : w_val = 8'h7F;
        8'h1C : w_val = 8'h7F;
        8'h1D : w_val = 8'h7F;
        8'h1E : w_val = 8'h7E;
        8'h1F : w_val = 8'h7E;
        8'h20 : w_val = 8'h7E;
        8'h21 : w_val = 8'h7E;
        8'h22 : w_val = 8'h7D;
        8'h23 : w_val = 8'h7D;
        8'h24 : w_val = 8'h7D;
        8'h25 : w_val = 8'h7D;
        8'h26 : w_val = 8'h7C;
        8'h27 : w_val = 8'h7C;
        8'h28 : w_val = 8'h7C;
        8'h29 : w_val = 8'h7C;
        8'h2A : w_val = 8'h7B;
        8'h2B : w_val = 8'h7B;
        8'h2C : w_val = 8'h7B;
        8'h2D : w_val = 8'h7B;
        8'h2E : w_val = 8'h7A;
        8'h2F : w_val = 8'h7A;
        8'h30 : w_val = 8'h7A;
        8'h31 : w_val = 8'h7A;
        8'h32 : w_val = 8'h79;
        8'h33 : w_val = 8'h79;
        8'h34 : w_val = 8'h79;
        8'h35 : w_val = 8'h79;
        8'h36 : w_val = 8'h78;
        8'h37 : w_val = 8'h78;
        8'h38 : w_val = 8'h78;
        8'h39 : w_val = 8'h78;
        8'h3A : w_val = 8'h77;
        8'h3B : w_val = 8'h77;
        8'h3C : w_val = 8'h77;
        8'h3D : w_val = 8'h77;
        8'h3E : w_val = 8'h76;
        8'h3F : w_val = 8'h76;
        8'h40 : w_val = 8'h76;
        8'h41 : w_val = 8'h76;
        8'h42 : w_val = 8'h75;
        8'h43 : w_val = 8'h75;
        8'h44 : w_val = 8'h75;
        8'h45 : w_val = 8'h75;
        8'h46 : w_val = 8'h74;
        8'h47 : w_val = 8'h74;
        8'h48 : w_val = 8'h74;
        8'h49 : w_val = 8'h74;
        8'h4A : w_val = 8'h73;
        8'h4B : w_val = 8'h73;
        8'h4C : w_val = 8'h73;
        8'h4D : w_val = 8'h73;
        8'h4E : w_val = 8'h72;
        8'h4F : w_val = 8'h72;
        8'h50 : w_val = 8'h72;
        8'h51 : w_val = 8'h72;
        8'h52 : w_val = 8'h71;
        8'h53 : w_val = 8'h71;
        8'h54 : w_val = 8'h71;
        8'h55 : w_val = 8'h71;
        8'h56 : w_val = 8'h70;
        8'h57 : w_val = 8'h70;
        8'h58 : w_val = 8'h70;
        8'h59 : w_val = 8'h70;
        8'h5A : w_val = 8'h6F;
        8'h5B : w_val = 8'h6F;
        8'h5C : w_val = 8'h6F;
        8'h5D : w_val = 8'h6F;
        8'h5E : w_val = 8'h6E;
        8'h5F : w_val = 8'h6E;
        8'h60 : w_val = 8'h6E;
        8'h61 : w_val = 8'h6E;
        8'h62 : w_val = 8'h6D;
        8'h63 : w_val = 8'h6D;
        8'h64 : w_val = 8'h6D;
        8'h65 : w_val = 8'h6D;
        8'h66 : w_val = 8'h6D;
        8'h67 : w_val = 8'h6C;
        8'h68 : w_val = 8'h6C;
        8'h69 : w_val = 8'h6C;
        8'h6A : w_val = 8'h6C;
        8'h6B : w_val = 8'h6B;
        8'h6C : w_val = 8'h6B;
        8'h6D : w_val = 8'h6B;
        8'h6E : w_val = 8'h6B;
        8'h6F : w_val = 8'h6A;
        8'h70 : w_val = 8'h6A;
        8'h71 : w_val = 8'h6A;
        8'h72 : w_val = 8'h6A;
        8'h73 : w_val = 8'h69;
        8'h74 : w_val = 8'h69;
        8'h75 : w_val = 8'h69;
        8'h76 : w_val = 8'h69;
        8'h77 : w_val = 8'h68;
        8'h78 : w_val = 8'h68;
        8'h79 : w_val = 8'h68;
        8'h7A : w_val = 8'h68;
        8'h7B : w_val = 8'h67;
        8'h7C : w_val = 8'h67;
        8'h7D : w_val = 8'h67;
        8'h7E : w_val = 8'h67;
        8'h7F : w_val = 8'h66;
        8'h80 : w_val = 8'h66;
        8'h81 : w_val = 8'h66;
        8'h82 : w_val = 8'h66;
        8'h83 : w_val = 8'h65;
        8'h84 : w_val = 8'h65;
        8'h85 : w_val = 8'h65;
        8'h86 : w_val = 8'h65;
        8'h87 : w_val = 8'h65;
        8'h88 : w_val = 8'h64;
        8'h89 : w_val = 8'h64;
        8'h8A : w_val = 8'h64;
        8'h8B : w_val = 8'h64;
        8'h8C : w_val = 8'h63;
        8'h8D : w_val = 8'h63;
        8'h8E : w_val = 8'h63;
        8'h8F : w_val = 8'h63;
        8'h90 : w_val = 8'h62;
        8'h91 : w_val = 8'h62;
        8'h92 : w_val = 8'h62;
        8'h93 : w_val = 8'h62;
        8'h94 : w_val = 8'h61;
        8'h95 : w_val = 8'h61;
        8'h96 : w_val = 8'h61;
        8'h97 : w_val = 8'h61;
        8'h98 : w_val = 8'h61;
        8'h99 : w_val = 8'h60;
        8'h9A : w_val = 8'h60;
        8'h9B : w_val = 8'h60;
        8'h9C : w_val = 8'h60;
        8'h9D : w_val = 8'h5F;
        8'h9E : w_val = 8'h5F;
        8'h9F : w_val = 8'h5F;
        8'hA0 : w_val = 8'h5F;
        8'hA1 : w_val = 8'h5E;
        8'hA2 : w_val = 8'h5E;
        8'hA3 : w_val = 8'h5E;
        8'hA4 : w_val = 8'h5E;
        8'hA5 : w_val = 8'h5D;
        8'hA6 : w_val = 8'h5D;
        8'hA7 : w_val = 8'h5D;
        8'hA8 : w_val = 8'h5D;
        8'hA9 : w_val = 8'h5D;
        8'hAA : w_val = 8'h5C;
        8'hAB : w_val = 8'h5C;
        8'hAC : w_val = 8'h5C;
        8'hAD : w_val = 8'h5C;
        8'hAE : w_val = 8'h5B;
        8'hAF : w_val = 8'h5B;
        8'hB0 : w_val = 8'h5B;
        8'hB1 : w_val = 8'h5B;
        8'hB2 : w_val = 8'h5A;
        8'hB3 : w_val = 8'h5A;
        8'hB4 : w_val = 8'h5A;
        8'hB5 : w_val = 8'h5A;
        8'hB6 : w_val = 8'h5A;
        8'hB7 : w_val = 8'h59;
        8'hB8 : w_val = 8'h59;
        8'hB9 : w_val = 8'h59;
        8'hBA : w_val = 8'h59;
        8'hBB : w_val = 8'h58;
        8'hBC : w_val = 8'h58;
        8'hBD : w_val = 8'h58;
        8'hBE : w_val = 8'h58;
        8'hBF : w_val = 8'h58;
        8'hC0 : w_val = 8'h57;
        8'hC1 : w_val = 8'h57;
        8'hC2 : w_val = 8'h57;
        8'hC3 : w_val = 8'h57;
        8'hC4 : w_val = 8'h56;
        8'hC5 : w_val = 8'h56;
        8'hC6 : w_val = 8'h56;
        8'hC7 : w_val = 8'h56;
        8'hC8 : w_val = 8'h56;
        8'hC9 : w_val = 8'h55;
        8'hCA : w_val = 8'h55;
        8'hCB : w_val = 8'h55;
        8'hCC : w_val = 8'h55;
        8'hCD : w_val = 8'h54;
        8'hCE : w_val = 8'h54;
        8'hCF : w_val = 8'h54;
        8'hD0 : w_val = 8'h54;
        8'hD1 : w_val = 8'h54;
        8'hD2 : w_val = 8'h53;
        8'hD3 : w_val = 8'h53;
        8'hD4 : w_val = 8'h53;
        8'hD5 : w_val = 8'h53;
        8'hD6 : w_val = 8'h52;
        8'hD7 : w_val = 8'h52;
        8'hD8 : w_val = 8'h52;
        8'hD9 : w_val = 8'h52;
        8'hDA : w_val = 8'h52;
        8'hDB : w_val = 8'h51;
        8'hDC : w_val = 8'h51;
        8'hDD : w_val = 8'h51;
        8'hDE : w_val = 8'h51;
        8'hDF : w_val = 8'h50;
        8'hE0 : w_val = 8'h50;
        8'hE1 : w_val = 8'h50;
        8'hE2 : w_val = 8'h50;
        8'hE3 : w_val = 8'h50;
        8'hE4 : w_val = 8'h4F;
        8'hE5 : w_val = 8'h4F;
        8'hE6 : w_val = 8'h4F;
        8'hE7 : w_val = 8'h4F;
        8'hE8 : w_val = 8'h4F;
        8'hE9 : w_val = 8'h4E;
        8'hEA : w_val = 8'h4E;
        8'hEB : w_val = 8'h4E;
        8'hEC : w_val = 8'h4E;
        8'hED : w_val = 8'h4D;
        8'hEE : w_val = 8'h4D;
        8'hEF : w_val = 8'h4D;
        8'hF0 : w_val = 8'h4D;
        8'hF1 : w_val = 8'h4D;
        8'hF2 : w_val = 8'h4C;
        8'hF3 : w_val = 8'h4C;
        8'hF4 : w_val = 8'h4C;
        8'hF5 : w_val = 8'h4C;
        8'hF6 : w_val = 8'h4C;
        8'hF7 : w_val = 8'h4B;
        8'hF8 : w_val = 8'h4B;
        8'hF9 : w_val = 8'h4B;
        8'hFA : w_val = 8'h4B;
        8'hFB : w_val = 8'h4B;
        8'hFC : w_val = 8'h4A;
        8'hFD : w_val = 8'h4A;
        8'hFE : w_val = 8'h4A;
        8'hFF : w_val = 8'h4A;
       
    endcase
    end
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            y_long_d1  <= 8'd0;
            y_short_d1 <= 8'd0;
            {vs_d1, hs_d1, de_d1} <= 3'b0;
        end else begin
            // 缓存输入数据，使其与查找表输出对齐
            y_long_d1  <= i_y_long;
            y_short_d1 <= i_y_short;
            {vs_d1, hs_d1, de_d1} <= {i_vsync, i_href, i_de};
        end
    end

    //-------------------------------------------------------
    // 第二级流水线：乘法运算 (Latency: 1)
    // 公式：W*Y_long + (255-W)*Y_short
    //-------------------------------------------------------
    reg [15:0] prod_long;
    reg [15:0] prod_short;
    reg        vs_d2, hs_d2, de_d2;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            prod_long  <= 16'd0;
            prod_short <= 16'd0;
            {vs_d2, hs_d2, de_d2} <= 3'b0;
        end else begin
            prod_long  <= y_long_d1  * w_val;
            prod_short <= y_short_d1 * (8'd255 - w_val);
            
            {vs_d2, hs_d2, de_d2} <= {vs_d1, hs_d1, de_d1};
        end
    end

    //-------------------------------------------------------
    // 第三级流水线：求和并归一化 (Latency: 1)
    //-------------------------------------------------------
    reg [16:0] sum_res;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            o_y_hdr <= 8'd0;
            {o_vsync, o_href, o_de} <= 3'b0;
        end else begin
            sum_res <= prod_long + prod_short;
            
            // 右移 8 位相当于除以 256，完成 8-bit 映射
            o_y_hdr <= sum_res[15:8];
            
            {o_vsync, o_href, o_de} <= {vs_d2, hs_d2, de_d2};
        end
    end

endmodule
