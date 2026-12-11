`timescale 1ns/1ps
module instruction_register_tb();    
    logic clk=0;
    logic reset;
    logic ir_write;
    logic [15:0]instruction;
    logic [15:0]instruction_out;
    logic [15:0]expected;
    logic [15:0]r_instr;
    logic r_en=0; 
    int pass_cnt=0,fail_cnt=0;


    instruction_register dut(.clk(clk),.reset(reset),
    .ir_write(ir_write),.instruction(instruction),
    .instruction_out(instruction_out));

    always #5 clk =~clk;

    task automatic check(input[15:0]instr,input enable);
      @(negedge clk);
        instruction=instr;
        ir_write=enable;
        begin
            if(enable)
                expected=instr;

        end

        @(posedge clk);
        #1;
        if(instruction_out === expected)begin
            pass_cnt++;
            $display("PASS :in=%h en=%b out=%h",instr,enable,instruction_out);
        end else begin
            fail_cnt++;
            $display("FAIL :in=%h en=%b exp=%h out=%h",instr,enable,expected,instruction_out);
        end

    endtask

    initial begin
      	reset=1;instruction=16'hA000;ir_write=0;expected=0;
        repeat(2) @(posedge clk);
        reset=0;
        check(16'h1234,1);
        check(16'h6789,1);
        check(16'hABCD,1);
        check(16'hFFFF,0);
        check(16'h1111,1);
        check(16'h1234,0);
        check(16'h3456,0);
        check(16'h6789,0);
      
        //Randomise
      repeat(10)begin
      	std ::randomize(r_instr,r_en);
        check(r_instr,r_en);
      end
      
      //std::randomize(r_instr, r_en) with { r_en dist { 1 := 70, 0 := 30 }; }; 70% load, 30% hold)
      
        $display("pass=%d fail=%d",pass_cnt,fail_cnt);
        $finish;
    end
        


    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,instruction_register_tb);
    end
    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
