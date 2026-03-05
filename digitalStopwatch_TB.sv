// Specify simulation timescape
// Format: unit step / resolution
`timescale 1ms/1ms

module digitalStopwatch_tb;

// Testbench wires
logic clk, en, rst, lap;
logic[5:0] s;

// Instantiate the module to test
counter DUT(clk, rst, lap, s);

// Initialize signals
initial begin
    {clk, en, lap, rst} = 1;//this is saying {clk, en, lap, rst} = 0001
end

// Release reset signal and activate enable signal
// (after 15-unit delay)
initial begin
    #15 rst = 0;
    #5 rst = 1;
    #5 rst = 0;
    en = 1;
end

// Clock
always begin
    #10 clk = ~clk;
end
always begin
    #2500 lap = ~lap;
end
endmodule
