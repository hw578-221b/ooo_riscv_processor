`ifndef ROB_SV
`define ROB_SV

module ROB
#(
  // pass the type from Dpath into ROB so both modules share the exact specialized type
  parameter type rob_entry_t,
  
  parameter p_preg_num = 41,
  parameter p_rob_entry_num = 16,
  // parameters not meant to be set outside this module
  parameter rob_idx_nbits = $clog2(p_rob_entry_num),
  parameter preg_addr_nbits = $clog2(p_preg_num)
)(
  input  logic clk,
  input  logic reset,

  // ROB allocation (enqueue, single issue) in D stage
  input  logic enq_val,  // set high in D stage
  output logic enq_rdy,  // stall the pipeline when ROB is full
  input  rob_entry_t enq_msg,

  // for insts to track their the ROB entry
  output logic [rob_idx_nbits-1:0] tail,
  
  // ROB write in W stage (single issue), wren =1 and set pending field of wr_idx entry from 1 to 0
  input  logic wen,
  input  logic [rob_idx_nbits-1:0] wr_idx,

  // ROB read & dealloc in C stage (single issue), output head entry data when it's not pending
  // ART and FL need to update from rd_data when commit is high!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  output  logic commit,
  output  rob_entry_t rd_data,

  // preg addr for csrw insts to read from PRF for proc2mngr_data and stats_en
  // connect PRF read data to both proc2mngr_data and stats_en_q outside!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
  output logic [preg_addr_nbits-1:0] prf_rd_addr,

  // for csrw proc2mgnr commitment
  input  logic proc2mngr_rdy,
  output logic proc2mngr_val,

  // for csrw stats_en commitment
  output logic stats_en_wen
);

rob_entry_t entries [0:p_rob_entry_num-1];

logic full, enq_fire;
logic head_ready, commit_general, commit_csrw_p, commit_csrw_s;
logic [rob_idx_nbits-1:0] head;

assign enq_fire = enq_val && enq_rdy;
// accounts for same cycle dequeue when full!
assign enq_rdy = !reset && (!full || commit);
// this enable ROB to hold p_rob_entry_num entries instead of (p_rob_entry_num-1) entries
// use a register full if enq_rdy become one of the critical path
assign full = (head == tail) && rd_data.valid;

// read from ROB head at C
assign rd_data = entries[head];

// commitment for non-csrw instructions
assign commit_general = head_ready && (rd_data.csrw == 2'd0);
assign head_ready = !reset && rd_data.valid && !rd_data.pending;

// commitment for csrw proc2mngr instruction
assign commit_csrw_p = proc2mngr_val && proc2mngr_rdy;
// ouput high when these is valid csrw proc2mngr inst in ROB head
assign proc2mngr_val = head_ready && (rd_data.csrw == 2'd1);

// commitment for csrw stats instruction
assign commit_csrw_s = head_ready && (rd_data.csrw == 2'd2);
// output high when commit
assign stats_en_wen = commit_csrw_s;

// combined commit condtion
assign commit = commit_general || commit_csrw_p || commit_csrw_s;

// use preg field of head (for csrw inst) to read from PRF
assign prf_rd_addr = entries[head].preg;

always_ff @(posedge clk) begin
  if(reset) begin
    head <= '0;
    tail <= '0;
    entries <= '{default: '0}; // clear all fields of all entry, include valid bits
  end
  else begin 
    // all three events can happen at same edge, so don't use if/else if here

    // ROB allocation (enqueue) in D stage
    if(enq_fire) begin
      entries[tail] <= enq_msg;
      // overwrite the entry's valid bit with 1
      entries[tail].valid <= 1'd1;
      // % is only very cheap at power of 2, otherwise it will go into standard remainder
      tail <= (tail == p_rob_entry_num - 1)? '0 : (tail + 1'b1);
    end

    // ROB write in W stage
    if(wen) begin
      entries[wr_idx].pending <= 1'd0; // including when dst_valid is 0
    end

    // ROB read & dealloc in C stage
    if(commit) begin
      entries[head].valid <= 1'd0; // set valid to 0 when dequeue
      head <= (head == p_rob_entry_num - 1)? '0 : (head + 1'b1);
    end
  end
end
endmodule


// assemble ROB enqueue message in D stage
module ROB_msg_asm
#(
  // pass the type from Dpath into ROB so both modules share the exact specialized type
  parameter type rob_entry_t,
  parameter p_preg_num = 41,
  // parameters not meant to be set outside this module
  parameter preg_addr_nbits = $clog2(p_preg_num)
)(
  
  // from instruction decode table in D
  input  logic [1:0] csrw,
  input  logic dst_valid,
  input  logic [4:0] areg,

  // from RT
  input  logic [preg_addr_nbits-1:0] preg,
  input  logic [preg_addr_nbits-1:0] ppreg,

  // ROB enque message
  output rob_entry_t rob_enq_msg
);

// In D stage, pending bit for p0 producer is still 1, pending track inst completion
// for !dst_valid or csrw, also 1, those insts go through pipeline normally, prevent premature commitment 
 
assign rob_enq_msg.valid = 1'b1;
assign rob_enq_msg.pending = 1'b1;
assign rob_enq_msg.csrw = csrw;
assign rob_enq_msg.dst_valid = dst_valid;
assign rob_enq_msg.preg = preg;
assign rob_enq_msg.areg = areg;
assign rob_enq_msg.ppreg = ppreg;

endmodule

`endif /* ROB_SV */