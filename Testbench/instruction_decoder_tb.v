`timescale 1ns/1ps
module instruction_decoder_tb();
    logic [15:0]instruction_in;
    logic [3:0]op_code;
    logic [2:0]rd,rs1,rs2;
    logic [5:0]immediate;
    logic [5:0]offset;
    logic [11:0]target;
    logic  [3:0]code;
    logic [2:0]rdd;
    logic [2:0]rss1;
    logic [2:0]rss2;
    logic [5:0]offs;
    logic [5:0]imme;
    logic [11:0]target1;
    logic [15:0]r_instr;


    instruction_decoder dut(.instruction_in(instruction_in),
             .op_code(op_code),.rd(rd),.rs1(rs1),.rs2(rs2),
    .immediate(immediate),.offset(offset),.target(target));

    task automatic check(input [15:0]instr);
        instruction_in = instr;
   	    code=instr[15:12];
        #10;
        begin
          if(code inside {4'b0000,4'b0001,4'b0010,4'b0011,
             4'b0100,4'b0101,4'b0110,4'b0111,
                          4'b1110,4'b1111})begin
                    code=instr[15:12];
                    rdd=instr[11:9];
                    rss1=instr[8:6];
                    rss2=instr[5:3];
                    $display("REGISTER-TYPE INSTRUCTION FORMAT");
                    $display("code=%0b rdd=%0b rss1=%0b rss2=%0b",code,rdd,rss1,rss2);
                end

          else if(code inside {4'b1000,4'b1001,4'b1010})begin
                code=instr[15:12];
                rdd=instr[11:9];
                rss1=instr[8:6];
                imme=instr[5:0];
                $display("IMMEDIATE-TYPE INSTRUCTION FORMAT");
              $display("code=%0b rdd=%0b rss1=%0b imm=%0b",code,rdd,rss1,imme);
            end

          else if(code inside {4'b1011,4'b1100})begin
                code=instr[15:12];
                rss1=instr[11:9];
                rss2=instr[8:6];
                offs=instr[5:0];
                $display("OFFSET-TYPE INSTRUCTION FORMAT");
                $display("code=%0b rss1=%0b rss2=%0b offs=%0b",code,rss1,rss2,offs);

            end

            else if(code==4'b1101)begin
                code=instr[15:12];
                target1=instr[11:0];
                 $display("OFFSET-TYPE INSTRUCTION FORMAT");
                $display("code=%0b  target1=%0b",code,target1);

            end
        
        end
    endtask

    initial begin
        instruction_in=16'b0000011010001000;
        check(16'b0001011010001000);
        check(16'b0011011010001000);
        check(16'b0101011010001000);
        check(16'b1001011010001000);
        check(16'b1111011010001000);
      
   	    repeat(10)begin
          std::randomize(r_instr);
          $display("INSTRUCTION =%0b",r_instr);
          check(r_instr);
        end
        
        /*// Random tests: all 16 opcodes, 5 random lower-12-bit patterns each
        for (int op = 0; op < 16; op++) begin
            repeat (5) begin
                std::randomize(r_low);
                check({op[3:0], r_low});
            end
        end */

        $finish;
        
    end

    initial begin
        $dumpfile("instruction_decoder.vcd");
        $dumpvars(0,instruction_decoder_tb);
    end

    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
