//========================================================================
// ROB unit tests
//========================================================================

`include "util/ece2300-test.sv"
`include "proc/ROB.sv"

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
  // assume 41 pregs and 16 ROB entries

  // ROB entry defintion
  typedef struct packed {
    logic valid;
    logic pending;                     
    logic [1:0] csrw;                  
    logic dst_valid;
    logic [5:0] preg;
    logic [4:0] areg;                  
    logic [5:0] ppreg;
  } rob_entry_t;

  // input
  logic enq_val;
  rob_entry_t enq_msg;
  logic wen;
  logic [3:0] wr_idx;
  logic proc2mngr_rdy;

  // output
  logic enq_rdy;
  logic [3:0] tail;
  logic commit; 
  rob_entry_t rd_data;
  logic [5:0] prf_rd_addr;
  logic proc2mngr_val;
  logic stats_en_wen;

  ROB #(
    .rob_entry_t     (rob_entry_t)
  ) dut (.*);

  //----------------------------------------------------------------------
  // Check
  //----------------------------------------------------------------------
  // TestUtilsClkRst starts each check one time unit after a rising edge.
  // Sample the current head and tail before the next rising edge.

  // Keep optional CSR arguments last so ordinary cycles take eight arguments.
  // The manager defaults to ready. An all-'z expected output skips its check.
  task automatic check(
    // input
    input logic       enq_val_,
    input rob_entry_t enq_msg_,
    input logic       wen_,
    input logic [3:0] wr_idx_,

    // output
    input logic       enq_rdy_,
    input logic [3:0] tail_,
    input logic       commit_,
    input rob_entry_t rd_data_,

    // optional arguments (put at last)
    // if want to compare say proc2mngr_val, must include all previous arguements (proc2mngr_rdy) in check()!
    input logic       proc2mngr_rdy_ = 1'b1,
    input logic       proc2mngr_val_ = 'z,
    input logic       stats_en_wen_  = 'z,
    input logic [5:0] prf_rd_addr_   = 'z
  );
    t.num_checks += 1;

    enq_val       = enq_val_;
    enq_msg       = enq_msg_;
    wen           = wen_;
    wr_idx        = wr_idx_;
    proc2mngr_rdy = proc2mngr_rdy_;

    #8;

    `ECE2300_CHECK_EQ( enq_rdy,       enq_rdy_       );
    `ECE2300_CHECK_EQ( tail,          tail_          );
    `ECE2300_CHECK_EQ( commit,        commit_        );
    `ECE2300_CHECK_EQ( rd_data,       rd_data_       );
    `ECE2300_CHECK_EQ( prf_rd_addr,   prf_rd_addr_   );
    `ECE2300_CHECK_EQ( proc2mngr_val, proc2mngr_val_ );
    `ECE2300_CHECK_EQ( stats_en_wen,  stats_en_wen_  );

    #2;
  endtask

  //----------------------------------------------------------------------
  // ROB entry assemble
  //----------------------------------------------------------------------

  function automatic rob_entry_t asm(
    input logic [1:0] csrw,     
    input logic       dst_valid,     
    input logic [5:0] preg, 
    input logic [4:0] areg,    
    input logic [5:0] ppreg     
  );
    rob_entry_t msg;

    msg.valid     = 1'b1;
    msg.pending   = 1'b1;
    msg.csrw      = csrw;
    msg.dst_valid = dst_valid;
    msg.areg      = areg;
    msg.preg      = preg;
    msg.ppreg     = ppreg;

    return msg;
  endfunction

  //----------------------------------------------------------------------
  // helper function
  //----------------------------------------------------------------------

  function automatic rob_entry_t done(
    input rob_entry_t msg
  );
    rob_entry_t result;

    result = msg;
    result.pending = 1'b0;

    return result;
  endfunction


  task automatic test_case_1_basic();
    rob_entry_t msg1, msg2;

    t.test_case_begin("test_case_1_basic");
    //         csrw dst_v preg areg ppreg
    msg1 = asm( 0,   1,    32,  5,   5 );
    msg2 = asm( 0,   1,    33,  6,   6 );
    
    //     enq msg   wen idx enq_rdy tail commit head_data
    check( 1,  msg1,  0,  0,    1,    0,    0,   '0         ); // Allocate slot 0
    check( 1,  msg2,  0,  0,    1,    1,    0,   msg1       ); // Allocate slot 1
    check( 0,  '0,    1,  0,    1,    2,    0,   msg1       ); // Write back slot 0
    check( 0,  '0,    1,  1,    1,    2,    1,   done(msg1) ); // Commit slot 0 and write back slot 1
    check( 0,  '0,    0,  0,    1,    2,    1,   done(msg2) ); // Commit slot 1
    check( 0,  '0,    0,  0,    1,    2,    0,   'z         ); // ROB empty
  
    t.test_case_end();
  endtask

  task automatic test_case_2_write_tail_first();
    rob_entry_t msg0, msg1, msg2, msg3;

    t.test_case_begin("test_case_2_write_tail_first");
    //         csrw dst_v preg areg ppreg
    msg0 = asm( 0,   1,    32,  5,   5 );
    msg1 = asm( 0,   1,    33,  6,   6 );
    msg2 = asm( 0,   1,    34,  7,   7 );
    msg3 = asm( 0,   1,    35,  8,   8 );
    
    //     enq msg   wen idx enq_rdy tail commit head_data
    check( 1,  msg0,  0,  0,    1,    0,    0,   '0         );
    check( 1,  msg1,  0,  0,    1,    1,    0,   msg0       );
    check( 1,  msg2,  0,  0,    1,    2,    0,   msg0       );
    check( 0,  '0,    1,  2,    1,    3,    0,   msg0       ); // write back slot 2
    check( 0,  '0,    1,  1,    1,    3,    0,   msg0       ); // write back slot 1
    check( 0,  '0,    1,  0,    1,    3,    0,   msg0       ); // write back slot 0
    check( 0,  '0,    0,  0,    1,    3,    1,   done(msg0) );
    check( 0,  '0,    0,  0,    1,    3,    1,   done(msg1) );
    check( 0,  '0,    0,  0,    1,    3,    1,   done(msg2) );

    check( 1,  msg3,  0,  0,    1,    3,    0,   'z         );
    check( 0,  '0,    0,  0,    1,    4,    0,   msg3       );
    check( 0,  '0,    1,  3,    1,    4,    0,   msg3       );
    check( 0,  '0,    0,  0,    1,    4,    1,   done(msg3) );
    check( 0,  '0,    0,  0,    1,    4,    0,   'z         );
  
    t.test_case_end();
  endtask

  task automatic test_case_3_simultaneous_event();
    rob_entry_t msg0, msg1, msg2, msg3;

    t.test_case_begin("test_case_3_simultaneous_event");
    //         csrw dst_v preg areg ppreg
    msg0 = asm( 0,   1,    32,  5,   5 );
    msg1 = asm( 0,   1,    33,  6,   6 );
    msg2 = asm( 0,   1,    34,  7,   7 );
    msg3 = asm( 0,   1,    35,  8,   8 );

    //     enq msg   wen idx enq_rdy tail commit head_data
    check( 1,  msg0,  0,  0,    1,    0,    0,   '0         );
    check( 1,  msg1,  1,  0,    1,    1,    0,   msg0       );
    check( 1,  msg2,  0,  0,    1,    2,    1,   done(msg0) );
    check( 1,  msg3,  1,  2,    1,    3,    0,   msg1       );
    check( 0,    '0,  1,  1,    1,    4,    0,   msg1       );
    check( 0,    '0,  1,  3,    1,    4,    1,   done(msg1) );
    check( 0,    '0,  0,  0,    1,    4,    1,   done(msg2) );
    check( 0,    '0,  0,  0,    1,    4,    1,   done(msg3) );
    check( 0,    '0,  0,  0,    1,    4,    0,   'z         );

    t.test_case_end();
  endtask

  task automatic test_case_4_csrw_1();
    rob_entry_t msg0, msg1, msg2;

    t.test_case_begin("test_case_4_csrw_1");
    //         csrw dst_v preg areg ppreg
    msg0 = asm( 1,   0,    3,  'z,   'z );
    msg1 = asm( 1,   0,    4,  'z,   'z );
    msg2 = asm( 1,   0,    5,  'z,   'z );

    //     enq msg   wen idx rdy tail commit rdata       mngr_rdy proc_val stats_wen prf_addr
    check( 1,  msg0,  0,  0,  1,   0,    0,   '0,           1,        0,       0,      'z );
    check( 0,    '0,  1,  0,  1,   1,    0,   msg0,         1,        0,       0,       3 );
    check( 1,  msg1,  0,  0,  1,   1,    1,   done(msg0),   1,        1,       0,       3 );
    check( 0,    '0,  1,  1,  1,   2,    0,   msg1,         1,        0,       0,       4 );
    check( 1,  msg2,  0,  0,  1,   2,    0,   done(msg1),   0,        1,       0,       4 ); // Manager stalls commit
    check( 0,    '0,  1,  2,  1,   3,    0,   done(msg1),   0,        1,       0,       4 );
    check( 0,    '0,  0,  0,  1,   3,    1,   done(msg1),   1,        1,       0,       4 ); // Manager accepts msg1
    check( 0,    '0,  0,  0,  1,   3,    1,   done(msg2),   1,        1,       0,       5 );
    check( 0,    '0,  0,  0,  1,   3,    0,   'z,           1,        0,       0,      'z );

    t.test_case_end();
  endtask

  task automatic test_case_5_csrw_2();
    rob_entry_t msg0, msg1;

    t.test_case_begin("test_case_5_csrw_2");
    //         csrw dst_v preg areg ppreg
    msg0 = asm( 2,   0,    3,  'z,   'z );
    msg1 = asm( 2,   0,    4,  'z,   'z );

    //     enq msg   wen idx rdy tail commit rdata        mngr_rdy proc_val stats_wen
    check( 1,  msg0,  0,  0,  1,   0,    0,   '0,            1,        0,       0 );
    check( 1,  msg1,  1,  0,  1,   1,    0,   msg0,          1,        0,       0 );
    check( 0,    '0,  1,  1,  1,   2,    1,   done(msg0),    1,        0,       1 );
    check( 0,    '0,  0,  0,  1,   2,    1,   done(msg1),    1,        0,       1 );
    check( 0,    '0,  0,  0,  1,   2,    0,   'z,            1,        0,       0 );
 
    t.test_case_end();
  endtask

  task automatic test_case_6_rob_full_and_wrap();
    rob_entry_t msg[0:17];

    t.test_case_begin("test_case_6_rob_full_and_wrap");

    for(int i=0; i<18; i=i+1) begin
      msg[i] = asm(0, 1, (i+32)%41, i+1, i+1);
    end
    
    //     enq msg     wen idx enq_rdy tail commit head_data
    check( 1,  msg[0],  0,  0,    1,    0,    0,   '0            );
    for(int i=1; i<15; i=i+1) begin   
    check( 1,  msg[i],  0,  0,    1,    i,    0,    msg[0]       ); // fill the ROB
    end    
    check( 1,  msg[15], 0,  0,    1,    15,   0,    msg[0]       );
    check( 1,  msg[16], 0,  0,    0,    0,    0,    msg[0]       ); // ROB now full
    check( 1,  msg[16], 0,  0,    0,    0,    0,    msg[0]       ); // processor stall
    check( 1,  msg[16], 1,  0,    0,    0,    0,    msg[0]       ); // processor stall
    check( 1,  msg[16], 1,  1,    1,    0,    1,    done(msg[0]) ); // msg[16] enqueue this cycle as msg[0] dequeue
    check( 1,  msg[17], 1,  2,    1,    1,    1,    done(msg[1]) ); 
    check( 0,        0, 1,  3,    1,    2,    1,    done(msg[2]) ); 
    check( 0,        0, 1,  4,    1,    2,    1,    done(msg[3]) );
    check( 0,        0, 0,  0,    1,    2,    1,    done(msg[4]) );
    check( 0,        0, 0,  0,    1,    2,    0,    msg[5]       );

    t.test_case_end();
  endtask

  initial begin
    t.test_bench_begin();
    
    if (t.n == 0 || t.n == 1) test_case_1_basic();
    if (t.n == 0 || t.n == 2) test_case_2_write_tail_first();
    if (t.n == 0 || t.n == 3) test_case_3_simultaneous_event();
    if (t.n == 0 || t.n == 4) test_case_4_csrw_1();
    if (t.n == 0 || t.n == 5) test_case_5_csrw_2();
    if (t.n == 0 || t.n == 6) test_case_6_rob_full_and_wrap();

    t.test_bench_end();
  end
endmodule

// Trouble with the following version:
// 1. You cannot easily simulate simultaneous events.
// 2. Previous inputs remain asserted.
// 3. You might miss incorrect behavior: For example, alloc_check() only checks enq_rdy and tail.
// If your ROB incorrectly asserts commit while the head is still pending, your test could miss that bug.

// task automatic alloc_check(
//   input logic enq_val_,                  
//   input rob_entry_t enq_msg_,             

//   input logic enq_rdy_,                         
//   input logic [3:0] tail_               
// );

//   t.num_checks += 1;

//   enq_val = enq_val_;
//   enq_msg = enq_msg_;
//   #8;

//   `ECE2300_CHECK_EQ( enq_rdy, enq_rdy_ );
//   `ECE2300_CHECK_EQ( tail, tail_ );
//   #2;

