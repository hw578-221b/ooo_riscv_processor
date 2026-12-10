#=========================================================================
# Alu PyMTL Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *

class ProcDpathAlu( VerilogPlaceholder, Component ):
  def construct( s ):
    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )
    s.in0      = InPort ( 32 )
    s.in1      = InPort ( 32 )
    s.fn       = InPort ( 4  )
    s.out      = OutPort( 32 )
    s.ops_eq   = OutPort()
    s.ops_lt   = OutPort()
    s.ops_ltu  = OutPort()
    s.ops_ge   = OutPort()
    s.ops_geu  = OutPort()

