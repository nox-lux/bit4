(* top *) module cpu_top(
  (* iopad_external_pin, clkbuf_inhibit *) input clk,
  (* iopad_external_pin *) output uart_tx,
  (* iopad_external_pin *) output uart_tx_en,
  (* iopad_external_pin *) output led,
  (* iopad_external_pin *) output led_en,
  (* iopad_external_pin *) output clk_en
);
  reg [23:0] por_count=0;
  reg reset=1;
  wire [3:0] out_value, acc_value;
  wire overflow;
  wire out_valid, halted;
  wire tx_busy;
  wire tx_start=out_valid & ~tx_busy;
  assign clk_en=1'b1; assign uart_tx_en=1'b1; assign led_en=1'b1;
  assign led=halted;
  always @(posedge clk) begin
    if(reset) begin
      if(por_count==24'd500000) reset<=0;
      else por_count<=por_count+1'b1;
    end
  end
  cpu_core cpu(.clk(clk),.reset(reset),.out_value(out_value),.out_valid(out_valid),.halted(halted),.acc_value(acc_value),.overflow(overflow));
  uart_tx #(.CLKS_PER_BIT(434)) transmitter(.clk(clk),.reset(reset),.start(tx_start),.data({4'b0,out_value}),.tx(uart_tx),.busy(tx_busy));
endmodule
