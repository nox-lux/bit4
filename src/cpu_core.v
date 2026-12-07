// Small autonomous core retaining MAIN_fixed's PC, IR, ACC, ROM and ALU behavior.
module cpu_core(input clk, input reset, output reg [3:0] out_value,
                output reg out_valid, output reg halted, output reg [3:0] acc_value,
                output reg overflow);
  reg [7:0] pc;
  reg [7:0] ir;
  reg [2:0] state;
  reg [3:0] operand;
  reg [3:0] opcode;
  reg [4:0] alu_ext;
  localparam FETCH=0, EXECUTE=1, SEND=2, HALT=3;
  function [7:0] rom(input [7:0] address);
    begin
      case (address)
        0: rom=8'h09; 1: rom=8'h15; 2: rom=8'h30; 3: rom=8'h23;
        4: rom=8'h30; 5: rom=8'h2f; 6: rom=8'h30; 7: rom=8'hf0;
        default: rom=8'hf0;
      endcase
    end
  endfunction
  always @(posedge clk) begin
    if (reset) begin
      pc<=0; ir<=0; acc_value<=0; out_value<=0; out_valid<=0; halted<=0; overflow<=0; state<=FETCH;
    end else begin
      out_valid<=0;
      case(state)
        FETCH: begin ir<=rom(pc); pc<=pc+1'b1; state<=EXECUTE; end
        EXECUTE: begin
          opcode=ir[7:4]; operand=ir[3:0];
          case(opcode)
            4'h0: begin acc_value<=operand; state<=FETCH; end
            4'h1: begin alu_ext={1'b0,acc_value}+{1'b0,operand}; acc_value<=alu_ext[3:0]; overflow<=alu_ext[4]; state<=FETCH; end
            4'h2: begin alu_ext={1'b0,acc_value}+{1'b0,(~operand)}+5'd1; acc_value<=alu_ext[3:0]; overflow<=alu_ext[4]; state<=FETCH; end
            4'h3: begin out_value<=acc_value; state<=SEND; end
            4'hf: begin halted<=1; state<=HALT; end
            default: state<=FETCH;
          endcase
        end
        SEND: begin out_valid<=1; state<=FETCH; end
        HALT: begin halted<=1; end
        default: state<=HALT;
      endcase
    end
  end
endmodule
