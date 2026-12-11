`timescale 1ns/1ps
module alu_tb();
    logic [15:0]A,B;
    logic [3:0]alu_ctrl;
    logic [15:0]alu_result;
    logic zero_flag;
    logic equal_flag;
    logic carry_flag;
    logic [3:0]ctrl;
    logic [15:0]exp_result;
    logic exp_carry;
    int pass=0,fail=0;

    arithmetic_logic_unit dut(.A(A),.B(B),.alu_ctrl(alu_ctrl),
    .alu_result(alu_result),.zero_flag(zero_flag),
    .equal_flag(equal_flag),.carry_flag(carry_flag));

    task automatic check(input [15:0]a,input [15:0]b,input [3:0]ctrl);
        A=a;
        B=b;
        alu_ctrl=ctrl;
        #10;
        begin
            exp_carry=0;
            case(ctrl)
                4'd0 : {exp_carry,exp_result}=a+b;
                4'd1 : {exp_carry,exp_result}=a-b;
                4'd2 : exp_result=a&b;
                4'd3 : exp_result=a|b;
                4'd4 : exp_result=a^b;
                4'd5 : exp_result=~a;
                4'd6 : exp_result=a*b;
                4'd7 : exp_result=a;
                default :exp_result=16'h0000;
            endcase
            
            if(alu_result==exp_result &&carry_flag==exp_carry)begin
                pass++;
                $display("PASS :alu_result=%0h carry_flag=%0b ",alu_result,carry_flag);
              if(alu_result==16'h0000)
                $display("Zero Flag =%0h", zero_flag);
              else if(a==b)
                $display(" Carry Flag=%0h", carry_flag);
            end else begin
                fail++;
                $display("FAIL :exp_result=%0h alu_result=%0h exp_carry=%0b carry_flag=%0b",exp_result ,alu_result,exp_carry,carry_flag);
            end
        end
    endtask

    initial begin  
        A=16'h0000; B=16'h0000;alu_ctrl=4'd0;

        check(16'hffff,16'h0001,4'b0000);
        check(16'h0000,16'h0001,4'b0001);
        check(16'hffff,16'h0001,4'b0110);
        check(16'hffff,16'h0001,4'b0100);
        check(16'hffff,16'h0001,4'b0111);
        check(16'h0011,16'h0011,4'b0111);
        check(16'h0000,16'h0000,4'b0111);

        $display("PASS=%0d FAIL=%0d",pass,fail);
        $finish;
    end

    initial begin
        $dumpfile("arithmetic_logic_unit.vcd");
        $dumpvars(0,alu_tb);
    end
    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
    