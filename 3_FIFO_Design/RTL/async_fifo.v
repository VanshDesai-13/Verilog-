`timescale 1ns / 1ps

module async_fifo(
    input wr_clk,rd_clk,rst,wr_en,rd_en,[7:0] wr_data,output reg [7:0] rd_data,reg full,reg empty
    );
    reg [7:0] mem[0:7];
    
    reg [3:0] wr_pntr,wr_pntr_g;
    reg [3:0] rd_pntr,rd_pntr_g;
    
    wire [3:0] wr_pntr_next,wr_pntr_next_g;
    wire [3:0] rd_pntr_next,rd_pntr_next_g;
    wire full_next,empty_next;
    
    reg [3:0] wr_pntr_g_ff1,wr_pntr_g_ff2;
    reg [3:0] rd_pntr_g_ff1,rd_pntr_g_ff2;
    
    //write clock domain
    wire wr_fire= wr_en && !full;
    assign wr_pntr_next= wr_pntr + {{3{1'b0}},wr_fire};
    assign wr_pntr_next_g= wr_pntr_next ^ (wr_pntr_next >> 1);
    
    assign full_next= (wr_pntr_next_g == {~(rd_pntr_g_ff2[3:2]),rd_pntr_g_ff2[1:0]});
    
    always@(posedge wr_clk) begin
    if(rst) begin
    wr_pntr <= 4'b0000;
    wr_pntr_g <=4'b0000;
    full <= 1'b0;
    end
    else
    begin
    if(wr_fire)
    mem[wr_pntr[2:0]]<= wr_data;
    wr_pntr <= wr_pntr_next;
    wr_pntr_g <= wr_pntr_next_g;
    full <= full_next;
    end
    end 
    
    wire rd_fire= rd_en && !empty;
    assign rd_pntr_next= rd_pntr+ {{3{1'b0}},rd_fire};       
    assign rd_pntr_next_g=rd_pntr_next ^ (rd_pntr_next >>1);
    
    assign empty_next= (rd_pntr_next_g == wr_pntr_g_ff2);
    
    always@(posedge rd_clk) begin
    if(rst) begin
    rd_pntr<=4'b0000;
    rd_pntr_g<=4'b0000;
    empty<=1'b0;
    end
    else
    begin
    if(rd_fire)
    rd_data<= mem[rd_pntr[2:0]];
    rd_pntr<=rd_pntr_next;
    rd_pntr_g<=rd_pntr_next_g;
    empty<=empty_next;
    end
    end
    
    always@(posedge rd_clk) begin
    if (rst) begin
    wr_pntr_g_ff1<= 4'b0000;
    wr_pntr_g_ff2<= 4'b0000;
    end
    else begin
    wr_pntr_g_ff1<= wr_pntr_g;
    wr_pntr_g_ff2<= wr_pntr_g_ff1;
    end
    end
    
    always@(posedge wr_clk) begin
    if (rst) begin
    rd_pntr_g_ff1<= 4'b0000;
    rd_pntr_g_ff2<= 4'b0000;
    end
    else begin
    rd_pntr_g_ff1<= rd_pntr_g;
    rd_pntr_g_ff2<= rd_pntr_g_ff1;
    end
    end
    
endmodule
