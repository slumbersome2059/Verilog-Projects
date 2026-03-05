//rotary tb
`timescale 1ns / 1ps

// -----------------------------------------------------------------
// 2. The Testbench
// -----------------------------------------------------------------
module rotary_tb;

    // -- Testbench Signals --
    logic clk;
    logic rst;
    logic [1:0] rotary_in;  // {B, A}
    logic [7:0] rotary_pos;
    logic rot_cw;
    logic rot_ccw;
    logic a;
    logic b;

    // -- Timing Parameters --
    // Clock 100MHz (10ns)
    localparam CLK_PERIOD = 20; 
    
    // We need to wait longer than 0.3ms for the debouncer to accept a value.
    // 0.3ms = 300,000ns. Let's wait 400,000ns per step to be safe.
    localparam STEP_DELAY = 400000; 

    // -- Instantiate the Unit Under Test (UUT) --
    rotary dut (
        .clk(clk),
        .rst(rst),
        .rotary_in(rotary_in),
        .rotary_pos(rotary_pos),
        .rot_cw(rot_cw),
        .rot_ccw(rot_ccw), .a(a), .b(b)
    );

    // -- Clock Generation --
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // -- Stimulus --
    initial begin
        // 1. Initialization
        $display("Starting Simulation...");
        rst = 1;
        rotary_in = 2'b00;
        
        // Hold reset for a bit
        #100; 
        rst = 0;
        #100;
        
        $display("Test 1: Rotate Clockwise (CW)");
        // Sequence: 00 -> 01 -> 11 -> 10 -> 00
        // We use a task to handle the long delays required by the debouncer
        drive_quadrature(2'b01);
        drive_quadrature(2'b11);
        drive_quadrature(2'b10);
        drive_quadrature(2'b00);
        
        // Check result
        if (rotary_pos === 8'd4) $display("PASS: Counter incremented to 1");
        else $error("FAIL: Counter is %d (expected 1)", rotary_pos);


        $display("Test 2: Rotate Counter-Clockwise (CCW)");
        // Sequence: 00 -> 10 -> 11 -> 01 -> 00
        drive_quadrature(2'b10);
        drive_quadrature(2'b11);
        drive_quadrature(2'b01);
        drive_quadrature(2'b00);

        // Check result
        if (rotary_pos === 8'd0) $display("PASS: Counter decremented back to 0");
        else $error("FAIL: Counter is %d (expected 0)", rotary_pos);


        $display("Test 3: Noise/Bouncing (Should be ignored)");
        // We will toggle the input rapidly (every 100ns).
        // The debouncer requires 300,000ns stability, so this should change nothing.
        
        repeat(50) begin
            rotary_in = 2'b01;
            #100;
            rotary_in = 2'b00;
            #100;
        end
        
        // Wait a moment to ensure no delayed reaction
        #STEP_DELAY;
        
        if (rotary_pos === 8'd0) $display("PASS: Noise was ignored.");
        else $error("FAIL: Noise caused counter movement!");

        $display("Simulation Complete.");
        $stop;
    end

    // -- Helper Task --
    // Changes input and waits long enough for debouncer to latch it
    task drive_quadrature(input logic [1:0] val);
        begin
            rotary_in = val;
            #(STEP_DELAY); 
        end
    endtask

endmodule
