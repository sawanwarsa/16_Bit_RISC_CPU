`timescale 1ns/1ps
module data_memory_tb();
    logic clk=0,reset;
    logic mem_read,mem_write;
    logic [7:0]address;
    logic [15:0]write_data;
    logic [15:0]read_data;
    logic [15:0]exp_read;
    logic [15:0]array [0:255];
  	integer i;
	int pass=0,fail=0;
    data_memory dut(.clk(clk),.reset(reset),.mem_read(mem_read),
    .mem_write(mem_write),.address(address),.write_data(write_data),
    .read_data(read_data));

    always #5 clk=~clk;
  
  task automatic rst_check();
    @(negedge clk);
    reset=1;mem_read=0;mem_write=0;
    for(i=0;i<256;i=i+1)
        array[i]=0;
        exp_read=16'h0000;
    
    @(posedge clk);
    @(negedge clk);
    reset=0;
  endtask
      
      
      
  task automatic values(input read,input write ,input [7:0]addr,input [15:0]data,input string msg);  
        @(negedge clk);
        mem_read=read;
        mem_write=write;
        address=addr;
        write_data=data;
        
        case({read,write})
            2'b01 :array[addr]=data;//write
            2'b10 :exp_read=array[addr];//read
            2'b11 :array[addr]=data; //write wins
            default : ;
        endcase
      
      	
        @(posedge clk);
        #1;
      	begin
          if(read_data===exp_read)begin
            pass++;
            $display("PASS [%s] rd=%0b rw=%0b addr=%0d data=%0h             rddata=%0h",msg,read,write,addr,data,read_data);
          end else begin
            fail++;
            $display("Fail [%s] rd=%0b rw=%0b addr=%0d data=%0h              read_data=%0h exp_read=%0h",msg,read,write,addr,data,
                     read_data,exp_read);
          end
        end
          

    endtask
    
    initial begin
      reset=0;mem_read=0;mem_write=0;address=0;
      write_data=0;exp_read=0;   // no clk=0, no reset=1
        rst_check();                                                        // reset FIRST

        values(1,0,8'd10, 16'h0000,"read 10 after reset");   // expect 0000
        values(0,1,8'd10, 16'hA000,"write 10");              // read_data holds 0000
        values(1,0,8'd10, 16'h0000,"read 10 back");          // expect A000  <- first real data
        values(1,0,8'd15, 16'h0000,"read 15 unwritten");     // expect 0000
        values(1,1,8'd11, 16'hFF00,"both high, write 11");   // write wins, read_data holds 0000
        values(1,0,8'd11, 16'h0000,"read 11 back");          // expect FF00
        values(0,0,8'd100,16'hA0B0,"hold");                  // holds FF00
        rst_check();                                         // second reset
        values(1,0,8'd10, 16'h0000,"read 10 after reset 2"); // expect 0000
        $display("Pass=%0d Fail=%0d ",pass,fail);
        $finish;

    end

    initial begin
        $dumpfile("data_memory.vcd");
        $dumpvars(0,data_memory_tb);
    end
    initial begin    
        #100_000;
        $display("TIMEOUT");
        $finish;
    end
endmodule