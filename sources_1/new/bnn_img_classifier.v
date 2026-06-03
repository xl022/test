/* Module: bnn_img_classifier
 * Description: Captures grayscale frame, downsamples to 16x16, binarizes,
 *              and runs through BNN net16 for classification.
 *              Outputs class result at end of each frame.
 *
 * Downsample: from 640x480 to 16x16, step = 40 (h), 30 (v)
 * Counts pixels using de + hsync signals.
 * Binarize: pixel >= threshold ? 1 : 0
 */

module bnn_img_classifier
(
    input  wire        clk,
    input  wire        rst_n,

    // Grayscale pixel stream (from rgb2ycbcr)
    input  wire [7:0]  img_y,
    input  wire        post_video_vsync,
    input  wire        post_video_hsync,
    input  wire        post_video_de,

    // Configuration
    input  wire [7:0]  bin_threshold,   // Binarization threshold (default 128)

    // BNN input image buffer output (for debug/monitoring)
    output wire [255:0] bnn_input_img,

    // Classification result (valid at frame end)
    output reg [27:0] class_result,
    output reg         result_valid     // pulses high for 1 cycle at frame end
);

    //----------------------------------------------------------------------
    // Pixel position counters
    //----------------------------------------------------------------------
    reg [10:0] h_cnt;   // horizontal pixel counter (0-639)
    reg [10:0] v_cnt;   // vertical line counter (0-479)
    reg        vsync_d0, vsync_d1;
    wire       vsync_pos, vsync_neg;
    reg        hsync_d0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            vsync_d0 <= 1'b0;
            vsync_d1 <= 1'b0;
            hsync_d0 <= 1'b0;
        end else begin
            vsync_d0 <= post_video_vsync;
            vsync_d1 <= vsync_d0;
            hsync_d0 <= post_video_hsync;
        end
    end
    assign vsync_pos = ~vsync_d1 & vsync_d0;  // rising edge
    assign vsync_neg = vsync_d1 & ~vsync_d0;  // falling edge

    // When hsync goes low -> end of line
    wire hsync_falling = hsync_d0 & ~post_video_hsync;

    // Counter logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            h_cnt <= 11'd0;
            v_cnt <= 11'd0;
        end else if (vsync_pos) begin
            // Start of new frame
            h_cnt <= 11'd0;
            v_cnt <= 11'd0;
        end else if (post_video_de) begin
            if (hsync_falling) begin
                // End of line: reset h_cnt, inc v_cnt
                h_cnt <= 11'd0;
                v_cnt <= v_cnt + 11'd1;
            end else begin
                h_cnt <= h_cnt + 11'd1;
            end
        end
    end

    //----------------------------------------------------------------------
    // Downsample and binarize
    // Sample when h_cnt % 40 == 0 and v_cnt % 30 == 0
    // 40*16=640, 30*16=480 -> covers full frame
    //----------------------------------------------------------------------
    wire sample_pixel;
    assign sample_pixel = post_video_de && 
                          (h_cnt[5:0] == 6'd0) && (h_cnt < 11'd640) &&
                          (v_cnt[4:0] == 5'd0) && (v_cnt < 11'd480);

    reg [3:0] buf_waddr_x, buf_waddr_y;
    reg [255:0] img_buf;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            img_buf <= {256{1'b0}};
            buf_waddr_x <= 4'd0;
            buf_waddr_y <= 4'd0;
        end else begin
            if (vsync_pos) begin
                // Reset write pointer for new frame
                buf_waddr_x <= 4'd0;
                buf_waddr_y <= 4'd0;
            end else if (sample_pixel) begin
                img_buf[{buf_waddr_y,buf_waddr_x}] <= (img_y >= bin_threshold) ? 1'b1 : 1'b0;
                if (buf_waddr_x == 4'd15) begin
                    buf_waddr_x <= 4'd0;
                    if (buf_waddr_y == 4'd15) begin
                        buf_waddr_y <= 4'd0;
                    end else begin
                        buf_waddr_y <= buf_waddr_y + 4'd1;
                    end
                end else begin
                    buf_waddr_x <= buf_waddr_x + 4'd1;
                end
            end
        end
    end

    assign bnn_input_img = img_buf;

    //----------------------------------------------------------------------
    // BNN instantiation (combinational)
    //----------------------------------------------------------------------
    wire [27:0] bnn_result;
    bnn_net16_top u_bnn (
        .layer_i (img_buf),
        .layer_o (bnn_result)
    );

    //----------------------------------------------------------------------
    // Latch result at frame end
    //----------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            class_result <= {4{7'b0}};
            result_valid <= 1'b0;
        end else begin
            result_valid <= 1'b0;
            if (vsync_neg) begin
                class_result <= bnn_result;
                result_valid <= 1'b1;
            end
        end
    end

endmodule
