`timescale 1ns/1ps
module data_memory(
    input clk,reset,
    input mem_read,mem_write,
    input [7:0]address,
    input [15:0]write_data,
    output reg[15:0]read_data
);
    reg [15:0]mem_array [0:255];
    integer i;

    always@(posedge clk)
        if(reset)begin
            read_data<=16'h0000;
            for(i=0;i<256;i=i+1)
            mem_array[i]<=16'h0000;
        end else begin
            case({mem_read,mem_write})
                2'b00 :read_data<=read_data;  // Hold operation
                2'b01 :mem_array[address]<=write_data; //store operation
                2'b10 :read_data<=mem_array[address]; // Load operation 
                2'b11 :mem_array[address]<=write_data; // Store operation wins        
                default : read_data<=16'h0000;  // No operation
            endcase
        end

endmodule