#=========================================================================
# IntMulBase PyMTL3 Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *
from pymtl3.stdlib.stream.ifcs import IStreamIfc, OStreamIfc

class IntMulBase( VerilogPlaceholder, Component ):
  def construct( s ):
    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )
    s.istream = IStreamIfc( Bits64 )
    s.ostream = OStreamIfc( Bits32 )

