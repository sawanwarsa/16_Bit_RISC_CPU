`timescale 1ns/1ps
module interm_reg_mux(
    input clk,reset,
    input write_en_a,write_en_b,alu_en,mdr_en,
    input alu_sel_a,mem_to_reg,
    input [1:0]alu_sel_b,
    input [15:0]data_in_a,data_in_b,alu_result,mem_read_data,
    input [15:0]pc_value,immediate,
    output reg [15:0]alu_a,alu_b,writeback_data,
    output reg [15:0]data_out_a,data_out_b,alu_out,mdr_out
);
    always@(posedge clk)
        if(reset)
            data_out_a<=16'h0000;
        else if(write_en_a)
            data_out_a<=data_in_a;

    always@(posedge clk)
        if(reset)
            data_out_b<=16'h0000;
        else if(write_en_b)
            data_out_b<=data_in_b;
    always@(posedge clk)
        if(reset)
            alu_out<=16'h0000;
        else if(alu_en)
            alu_out<=alu_result;
    always@(posedge clk)
        if(reset)
            mdr_out<=16'h0000;
        else if(mdr_en)
            mdr_out<=mem_read_data;


    always@(*)begin
        case(alu_sel_a)
            1'b0 :alu_a=pc_value;
            1'b1 :alu_a=data_out_a;
            default :alu_a=pc_value;
        endcase
    
        case(alu_sel_b)
            2'b00 :alu_b=data_out_b;
            2'b01 :alu_b=immediate;
            2'b10 :alu_b=16'd1;
            default:alu_b=16'h0000;
        endcase
  
        case(mem_to_reg)
            1'b0 :writeback_data=alu_out;
            1'b1 :writeback_data=mdr_out;
            default:writeback_data=16'h0000;
        endcase
    end
       
endmodule

