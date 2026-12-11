`timescale 1ns/1ps
module program_counter_tb();
    logic pc_write;
    logic clk;
    logic reset;
    logic [1:0]pc_sel;
    logic [7:0]pc_in;
    logic signed [5:0]offset;
    logic [7:0]jump_target;

    logic [7:0]pc_out;


    always #5 clk=~clk;

    program_counter dut(.pc_write(pc_write),.clk(clk),.reset(reset),
    .pc_sel(pc_sel),.pc_in(pc_in),.offset(offset),
    .jump_target(jump_target),.pc_out(pc_out));

    initial begin    
         pc_write=0;
         clk=0;
         reset=1;
         pc_sel=0;
         pc_in=8'h12345678;
         offset=0;
         jump_target=0;

        #10 reset=0;pc_sel=2'b00;pc_write=1;
        #20 reset=0;pc_sel=2'b01;pc_write=1;offset=6'd15;
        #20 reset=0;pc_sel=2'b10;pc_write=1;
                   jump_target=8'h56781234;
        #20 reset=0;pc_sel=2'b11;pc_write=1;
        #1000 $finish;

    end

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,program_counter_tb);
    end


    initial begin
        #150_000;
        $display("TIMEOUT");
        $finish; 
    end


endmodule
