module data_loader#(
	//	Setting up default timing
	parameter 	H_FRONT	= 12'd1,
			H_SYNC 	=  12'd1,
			H_BACK 	= 12'd1  ,
			H_DISP	= 12'd640,
			H_TOTAL	= 12'd643,
						
			V_FRONT	= 12'd1,
			V_SYNC 	= 12'd1,
			V_BACK 	= 12'd2,
			V_DISP 	= 12'd480,
			V_TOTAL	= 12'd484,
			DATA_WIDTH 	= 11'd24  
/*parameter	DATA_WIDTH 	= 11'd24 ,  
    		  H_SYNC   =  11'd96,   
               H_BACK   =  11'd48,   
               H_DISP   =  11'd640,  
               H_FRONT  =  11'd16,   
               H_TOTAL  =  11'd800, 
               
               V_SYNC   =  11'd2,    
               V_BACK   =  11'd33,   
               V_DISP   =  11'd480,  
               V_FRONT  =  11'd10,   
               V_TOTAL  =  11'd525 */
)(  	
	//global clocks
	//input clk_x27,
	input					    clk,			//system clock
	input					    rst_n,     		//sync reset

	input                       fifo_in_req,
	input                       frame_sync,
	output reg			        data_hs,	    	//lcd horizontal sync
	output reg			        data_vs,	    	//lcd vertical sync
	output reg			        data_en,			//lcd display enable
	output	[DATA_WIDTH-1:0]	data_rgb,		//lcd display data

	//user interface
	output reg			        data_re0q,	//lcd data request

	input 	[DATA_WIDTH-1:0]	data_data		//lcd data

	
);	 
reg [13:0] hcnt; 
reg [11:0] vcnt;
wire [23:0]fake_data;
assign fake_data = (hcnt < H_SYNC + H_BACK + H_DISP/2)? 
				   
				   ((vcnt < V_SYNC + V_BACK + V_DISP/2)? 24'hFFFFFF : 24'h00FF00)
					:
				   ((vcnt < V_SYNC + V_BACK + V_DISP/2)? 24'h0000FF : 24'hFF0000);
				   

/*
parameter WHITE   = 24'hffffff   ;
parameter CYAN    = 24'h00ffff   ;
parameter YELLOW  = 24'hffff00   ;
parameter MAGENTA = 24'hff00ff   ;
parameter BLUE    = 24'h0000ff   ;
parameter GREEN   = 24'h00ff00   ;
parameter RED     = 24'hff0000   ;
parameter BLACK   = 24'h000000   ;
*/




/*******************************************
		SYNC--BACK--DISP--FRONT
*******************************************/
//------------------------------------------

reg order_mes;

// ---------------------------------------------------------
// 1. 修改 h_sync counter
// ---------------------------------------------------------
always @ (posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        hcnt <= 12'd0;
        order_mes <= 0;
        data_hs <= 1'b0;
    end else if (frame_sync) begin
        // 🌟 收到外部同步，开始新的一帧
        hcnt <= 12'd0;     
        order_mes <= 0; 
        data_hs <= 1'b0;
    end else begin
        if(fifo_in_req) begin
            order_mes <= 1;
        end 
        if(order_mes) begin
            // 🌟 【核心修改】：如果当前已经在帧的最右下角盲区，停住不走，等待 frame_sync
            if(hcnt == H_TOTAL - 1'b1 && vcnt == V_TOTAL - 1'b1) begin
                hcnt <= hcnt; // 停滞
            end else if(hcnt < H_TOTAL - 1'b1) begin                 
                hcnt <= hcnt + 1'b1;
            end else begin
                hcnt <= 12'd0;
                order_mes <= 0;
            end
            data_hs <= ((hcnt <= H_SYNC - 1'b1) ? 1'b0 : 1'b1);
        end
    end
end 

// ---------------------------------------------------------
// 2. 修改 v_sync counter
// ---------------------------------------------------------
always@(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        vcnt <= 12'b0;
        data_vs <= 1'b0;
    end else if (frame_sync) begin
        // 🌟 同步信号到来，产生可靠、完美的下降沿
        vcnt <= 12'b0;     
        data_vs <= 1'b0;
    end else if(hcnt == H_TOTAL - 1'b1 && order_mes) begin
        if(vcnt < V_TOTAL - 1'b1)       
            vcnt <= vcnt + 1'b1;
        else
            vcnt <= vcnt;  // 🌟【核心修改】：不再自动清零，保持在 V_TOTAL-1 等待 frame_sync
            
        data_vs <= (vcnt <= V_SYNC - 1'b1) ? 1'b0 : 1'b1;
    end
end


//-----------------------------------------
reg     [DATA_WIDTH-1:0]  r_data_rgb = 0; 
always@(posedge clk) begin
	data_en		<=	(hcnt >= H_SYNC + H_BACK  && hcnt < H_SYNC + H_BACK + H_DISP) &&
						(vcnt >= V_SYNC + V_BACK  && vcnt < V_SYNC + V_BACK + V_DISP) 
						? 1'b1 : 1'b0;
    r_data_rgb 	<= 	data_data;
/*if(data_re0q) begin
        if((hcnt >= H_SYNC + H_BACK) && (hcnt < H_SYNC + H_BACK + 12'd160))
            r_data_rgb <= RED;
        else if((hcnt >= H_SYNC + H_BACK + 12'd160) && (hcnt < H_SYNC + H_BACK + 12'd320))
            r_data_rgb <= BLUE; 
        else if((hcnt >= H_SYNC + H_BACK + 12'd320) && (hcnt < H_SYNC + H_BACK + 12'd480))
            r_data_rgb <= YELLOW;
        else if((hcnt >= H_SYNC + H_BACK + 12'd480) && (hcnt < H_SYNC + H_BACK + 12'd640))
            r_data_rgb <= GREEN;
        else
            r_data_rgb <= BLACK;  // 可选：默认黑色
    end  */
end 
assign data_rgb = data_en ? r_data_rgb : 0; 

//------------------------------------------
//ahead x clock
localparam	H_AHEAD = 	12'd1;

//	Standard FIFO Request Port
 always@(posedge clk) begin
	data_re0q	<=	(hcnt >= H_SYNC + H_BACK - H_AHEAD && hcnt < H_SYNC + H_BACK + H_DISP - H_AHEAD) &&
						 (vcnt >= V_SYNC + V_BACK && vcnt < V_SYNC + V_BACK + V_DISP) 
						 ? 1'b1 : 1'b0;
end


endmodule