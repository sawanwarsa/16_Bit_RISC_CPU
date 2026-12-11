`timescale 1ns/1ps
module instruction_decoder(
    input [15:0]instruction_in,
    output [3:0]op_code,
    output reg [2:0]rd,rs1,rs2,
    output reg [5:0]immediate,
    output reg [5:0]offset,
    output reg [11:0]target
);
    reg [15:0]bits;
    assign bits = instruction_in;
    assign op_code = instruction_in[15:12];

always@(*)
    case(op_code)
        4'b0000,4'b0001,4'b0010,4'b0011,
        4'b0100,4'b0101,4'b0110,4'b0111,
        4'b1110,4'b1111 : begin
          rd = bits[11:9];
          rs1= bits[8:6];
          rs2= bits[5:3];
          immediate=0;
          offset=0;
          target=0;  
        end

        4'b1000,4'b1001,4'b1010 : begin
            rd = bits[11:9];
            rs1= bits[8:6];
            rs2=0;
            immediate=bits[5:0];
            offset=0;
            target=0;
        end

        4'b1011,4'b1100 : begin
            rd = 0;
            rs1= bits[11:9];
            rs2=bits[8:6];
            immediate=0;
            offset=bits[5:0];
            target=0;
        end

        4'b1101 : begin
            rd=0;
            rs1=0;
            rs2=0;
            immediate=0;
            offset=0;
            target=bits[11:0];
        end

        default : begin
            rd =0;
            rs1=0;
            rs2=0;
            immediate=0;
            offset=0;
            target=0;
        end
    endcase

endmodule