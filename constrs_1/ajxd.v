module ajxd(
    input clk,
    input rst_n,
    input key,
    output reg press_flag,
    output reg reset_flag,
    output reg key_state
    );
    
    reg [1:0]r_key;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            r_key<=2'b11;
        end
        else begin
            r_key[1:0]<={r_key[0],key};
        end
    end
        
    wire pedge;
    wire nedge;
    
    assign pedge = (r_key==2'b01);
    assign nedge = (r_key==2'b10);
    
    reg [1:0]state;
    reg [19:0]cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state<=0;
            cnt<=0;
            press_flag<=0;
            reset_flag<=0;
            key_state<=0;
        end
        else begin
            case (state)
                0:begin
                    reset_flag<=0;
                    if (pedge) begin
                        state<=1;
                    end
                    else begin
                        state<=0;
                        key_state<=0;
                    end
                end
                1:begin
                    if (cnt==999999) begin
                        state<=2;
                        cnt<=0;
                        press_flag<=1;
                        key_state<=1;
                    end
                    else if (nedge&&cnt<999999) begin
                        state<=0;
                        cnt<=0;
                    end
                    else begin
                        cnt<=cnt+1;
                    end
                end
                2:begin
                    press_flag<=0;
                    if(nedge)begin
                        state<=3;
                    end
                    else begin
                        state<=2;
                        key_state<=1;
                    end
                end
                3:begin
                    if(cnt==999999)begin
                        state<=0;
                        cnt<=0;
                        reset_flag<=1;
                        key_state<=0;
                    end 
                    else if(pedge&&cnt<999999)begin
                        state<=2;
                        cnt<=0;
                    end
                    else begin
                        cnt<=cnt+1;
                    end  
                end
            endcase
        end
    end  
endmodule
