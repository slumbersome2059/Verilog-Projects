`timescale 1ns/1ns

module divideByFive_tb;

// Testbench wires
logic [0:0] y;
logic clk, reset;

// Instantiate the module to test
divFive DUT(.*);

// Initialize signals
initial begin
    {clk, reset} = 3'b001;
end

// Release reset signal and activate enable signal
// (after 15-unit delay)
initial begin
    #15;
    reset = 0;
end

// Clock
always begin
    #10 clk = ~clk;
end

endmodule
