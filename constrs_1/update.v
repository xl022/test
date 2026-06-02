`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-11-2026 20:43:23
// Design Name:
// Module Name: update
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


module update(
	input		clk,
	input		rst_n,
	input		vsync,
	output reg	up_date
	);
	
	reg 	[1:0]	vsync_r;
	reg     [7:0]	cnt;

	always @(posedge clk or negedge rst_n) begin//¼ì²âvsyncµÄÉÏÉýÑØ
		if (!rst_n) begin
			vsync_r<=2'b0;
		end
		else begin
			vsync_r<={vsync_r[0],vsync};
		end
	end

	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			cnt<=8'd0;
		end
		else if (vsync_r<=2'b01) begin
			cnt<=8'd0;
		end
		else if (up_date==1'b1) begin
			cnt<=cnt+1'b1;
		end
		else if (cnt==8'hff) begin
			cnt<=cnt;
		end
		else begin
			cnt<=cnt;
		end
	end

	always @(posedge clk or negedge rst_n) begin
		if (!rst_n) begin
			up_date<=1'b0;
		end
		else if (vsync_r<=2'b01) begin
			up_date<=1'b1;
		end
		else if (cnt==8'hff) begin
			up_date<=1'b0;
		end
		else begin
			up_date<=up_date;
		end
	end
	
endmodule