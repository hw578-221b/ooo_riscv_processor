#=========================================================================
# MultiCoreSysFL_mem_test.py
#=========================================================================
# This is where you should include directed tests meant to specifically
# stress the multicore memory system. So focus on tests with different
# load/store access patterns, but keep in mind that different cores
# should not load/store the same word! If two cores load, modify, store
# different values to the same address there is no guarantee what the
# final correct result should be. This is a "race condition". You
# _should_ include tests where multiple cores are accessing different
# words on the same cache line. Random testing is also great to help
# stress the multicore memory system.

import pytest

from pymtl3 import *

from system.test.harness import asm_test
from system.test.harness import run_mcore_test as run_test

from system.MultiCoreSysFL import MultiCoreSysFL

from system.test  import inst_mem_mcore

#-------------------------------------------------------------------------
# Tests
#-------------------------------------------------------------------------

@pytest.mark.usefixtures("cmdline_opts")
class Tests:

  @classmethod
  def setup_class( cls ):
    cls.SysType = MultiCoreSysFL

  #-----------------------------------------------------------------------
  # mem_mcore
  #-----------------------------------------------------------------------

  @pytest.mark.parametrize( "name,test", [
    asm_test( inst_mem_mcore.gen_basic_test     ),
    asm_test( inst_mem_mcore.gen_adja_words_in_line_test     ),
    asm_test( inst_mem_mcore.gen_diff_bank_test     ),
    asm_test( inst_mem_mcore.gen_diff_line_same_bank_test     ),
    asm_test( inst_mem_mcore.gen_same_word_in_line_test     ),
    asm_test( inst_mem_mcore.gen_core_bank_rotate_test1     ),
    asm_test( inst_mem_mcore.gen_core_bank_rotate_test2     ),
    asm_test( inst_mem_mcore.gen_read_miss_test     ),
    asm_test( inst_mem_mcore.gen_random_access_test     ),
  ])
  def test_mem_mcore( s, name, test ):
    run_test( s.SysType, test, cmdline_opts=s.__class__.cmdline_opts )

  def test_mem_mcore_delays( s ):
    run_test( s.SysType, inst_mem_mcore.gen_random_access_test, delays=True, 
             cmdline_opts=s.__class__.cmdline_opts )