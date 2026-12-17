//========================================================================
// ART unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/ART.sv"

module Top #( parameter p_preg_num = 41 ) ();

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

  logic commit, dst_valid;
  logic [4:0] areg;
  logic [preg_addr_nbits-1:0] preg;

  ART #(
    .p_preg_num (p_preg_num)
  ) dut (.*);

  //----------------------------------------------------------------------
  // Check
  //----------------------------------------------------------------------
  // ART has no read port. Sample the selected mapping before the commit edge.

  task automatic check
  (
    input logic                       commit_,
    input logic                       dst_valid_,
    input logic [4:0]                 areg_,
    input logic [preg_addr_nbits-1:0] preg_,
    input logic [preg_addr_nbits-1:0] expected_preg_
  );

    t.num_checks += 1;

    commit    = commit_;
    dst_valid = dst_valid_;
    areg      = areg_;
    preg      = preg_;

    #8;

    `ECE2300_CHECK_EQ( dut.entries[areg], expected_preg_ );

    #2;

  endtask

  task test_case_1_basic();

    t.test_case_begin("test_case_1_basic");

    //     commit dst_valid areg preg current_preg
    check(    1,      1,      5,  32,     5       ); // Commit x5 from p5 to p32
    check(    0,      1,      5,  33,    32       ); // No commit
    check(    0,      0,      5,   0,    32       ); // x5 still maps to p32
    check(    0,      0,      6,   0,     6       ); // x6 maintain its original mapping

    t.test_case_end();
  endtask

  task test_case_2_dst_valid_0();

    t.test_case_begin("test_case_2_dst_valid_0");

    //     commit dst_valid areg preg current_preg
    check(    1,      1,      5,  32,     5       );
    check(    1,      0,      5,  33,    32       );
    check(    0,      1,      5,  34,    32       );
    check(    1,      1,      5,  35,    32       );
    check(    0,      0,      5,  36,    35       );

    t.test_case_end();
  endtask

  task test_case_3_x0_update();

    t.test_case_begin("test_case_3_x0_update");

    //     commit dst_valid areg preg current_preg
    check(    1,      0,      0,  0,     0       );
    check(    0,      0,      0,  0,     0       );

    t.test_case_end();
  endtask

  task test_case_4_assertion_1();

    t.test_case_begin("test_case_4_assertion_1");

    //     commit dst_valid areg preg current_preg
    check(    1,      1,      0,  0,     0       );

    $fatal(1, "assert_x0_dst_valid_0 not triggered!");

    t.test_case_end();
  endtask

  task test_case_5_assertion_2();

    t.test_case_begin("test_case_5_assertion_2");

    //     commit dst_valid areg preg current_preg
    check(    1,      0,      0,  2,     0       );

    $fatal(1, "assert_x0_with_p0 not triggered!");

    t.test_case_end();
  endtask

  initial begin
    t.test_bench_begin();

    if (t.n == 0 || t.n == 1) test_case_1_basic();
    if (t.n == 0 || t.n == 2) test_case_2_dst_valid_0();
    if (t.n == 0 || t.n == 3) test_case_3_x0_update();
    if (t.n == 4) test_case_4_assertion_1();
    if (t.n == 5) test_case_5_assertion_2();

    t.test_bench_end();
  end
endmodule
