#=========================================================================
# CacheAlt PyMTL Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *
from pymtl3.stdlib.mem.ifcs    import MemRequesterIfc, MemResponderIfc
from pymtl3.stdlib.mem         import mk_mem_msg

class CacheAltOp1( VerilogPlaceholder, Component ):
  def construct( s, p_num_banks=1 ):

    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )

    CacheReqType, CacheRespType = mk_mem_msg( 8, 32, 32  )
    MemReqType,   MemRespType   = mk_mem_msg( 8, 32, 128 )

    s.proc2cache = MemResponderIfc( CacheReqType, CacheRespType )
    s.cache2mem  = MemRequesterIfc( MemReqType,   MemRespType   )

