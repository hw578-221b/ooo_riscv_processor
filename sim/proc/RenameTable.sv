`ifndef RENAMETABLE_SV
`define RENAMETABLE_SV

module RenameTable
#(
  parameter p_preg_num = 41,

  // parameters not meant to be set outside this module
  parameter preg_addr_nbits = $clog2(p_preg_num)
)(
  input  logic clk,
  input  logic reset,

  // from inst_unpack
  input  logic [4:0] rs1_areg,
  input  logic [4:0] rs2_areg,
  input  logic [4:0] rd_areg,

  // update RT in D stage
  input  logic dst_valid,

  // for IQ and ROB
  output logic [preg_addr_nbits-1:0] rs1_preg,
  output logic [preg_addr_nbits-1:0] rs2_preg,
  output logic [preg_addr_nbits-1:0] rd_preg,

  // from status (free) list
  input  logic [preg_addr_nbits-1:0] free_preg,

  // for ROB
  output logic [preg_addr_nbits-1:0] ppreg
);

// RT entry definition
logic [preg_addr_nbits-1:0] entries [0:31];

// unconditional combinational lookup for src and dst preg
// result will be discarded in ctrl unit if any field is not valid!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
assign rs1_preg = entries[rs1_areg];
assign rs2_preg = entries[rs2_areg];
// dst rename logic, x0 will be renamed to p0 which is always 0!
// when dst_valid=0,rd_preg will still get the free preg value but won't be accepted by ctrl unit!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
assign rd_preg = (rd_areg == 5'd0)? '0 : free_preg;
assign ppreg = (rd_areg == 5'd0)? '0 : entries[rd_areg];

always_ff @(posedge clk) begin
  if(reset) begin
    for(int i=0; i<32; i=i+1) entries[i] <= preg_addr_nbits'(i);
  end
  else begin
    // updata RT on valid rename in D (dst_valid is 0 when src is x0)
    if(dst_valid)
      entries[rd_areg] <= free_preg;
  end
end

`ifndef SYNTHESIS

assert_x0_mapping: assert property (
  @(posedge clk) disable iff (reset)
  entries[0] == '0
) else $fatal(1, "x0 mapping corrupted!");

assert_dst_invalid_when_x0: assert property (
  @(posedge clk) disable iff (reset)
  dst_valid |-> (rd_areg != 5'd0)
) else $fatal(1, "dst_valid is 1 when rd is x0!");

`endif

endmodule

`endif /* RENAMETABLE_SV */
