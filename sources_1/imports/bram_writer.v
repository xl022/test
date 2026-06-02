module bram_writer (
    input  wire        clk_25m,
    input  wire        rst_n,
    // 来自SDRAM读FIFO
    input  wire [15:0] fifo_rd_data,   // O_fifo_rd_data
    output reg         fifo_rd_req,    // 接 I_fifo_rd_req
    // 帧同步（用摄像头场同步）
    input  wire        frame_vsync,    // 例如 cmos_frame_vsync
    // BRAM写端口
    output reg [18:0]  bram_wr_addr,
    output reg         bram_wr_en,
    output reg [15:0]  bram_wr_data
);
    reg [18:0] addr_cnt;
    reg        writing;

    always @(posedge clk_25m or negedge rst_n) begin
        if (!rst_n) begin
            addr_cnt <= 0;
            writing <= 0;
            fifo_rd_req <= 0;
            bram_wr_en <= 0;
        end else begin
            // 帧同步上升沿开始新一帧写入
            if (frame_vsync) begin
                addr_cnt <= 0;
                writing <= 1;
            end

            if (writing) begin
                fifo_rd_req <= 1'b1;               // 持续请求数据
                // 假设数据在请求后下一拍有效
                bram_wr_en   <= 1'b1;
                bram_wr_data <= fifo_rd_data;
                bram_wr_addr <= addr_cnt;
                addr_cnt     <= addr_cnt + 1;
                if (addr_cnt == 307199)            // 写完一帧
                    writing <= 0;
            end else begin
                fifo_rd_req <= 1'b0;
                bram_wr_en <= 1'b0;
            end
        end
    end
endmodule