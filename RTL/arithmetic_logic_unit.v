`timescale 1ns/1ps
module arithmetic_logic_unit(
    input [15:0]A,
    input [15:0]B,
    input [3:0]alu_ctrl,
    output reg [15:0]alu_result,
    output zero_flag,
    output equal_flag,
    output reg carry_flag
);
    always@(*)begin
        carry_flag=1'b0;
        case(alu_ctrl)
            4'b0000 : {carry_flag,alu_result}=A+B; //ADD carry out
            4'b0001 : {carry_flag,alu_result}=A-B; //SUBTRACT carry borrow 
            4'b0010 : alu_result=A&B; //AND
            4'b0011 : alu_result=A|B; //OR
            4'b0100 : alu_result=A^B; //XOR
            4'b0101 : alu_result=~A;  //NOT
            4'b0110 : alu_result=A*B; //MULTIPLICATION
            4'b0111 : alu_result=A;   //MOVE
            default : alu_result=16'h0000;
    
        endcase
    end
    
    
    assign zero_flag = (alu_result==16'h0000);
    assign equal_flag = (A==B);
    

endmodule