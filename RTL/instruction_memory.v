`timescale 1ns/1ps
module instruction_memory(
  input [7:0]addr, //8-bit address
  output [15:0]instruction  //16-bit instruction output
   );
   
  reg [15:0] instr_mem [0:255]; //256 locations each has 16 bit value
  integer i;
  initial begin
    for(i=0;i<256;i=i+1)begin
      instr_mem[i]=16'hA000+i;
    end
    instr_mem[0]=16'hA000;
    instr_mem[1]=16'hA001;
    instr_mem[2]=16'hA002;
  end
    
  assign instruction=instr_mem[addr];
  
  
endmodule
  
  
  
  