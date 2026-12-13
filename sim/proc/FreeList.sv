`ifndef FREELIST_SV
`define FREELIST_SV

// implement using bypass queue, trade lager area (need more FFs than table structure) for shorter time (no priority encoder to get first free preg)
module FreeList
#(
  parameter p_preg_num = 41,

  // parameters not meant to be set outside this module
  parameter preg_addr_nbits = $clog2(p_preg_num)
)(
  input  logic clk,
  input  logic reset,

  // free bit dealloc from RT in D
  input  logic deq_rdy,                         // when dst_valid (valid rename happens)
  output logic deq_val,                         // stall when no free preg available!
  output logic [preg_addr_nbits-1:0] free_preg, 

  // free bit alloc from ROB ppreg in C
  input  logic enq_val,                         // when ROB entry commit
  input  logic [preg_addr_nbits-1:0] enq_preg   // ppreg field in ROB head
);

// p0 is always not free (never enqueue)!

localparam fl_depth = p_preg_num-32;
localparam fl_idx_width = (fl_depth > 1) ? $clog2(fl_depth) : 1;

// free list entry definition
logic [preg_addr_nbits-1:0] entries [0:fl_depth-1];

logic [fl_idx_width-1:0] head, tail, next_head, next_tail;
logic full, empty, deq_fire, enq_fire, bypass;

// Storage status
assign empty = (head == tail) && !full;

// have valid data (deq_val) when not empty or when empty and there is enq request (bypass behavior)!!!!!!!
assign deq_val = !reset && (!empty || enq_fire);
assign deq_fire = deq_val && deq_rdy;
// no enqueue when inst with p0 producer commits, as p0 is never free and always tied to x0!
// enq_rdy should always be 1 (no enqueue backpressure) as FL design to be never overflow!
assign enq_fire = !reset && enq_val && (enq_preg != '0);

assign next_tail = (tail == fl_depth-1)? '0 : tail + 1;
assign next_head = (head == fl_depth-1)? '0 : head + 1;

// combinational C-to-D free preg bypassing
// when consumer need data (deq_rdy), queue is empty but has a valid data to be entered (enq_fire)
// also need to set deq_val, indicating there is data to pass (though not from queue), for consumer to accept
assign bypass = deq_rdy && enq_fire && empty;
// use empty here! when empty, use the enq data for free_reg, since all data in the queue now are staled data
// regardless of whether this is a bypass queue or not
assign free_preg = empty? enq_preg : entries[head];

always_ff @(posedge clk) begin
  if(reset) begin
    for(int i=0; i<fl_depth; i=i+1)  // no generate inside always_ff, evaluated during simulation
      entries[i] = preg_addr_nbits'(i + 32);
    head <= '0;
    tail <= '0; // tail is the next data slot to be written, so when full it should be 0!
  end
  else begin
    // no actual enqueue action when bypass (go directly to RT in D)
    if(enq_fire && !bypass) begin
      entries[tail] <= enq_preg;
      tail <= next_tail;
    end
    // no actual dequeue action when bypass (deq_fire will be 1!)
    if(deq_fire && !bypass) begin
      head <= next_head;
    end
  end
end

// registered full flag, enable all entries to store data (head and tail can overlap)!!!!!
always_ff @(posedge clk) begin
  if(reset) begin
    full <= 1'b1;
  end
  else begin
    // no need to gate with !bypass, as when bypass, both enq_fire and deq_fire is 1
    if(enq_fire && !deq_fire)
      full <= (next_tail == head);
    else if(!enq_fire && deq_fire)
      full <= 1'b0;
    // if both enq_fire and deq_fire, entry count stay the same, full flag don't update
  end
end

`ifndef SYNTHESIS

assert_no_overflow: assert property (
  @(posedge clk) disable iff (reset)
  !(full && enq_fire && !deq_fire)
) else $fatal(1, "FreeList overflow!");

assert_no_p0_alloc: assert property (
  @(posedge clk) disable iff (reset)
  deq_fire |-> (free_preg != '0)
) else $fatal(1, "Allocated p0 from FL!");

assert_bypass_empty: assert property (
  @(posedge clk) disable iff (reset)
  bypass |=> empty
) else $error(1, "Queue is not empty after bypass!");

`endif /* SYNTHESIS */

endmodule

`endif /* FREELIST_SV */