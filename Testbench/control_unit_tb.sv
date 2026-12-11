`timescale 1ns/1ps 
module control_unit_tb();
    logic clk;
    logic reset;
    logic [3:0]opcode;
    logic equal_flag;
    logic  pc_write;
    logic  [1:0]pc_sel;
    logic  ir_write,reg_write;
    logic  mem_read,mem_write;
    logic  [3:0]alu_ctrl;
    logic  mem_to_reg;
    logic  halt ;
    int pass=0,fail=0;


    control_unit dut(.clk(clk),.reset(reset),.opcode(opcode),.equal_flag(equal_flag),
                     .pc_write(pc_write),.pc_sel(pc_sel),.ir_write(ir_write),
                     .reg_write(reg_write),.mem_read(mem_read),.mem_write(mem_write),
                     .alu_ctrl(alu_ctrl),.mem_to_reg(mem_to_reg),.halt(halt));

    always #5 clk=~clk;
    /*initial begin
      clk=0;reset=1;opcode=4'b0000;
      #10 reset=0;opcode=4'b0001;
      #10 opcode=4'b0010;
      #10 opcode=4'b1010;
      #10 opcode=4'b1110;
      #10 opcode=4'b0111;
      #10 opcode=4'b0011;
      #100 $finish;
    end*/
    
    // Check an expected control output
    task automatic check(
        input string msg,
        input logic condition
    );
        begin
            if (condition === 1'b1) begin
                pass++;
                $display("PASS: %s", msg);
            end
            else begin
                fail++;
                $display("FAIL: %s", msg);
            end
        end
    endtask

    // Apply one instruction and allow its FSM sequence to complete
    task automatic run_instruction(
        input logic [3:0] op,
        input logic eq
    );
        begin
            @(negedge clk);
            opcode = op;
            equal_flag = eq;

            // Allow FETCH, DECODE and execution states to run
            repeat (6) @(negedge clk);
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        opcode = 4'b0000;
        equal_flag = 0;

        repeat (2) @(negedge clk);
        reset = 0;

        // Arithmetic instructions
        run_instruction(4'b0000, 0);
        check("ADD ALU control", alu_ctrl == 4'b0000);

        run_instruction(4'b0001, 0);
        check("SUB ALU control", alu_ctrl == 4'b0001);

        run_instruction(4'b0010, 0);
        check("AND ALU control", alu_ctrl == 4'b0010);

        run_instruction(4'b0011, 0);
        check("OR ALU control", alu_ctrl == 4'b0011);

        run_instruction(4'b0100, 0);
        check("XOR ALU control", alu_ctrl == 4'b0100);

        run_instruction(4'b0101, 0);
        check("NOT ALU control", alu_ctrl == 4'b0101);

        run_instruction(4'b0110, 0);
        check("MUL ALU control", alu_ctrl == 4'b0110);

        run_instruction(4'b0111, 0);
        check("MOV ALU control", alu_ctrl == 4'b0111);

        // Load instruction
        run_instruction(4'b1001, 0);
        check("LD memory read", mem_read == 1);
        check("LD register writeback selection", mem_to_reg == 1);

        // Store instruction
        run_instruction(4'b1010, 0);
        check("ST memory write", mem_write == 1);

        // BEQ: equal_flag = 1 means branch
        run_instruction(4'b1011, 1);
        check("BEQ branch taken", pc_write == 1);
        check("BEQ branch PC selection", pc_sel == 2'b01);

        // BEQ: equal_flag = 0 means no branch
        run_instruction(4'b1011, 0);
        check("BEQ not taken", pc_write == 0);

        // BNE: equal_flag = 0 means branch
        run_instruction(4'b1100, 0);
        check("BNE branch taken", pc_write == 1);

        // BNE: equal_flag = 1 means no branch
        run_instruction(4'b1100, 1);
        check("BNE not taken", pc_write == 0);

        // Jump instruction
        run_instruction(4'b1101, 0);
        check("JUMP PC selection", pc_sel == 2'b10);
        check("JUMP PC write", pc_write == 1);

        // NOP instruction
        run_instruction(4'b1110, 0);
        check("NOP no register write", reg_write == 0);
        check("NOP no memory write", mem_write == 0);

        // HALT instruction
        run_instruction(4'b1111, 0);
        check("HALT signal asserted", halt == 1);

        repeat (3) @(negedge clk);
        check("HALT remains asserted", halt == 1);

        // Reset should release HALT
        reset = 1;
        @(negedge clk);
        reset = 0;
        check("Reset releases HALT", halt == 0);

        $display("--------------------------------");
        $display("TOTAL PASS = %0d", pass);
        $display("TOTAL FAIL = %0d", fail);
        $display("--------------------------------");

        $finish;
    end

    initial begin
        $dumpfile("control_unit.vcd");
        $dumpvars(0,control_unit_tb);
    end
    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end
    

endmodule
  