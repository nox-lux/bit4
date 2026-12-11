// Small autonomous 4-bit CPU with a fixed demonstration ROM.
module cpu_core(
  input clk,
  input reset,
  output reg [3:0] out_value,
  output reg out_valid,
  output reg halted,
  output reg [3:0] acc_value,
  output reg overflow
);
  reg [7:0] pc;
  reg [7:0] ir;
  reg [1:0] state;

  localparam FETCH   = 2'd0;
  localparam EXECUTE = 2'd1;
  localparam SEND    = 2'd2;
  localparam HALT    = 2'd3;

  wire [3:0] opcode = ir[7:4];
  wire [3:0] operand = ir[3:0];
  wire [4:0] add_result = {1'b0, acc_value} + {1'b0, operand};
  wire [4:0] sub_result = {1'b0, acc_value} + {1'b0, ~operand} + 5'd1;

  function [7:0] rom(input [7:0] address);
    begin
      case (address)
        8'd0: rom = 8'h09;
        8'd1: rom = 8'h15;
        8'd2: rom = 8'h30;
        8'd3: rom = 8'h23;
        8'd4: rom = 8'h30;
        8'd5: rom = 8'h2f;
        8'd6: rom = 8'h30;
        8'd7: rom = 8'hf0;
        default: rom = 8'hf0;
      endcase
    end
  endfunction

  always @(posedge clk) begin
    if (reset) begin
      pc <= 0;
      ir <= 0;
      state <= FETCH;
      out_value <= 0;
      out_valid <= 0;
      halted <= 0;
      acc_value <= 0;
      overflow <= 0;
    end else begin
      out_valid <= 0;
      case (state)
        FETCH: begin
          ir <= rom(pc);
          pc <= pc + 1'b1;
          state <= EXECUTE;
        end

        EXECUTE: begin
          case (opcode)
            4'h0: begin
              acc_value <= operand;
              state <= FETCH;
            end
            4'h1: begin
              acc_value <= add_result[3:0];
              overflow <= add_result[4];
              state <= FETCH;
            end
            4'h2: begin
              acc_value <= sub_result[3:0];
              overflow <= sub_result[4];
              state <= FETCH;
            end
            4'h3: begin
              out_value <= acc_value;
              state <= SEND;
            end
            4'hf: begin
              halted <= 1;
              state <= HALT;
            end
            default: state <= FETCH;
          endcase
        end

        SEND: begin
          out_valid <= 1;
          state <= FETCH;
        end

        HALT: begin
          halted <= 1;
        end

        default: begin
          halted <= 1;
          state <= HALT;
        end
      endcase
    end
  end
endmodule
