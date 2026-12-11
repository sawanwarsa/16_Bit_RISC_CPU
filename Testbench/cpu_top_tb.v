
`timescale 1ns/1ps

module cpu_top_tb;

    // 1. Testbench signals
    logic clk, reset;
    wire halt;

    localparam N = 17;
    localparam MAX_LOG = 90;

    logic [15:0] imem_image [0:N-1];
    logic [2:0] expected_rd [0:8];
    logic [15:0] expected_data [0:8];

    integer errors, logs;
    integer fetch_count, decode_count, execute_count;
    integer wb_count, wb_states, zero_writes;
    integer mem_reads, mem_writes, branches, jumps, halts;
    integer pc_updates, i;

    logic pc_fault, timeout_flag;
    logic [7:0] old_pc;
    logic [15:0] expected_result;
    logic result_valid;

    // 2. DUT
    cpu_top dut (
        .clk(clk),
        .reset(reset),
        .halt(halt)
    );

    // 3. Clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    

    // 4. Opcode name
    function automatic string opname(input logic [3:0] op);
        case(op)
            0: opname="ADD";
            1: opname="SUB";
            2: opname="AND";
            3: opname="OR";
            4: opname="XOR";
            5: opname="NOT";
            6: opname="MUL";
            7: opname="MOV";
            8: opname="ADDI";
            9: opname="LD";
            10: opname="ST";
            11: opname="BEQ";
            12: opname="BNE";
            13: opname="JMP";
            14: opname="NOP";
            15: opname="HALT";
            default: opname="UNKNOWN";
        endcase
    endfunction

    // 5. Limited display
    task print_msg(input string msg);
        begin
            if (logs < MAX_LOG) begin
                $display("%s", msg);
                logs = logs + 1;
            end
        end
    endtask

    // 6. Register checking task
    // Deliberately NOT automatic because it uses force.
    task check_register(
        input logic [2:0] idx,
        input logic [15:0] expected
    );
        begin
            force dut.d1.rs1 = idx;
            #1;

            if (dut.d1.A !== expected) begin
                errors = errors + 1;
                print_msg($sformatf(
                    "FAIL | R%0d | Expected=%04h Actual=%04h",
                    idx, expected, dut.d1.A
                ));
            end
            else begin
                print_msg($sformatf(
                    "PASS | R%0d = %04h", idx, dut.d1.A
                ));
            end

            release dut.d1.rs1;
            #1;
        end
    endtask

    // 7. CPU state monitor
    always @(posedge clk) begin

        if (!reset && !pc_fault && !timeout_flag) begin

            case(dut.c1.present_state)

                // FETCH
                4'd0: begin
                    old_pc = dut.d1.pc_out;

                    if (dut.ir_write !== 1'b1 ||
                        dut.pc_write !== 1'b1) begin
                        errors = errors + 1;
                        print_msg("FAIL | FETCH CONTROL");
                    end
                    else begin
                        print_msg($sformatf(
                            "PASS | FETCH | PC=%0d | INSTR=%04h | %s",
                            old_pc,
                            dut.d1.instruction,
                            opname(dut.d1.instruction[15:12])
                        ));
                    end

                    if (fetch_count >= N ||
                        old_pc !== fetch_count[7:0] ||
                        dut.d1.instruction !== imem_image[fetch_count]) begin

                        errors = errors + 1;
                        print_msg("FAIL | FETCH ADDRESS/INSTRUCTION");

                    end

                    fetch_count = fetch_count + 1;

                    #1;

                    pc_updates = pc_updates + 1;

                    if (dut.d1.pc_out !== old_pc + 8'd1) begin
                        errors = errors + 1;
                        pc_fault = 1'b1;

                        $display(
                            "FAIL | PC INCREMENT | Expected=%0d Actual=%0d",
                            old_pc + 8'd1, dut.d1.pc_out
                        );
                        $display("STOPPING: Correct PC before further testing.");
                    end
                end

                // DECODE
                4'd1: begin
                    decode_count = decode_count + 1;

                    if (dut.d1.instruction_out !==
                            imem_image[decode_count-1] ||
                        dut.opcode !== dut.d1.instruction_out[15:12]) begin

                        errors = errors + 1;
                        print_msg("FAIL | DECODE");

                    end
                    else begin
                        print_msg($sformatf(
                            "PASS | DECODE | OPCODE=%b | %s",
                            dut.opcode, opname(dut.opcode)
                        ));
                    end

                end

                // EXECUTE
                4'd2: begin
                    execute_count = execute_count + 1;
                    expected_result = 16'h0000;
                    result_valid = 1'b1;

                    case(dut.opcode)
                        4'h0: expected_result =
                            dut.d1.alu_a + dut.d1.alu_b;

                        4'h1: expected_result =
                            dut.d1.alu_a - dut.d1.alu_b;

                        4'h2: expected_result =
                            dut.d1.alu_a & dut.d1.alu_b;

                        4'h3: expected_result =
                            dut.d1.alu_a | dut.d1.alu_b;

                        4'h4: expected_result =
                            dut.d1.alu_a ^ dut.d1.alu_b;

                        4'h5: expected_result =
                            ~dut.d1.alu_a;

                        4'h6: expected_result =
                            dut.d1.alu_a * dut.d1.alu_b;

                        4'h7: result_valid = 1'b0;

                        4'h8, 4'h9, 4'hA:
                            expected_result =
                                dut.d1.alu_a + dut.d1.alu_b;

                        default: result_valid = 1'b0;
                    endcase

                    if (dut.alu_en !== 1'b1) begin
                        errors = errors + 1;
                        print_msg("FAIL | EXECUTE ENABLE");
                    end
                    else if (result_valid &&
                        (!$isunknown(dut.d1.alu_result)) &&
                        dut.d1.alu_result === expected_result) begin

                        print_msg($sformatf(
                            "PASS | %s | A=%04h B=%04h RESULT=%04h",
                            opname(dut.opcode),
                            dut.d1.alu_a,
                            dut.d1.alu_b,
                            dut.d1.alu_result
                        ));

                    end
                    else if (result_valid) begin

                        errors = errors + 1;
                        print_msg($sformatf(
                            "FAIL | %s | Expected=%04h Actual=%04h",
                            opname(dut.opcode),
                            expected_result,
                            dut.d1.alu_result
                        ));

                    end
                    else begin

                        print_msg($sformatf(
                            "PASS | %s | EXECUTE CONTROL",
                            opname(dut.opcode)
                        ));

                    end
                end

                // MEMORY READ
                4'd3: begin
                    mem_reads = mem_reads + 1;

                    if (dut.mem_read && dut.mdr_en)
                        print_msg("PASS | LD | MEMORY READ CONTROL");
                    else begin
                        errors = errors + 1;
                        print_msg("FAIL | LD | MEMORY READ CONTROL");
                    end
                end

                // MEMORY WRITE
                4'd4: begin
                    mem_writes = mem_writes + 1;

                    if (dut.mem_write)
                        print_msg("PASS | ST | MEMORY WRITE CONTROL");
                    else begin
                        errors = errors + 1;
                        print_msg("FAIL | ST | MEMORY WRITE CONTROL");
                    end
                end

                // WRITEBACK
                4'd5: begin
                    wb_states = wb_states + 1;

                    if (!dut.reg_write) begin
                        errors = errors + 1;
                        print_msg("FAIL | WRITEBACK ENABLE");
                    end
                    else if (dut.d1.rd == 0) begin
                        zero_writes = zero_writes + 1;
                        print_msg("PASS | R0 WRITE IGNORED");
                    end
                    else if (wb_count < 9) begin

                        if (dut.d1.rd !== expected_rd[wb_count] ||
                            dut.d1.write_data !== expected_data[wb_count]) begin

                            errors = errors + 1;
                            print_msg($sformatf(
                                "FAIL | WRITEBACK | R%0d | DATA=%04h",
                                dut.d1.rd, dut.d1.write_data
                            ));

                        end
                        else begin
                            print_msg($sformatf(
                                "PASS | WRITEBACK | R%0d <= %04h",
                                dut.d1.rd, dut.d1.write_data
                            ));
                        end

                        wb_count = wb_count + 1;

                    end
                end

                // BRANCH
                4'd6: begin
                    branches = branches + 1;

                    if (dut.alu_ctrl == 4'b0001 &&
                        dut.alu_en &&
                        dut.pc_sel == 2'b01 &&
                        !dut.pc_write) begin

                        print_msg($sformatf(
                            "PASS | %s | NOT TAKEN",
                            opname(dut.opcode)
                        ));

                    end
                    else begin
                        errors = errors + 1;
                        print_msg("FAIL | BRANCH CONTROL");
                    end
                end

                // JUMP
                4'd7: begin
                    jumps = jumps + 1;

                    if (dut.pc_sel == 2'b10 && dut.pc_write) begin
                         pc_updates = pc_updates + 1;    print_msg("PASS | JMP | CONTROL");
                    end
                    else begin
                        errors = errors + 1;
                        print_msg("FAIL | JMP | CONTROL");
                    end
                end

                // HALT
                4'd8: begin
                    halts = halts + 1;

                    if (halt)
                        print_msg("PASS | HALT");
                    else begin
                        errors = errors + 1;
                        print_msg("FAIL | HALT");
                    end
                end

            endcase

        end

    end

    // 8. MAIN TEST SEQUENCE
    initial begin

        reset = 1'b1;
        errors = 0;
        logs = 0;
        pc_fault = 0;
        timeout_flag = 0;

        fetch_count = 0;
        decode_count = 0;
        execute_count = 0;
        wb_count = 0;
        wb_states = 0;
        zero_writes = 0;
        mem_reads = 0;
        mem_writes = 0;
        branches = 0;
        jumps = 0;
        halts = 0;
        pc_updates = 0;

        // Expected writebacks
        expected_rd[0]=1; expected_data[0]=16'h0005;
        expected_rd[1]=2; expected_data[1]=16'h0003;
        expected_rd[2]=3; expected_data[2]=16'h0008;
        expected_rd[3]=4; expected_data[3]=16'h0002;
        expected_rd[4]=5; expected_data[4]=16'h0001;
        expected_rd[5]=6; expected_data[5]=16'h0007;
        expected_rd[6]=7; expected_data[6]=16'h0006;
        expected_rd[7]=3; expected_data[7]=16'h000F;
        expected_rd[8]=4; expected_data[8]=16'hFFFA;

        // Program: all 16 opcode paths
        imem_image[0]  = 16'h8205; // ADDI R1,R0,5
        imem_image[1]  = 16'h8403; // ADDI R2,R0,3
        imem_image[2]  = 16'h0650; // ADD R3,R1,R2
        imem_image[3]  = 16'h1850; // SUB R4,R1,R2
        imem_image[4]  = 16'h2A50; // AND R5,R1,R2
        imem_image[5]  = 16'h3C50; // OR R6,R1,R2
        imem_image[6]  = 16'h4E50; // XOR R7,R1,R2
        imem_image[7]  = 16'h6650; // MUL R3,R1,R2
        imem_image[8]  = 16'h5840; // NOT R4,R1
        imem_image[9]  = 16'h7050; // MOV R0,R1,R2
        imem_image[10] = 16'hB280; // BEQ R1,R2,0
        imem_image[11] = 16'hC240; // BNE R1,R1,0
        imem_image[12] = 16'hD00D; // JMP 13
        imem_image[13] = 16'h9000; // LD R0,[R0+0]
        imem_image[14] = 16'hA000; // ST R0,[R0+0]
        imem_image[15] = 16'hE000; // NOP
        imem_image[16] = 16'hF000; // HALT

        // Initialize memory
        #1;

        for (i=0; i<256; i=i+1)
            dut.d1.i1.instr_mem[i] = 16'hE000;

        for (i=0; i<N; i=i+1)
            dut.d1.i1.instr_mem[i] = imem_image[i];

        // Apply reset
        repeat(2) @(negedge clk);
        reset = 1'b0;

        $display("\n======= CPU TEST STARTED =======");

        // Stop on first PC failure, HALT, or timeout
        fork
            begin
                wait(halt === 1'b1);
            end

            begin
                wait(pc_fault === 1'b1);
            end

            begin
                #2000;
                timeout_flag = 1'b1;
            end
        join_any

        disable fork;

        #2;

        if (pc_fault) begin
            $display("CPU TEST STOPPED: Fix PC increment first.");
        end
        else if (timeout_flag || halt !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL | CPU TIMEOUT");
        end
        else begin

            // Check every register
            check_register(0,16'h0000);
            check_register(1,16'h0005);
            check_register(2,16'h0003);
            check_register(3,16'h000F);
            check_register(4,16'hFFFA);
            check_register(5,16'h0001);
            check_register(6,16'h0007);
            check_register(7,16'h0006);
            $display("WB COUNT       = %0d", wb_count);
$display("ZERO WRITES    = %0d", zero_writes);
$display("PC UPDATES     = %0d", pc_updates);

            // Check coverage
            if (fetch_count != 17) errors++;
            if (decode_count != 17) errors++;
            if (execute_count != 12) errors++;
            if (wb_count != 9) errors++;
            if (wb_states != 11) errors++;
            if (zero_writes != 2) errors++;
            if (mem_reads != 1) errors++;
            if (mem_writes != 1) errors++;
            if (branches != 2) errors++;
            if (jumps != 1) errors++;
            if (halts != 1) errors++;
            if (pc_updates != 18) errors++;

        end

        // Final result
        $display("\n======= FINAL SUMMARY =======");
        $display("FETCH       : %0d / 17",fetch_count);
        $display("DECODE      : %0d / 17",decode_count);
        $display("EXECUTE     : %0d / 12",execute_count);
        $display("WRITEBACK   : %0d / 11",wb_states);
        $display("MEM_READ    : %0d / 1",mem_reads);
        $display("MEM_WRITE   : %0d / 1",mem_writes);
        $display("BRANCH      : %0d / 2",branches);
        $display("JUMP        : %0d / 1",jumps);
        $display("HALT        : %0d / 1",halts);

        if (errors == 0 && halt === 1'b1 && !pc_fault)
            $display("FINAL RESULT: ALL TESTS PASSED");
        else
            $display("FINAL RESULT: FAILED | ERRORS=%0d",errors);

        $display("=============================");
        $finish;

    end
    initial begin
      $dumpfile("cpu_top.vcd");
      $dumpvars(0,cpu_top_tb);
    end
            
endmodule
