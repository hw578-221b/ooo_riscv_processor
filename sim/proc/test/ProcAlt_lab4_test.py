#=========================================================================
# ProcAlt_lab4_test.py
#=========================================================================
# It is as simple as inheriting from FL tests and change the ProcType.

from proc.ProcAlt import ProcAlt
from proc.test.ProcFL_lab4_test import Tests as ProcFL_lab4_TestsBaseClass

#-------------------------------------------------------------------------
# Tests
#-------------------------------------------------------------------------

class Tests( ProcFL_lab4_TestsBaseClass ):

  @classmethod
  def setup_class( cls ):
    cls.ProcType = ProcAlt

