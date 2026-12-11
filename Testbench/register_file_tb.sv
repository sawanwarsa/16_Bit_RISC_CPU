`timescale 1ns/1ps
module register_file_tb();
    logic  clk;
    logic  reset;
    logic reg_write;
    logic [2:0]rs1;
    logic [2:0]rs2;
    logic [2:0]rd;
    logic [15:0]write_data;
    logic [15:0]read_data1;
    logic [15:0]read_data2;
    logic [15:0]regs[7:0];
    logic r_we;
    logic r_rd;
    logic [15:0]r_data;
    logic [2:0]r_rs1;
    logic [2:0]r_rs2;
    int pass_cnt,fail_cnt;
    integer i;
  

    register_file dut(.clk(clk),.reset(reset),.reg_write(reg_write),
    .rs1(rs1),.rs2(rs2),.rd(rd),.write_data(write_data),
    .read_data1(read_data1),.read_data2(read_data2));
  
	initial clk=1'b0;
    always #5 clk=~clk;

    task automatic write_c(input write ,input [2:0]r,input[15:0]data);
        
        @(negedge clk);
        reg_write=write ; 
        rd=r;
        write_data=data;
        if(write && r!=3'b000)
            regs[r]=data;
        
        @(negedge clk)
        reg_write=0;
    endtask
             

    task automatic rst_check;
        @(negedge clk);
        reset=1;
        for(i=0;i<8;i++);
        regs[i]=16'h000;
        @(posedge clk);
        reset=0;
    endtask

    task automatic read_c(input [2:0]r1,input[2:0]r2);
        rs1=r1; rs2=r2;
		#1
        if(read_data1==regs[r1] && read_data2==regs[r2])begin
            pass_cnt++;
            $display("PASS : r1-%d=%h r2-%d=%h",r1,read_data1,r2,read_data2);
 
        end else begin
            fail_cnt++;
            $display("FAIL : r1-%d g1%h exp%h | r2-%d g2%h  exp%h",r1,read_data1,regs[r1],r2,read_data2,regs[r2]);
        end
    endtask
                     
    initial begin
    // Starting values
    reset = 1; reg_write = 0; rs1 = 0; rs2 = 0; rd = 0; write_data = 0;
    pass_cnt = 0; fail_cnt = 0;
    for (int k = 0; k < 8; k++) regs[k] = 16'h0000;

    // reset, then all registers read zero
    rst_check();
    for (int k = 0; k < 8; k++) read_c(k, k);

    //  write R1, read R1
    write_c(1, 3'd1, 16'h1234);
    read_c(3'd1, 3'd0);

    //  write R2
    write_c(1, 3'd2, 16'hABCD);

    //  read R1 and R2 at the same time
    read_c(3'd1, 3'd2);

    // write R0 (ignored), then read R0
    write_c(1, 3'd0, 16'hFFFF);
    read_c(3'd0, 3'd0);

    // reg_write = 0, values must stay
    write_c(0, 3'd1, 16'h5555);
    read_c(3'd1, 3'd2);

    //  reset again
    rst_check();
    for (int k = 0; k < 8; k++) read_c(k, k);

    // Random tests: 70% writes, rd may also be 0
    repeat (10) begin
        std::randomize(r_rd, r_data, r_rs1, r_rs2);
        std::randomize(r_we) with { r_we dist { 1 := 70, 0 := 30 }; };
        write_c(r_we, r_rd, r_data);
        read_c(r_rs1, r_rs2);
    end

    $display("PASS=%0d FAIL=%0d -> %s", pass_cnt, fail_cnt,
             (fail_cnt == 0) ? "TEST PASSED" : "TEST FAILED");
    $finish;
end                 
 

    initial begin
        $dumpfile("register_file.vcd");
        $dumpvars(0,register_file_tb);
    end

    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end

endmodule