// endtask

// task automatic W_update(       
//   input logic wen_,                       
//   input logic [3:0] wr_idx_,
// );

//   wen = wen_;
//   wr_idx = wr_idx_;
//   #10;

// endtask

// task automatic commit_check(
//   input logic commit_,                           
//   input rob_entry_t rd_data_,
// );

//   t.num_checks += 1;

//   `ECE2300_CHECK_EQ( commit, commit_ );
//   `ECE2300_CHECK_EQ( rd_data, rd_data_ );
//   #10;

// endtask

// task automatic csr_commit_check(
//   input logic proc2mngr_rdy_,

//   // for csrr check
//   input logic commit_,                           
//   input rob_entry_t rd_data_,

//   // for csrw check               
//   input logic [5:0] prf_rd_addr_,
//   input logic proc2mngr_val_,                   
//   input logic stats_en_wen_
// );

//   t.num_checks += 1;

//   proc2mngr_rdy = proc2mngr_rdy_;
//   #8;

//   `ECE2300_CHECK_EQ( commit, commit_ );
//   `ECE2300_CHECK_EQ( rd_data, rd_data_ );
//   `ECE2300_CHECK_EQ( prf_rd_addr, prf_rd_addr_ );
//   `ECE2300_CHECK_EQ( proc2mngr_val, proc2mngr_val_ );
//   `ECE2300_CHECK_EQ( stats_en_wen, stats_en_wen_ );
//   #2;

// endtask
