
`timescale 1s/1s

module trafficLightSimulator_tb;
	// Testbench wires
	logic [0:0] Ta;
	logic [0:0] Tb;
	logic [0:0] clk;
	logic [0:0] reset;
	logic [1:0] La, Lb;
	// Instantiate the module to test
	tLSimulator DUT(.*);

	// Initialize signals
	initial begin
	clk = 0;	
	reset = 1;
    	#1;
    	reset = 0;
	Ta = 1;
	#10;
	Tb = 1;
	end

	// Clock
	always begin
    	#5 clk = 1; #5 clk = 0;
	end
	//
	always begin
	#15 Ta = ~Ta;
	end
	//
	always begin
	#20 Tb = ~Tb;
	end
endmodule
