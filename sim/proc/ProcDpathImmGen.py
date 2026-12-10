#=========================================================================
# ImmGen PyMTL Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *

class ProcDpathImmGen( VerilogPlaceholder, Component ):
  def construct( s ):
    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )
    s.imm_type = InPort ( 3  )
    s.inst     = InPort ( 32 )
    s.imm      = OutPort( 32 )

