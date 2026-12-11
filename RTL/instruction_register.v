`timescale 1ns/1ps
module instruction_register(
    input clk,reset,ir_write,
    input [15:0]instruction,
    output reg [15:0]instruction_out
);
    reg [15:0]instr_in;

  always@(*)begin
        case(ir_write)
            1'b0 : instr_in=instruction_out;   //hold previous value
            1'b1 : instr_in=instruction;  //load new instr at the rising edge
            default : instr_in=16'h0000;
        endcase
  end

    always@(posedge clk)begin
        if(reset)
            instruction_out<=16'h0000;
        else 
            instruction_out<=instr_in;  
    end

endmodule
