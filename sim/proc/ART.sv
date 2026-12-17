`ifndef ART_SV
`define ART_SV

// Architectural Rename Table
module ART
#(
  parameter p_preg_num = 41,

  // parameters not meant to be set outside this module
  parameter preg_addr_nbits = $clog2(p_preg_num)
)(
  input  logic clk,
  input  logic reset,

  // write ART in C stage, from ROB head
  input  logic commit,
  input  logic dst_valid,
  input  logic [4:0] areg,
  input  logic [preg_addr_nbits-1:0] preg

  // Add an output exposing all 32 committed mappings to restore the RT for future recovery!!!!!!!
);

// use RT for source regs' preg lookup, because consumers must depend on the latest preceding producer, even if it hasn't committed yet
// if the producer hasn't finished, the consumer waits in the IQ using the Pending Table
// reading from ART would give a stale value and violate RAW dependencies

// ART maintains committed mappings for architectural state and recovery!

// ART entry definition
logic [preg_addr_nbits-1:0] entries [0:31];

always_ff @(posedge clk) begin
  if(reset) begin
    for(int i=0; i<32; i=i+1) entries[i] <= preg_addr_nbits'(i);
  end
  else begin
    // update when ROB commit and there is valid destination reg (valid renaming)
    if(commit && dst_valid)
      entries[areg] <= preg;
  end
end

`ifndef SYNTHESIS

assert_x0_dst_valid_0: assert property (
  @(posedge clk) disable iff (reset)
  (areg == '0) |-> (dst_valid == 0)
) else $fatal(1, "dst_valid is not 0 when rd_areg is x0!");

assert_x0_with_p0: assert property (
  @(posedge clk) disable iff (reset)
  (areg == '0) |-> (preg == '0)
) else $fatal(1, "Corresponding preg is not p0 when rd_areg is x0!");

`endif /* SYNTHESIS */


endmodule

`endif /* ART_SV */