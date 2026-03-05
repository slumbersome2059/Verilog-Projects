//debouncer sv
module debounce(input logic clk, 
	input logic rst, 
	input logic bouncy_in, 
	output reg clean_out);
	reg sync;
	synchroniser newSync(bouncy_in, clk, sync);
	logic prev = sync;
	logic [13:0] count;
	always_ff @(posedge clk, posedge rst)
		begin
		if(rst) 
			begin
			count <= 0;
			clean_out <= sync;
			end
		else
			begin
			if(sync !== prev) 
				begin
				count <= 0;
				prev <= sync;
				end
			else if(count > 15000) 
				begin
				clean_out <= sync;
				count <= 0;
				end
			else count <= count + 1;
			end
		end
endmodule