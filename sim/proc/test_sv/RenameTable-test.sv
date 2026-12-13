//========================================================================
// RenameTable unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/RenameTable.sv"

module Top #(
  parameter int p_preg_num = 41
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

  typedef logic [$clog2(p_preg_num)-1:0] preg_t;

  logic       dst_valid;
  logic [4:0] rs1_areg, rs2_areg, rd_areg;
  preg_t      free_preg, rs1_preg, rs2_preg, rd_preg, ppreg;

  RenameTable #(.p_preg_num(p_preg_num)) dut (.*);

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

  task test_case_1_rename();
    // With just one spare register, model p5 returning after the first commit.
    preg_t second, unused_id;
    second    = (p_preg_num > 33) ? 33 : 5;
    unused_id = (p_preg_num > 34) ? 34 : 0;

    t.test_case_begin("test_case_1_rename");

    //    val s1 s2 rd  free        rs1 rs2    rd  old
    check( 1,  0, 0, 5, 32,           0,  0,   32,   5 );
    check( 1,  5, 0, 5, second,      32,  0, second, 32 );
    check( 0,  5, 0, 0, unused_id, second, 0,    0,   0 );
    check( 0,  0, 0, 0, unused_id,    0,  0,    0,   0 );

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

  // highest preg, both sources and disabled write
  task test_case_3_highest_preg();
    preg_t last;
    last = preg_t'(p_preg_num - 1);
    t.test_case_begin("test_case_3_highest_preg");

    // A disabled write still drives rd_preg but must leave the mapping intact.
    //    val  s1  s2  rd  free   rs1   rs2    rd   old
    check( 1,  0, 31, 31, last,    0,   31, last,   31 );
    check( 0, 31, 31, 31,    0, last, last,    0, last );
    check( 0,  0, 31,  0,    0,    0, last,    0,    0 );

    t.test_case_end();
  endtask

  initial begin
    if (p_preg_num <= 32)
      $fatal(1, "Rename tests require at least one spare physical register");

    t.test_bench_begin();
    
    if (t.n == 0 || t.n == 1) test_case_1_rename();
    if (t.n == 0 || t.n == 2) test_case_2_waw();
    if (t.n == 0 || t.n == 3) test_case_3_highest_preg();

    t.test_bench_end();
  end
endmodule
