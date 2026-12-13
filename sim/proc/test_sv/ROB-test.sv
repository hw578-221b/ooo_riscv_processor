//========================================================================
// ROB unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/ROB.sv"

module Top #(
  parameter int p_preg_num = 41,
  parameter int p_rob_entry_num = 16
);

  //----------------------------------------------------------------------
  // Setup
  //----------------------------------------------------------------------

  logic clk, reset;

  TestUtilsClkRst t 
  ( 
    .clk(clk), 
    .rst(reset) 
  );

  //----------------------------------------------------------------------
  // Instantiate DUT
  //----------------------------------------------------------------------
  localparam preg_addr_nbits = $clog2(p_preg_num);

  // ROB entry defintion
  typedef struct packed {
    logic valid;
    logic pending;                     
    logic [1:0] csrw;                  
    logic dst_valid;
    logic [preg_addr_nbits-1:0] preg;
    logic [4:0] areg;                  
    logic [preg_addr_nbits-1:0] ppreg;
  } rob_entry_t;

  ROB #(
    .rob_entry_t     (rob_entry_t),
    .p_preg_num      (p_preg_num),
    .p_rob_entry_num (p_rob_entry_num)
  ) dut (.*);

  //----------------------------------------------------------------------
  // Check
  //----------------------------------------------------------------------

  // TestUtilsClkRst starts each check one time unit after a rising edge.
  // Sample the old mappings before the next rising edge updates the table.
  task automatic check(
    input logic       valid,
    input logic [4:0] src1, src2, dst,
    input preg_t      free_id,
    input preg_t      exp_src1, exp_src2, exp_dst, exp_old
  );
  
    t.num_checks += 1;

    dst_valid = valid;
    rs1_areg  = src1;
    rs2_areg  = src2;
    rd_areg   = dst;
    free_preg = free_id;

    #8;

    `ECE2300_CHECK_EQ( rs1_preg, exp_src1 );
    `ECE2300_CHECK_EQ( rs2_preg, exp_src2 );
    `ECE2300_CHECK_EQ( rd_preg,  exp_dst  );
    `ECE2300_CHECK_EQ( ppreg,    exp_old  );

    #2;

  endtask


  initial begin
    t.test_bench_begin();
    
    if (t.n == 0 || t.n == 1) 
    if (t.n == 0 || t.n == 2) 
    if (t.n == 0 || t.n == 3) 

    t.test_bench_end();
  end
endmodule
