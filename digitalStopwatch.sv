module divClock(input logic clk, reset, output logic oClock);
	logic [25:0] count;
	always @( posedge clk, posedge reset)begin
		if(count === 50)//frequency
		begin
			count <= 0;
			oClock <= ~oClock;
		end
		else if (count < 50) count <= count + 1;
		else
		begin
		oClock <= 0;
		count <= 0;
		end
	end
endmodule
module counter(input logic clk, reset, lap, output logic[5:0] s);
	logic mClk;
	assign combinedReset = reset | lap;
	divClock newClock(clk, combinedReset, mClk);
	always @( posedge mClk, posedge combinedReset)begin
		if(s === 59) s <= 0;
		else if (s < 59) s <= s+1;
		else s <= 0;
	end
endmodule
