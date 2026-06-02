`timescale 1 ps/ 1 ps
//////////////////////////////////////////////////////////////////////////////////
// Company:
// Engineer:
//
// Create Date: 03-11-2026 21:56:48
// Design Name:
// Module Name: vga_dri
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
/////////////////////////////////////////////////////////////////////////////////


module vga_dri(
    input               mode,
    input               vga_clk,      //VGAģ      ʱ  
    input               rst_n,        //  λ ź 
    input   [15:0]      pixel_data,   //   ص     
    input   [3:0]       vip_choose,
    input                start_disp,
    input   [11:0]C_DST_IMG_WIDTH ,
    input   [11:0]C_DST_IMG_HEIGHT,
    output  reg         data_req,   //       ص   ɫ         
    output  reg [12:0]  pixel_xpos,   //   ص      
    output  reg [12:0]  pixel_ypos,   //   ص       
    output              out_vsync,    //֡  λ      Ч 
	output 	reg	[12:0]		h_cnt,
	output  reg	[12:0]		v_cnt,
	output  reg vga_de,
    //RGB vga ӿ                           
    output              vga_hs,       //VGA   ͬ   ź 
    output              vga_vs,       //VGA   ͬ   ź 

    output  [15:0]      vga_rgb      //VGA RGB565  ɫ     
);
                                                       
   /* //parameter define  
    //640*480
    parameter  H_SYNC   =  11'd96;    //  ͬ  
    parameter  H_BACK   =  11'd48;     //    ʾ    
    parameter  H_DISP   =  11'd640;    //    Ч    
    parameter  H_FRONT  =  11'd16;     //    ʾǰ  
    parameter  H_TOTAL  =  11'd800;   //  ɨ      
       
    parameter  V_SYNC   =  11'd2;      //  ͬ  
    parameter  V_BACK   =  11'd33;     //    ʾ    
    parameter  V_DISP   =  11'd480;    //    Ч    
    parameter  V_FRONT  =  11'd10;     //    ʾǰ  
    parameter  V_TOTAL  =  11'd525;    //  ɨ         
    */
    /*
  //1280*720 60hz
    parameter  H_SYNC   =  11'd40;    //  ͬ  
    parameter  H_BACK   =  11'd220;     //    ʾ    
    parameter  H_DISP   =  11'd1280;    //    Ч    
    parameter  H_FRONT  =  11'd110;     //    ʾǰ  
    parameter  H_TOTAL  =  11'd1650;   //  ɨ      
     
    parameter  V_SYNC   =  11'd5;      //  ͬ  
    parameter  V_BACK   =  11'd20;     //    ʾ    
    parameter  V_DISP   =  11'd720;    //    Ч    
    parameter  V_FRONT  =  11'd5;     //    ʾǰ  
    parameter  V_TOTAL  =  11'd750;    //  ɨ       
    
*/
  /*  //1280*720 50hz
    parameter  H_SYNC   =  11'd40;    //  ͬ  
    parameter  H_BACK   =  11'd440;     //    ʾ    
    parameter  H_DISP   =  11'd1280;    //    Ч    
    parameter  H_FRONT  =  11'd220;     //    ʾǰ  
    parameter  H_TOTAL  =  11'd1980;   //  ɨ      
     
    parameter  V_SYNC   =  11'd5;      //  ͬ  
    parameter  V_BACK   =  11'd20;     //    ʾ    
    parameter  V_DISP   =  11'd720;    //    Ч    
    parameter  V_FRONT  =  11'd5;     //    ʾǰ  
    parameter  V_TOTAL  =  11'd750; 
    */
    //wire define
    
    wire        vga_en ;
    wire        hs_w    ;
    wire        vs_w    ;
     //     Ĵ              
    reg [15:0]pixel_data_sync1;
    reg [15:0]pixel_data_sync2;
    reg vga_hs_reg;
    reg vga_vs_reg;
    reg [15:0] vga_rgb_reg;
    
    reg [10:0]H_SYNC; 
    reg [10:0]H_BACK; 
    reg [10:0]H_DISP; 
    reg [10:0]H_FRONT;
    reg [10:0]H_TOTAL;
    reg [10:0]V_SYNC; 
    reg [10:0]V_BACK; 
    reg [10:0]V_DISP; 
    reg [10:0]V_FRONT;
    reg [10:0]V_TOTAL;
  
    reg mode_sync;
    always @(posedge vga_clk) begin
        if(v_cnt == 0 && h_cnt == 0) // 只在一帧开始时更新模式
            mode_sync <= mode;
end
    always @(posedge vga_clk or negedge rst_n) begin
        if(!rst_n)begin
            H_SYNC   <=11'd40;   
            H_BACK   <=11'd220;  
            H_DISP   <=11'd1280; 
            H_FRONT  <=11'd110;  
            H_TOTAL  <=11'd1650; 
        
            V_SYNC   <=11'd5;   
            V_BACK   <=11'd20;  
            V_DISP   <=11'd720; 
            V_FRONT  <=11'd5;   
            V_TOTAL  <=11'd750; 
        end 
         else if(mode_sync==1'b0)begin
            H_SYNC   <=11'd40;   
            H_BACK   <=11'd220;  
            H_DISP   <=11'd1280; 
            H_FRONT  <=11'd110;  
            H_TOTAL  <=11'd1650; 
        
            V_SYNC   <=11'd5;   
            V_BACK   <=11'd20;  
            V_DISP   <=11'd720; 
            V_FRONT  <=11'd5;   
            V_TOTAL  <=11'd750; 
        end else 
        if(mode_sync==1'b1)begin
            H_SYNC   <=11'd40;   
            H_BACK   <=11'd440;  
            H_DISP   <=11'd1280; 
            H_FRONT  <=11'd220;  
            H_TOTAL  <=11'd1980; 

            V_SYNC   <=11'd5;  
            V_BACK   <=11'd20; 
            V_DISP   <=11'd720;
            V_FRONT  <=11'd5;  
            V_TOTAL  <=11'd750;
        end
        else begin
            H_SYNC   <=11'd40;   
            H_BACK   <=11'd220;  
            H_DISP   <=11'd1280; 
            H_FRONT  <=11'd110;  
            H_TOTAL  <=11'd1650; 
        
            V_SYNC   <=11'd5;   
            V_BACK   <=11'd20;  
            V_DISP   <=11'd720; 
            V_FRONT  <=11'd5;   
            V_TOTAL  <=11'd750; 
        end
    end

    
       always @(posedge vga_clk or negedge rst_n) begin
        if(!rst_n) begin
            pixel_data_sync1 <= 16'd0;
            pixel_data_sync2 <= 16'd0;
        end else begin
            pixel_data_sync1 <= pixel_data;
            pixel_data_sync2 <= pixel_data_sync1;
        end
    end


    always @(posedge vga_clk or negedge rst_n) begin
        if(!rst_n) begin
            vga_hs_reg  <= 1'b0; 
            vga_vs_reg  <= 1'b0;
            vga_rgb_reg <= 16'd0;
        end else begin
            vga_hs_reg  <= hs_w;
            vga_vs_reg  <= vs_w;
        //if(mode_sync==1'b0)
            vga_rgb_reg <= (data_req&& pixel_xpos>13'd10 &&pixel_ypos>13'd2 ) ? pixel_data_sync2 : 16'd0; 
        /*else if(mode_sync==1'b1)    
         vga_rgb_reg <= (data_req&& pixel_xpos>13'd10 &&  pixel_ypos>13'd35) ? pixel_data_sync2 : 16'd0; */
           /* vga_rgb_reg <= ((h_cnt >= H_SYNC + H_BACK  && h_cnt < H_SYNC + H_BACK +H_DISP )
			&&((v_cnt >= V_SYNC + V_BACK  ) && (v_cnt < V_SYNC + V_BACK +V_DISP))) ? pixel_data : 16'd0; */
        end
    end


    //       ļĴ    ź         ˿ 
    assign vga_hs  = vga_hs_reg;
    assign vga_vs  = vga_vs_reg;
    assign vga_rgb = vga_en?vga_rgb_reg:0;

   
   //        ߼     ԭʼ   ڲ  ź  (w   β     wire)
    assign hs_w = (h_cnt >= H_SYNC) ? 1'b1 : 1'b0; 
    assign vs_w = (v_cnt >= V_SYNC) ? 1'b1 : 1'b0;

    assign vga_en = ((h_cnt >= H_SYNC + H_BACK) && (h_cnt < H_SYNC + H_BACK + H_DISP)
                      && (v_cnt >= V_SYNC + V_BACK) && (v_cnt < V_SYNC + V_BACK + V_DISP)) 
                      ? 1'b1 : 1'b0;
     
    //֡  λ      Ч               
    assign out_vsync = ((h_cnt <= 100) && (v_cnt == 1)) ? 1'b1 : 1'b0;
 
    //   ص     
    always@ (posedge vga_clk or negedge rst_n) begin
        if(!rst_n)
            pixel_xpos <= 13'd0;
        else if(data_req)
            pixel_xpos <= h_cnt + 2'd2 - H_SYNC - H_BACK -((H_DISP-C_DST_IMG_WIDTH)>>1);
        else 
            pixel_xpos <= 13'd0;
    end
           
    always@ (posedge vga_clk or negedge rst_n) begin
        if(!rst_n)
            pixel_ypos <= 13'd0;
        else if(v_cnt >= V_SYNC + V_BACK  +((V_DISP-C_DST_IMG_HEIGHT)>>1) && v_cnt < V_SYNC + V_BACK +((V_DISP+C_DST_IMG_HEIGHT)>>1))
            pixel_ypos <= v_cnt + 1'b1 - (V_SYNC + V_BACK)- ((V_DISP-C_DST_IMG_HEIGHT)>>1) ;
        else 
            pixel_ypos <= 13'd0;
    end

    //    ʹ   ź         
    always@ (posedge vga_clk or negedge rst_n) begin
        if(!rst_n)  
            vga_de <= 1'b0;
        else
            vga_de <= data_req;
    end
                      
    //       ص   ɫ          
    always@ (posedge vga_clk or negedge rst_n) begin
        if(!rst_n)  
            data_req <= 1'b0;
        else if((h_cnt >= H_SYNC + H_BACK - 2'd1+((H_DISP-C_DST_IMG_WIDTH)>>1)) && (h_cnt < H_SYNC + H_BACK + ((H_DISP+C_DST_IMG_WIDTH)>>1) - 2'd1)
                 && (v_cnt >= V_SYNC + V_BACK + ((V_DISP-C_DST_IMG_HEIGHT)>>1)) && (v_cnt < V_SYNC + V_BACK + ((V_DISP+C_DST_IMG_HEIGHT)>>1)))
        /*else if((h_cnt >= H_SYNC + H_BACK - 2'd1) && (h_cnt < H_SYNC + H_BACK +H_DISP  - 2'd1)
                 && (v_cnt >= V_SYNC + V_BACK ) && (v_cnt < V_SYNC + V_BACK +V_DISP))*/
            data_req <= 1'b1;
        else
            data_req <= 1'b0;
    end

   
    always@ (posedge vga_clk or negedge rst_n) begin
        if(!rst_n) 
            h_cnt <= 11'd0;
        else begin
            if(start_disp)begin
            if(h_cnt == H_TOTAL - 1'b1)
                h_cnt <= 11'd0;
            else
                h_cnt <= h_cnt + 1'b1;   
            end        
        end
    end


    always@ (posedge vga_clk or negedge rst_n) begin
        if(!rst_n) 
            v_cnt <= 11'd0;
        else begin
            if((h_cnt == H_TOTAL - 1'b1)&&(start_disp))begin
                if(v_cnt == V_TOTAL - 1'b1)
                    v_cnt <= 11'd0;
                else
                    v_cnt <= v_cnt + 1'b1;    
            end
        end    
    end

    

    
endmodule