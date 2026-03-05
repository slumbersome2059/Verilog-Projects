module tLSimulator(
input logic Ta, Tb, clk, reset, output logic [1:0] La, Lb);
typedef enum logic [1:0] {S0, S1, S2, S3} statetype;
statetype state, nextState;
always_ff @ (posedge clk, posedge reset)
	if (reset) state <= S0;
	else begin state <= nextState; end
always_comb
	case(state)
		S0: if(Ta) nextState = S0; else nextState = S1;	
		S1: nextState = S2;
		S2: if(Tb) nextState = S2; else nextState = S3;	
		S3: nextState = S0;
		default: nextState = S0;
	endcase
assign La = { nextState[1], nextState[0] & ~nextState[1]};
assign Lb = { ~ nextState[1], nextState[1] & nextState[0]}; 
endmodule
