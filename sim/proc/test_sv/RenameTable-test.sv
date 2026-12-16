//========================================================================
// RenameTable unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/RenameTable.sv"

module Top();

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

  // use default 41 preg for testing
  logic       dst_valid;
  logic [4:0] rs1_areg, rs2_areg, rd_areg;
  logic [5:0] free_preg, rs1_preg, rs2_preg, rd_preg, ppreg;

  RenameTable dut (.*);

  //----------------------------------------------------------------------
  // Check
  //----------------------------------------------------------------------
  // TestUtilsClkRst starts each check one time unit after a rising edge.
  // Sample the old mappings before the next rising edge updates the table.

  task automatic check
  (
    input logic       dst_valid_,
    input logic [4:0] rs1_areg_,
    input logic [4:0] rs2_areg_,
    input logic [4:0] rd_areg_,
    input logic [5:0] free_preg_,
    input logic [5:0] rs1_preg_,
    input logic [5:0] rs2_preg_,
    input logic [5:0] rd_preg_,
    input logic [5:0] ppreg_
  );
  
    t.num_checks += 1;

    dst_valid = dst_valid_;
    rs1_areg  = rs1_areg_;
    rs2_areg  = rs2_areg_;
    rd_areg   = rd_areg_;
    free_preg = free_preg_;

    #8;

    `ECE2300_CHECK_EQ( rs1_preg, rs1_preg_ );
    `ECE2300_CHECK_EQ( rs2_preg, rs2_preg_ );
    `ECE2300_CHECK_EQ( rd_preg,  rd_preg_  );
    `ECE2300_CHECK_EQ( ppreg,    ppreg_    );

    #2;

  endtask

  task test_case_1_rename();

    t.test_case_begin("test_case_1_rename");

    //    val rs1 rs2 rd free   s1  s2  rd old
    check(  1, 0,  0,  5, 32,   0,  0, 32,  5 );
    check(  1, 5,  0,  5, 33,  32,  0, 33, 32 );

    t.test_case_end();
  endtask

  task test_case_2_waw();

    t.test_case_begin("test_case_2_waw");

    //    val rs1 rs2 rd free   s1  s2  rd old
    check(  1, 1,  2,  5, 32,   1,  2, 32,  5 );
    check(  1, 5,  3,  5, 33,  32,  3, 33, 32 );
    check(  1, 5,  4,  5, 34,  33,  4, 34, 33 );

    check(  0, 5,  0,  0, 35,  34,  0,  0,  0 );

    t.test_case_end();
  endtask

  task test_case_3_rd_p0();

    t.test_case_begin("test_case_3_rd_p0");

    //    val rs1 rs2 rd free   s1  s2  rd old
    check(  0, 0,  5,  0, 32,   0,  5,  0,  0 );
    check(  0, 0,  6,  0, 32,   0,  6,  0,  0 );
    check(  0, 0,  0,  0, 32,   0,  0,  0,  0 );

    t.test_case_end();
  endtask

  // A disabled write still drives rd_preg but must leave the mapping intact.
  task test_case_4_dst_valid_0();

    t.test_case_begin("test_case_4_dst_valid_0");

    //    val rs1 rs2 rd free   s1  s2  rd old
    check(  0, 5,  0,  5, 32,   5,  0, 32,  5 );
    check(  1, 5,  0,  5, 32,   5,  0, 32,  5 );
    check(  1, 5,  0,  5, 33,  32,  0, 33,  32 );
    check(  1, 5,  0,  7, 34,  33,  0, 34,  7 );

    t.test_case_end();
  endtask

  // highest preg (p40)
  task test_case_5_highest_preg();

    t.test_case_begin("test_case_5_highest_preg");
    
    //    val rs1 rs2  rd free s1  s2  rd old
    check(  1, 0,  31, 31, 40,  0, 31, 40, 31 );
    check(  0, 31, 31, 31, 4,  40, 40,  4, 40 );
    check(  0, 0,  31,  0, 4,   0, 40,  0,  0 );

    t.test_case_end();
  endtask

  initial begin
    t.test_bench_begin();
    
    if (t.n == 0 || t.n == 1) test_case_1_rename();
    if (t.n == 0 || t.n == 2) test_case_2_waw();
    if (t.n == 0 || t.n == 3) test_case_3_rd_p0();
    if (t.n == 0 || t.n == 4) test_case_4_dst_valid_0();
    if (t.n == 0 || t.n == 5) test_case_5_highest_preg();

    t.test_bench_end();
  end
endmodule
