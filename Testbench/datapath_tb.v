`timescale 1ns/1ps
module datapath_tb();
    logic clk=0,reset;
    logic pc_write,ir_write;
    logic [1:0]pc_sel;
    logic write_en_a,write_en_b,alu_en,mdr_en;
    logic reg_write,mem_read,mem_write,alu_sel_a,halt;
    logic [1:0]alu_sel_b;
    logic [3:0]alu_ctrl;
    logic mem_to_reg;
    logic [3:0]opcode;
    logic equal_flag;
    logic [3:0] r_op;
    logic       r_eq;
    int pass_cnt = 0, fail_cnt = 0;
    string cur_name;
    bit verbose =1;

    // random test: program image, reference model, statistics
    localparam N = 60;                       // instructions per random program
    logic [15:0] prog  [0:255];
    logic [15:0] m_reg [0:7];                // model registers (m_reg[0] stays 0)
    logic [15:0] m_mem [0:255];              // model data memory
    logic [7:0]  m_pc;
    bit          stop;
    int n_alu = 0, n_addi = 0, n_ld = 0, n_st = 0, n_taken = 0, n_nottaken = 0, n_jmp = 0;
  


    datapath dut(.clk(clk),.reset(reset),.pc_write(pc_write),.ir_write(ir_write),
                 .pc_sel(pc_sel),.write_en_a(write_en_a),.write_en_b(write_en_b),.alu_en(alu_en),.mdr_en(mdr_en),
    .reg_write(reg_write),.mem_read(mem_read),.mem_write(mem_write),.alu_sel_a(alu_sel_a),.alu_sel_b(alu_sel_b),
                 .alu_ctrl(alu_ctrl),.mem_to_reg(mem_to_reg),.opcode(opcode),.equal_flag(equal_flag));

    always #5 clk=~clk;

    // ---------- Basic helpers ----------
    task automatic idle();                       // every control signal off
        begin
            pc_write = 0;  ir_write = 0;  pc_sel = 2'b00;
            write_en_a = 0;  write_en_b = 0;  alu_en = 0;  mdr_en = 0;
            reg_write = 0;  mem_read = 0;  mem_write = 0;
            alu_sel_a = 0;  alu_sel_b = 2'b00;  alu_ctrl = 4'b0000;  mem_to_reg = 0;
        end
    endtask

    task automatic tick();                       // one clock: controls set before the call are used at the edge
        begin
            @(posedge clk);
            #1;
        end
    endtask

    task automatic check(input string what, input [15:0] got, input [15:0] exp);
        begin
            if (got === exp) pass_cnt++;
            else begin
                fail_cnt++;
                $display("FAIL [%s] %s: got=%h exp=%h", cur_name, what, got, exp);
            end
        end
    endtask

    // ---------- One task per FSM state (the testbench plays the control unit) ----------
    task automatic fetch(input [3:0] exp_op);    // IR <- instruction memory, PC <- PC+1
        begin
            idle();  ir_write = 1;  pc_write = 1;  pc_sel = 2'b00;
            tick();
            check("opcode after fetch", opcode, exp_op);
        end
    endtask

    task automatic decode();                     // A <- regs[rs1], B <- regs[rs2 or rd]
        begin
            idle();  write_en_a = 1;  write_en_b = 1;
            tick();
        end
    endtask

    task automatic execute(input [1:0] selb, input [3:0] ctrl);   // ALUOut <- A op (B or immediate)
        begin
            idle();  alu_sel_a = 1;  alu_sel_b = selb;  alu_ctrl = ctrl;  alu_en = 1;
            tick();
        end
    endtask

    task automatic writeback(input mtr);         // regs[rd] <- ALUOut (mtr=0) or MDR (mtr=1)
        begin
            idle();  mem_to_reg = mtr;  reg_write = 1;
            tick();
        end
    endtask

    task automatic mem_rd();  begin idle();  mem_read  = 1;  tick(); end endtask   // data memory read
    task automatic mdr_ld();  begin idle();  mdr_en    = 1;  tick(); end endtask   // MDR <- data memory output
    task automatic mem_wr();  begin idle();  mem_write = 1;  tick(); end endtask   // data memory write of B

    // ---------- One task per instruction type ----------
    // R-type and ADDI: FETCH, DECODE, EXECUTE, WRITEBACK
    task automatic do_alu(input string name, input [3:0] exp_op, input [1:0] selb, input [3:0] ctrl,
                          input [2:0] rdn, input [15:0] exp_val, input [7:0] exp_pc);
        int f0;
        begin
            cur_name = name;  f0 = fail_cnt;
            fetch(exp_op);  decode();  execute(selb, ctrl);  writeback(0);
            check("destination register", dut.rf1.register[rdn], exp_val);
            check("pc", dut.pc_out, exp_pc);
            if (fail_cnt == f0 && verbose) $display("PASS: %s", name);
        end
    endtask

    // ST: FETCH, DECODE, EXECUTE (address), MEM_WRITE
    task automatic do_st(input string name, input [7:0] addr, input [15:0] exp_val, input [7:0] exp_pc);
        int f0;
        begin
            cur_name = name;  f0 = fail_cnt;
            fetch(4'b1010);  decode();  execute(2'b01, 4'b0000);  mem_wr();
            check("memory word", dut.d1.mem_array[addr], exp_val);
            check("pc", dut.pc_out, exp_pc);
            if (fail_cnt == f0 && verbose) $display("PASS: %s", name);
        end
    endtask

    // LD: FETCH, DECODE, EXECUTE (address), MEM_READ, MDR load, WRITEBACK
    task automatic do_ld(input string name, input [2:0] rdn, input [15:0] exp_val, input [7:0] exp_pc);
        int f0;
        begin
            cur_name = name;  f0 = fail_cnt;
            fetch(4'b1001);  decode();  execute(2'b01, 4'b0000);  mem_rd();  mdr_ld();  writeback(1);
            check("destination register", dut.rf1.register[rdn], exp_val);
            check("pc", dut.pc_out, exp_pc);
            if (fail_cnt == f0 && verbose) $display("PASS: %s", name);
        end
    endtask

    // BEQ / BNE: FETCH, DECODE, BRANCH (compare A and B, load PC if taken)
    task automatic do_br(input string name, input [3:0] exp_op, input is_beq,
                         input exp_eq, input [7:0] exp_pc);
        int  f0;
        logic taken;
        begin
            cur_name = name;  f0 = fail_cnt;
            fetch(exp_op);  decode();
            idle();  alu_sel_a = 1;  alu_sel_b = 2'b00;  #1;           // ALU compares A and B
            check("equal_flag", equal_flag, exp_eq);
            taken = is_beq ? equal_flag : !equal_flag;
            pc_sel = 2'b01;  pc_write = taken;
            tick();
            check("pc", dut.pc_out, exp_pc);
            if (fail_cnt == f0 && verbose) $display("PASS: %s", name);
        end
    endtask

    // JMP: FETCH, DECODE, JUMP
    task automatic do_jmp(input string name, input [7:0] exp_pc);
        int f0;
        begin
            cur_name = name;  f0 = fail_cnt;
            fetch(4'b1101);  decode();
            idle();  pc_sel = 2'b10;  pc_write = 1;
            tick();
            check("pc", dut.pc_out, exp_pc);
            if (fail_cnt == f0 && verbose) $display("PASS: %s", name);
        end
    endtask

    // ---------- Random test ----------
    // Reference ALU (written from the spec, not copied from the DUT)
    function automatic [15:0] alu_model(input [2:0] op, input [15:0] a, b);
        begin
            case (op)
                3'd0    : alu_model = a + b;
                3'd1    : alu_model = a - b;
                3'd2    : alu_model = a & b;
                3'd3    : alu_model = a | b;
                3'd4    : alu_model = a ^ b;
                3'd5    : alu_model = ~a;
                3'd6    : alu_model = a * b;
                default : alu_model = a;
            endcase
        end
    endfunction

    // Build one random instruction word. Branches and jumps only go forward, so every program ends.
    task automatic gen(input [7:0] a, output [15:0] w);
        int         kind;
        logic [2:0] f_rd, f_rs1, f_rs2, f_low, f_base;
        logic [5:0] f_imm;
        logic [3:0] f_op;
        logic [1:0] f_k;
        logic       f_beq;
        begin
            std::randomize(kind) with { kind dist { 0 := 4, 1 := 4, 2 := 2, 3 := 2, 4 := 2, 5 := 1 }; };
            std::randomize(f_rd, f_rs1, f_rs2, f_imm, f_op, f_k, f_beq, f_low);
            std::randomize(f_base) with { f_base dist { 0 := 40, [1:7] :/ 60 }; }; // R0 as base often, so LD/ST hit the same words
            case (kind)
                0       : w = {1'b0, f_op[2:0], f_rd, f_rs1, f_rs2, f_low};            // R-type ALU
                1       : w = {4'b1000, f_rd, f_base, f_imm};                          // ADDI
                2       : w = {4'b1001, f_rd, f_base, f_imm};                          // LD
                3       : w = {4'b1010, f_rd, f_base, f_imm};                          // ST
                4       : w = {f_beq ? 4'b1011 : 4'b1100, f_rd, f_rs2, 4'b0000, f_k};  // BEQ/BNE, offset 0..3
                default : w = {4'b1101, 4'b0000, a + 8'd1 + {6'b0, f_k}};              // JMP forward 0..3
            endcase
        end
    endtask

    // Compare R1..R7 and the PC with the model
    task automatic check_state();
        begin
            for (int r = 1; r < 8; r++) begin
                if (dut.rf1.register[r] === m_reg[r]) pass_cnt++;
                else begin
                    fail_cnt++;
                    $display("FAIL [%s] R%0d: got=%h exp=%h", cur_name, r, dut.rf1.register[r], m_reg[r]);
                end
            end
            check("pc", dut.pc_out, m_pc);
        end
    endtask

    // Run the next instruction of the random program on the DUT and on the model
    task automatic rand_step();
        logic [15:0] w;
        logic [3:0]  op;
        logic [2:0]  rd, rs1, rs2;
        logic [5:0]  imm;
        logic [7:0]  ea, new_pc;
        logic        eq, taken;
        int          f0;
        begin
            w = prog[m_pc];  op = w[15:12];
            rd = w[11:9];  rs1 = w[8:6];  rs2 = w[5:3];  imm = w[5:0];
            ea = m_reg[rs1] + {{10{imm[5]}}, imm};                  // address for LD / ST (low 8 bits)
            cur_name = $sformatf("random pc=%0d instr=%h", m_pc, w);
            f0 = fail_cnt;

            if (op[3] == 1'b0) begin                                // R-type ALU
                fetch(op);  decode();  execute(2'b00, op);  writeback(0);
                if (rd != 0) m_reg[rd] = alu_model(op[2:0], m_reg[rs1], m_reg[rs2]);
                m_pc = m_pc + 8'd1;  n_alu++;
            end else begin
                case (op)
                    4'b1000 : begin                                 // ADDI
                        fetch(op);  decode();  execute(2'b01, 4'b0000);  writeback(0);
                        if (rd != 0) m_reg[rd] = m_reg[rs1] + {{10{imm[5]}}, imm};
                        m_pc = m_pc + 8'd1;  n_addi++;
                    end
                    4'b1001 : begin                                 // LD
                        fetch(op);  decode();  execute(2'b01, 4'b0000);  mem_rd();  mdr_ld();  writeback(1);
                        if (rd != 0) m_reg[rd] = m_mem[ea];
                        m_pc = m_pc + 8'd1;  n_ld++;
                    end
                    4'b1010 : begin                                 // ST
                        do_st(cur_name, ea, m_reg[rd], m_pc + 8'd1);
                        m_mem[ea] = m_reg[rd];
                        m_pc = m_pc + 8'd1;  n_st++;
                    end
                    4'b1011, 4'b1100 : begin                        // BEQ, BNE
                        eq    = (m_reg[w[11:9]] == m_reg[w[8:6]]);
                        taken = (op == 4'b1011) ? eq : !eq;
                        new_pc = taken ? m_pc + 8'd1 + {2'b00, w[5:0]} : m_pc + 8'd1;
                        do_br(cur_name, op, op == 4'b1011, eq, new_pc);
                        m_pc = new_pc;
                        if (taken) n_taken++; else n_nottaken++;
                    end
                    default : begin                                 // JMP
                        do_jmp(cur_name, w[7:0]);
                        m_pc = w[7:0];  n_jmp++;
                    end
                endcase
            end
            check_state();
            if (fail_cnt != f0) stop = 1;                           // stop at the first mismatch
        end
    endtask

    // Reset, load a new random program into the DUT, run it, then compare the whole data memory
    task automatic random_program();
        bit          mem_ok;
        logic [15:0] w_new;
        begin
            for (int a = 0; a < 256; a++) begin                      // load the new program into the DUT first
                if (a < N) begin
                    gen(a[7:0], w_new);
                    prog[a] = w_new;
                end else
                    prog[a] = 16'hF000;                              // HALT after the program
                dut.i1.instr_mem[a] = prog[a];
            end
            reset = 1;  idle();  repeat (2) tick();  reset = 0;      // then reset: PC returns to 0, registers and memory are 0
            for (int r = 0; r < 8; r++)   m_reg[r] = 16'h0000;
            for (int a = 0; a < 256; a++) m_mem[a] = 16'h0000;
            m_pc = 0;  stop = 0;
            while (m_pc < N && !stop) rand_step();

            mem_ok = 1;
            for (int a = 0; a < 256; a++)
                if (dut.d1.mem_array[a] !== m_mem[a]) begin
                    mem_ok = 0;
                    $display("FAIL [data memory] addr=%0d got=%h exp=%h", a, dut.d1.mem_array[a], m_mem[a]);
                end
            cur_name = "random program end";
            check("data memory matches model", mem_ok, 1);
        end
    endtask

    // ---------- Main test ----------
    initial begin
        idle();  reset = 1;
        repeat (2) tick();
        reset = 0;

        // The 12 instructions below are the program stored in instruction_memory
        do_alu("ADDI R1,R0,#5",       4'b1000, 2'b01, 4'b0000, 3'd1, 16'd5, 8'd1);
        do_alu("ADDI R2,R0,#3",       4'b1000, 2'b01, 4'b0000, 3'd2, 16'd3, 8'd2);
        do_alu("ADD  R3,R1,R2",       4'b0000, 2'b00, 4'b0000, 3'd3, 16'd8, 8'd3);
        do_alu("SUB  R4,R1,R2",       4'b0001, 2'b00, 4'b0001, 3'd4, 16'd2, 8'd4);
        do_st ("ST   R3,10(R0)",      8'd10, 16'd8, 8'd5);
        do_ld ("LD   R5,10(R0)",      3'd5, 16'd8, 8'd6);
        do_br ("BEQ  R3,R5 taken",    4'b1011, 1, 1, 8'd8);          // equal, skips address 7
        do_br ("BEQ  R1,R2 not taken",4'b1011, 1, 0, 8'd9);          // 5 != 3
        do_alu("ADDI R6,R0,#1",       4'b1000, 2'b01, 4'b0000, 3'd6, 16'd1, 8'd10);
        do_br ("BNE  R1,R2 taken",    4'b1100, 0, 0, 8'd12);         // skips address 11
        do_jmp("JMP 14",              8'd14);                        // skips address 13
        do_alu("ADD  R6,R6,R3",       4'b0000, 2'b00, 4'b0000, 3'd6, 16'd9, 8'd15);

        // The skipped ADDI R7 instructions must never have run
        cur_name = "skipped instructions";
        check("R7 untouched", dut.rf1.register[7], 16'd0);

        // Negative immediate: needs sign extension (written into the free HALT slot at address 15)
        dut.i1.instr_mem[15] = 16'h8E3F;                             // ADDI R7,R0,#-1
        do_alu("ADDI R7,R0,#-1",      4'b1000, 2'b01, 4'b0000, 3'd7, 16'hFFFF, 8'd16);

        // Random programs
        verbose = 0;
        repeat (20) random_program();
        $display("random: %0d ALU, %0d ADDI, %0d LD, %0d ST, %0d branches taken, %0d not taken, %0d JMP",
                 n_alu, n_addi, n_ld, n_st, n_taken, n_nottaken, n_jmp);

        $display("PASS=%0d FAIL=%0d -> %s", pass_cnt, fail_cnt,
                 (fail_cnt == 0) ? "TEST PASSED" : "TEST FAILED");
        $finish;
    end
    initial begin
        $dumpfile("datapath.vcd");
        $dumpvars(0,datapath_tb);
    end
    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end

    endmodule