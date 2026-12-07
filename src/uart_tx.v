module uart_tx #(parameter CLKS_PER_BIT=434)(input clk,input reset,input start,input [7:0] data,
                output reg tx, output reg busy);
  reg [9:0] frame; reg [3:0] bit_index; reg [15:0] count;
  always @(posedge clk) begin
    if(reset) begin tx<=1'b1; busy<=0; frame<=10'h3ff; bit_index<=0; count<=0; end
    else if(!busy) begin
      tx<=1'b1;
      if(start) begin frame<={1'b1,data,1'b0}; busy<=1; bit_index<=0; count<=0; tx<=0; end
    end else if(count==CLKS_PER_BIT-1) begin
      count<=0;
      if(bit_index==9) begin busy<=0; tx<=1; end
      else begin bit_index<=bit_index+1'b1; tx<=frame[bit_index+1]; end
    end else count<=count+1'b1;
  end
endmodule
