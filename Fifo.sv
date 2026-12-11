// Define custom struct
typedef struct packed {
    logic[2:0] op_type;
    logic[31:0] operand1;
    logic[31:0] operand2;
    logic[4:0] dest_reg;
  } ext_instr_t;
  
module twoentryfifo (
    input  logic       clk,
    input  logic       rst,
  
    // Producer side
    input  logic       push,
    input  ext_instr_t instr_in,
    output logic       ready,
  
    // Consumer side
    input  logic       pop,
    output ext_instr_t instr_out,
    output logic       valid,
  
    output logic [4:0] dest_reges [2]
  );

  // insert your code here
  ext_instr_t buffer[2];
  logic[1:0] capacity;
  logic read, write;

  logic slot0Valid;
  logic slot1Valid;

  assign slot0Valid = (capacity == 2'd2) || (capacity == 2'd1) && (read == 1'b0); //we need to know when there is an item in  slot 0, iff we decrease capacity to 1 and update read to 0(read is updated to next correct value) or capacity is 2 
  assign slot1Valid = (capacity == 2'd2) || (capacity == 2'd1) && (read == 1'b1);

  assign dest_reges[0] = slot0Valid ? buffer[0].dest_reg : 5'b0;//only update things in ff that you can't update combinationally
  assign dest_reges[1] = slot1Valid ? buffer[1].dest_reg : 5'b0;

  //The part to activate valid, ready and instr_out isn't done in flip flop so that when there is a pop and the buffer is full, ready will become 1 and producer can send a signal to push so the push can happen in the upcoming rising edge rather than waiting for rising edge after the upcoming one
  assign valid = push || (capacity > 2'b00);
  //You might worry about capacity being 1 and then a pop gets signalled and then valid is still 1 till the next clock edge. So basically that valid does not
  // exactly follow what's happening in the buffer, but if that happened pop(produced combinationally in consumer) is reliant on valid so then pop will go off and then our read won't increment
  // Also in consumer it will only latch instr_out at next clock edge so until then valid has to be on to show there is something there.
  /*
  Starting from an empty fifo, this is what happens.
  Look at each bp as progress in time
  - RISING_EDGE happens here
  - Producer produces things at certain rising edges(same clock as fifo and consumer), little time later push gets activated, 
  valid gets activated, pop is an AND of (some logic on readiness of consumer, valid) so pop is 1. Ready is 1 but ready was already 1, for now push  will be 1
  - RISING EDGE happens
  >P Consumer latches instr_out seeing valid 1
  >P Producer doesn't want to produce anything, so signals appropriately to its AND
  >P Capacity is decreased
  - Valid settles at false, pop becomes 0, ready is 1 
  */
  assign ready = pop || (capacity < 2'b10);
  assign instr_out = (capacity == 2'b00) ? instr_in : buffer[read];  
  //instr_out is given values when no popping happens because when popping does eventually happen it could be that necessary values are already there
  
  
  // insert your code here
  always_ff @(posedge clk, posedge rst)
    begin
      if(rst)
        begin
          //buffer not given because we don't care what it starts up with, valid and read will control stuff
          write <= 1'b0;
          read <= 1'b0;
          capacity <= 2'b00;
        end
      else
        begin
          
          if(push && pop && (capacity == 2'b01)) 
            begin 
              read <= read + 1'b1;
              buffer[write] <= instr_in;
              write <= write + 1'b1;
            end
          else if(push && pop && (capacity == 2'b10)) 
            begin 
              read <= read + 1'b1;
              buffer[write] <= instr_in;
              write <= write + 1'b1;
            end
          else if(push && !pop && (capacity < 2'b10)) 
            begin  
              buffer[write] <= instr_in; 
              capacity <= capacity + 1'b1; 
              write <= write + 1'b1;
            end
          else if(~push && pop && (capacity > 2'b00)) 
            begin 
              capacity <= capacity - 1'b1; 
              read <= read + 1'b1;
            end
        end    
    end

endmodule // twoentryfifo


