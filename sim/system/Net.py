#=========================================================================
# Net PyMTL3 Wrapper
#=========================================================================

import os

from pymtl3 import *
from pymtl3.passes.backends.verilog import *
from pymtl3.stdlib.stream.ifcs import IStreamIfc, OStreamIfc

from system.NetMsg import mk_net_msg

class Net( VerilogPlaceholder, Component ):
  def construct( s, p_msg_nbits=44 ):

    s.set_metadata( VerilogPlaceholderPass.src_file,
                    os.path.abspath(os.path.splitext(__file__)[0] + ".sv") )

    NetMsgType = mk_net_msg( p_msg_nbits-12 )

    s.istream = [ IStreamIfc( NetMsgType ) for _ in range(4) ]
    s.ostream = [ OStreamIfc( NetMsgType ) for _ in range(4) ]

