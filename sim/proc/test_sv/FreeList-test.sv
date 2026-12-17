//========================================================================
// FreeList unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/FreeList.sv"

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

  logic deq_rdy, deq_val, enq_val;
  logic [5:0] enq_preg, free_preg;

  FreeList dut (.*);

  //----------------------------------------------------------------------
  // Check
  //----------------------------------------------------------------------
  // TestUtilsClkRst starts each check one time unit after a rising edge.
  // Sample the free register before the next rising edge updates the queue.

  task automatic check
  (
    input logic       deq_rdy_,
    input logic       enq_val_,
    input logic [5:0] enq_preg_,

    input logic       deq_val_,
    input logic [5:0] free_preg_
  );

    t.num_checks += 1;

    deq_rdy  = deq_rdy_;
    enq_val  = enq_val_;
    enq_preg = enq_preg_;

    #8;

    `ECE2300_CHECK_EQ( deq_val,   deq_val_   );
    `ECE2300_CHECK_EQ( free_preg, free_preg_ );

    #2;

  endtask

  task test_case_1_basic();

    t.test_case_begin("test_case_1_basic");

    //     deq_rdy enq_val enq_preg  deq_val free_preg
    check(    1,      0,      0,        1,      32 );
    check(    1,      0,      0,        1,      33 );
    check(    0,      0,      0,        1,      34 ); // hold when deq_rdy=0
    check(    1,      0,      0,        1,      34 ); // dequeue p34
    check(    1,      0,      0,        1,      35 );

    t.test_case_end();
  endtask

  task test_case_2_empty();

    t.test_case_begin("test_case_2_empty");

    //     deq_rdy enq_val enq_preg  deq_val free_preg
    for ( int i = 32; i < 41; i++ ) begin
    check(    1,      0,      0,        1,      i  );
    end
    check(    1,      0,      0,        0,      'z ); // Empty

    t.test_case_end();
  endtask

  task test_case_3_simultaneous_behavior();

    t.test_case_begin("test_case_3_simultaneous_behavior");

    //     deq_rdy enq_val enq_preg  deq_val free_preg
    for(int i=1; i<10; i=i+1) begin
    check(    1,      1,      i,        1,     i+31 ); // equeue and dequeue at same time
    end
    for(int i=1; i<10; i=i+1) begin
    check(    1,      0,      0,        1,      i );
    end
    check(    1,      0,      0,        0,      'z ); // Empty


    t.test_case_end();
  endtask

  task test_case_4_empty_bypass();

    t.test_case_begin("test_case_4_empty_bypass");

    //     deq_rdy enq_val enq_preg  deq_val free_preg
    for ( int i = 32; i < 41; i++ ) begin
    check(    1,      0,      0,        1,      i  );
    end
    check(    1,      0,      0,        0,      'z ); // Empty
    check(    1,      1,      5,        1,       5 ); // Bypass p5
    check(    1,      0,      0,        0,      'z ); // Empty (p5 not enqueue)
    check(    0,      1,      6,        1,       6 );
    check(    0,      0,      0,        1,       6 ); // Hold p6
    check(    1,      0,      0,        1,       6 );
    check(    1,      0,      0,        0,      'z ); // Empty

    t.test_case_end();
  endtask

  // Run separately with +test-case=5. The DUT's $fatal ends the simulation.
  task test_case_5_overflow_error();

    t.test_case_begin("test_case_5_overflow_error");

    // Reset fills the queue. Returning p2 without a dequeue must overflow.
    //     deq_rdy enq_val enq_preg  deq_val free_preg
    check(    0,      1,      2,        1,      32 );

    // check() returns one time unit after the offending rising edge.
    $fatal(1, "Expected assert_no_overflow to terminate the simulation");
  endtask

  initial begin
    t.test_bench_begin();

    if (t.n == 0 || t.n == 1) test_case_1_basic();
    if (t.n == 0 || t.n == 2) test_case_2_empty();
    if (t.n == 0 || t.n == 3) test_case_3_simultaneous_behavior();
    if (t.n == 0 || t.n == 4) test_case_4_empty_bypass();
    if (t.n == 5) test_case_5_overflow_error();

    t.test_bench_end();
  end
endmodule
