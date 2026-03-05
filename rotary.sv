//rotary sv
module rotary
  (
        input  logic clk,
        input  logic rst,
        input  logic [1:0] rotary_in,
        output logic [7:0] rotary_pos,
        output logic rot_cw,
        output logic rot_ccw,
	output logic a,
	output logic b
   );

        /* Add wire and register definitions */
	typedef enum logic [1:0] {S0,S1, S2, S3} stateType;
	stateType state, nextState;

        /* Instantiate debouncing components */
	
	debounce dZero(clk, rst, rotary_in[0], a);
	debounce dOne(clk, rst, rotary_in[1], b);
	logic a_prev;
	logic b_prev;
	
        /* Synchronous output value manipulation logic */
        always_ff @(posedge clk, posedge rst)
		begin
		if(rst) begin a_prev <= 0; b_prev <= 0; end
		else
			begin
			a_prev <= a;
			b_prev <= b;
			end
		end
        
	always_comb
	begin
	rot_cw = 0;
	rot_ccw = 0;
	case({b_prev,a_prev, b, a})
		4'b00_01:rot_cw = 1;
		4'b01_11:rot_cw = 1;
		4'b11_10:rot_cw = 1;
		4'b10_00:rot_cw = 1;

		4'b00_10:rot_ccw = 1;
		4'b10_11: rot_ccw = 1;
		4'b11_01:rot_ccw = 1;
		4'b01_00:rot_ccw = 1; 
		default: begin rot_cw = 0; rot_ccw = 0; end
	endcase
	end
	always_ff @(posedge clk, posedge rst)
	begin
		begin
		if(rst) begin rotary_pos <= 0; end
		else
			begin
			if(rot_cw === 1) rotary_pos <= rotary_pos + 1;
			else if(rot_ccw === 1) rotary_pos <= rotary_pos -1;
			end
		end
	end
	
 endmodule