`ifndef PENDINGTABLE_SV
`define PENDINGTABLE_SV

// 2 read ports, 2 write ports
module PendingTable
#(
  parameter p_preg_num = 41,

  // parameters not meant to be set outside this module
  parameter preg_addr_nbits = $clog2(p_preg_num)
)(
  input  logic clk,
  input  logic reset,

  // pending bit read in D (to IQ)
  input  logic [preg_addr_nbits-1:0] raddr_rs1,
  input  logic [preg_addr_nbits-1:0] raddr_rs2,
  output logic [preg_addr_nbits-1:0] rdata_rs1,
  output logic [preg_addr_nbits-1:0] rdata_rs2,

  // pending bit write (single issue, one wport per stage)
  input  logic wen_D, // D stage update pending bit to 1
  input  logic [preg_addr_nbits-1:0] waddr_D,
  input  logic wen_W, // W stage update pending bit to 0
  input  logic [preg_addr_nbits-1:0] waddr_W
);

// write address won't never be the same due to the PRF recycling policy!

logic [p_preg_num-1:0] pending_bits;

assign rdata_rs1 = pending_bits[raddr_rs1];
assign rdata_rs2 = pending_bits[raddr_rs2];

always_ff @(posedge clk) begin
  if(reset) begin
    pending_bits <= '0;
  end
  else begin
    // p0 is always not pending, therefore not updated!
    if(wen_D && (waddr_D != '0))
      pending_bits[waddr_D] <= 1'b1;
    
    if(wen_W && (waddr_W != '0))
      pending_bits[waddr_W] <= 1'b0;
  end
end

`ifndef SYNTHESIS

assert_no_write_collosion: assert property (
  @(posedge clk) disable iff (reset)
  (wen_D && wen_W && (waddr_D != '0) && (waddr_W != '0)) |-> (waddr_D != waddr_W)
) else $fatal(1, "D and W write to the same preg pending bit in PT!");

assert_p0_not_pending: assert property (
  @(posedge clk) disable iff (reset)
  (pending_bits[0] == 1'b0)
) else $fatal(1, "p0 is pending in PT!");

`endif /* SYNTHESIS */

endmodule

`endif /* PENDINGTABLE_SV */
