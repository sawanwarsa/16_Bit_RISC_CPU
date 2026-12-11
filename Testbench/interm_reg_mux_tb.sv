`timescale 1ns/1ps
module interm_reg_mux_tb();    
    logic clk,reset;
    logic write_en_a,write_en_b,alu_en,mdr_en;
    logic alu_sel_a,mem_to_reg;
    logic [1:0]alu_sel_b;
    logic [15:0]data_in_a,data_in_b,alu_result,mem_read_data;
    logic [15:0]pc_value,immediate;
    logic [15:0]alu_a,alu_b,writeback_data;
    logic [15:0]data_out_a,data_out_b,alu_out,mdr_out;
    logic [15:0]exp_a,exp_b,exp_alu,exp_mdr;
    int pass_cnt=0,fail_cnt=0;
    bit verbose=1;
    // random test variables
    logic [3:0]  r_en;
    logic [15:0] r_a, r_b, r_alu, r_mdr, r_pc, r_imm;
    logic        r_sel_a, r_mtr;
    logic [1:0]  r_sel_b;

    interm_reg_mux dut(.clk(clk),.reset(reset),.write_en_a(write_en_a),
                       .write_en_b(write_en_b),.alu_en(alu_en),.mdr_en(mdr_en),
                       .alu_sel_a(alu_sel_a),.mem_to_reg(mem_to_reg),.alu_sel_b(alu_sel_b),
                       .data_in_a(data_in_a),.data_in_b(data_in_b),.alu_result(alu_result),
                       .mem_read_data(mem_read_data),.pc_value(pc_value),.immediate(immediate),
                       .alu_a(alu_a),.alu_b(alu_b),.writeback_data(writeback_data),
                       .data_out_a(data_out_a),.data_out_b(data_out_b),.alu_out(alu_out),.mdr_out(mdr_out));


    always #5 clk=~clk;
    
    task automatic rst_check();
      @(negedge clk);
      reset=1;
      write_en_a = 0; write_en_b = 0; alu_en = 0; mdr_en = 0;
      exp_a = 16'h0000; exp_b = 16'h0000; exp_alu = 16'h0000; exp_mdr = 16'h0000;
      
      
      @(posedge clk);
      #1;
      reset=0;
      
      
    endtask
  
  task automatic load(input en_a,en_b,en_alu,en_mdr,
                      input [15:0] a,b,alu,mdr);
    @(negedge clk)
    write_en_a=en_a;
    write_en_b=en_b;
    alu_en=en_alu;
    mdr_en=en_mdr;
    data_in_a=a;
    data_in_b=b;
    alu_result=alu;
    mem_read_data=mdr;
    
    if(en_a==1)
      exp_a=a;
    if(en_b==1)
      exp_b=b;
    if(en_alu==1)
      exp_alu=alu;
    if(en_mdr==1)
      exp_mdr=mdr;
    
    @(posedge clk)
    #1;
    if(data_out_a==exp_a && data_out_b==exp_b && alu_out==exp_alu && mdr_out==exp_mdr)begin
      $display(" PASS : A=%0h B=%0h ALU_OUT=%0h MDR_OUT=%0h",data_out_a,data_out_b,alu_out,mdr_out);
    end
    else begin
      $display(" FAIL : A=%0h EXP_A=%0h B=%0h  EXP_b=%0h ALU_OUT=%0h  EXP_ALU=%0h MDR_OUT=%0h  EXP_mdr=%0h",data_out_a,exp_a,data_out_b,exp_b,alu_out,exp_alu,mdr_out,exp_mdr);
    end
    write_en_a = 0; write_en_b = 0; alu_en = 0; mdr_en = 0;
  endtask
  
  
  task automatic mux(input sel_a,input [1:0] sel_b,input mtr);
    logic [15:0] exp_opa, exp_opb, exp_wb;
    begin
        alu_sel_a = sel_a;  alu_sel_b = sel_b;  mem_to_reg = mtr;
        #1;                                           // combinational: no                                                               clock edge

        exp_opa = sel_a ? exp_a : pc_value;           // 1: register A, 0: PC
        case (sel_b)
            2'b00 : exp_opb = exp_b;                  // register B
            2'b01 : exp_opb = immediate;
            2'b10 : exp_opb = 16'd1;                  // constant 1
            2'b11 : exp_opb = 16'h0000;
        endcase
        exp_wb = mtr ? exp_mdr : exp_alu;             // 1: MDR, 0: ALUOut

        if (alu_a === exp_opa && alu_b === exp_opb && writeback_data === exp_wb) begin
            pass_cnt++;
            $display("PASS [mux] sel_a=%b sel_b=%b mtr=%b alu_a=%h alu_b=%h wb=%h",
                     sel_a, sel_b, mtr, alu_a, alu_b, writeback_data);
        end else begin
            fail_cnt++;
            $display("FAIL [mux] sel_a=%b sel_b=%b mtr=%b got a=%h b=%h wb=%h exp a=%h b=%h wb=%h",
                     sel_a, sel_b, mtr, alu_a, alu_b, writeback_data, exp_opa, exp_opb, exp_wb);
        end
    end
    
  endtask
  
  // All 16 select combinations (includes the unused alu_sel_b = 11)
    task automatic sweep();
        begin
            for (int a = 0; a < 2; a++)
                for (int b = 0; b < 4; b++)
                    for (int m = 0; m < 2; m++)
                        mux(a[0], b[1:0], m[0]);
        end
    endtask

    // ---------- Main test ----------
    initial begin
        // starting value for every input
        reset = 0;clk=0;  write_en_a = 0;  write_en_b = 0;  alu_en = 0;               mdr_en = 0;
        alu_sel_a = 0;  alu_sel_b = 2'b00;  mem_to_reg = 0;
        data_in_a = 0;  data_in_b = 0;  alu_result = 0;  mem_read_data = 0;
        pc_value = 16'h3333;  immediate = 16'h4F4F;

        // 1. Reset, then a few mux checks (registers are 0, PC and immediate still show)
        rst_check();
        mux(0,0,0);  mux(1,0,0);  mux(0,1,0);  mux(1,2'b10,1);

        // 2. Load all four, one at a time, hold, two at once
        load(1,1,1,1, 16'h1111, 16'h2222, 16'h5555, 16'h6666);
        load(1,0,0,0, 16'hAAAA, 16'hBBBB, 16'hCCCC, 16'hDDDD);
        load(0,1,0,0, 16'h1234, 16'h5678, 16'h9ABC, 16'hDEF0);
        load(0,0,1,0, 16'h0A0A, 16'h0B0B, 16'h0C0C, 16'h0D0D);
        load(0,0,0,1, 16'h1A1A, 16'h1B1B, 16'h1C1C, 16'h1D1D);
        load(0,0,0,0, 16'hFFFF, 16'hEEEE, 16'hDDDD, 16'hCCCC);   // hold: nothing changes
        load(1,0,0,1, 16'h7777, 16'h8888, 16'h9999, 16'h4444);

        // 3. Mux sweep with distinct, nonzero sources
        sweep();

        // 4. Direct paths: PC and immediate must follow with no clock edge
        pc_value  = 16'h7A7A;  mux(0,0,0);
        immediate = 16'h5B5B;  mux(0,1,0);

        // 5. Reset after loading: everything back to 0000
        rst_check();
        sweep();

        // 6. Random: random enables, data, PC, immediate and selects
        verbose = 0;
        repeat (10) begin
            std::randomize(r_en, r_a, r_b, r_alu, r_mdr, r_pc, r_imm, r_sel_a, r_sel_b, r_mtr);
            pc_value = r_pc;  immediate = r_imm;
            load(r_en[3], r_en[2], r_en[1], r_en[0], r_a, r_b, r_alu, r_mdr);
            mux(r_sel_a, r_sel_b, r_mtr);
        end

        $display("PASS=%0d FAIL=%0d -> %s", pass_cnt, fail_cnt,
                 (fail_cnt == 0) ? "TEST PASSED" : "TEST FAILED");
    
    
        $finish;
  end
    
    

    initial begin
        $dumpfile("interm_reg_mux.vcd");
        $dumpvars(0,interm_reg_mux_tb);
    end

    initial begin
        #100_000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
