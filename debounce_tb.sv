`timescale 1ns / 1ns
module debounce_tb();
	logic clk;
	logic bouncy;
	logic rst;
	logic [13:0] count;
	debounce dut(clk, rst, bouncy, clean
, count);
 	initial
		begin
			clk = 0;
			rst = 1;
			# 0.005 rst = 0;
		end
	always #10 clk<= !clk;//#0.000000001
	always begin bouncy <= 0;#1000000 bouncy <= 1; #50000 bouncy <= 0; #50000 bouncy <= 1; #1000000 bouncy <= 0; end	
endmodule
