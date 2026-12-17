//========================================================================
// PendingTable unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/PendingTable.sv"

module Top ();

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

  logic wen_D, wen_W;
  logic [5:0] waddr_D, waddr_W;
  logic [5:0] raddr_rs1, raddr_rs2;
  logic [5:0] rdata_rs1, rdata_rs2;

  PendingTable dut (.*);

  //----------------------------------------------------------------------
  // Check
  //----------------------------------------------------------------------
  // TestUtilsClkRst starts each check one time unit after a rising edge.
  // Sample the free register before the next rising edge updates the queue.

  task automatic check
  (
    input logic [5:0] raddr_rs1_,
    input logic [5:0] raddr_rs2_,
    input logic       wen_D_,
    input logic [5:0] waddr_D_,
    input logic       wen_W_,
    input logic [5:0] waddr_W_,

    input logic [5:0] rdata_rs1_,
    input logic [5:0] rdata_rs2_
  );

    t.num_checks += 1;

    raddr_rs1 = raddr_rs1_;
    raddr_rs2 = raddr_rs2_;
    wen_D     = wen_D_;
    waddr_D   = waddr_D_;
    wen_W     = wen_W_;
    waddr_W   = waddr_W_;

    #8;

    `ECE2300_CHECK_EQ( rdata_rs1, rdata_rs1_ );
    `ECE2300_CHECK_EQ( rdata_rs2, rdata_rs2_ );

    #2;

  endtask

  task test_case_1_basic();

    t.test_case_begin("test_case_1_basic");

    //     rs1 rs2  D_en D_addr  W_en W_addr  pend1  pend2
    check( 32, 33,    1,    32,    0,     0,     0,    0 ); // Set p32
    check( 32, 33,    1,    33,    1,    32,     1,    0 ); // Set p33 and clear p32
    check( 32, 33,    0,     0,    1,    33,     0,    1 ); // Clear p33
    check( 32, 33,    0,     0,    0,     0,     0,    0 ); // Both ready

    t.test_case_end();
  endtask

  task test_case_2_p0_update();

    t.test_case_begin("test_case_2_p0_update");

    //     rs1 rs2  D_en D_addr  W_en W_addr  pend1  pend2
    check( 0, 33,    1,    0,    0,     0,     0,    0 );
    check( 0, 33,    1,    0,    0,     0,     0,    0 );
    check( 0, 33,    0,    0,    1,     0,     0,    0 );

    t.test_case_end();
  endtask

  task test_case_3_simultaneous_update();

    t.test_case_begin("test_case_3_simultaneous_update");

    //     rs1 rs2  D_en D_addr  W_en W_addr  pend1  pend2
    check( 32, 33,    1,    32,    0,     0,     0,    0 );
    check( 32, 33,    1,    33,    1,    32,     1,    0 );
    check( 32, 33,    1,    34,    1,    33,     0,    1 );
    check( 33, 34,    0,     0,    1,    34,     0,    1 );
    check( 33, 34,    0,     0,    0,     0,     0,    0 );

    t.test_case_end();
  endtask


  initial begin
    t.test_bench_begin();

    if (t.n == 0 || t.n == 1) test_case_1_basic();
    if (t.n == 0 || t.n == 2) test_case_2_p0_update();
    if (t.n == 0 || t.n == 3) test_case_3_simultaneous_update();

    t.test_bench_end();
  end
endmodule
