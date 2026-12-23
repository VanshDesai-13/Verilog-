`timescale 1ns / 1ps

 module async_fifo_tb(
    );
   reg wr_clk=0,rd_clk=0,rst=1,wr_en=0,rd_en=0;
   reg [7:0] wr_data=0;
   wire [7:0] rd_data;wire full,empty;
   integer i;
   
   async_fifo dut(wr_clk,rd_clk,rst,wr_en,rd_en,wr_data,rd_data,full,empty);
   
   always #5 wr_clk=~wr_clk;
   always #8 rd_clk=~rd_clk;
   
   initial begin
   
   repeat(2) @(posedge rd_clk); // Holding reset high for 2 read clock cycles
   @(negedge rd_clk);
   rst=0;                       // reset low
   
   // Filling Dual Port Memory with 8 values (10,20,...80)
   for(i=1;i<=8;i=i+1) begin
   @(negedge wr_clk)
   wr_en=1;
   wr_data=10*i;
   end
   
   @(negedge wr_clk)
   wr_en=0;
   $display("After 8 write operations: full= %b (Expected=1)",full);
   
   // One extra write even after full (Should be ignored)
   wr_data=8'd90;
   wr_en=1;
   @(negedge wr_clk)
   wr_en=0;
   
   // Read operations to read all 8 locations
   repeat(4) @(posedge rd_clk); // To sync wr_pntr with rd_clk 
   for(i =1;i<=8;i=i+1) begin
   @(negedge rd_clk);
   rd_en=1;
   @(posedge rd_clk);  
   #1;                 // Wait for data to be updated
   
   if(rd_data == i*10)
    $display("Success: Read %0d",rd_data);
    else
    $display("Failure: Read %0d (Expected: %0d)",rd_data,10*i);
   end
   @(negedge rd_clk);
   rd_en=0;
    $display("After 8 read operations: empty= %b (Expected=1)",empty);
   
   // Wrap around check (Four more data written)
   repeat(4) @(posedge wr_clk); // Wait for syncing rd_ptr with wr_clk
   for(i=1;i<=4;i=i+1) begin
   @(negedge wr_clk);
   wr_en=1;
   wr_data=i+100;
   end
   
   @(negedge wr_clk)
   wr_en=0;
   
   // Reading those four data again
   repeat(4) @(posedge rd_clk); // To sync wr_pntr with rd_clk
   for (i=1;i<=4;i=i+1) begin
   @(negedge rd_clk);
   rd_en=1;
   @(posedge rd_clk);
   #1;
   if(rd_data== i+100)
   $display("Success: Read %0d",rd_data);
   else
   $display("Failure: Read %0d (Expected %0d)",rd_data,100+i);
   end

    @(negedge rd_clk);
    rd_en=0;
       
    #20;
    $finish;
    end
    
   
endmodule
