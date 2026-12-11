`timescale 1ns/1ps
module immediate_generator(
  input [5:0]immediate_in,
  input [5:0]offset_in,
  output [15:0]immediate_out,
  output [15:0]offset_out
  );
  	
  assign immediate_out = {{10{immediate_in[5]}},immediate_in};
  assign offset_out    = {{10{offset_in[5]}},offset_in};
  
  
endmodule