`timescale 1ns/1ps
module immediate_generator_tb();
  logic [5:0] immediate_in;
  logic [5:0] offset_in;
  logic [15:0] immediate_out;
  logic [15:0] offset_out;
  int pass_cnt=0,fail_cnt=0;
  
  
  immediate_generator dut(.immediate_in(immediate_in),
                          .immediate_out(immediate_out),
                          .offset_in(offset_in),.offset_out(offset_out));
  
  task automatic check(input [5:0]imm_in,input [5:0]of_in);
    immediate_in = imm_in ;
    offset_in = of_in ;
   
    #10;
    
    begin
      if(immediate_out !=16'h0000 ||offset_out !=16'h0000)begin
        pass_cnt++;
        $display("PASS : immediate_out=%0b    offset_out=%0b"
                 ,immediate_out,offset_out);
      end else begin
        fail_cnt++;
        $display("FAIL : immediate_out=%0b offset_out=%0b"
                 ,immediate_out,offset_out);
      end
    end
  endtask
  
  initial begin
 	 check(6'b000001,6'b000001);
     check(6'b000111,6'b111000);
     check(6'b100011,6'b111000);
     check(6'b111001,6'b000001);
     check(6'b000001,6'b110001);
     $finish;
  end

  
  
  initial begin
    $dumpfile("immediate_generator.vcd");
    $dumpvars(0,immediate_generator_tb);
  end
  
  initial begin
    #100_000;
    $display("TIMEOUT");
    $finish;
  end
endmodule
  