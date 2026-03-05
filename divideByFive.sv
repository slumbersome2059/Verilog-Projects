module divFive(input logic clk, 
input logic reset, output logic y);

typedef enum logic [2:0] {S0, S1, S2, S3, S4} stateType;
//The enum above is exactly like a enum in ocaml typedef basically is used to give the name of this custom enum
// The enum automatically gives bits in increasing order to the Ss
stateType nextState, state;
always_ff @(posedge clk, posedge reset)
if (reset) 
state <= S0;
else state <= nextState;

always_comb 
case (state)
S0: nextState = S1;// = is blocking so basically all these = statements are evaluated one after another
S1: nextState = S2;// <= would be evaluated in parallel
S2: nextState = S3;
S3: nextState = S4;
S4: nextState = S0;
default: nextState = S0;
endcase
assign y = (state == S0);
endmodule