`timescale 1ns/1ps
module instruction_memory_tb();
  logic [7:0]addr;
  logic [15:0]instruction;
  logic [15:0]expected [0:255];
  logic [7:0]r;
  integer i;
  int pass_cnt=0,fail_cnt=0;
  
  
  
  instruction_memory dut(.addr(addr),.instruction(instruction));
  
  task check(input [7:0] a);
    
    addr = a;
    #10;
   
    if (instruction === expected[a])begin
      pass_cnt++;
      $display("PASS: addr=%0d instr=%h", a, instruction);
    end else begin
       fail_cnt++;
      $display("FAIL: addr=%0d instr=%h expected=%h", a, instruction, expected[a]);
    end
  endtask

  initial begin
    for(i=0;i<256;i=i+1)
      expected[i]=16'hA000+i;
    
    expected[1]=16'hA001;
    expected[2]=16'hA002;
  
    // 1. Directed tests: addresses chosen by me
    check(0);
    check(1);
    check(171);
    check(200);
    check(251);
    check(255);

    // 2. Random tests: 10 random addresses
    repeat (10) begin
      std::randomize(r) with { r inside {[0:255]}; };
      check(r);
    end
    $display("PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
    $finish;
  end
   
  initial begin
    $dumpfile("instruction_memory.vcd");
    $dumpvars(0,instruction_memory_tb);
  end
  
  initial begin
    #100_000;
    $display("TIMEOUT");
    $finish;
  end
  
endmodule
  