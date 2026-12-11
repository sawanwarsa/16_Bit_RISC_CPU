`timescale 1ns/1ps
module register_file(
    input clk,
    input reset, //clear all registers
    input reg_write,//enable writing into a register
    input [2:0]rs1, //select first register to read
    input [2:0]rs2, //select second register to read
    input [2:0]rd,  //select destination register
    input [15:0]write_data, //data that needs to be stored
    output [15:0]read_data1, //data read from the register selected by rs1
    output [15:0]read_data2 //data read from the register selected by rs2
    
);
    reg [15:0] register [0:7]; // register array
    
    //Async read port1
   /* always@(*)
        case(rs1)
            3'd0 : read_data1 = 16'h0000;
            3'd1 : read_data1 = register[1];
            3'd2 : read_data1 = register[2];
            3'd3 : read_data1 = register[3];
            3'd4 : read_data1 = register[4];
            3'd5 : read_data1 = register[5];
            3'd6 : read_data1 = register[56;
            3'd7 : read_data1 = register[7];
            default : read_data1 =16'h0000;
        endcase*/


    assign read_data1 = (rs1 == 3'b000) ?16'h0000 :register[rs1];
    //Async read port2
    assign read_data2 = (rs2 == 3'b000) ?16'h0000 :register[rs2];
    
    //sync reset and write operation
    always@(posedge clk) begin    
        if(reset) begin
            for(int i=0; i<8; i++)begin
                register[i] <=16'h0000;
            end
        end

        else if(reg_write &&(rd != 3'b000))begin
            register[rd]<=write_data;
        end
    end
endmodule