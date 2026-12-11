`timescale 1ns/1ps
module cpu_top(
    input clk,
    input reset,
    output halt
);
    reg pc_write,ir_write,equal_flag;
    reg [1:0]pc_sel,alu_sel_b;
    reg write_en_a,write_en_b,alu_en,mdr_en,reg_write;
    reg mem_read,mem_write,alu_sel_a,mem_to_reg;
    reg [3:0]opcode,alu_ctrl;


    control_unit c1(.clk(clk),.reset(reset),.opcode(opcode),.equal_flag(equal_flag),
    .pc_write(pc_write),.pc_sel(pc_sel),.ir_write(ir_write),.reg_write(reg_write),
    .mem_read(mem_read),.mem_write(mem_write),.alu_ctrl(alu_ctrl),.mem_to_reg(mem_to_reg),
    .halt(halt),.write_en_a(write_en_a),.write_en_b(write_en_b),.alu_en(alu_en),.mdr_en(mdr_en),
    .alu_sel_a(alu_sel_a),.alu_sel_b(alu_sel_b));


    datapath d1(.clk(clk),.reset(reset),.pc_write(pc_write),.ir_write(ir_write),
    .pc_sel(pc_sel),.write_en_a(write_en_a),.write_en_b(write_en_b),.alu_en(alu_en),
    .mdr_en(mdr_en),.reg_write(reg_write),.mem_read(mem_read),.mem_write(mem_write),
    .alu_sel_a(alu_sel_a),.alu_sel_b(alu_sel_b),.alu_ctrl(alu_ctrl),.mem_to_reg(mem_to_reg),
    .opcode(opcode),.equal_flag(equal_flag));



endmodule