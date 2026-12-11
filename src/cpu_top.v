(* top *) module cpu_top(
  (* iopad_external_pin, clkbuf_inhibit *) input clk,
  (* iopad_external_pin *) input uart_pad_in,
  (* iopad_external_pin *) output uart_tx,
  (* iopad_external_pin *) output uart_tx_en,
  (* iopad_external_pin *) output led,
  (* iopad_external_pin *) output led_en,
  (* iopad_external_pin *) output clk_en
);
  assign clk_en=1'b1;
  assign uart_tx_en=1'b0;
  assign led_en=1'b1;
  // Leave the selected interconnect pad as an input and show its level on the FPGA LED.
  assign uart_tx=1'b0;
  assign led=uart_pad_in;
endmodule
