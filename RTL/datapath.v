`timescale 1ns/1ps
module datapath(
    input clk,reset,
    input pc_write,ir_write,
    input [1:0]pc_sel,
    input write_en_a,write_en_b,alu_en,mdr_en,
    input reg_write,mem_read,mem_write,alu_sel_a,
    input [1:0]alu_sel_b,
    input [3:0]alu_ctrl,
    input mem_to_reg,
    output [3:0]opcode,
    output equal_flag
);  
    wire [7:0]pc_in,pc_out;
    wire [5:0]offset,immediate;
    reg [7:0]jump_target;
    reg [15:0]instruction,instruction_out;
    wire [2:0]rd,rs1,rs2;
    wire [11:0]target;
    reg [15:0]write_data;
    wire [15:0]A,B,alu_result,mem_read_data;
    reg zero_flag,carry_flag;
    reg [7:0]address;
    reg [15:0]alu_a,alu_b,data_out_a,data_out_b,alu_out,mdr_out;
    wire [2:0]rf_rs2;
    
    assign pc_in = pc_out + 8'd1;
    assign jump_target = target[7:0];
    assign address = alu_out[7:0];
    assign rf_rs2 = (opcode == 4'b1010) ? rd : rs2;


    program_counter p1(.clk(clk),.reset(reset),.pc_write(pc_write),
                       .pc_sel(pc_sel),.pc_in(pc_in),.offset(offset),
                       .jump_target(jump_target),.pc_out(pc_out));

    instruction_memory i1(.addr(pc_out),.instruction(instruction));

    instruction_register ir1(.clk(clk),.reset(reset),.ir_write(ir_write),
                            .instruction(instruction),.instruction_out(instruction_out));

    instruction_decoder id1(.instruction_in(instruction_out),.op_code(opcode),
                               .rd(rd),.rs1(rs1),.rs2(rs2),.immediate(immediate),.offset(offset),.target(target));

    register_file rf1(.clk(clk),.reset(reset),.reg_write(reg_write),.rs1(rs1),.rs2(rs2),.rd(rd),
                   .write_data(write_data),.read_data1(A),.read_data2(B));

    arithmetic_logic_unit a1(.A(alu_a),.B(alu_b),.alu_ctrl(alu_ctrl),.alu_result(alu_result),.zero_flag(zero_flag),
                            .equal_flag(equal_flag),.carry_flag(carry_flag));


    data_memory d1(.clk(clk),.reset(reset),.mem_read(mem_read),.mem_write(mem_write),.address(address),
                   .write_data(data_out_b),.read_data(mem_read_data));

    interm_reg_mux i2(.clk(clk),.reset(reset),.write_en_a(write_en_a),.write_en_b(write_en_b),
                  .alu_en(alu_en),.mdr_en(mdr_en),.alu_sel_a(alu_sel_a),.alu_sel_b(alu_sel_b),
                  .mem_to_reg(mem_to_reg),.data_in_a(A),.data_in_b(B),.alu_result(alu_result),
                      .mem_read_data(mem_read_data),.pc_value({8'h00,pc_out}),.immediate({10'd0,immediate}),
                  .alu_a(alu_a),.alu_b(alu_b),.writeback_data(write_data),.data_out_a(data_out_a),
                      .data_out_b(data_out_b),.alu_out(alu_out),.mdr_out(mdr_out));

endmodule