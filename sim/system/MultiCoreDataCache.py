#=========================================================================
# MultiCoreDataCache PyMTL3 Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *
from pymtl3.stdlib.mem.ifcs import MemRequesterIfc, MemResponderIfc
from pymtl3.stdlib.mem      import mk_mem_msg

class MultiCoreDataCache( VerilogPlaceholder, Component ):
  def construct( s ):

    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )

    CacheReqType, CacheRespType = mk_mem_msg( 8, 32, 32  )
    MemReqType,   MemRespType   = mk_mem_msg( 8, 32, 128 )

    s.proc2cache = [ MemResponderIfc( CacheReqType, CacheRespType ) for _ in range(4) ]
    s.cache2mem  = MemRequesterIfc( MemReqType, MemRespType )

