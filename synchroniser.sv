//Synchroniser
module synchroniser(input logic async_inp, clk, 
	output logic sync_out);
	logic q1;
	always @(posedge clk)
		begin
		q1 <= async_inp;
		sync_out <= q1;
		end
endmodule