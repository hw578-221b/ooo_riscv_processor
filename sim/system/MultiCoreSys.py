#=========================================================================
# Multi Core System PyMTL Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *
from pymtl3.stdlib.stream.ifcs import IStreamIfc, OStreamIfc
from pymtl3.stdlib.mem.ifcs    import MemRequesterIfc
from pymtl3.stdlib.mem         import mk_mem_msg

class MultiCoreSys( VerilogPlaceholder, Component ):
  def construct( s ):

    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )

    MemReqType, MemRespType = mk_mem_msg( 8, 32, 128 )

    s.mngr2proc     = [ IStreamIfc( Bits32 ) for _ in range(4) ]
    s.proc2mngr     = [ OStreamIfc( Bits32 ) for _ in range(4) ]
    s.imem          = MemRequesterIfc( MemReqType, MemRespType )
    s.dmem          = MemRequesterIfc( MemReqType, MemRespType )

    s.stats_en      = OutPort()
    s.commit_inst   = OutPort()
    s.icache_access = OutPort()
    s.icache_miss   = OutPort()
    s.dcache_access = OutPort()
    s.dcache_miss   = OutPort()

