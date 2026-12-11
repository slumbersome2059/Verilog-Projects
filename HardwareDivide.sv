module alu_div (
    input  logic        clk, rst,
    input  logic [1:0]  op,
    input  logic [31:0] a, b,
    output logic [31:0] result,
    input  logic        start,
    output logic        done
  );

  // insert your code here
  typedef enum logic {IDLE, CALC} statetype;
  logic [62:0] accQuoReg;
  logic [31:0] denReg;
  logic [4:0] count;
  
  //maths per iteration
  
  logic [63:0] outAccQuo;
  statetype state;
  always_comb
    begin
      if(accQuoReg[62:31] < denReg)
        begin
          outAccQuo = {accQuoReg[62:31], accQuoReg[30:0], 1'b0};
        end
      else
        begin
          outAccQuo = {accQuoReg[62:31] - denReg, accQuoReg[30:0], 1'b1};
        end
    end

  

  logic [1:0] opReg;
  logic negateOut;
  logic remNegate;
    
  always_ff @(posedge clk, posedge rst)
    if(rst)
      begin
        state <= IDLE;
        accQuoReg <= 0;
        denReg <= 0;
        count <= 0;
        negateOut <= 0;
        remNegate <= 0;
      end
    else
      begin
        case(state)
          IDLE:
            begin
              if(start)
                begin
                  accQuoReg <= {31'b0, (a[31] == 1 & op[0] == 0) ? ~a + 1: a};
                  denReg <= (b[31] == 1 & op[0] == 0) ? ~b + 1: b;
                  state <= CALC;
                  done <= 0;
                  opReg <= op;
                  negateOut <= ((a[31] == 1 & op[0] == 0) ^ (b[31] == 1 & op[0] == 0))&(b!=0);
                  remNegate <= (a[31] == 1 & op[0] == 0);
                end
            end
          CALC:
            begin
              if(count == 31)
                begin
                  count <= 0;
                  state <= IDLE;
                  done <= 1;
                  result <= opReg[1] ? (remNegate ? ~(outAccQuo[63:32]) + 1 : outAccQuo[63:32]) : (negateOut ? ~(outAccQuo[31:0]) + 1 : outAccQuo[31:0]);
                  $display("negateOut=%b, remNegate=%b", negateOut, remNegate);
                end
              else
                begin
                  count <= count + 1;
                  done <= 0 & opReg[0];
                  accQuoReg <= outAccQuo[62:0];
                end
            end
        endcase
      end
    
  
endmodule // alu_div
