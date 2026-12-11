`timescale 1ns/1ps
module program_counter(
    input pc_write,clk,reset,
    input [1:0]pc_sel,
    input [7:0]pc_in,
    input signed [5:0]offset,
    input [7:0]jump_target,
    output reg[7:0]pc_out
);

reg [7:0]next_pc;

always@(*)begin
    case(pc_sel)
       2'b00 : next_pc=pc_in;  //sequential fetch
       2'b01 : next_pc=pc_in+offset; //brach condition
       2'b10 : next_pc=jump_target ; //jump_target
       2'b11 : next_pc=pc_in ; //Hold
       default : next_pc=pc_in;
       
    endcase 
end
   


always@(posedge clk)begin
    
        if(reset)
            pc_out<=8'h00;
        else if (!pc_write)
            pc_out<=pc_out; //Hold
        else if(pc_write)
            pc_out<=next_pc;
end
    
endmodule

    