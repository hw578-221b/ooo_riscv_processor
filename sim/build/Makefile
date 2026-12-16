# From sim/build: make RenameTable-test && ./RenameTable-test
# Add finished testbenches to the list for "make check".
TESTS := RenameTable-test
PREG_NUM ?= 41
BUILD := vcs/p$(PREG_NUM)

.PHONY: check FORCE
check: $(TESTS)
	@status=0; for test in $^; do \
	  echo "Running $$test"; \
	  ./$$test -no_save -l $$test.log && \
	    grep -Eq '^num_test_cases_passed *= *[1-9]' $$test.log && \
	    grep -Eq '^num_test_cases_failed *= *0$$' $$test.log || status=1; \
	done; exit $$status

# VCS expects a matching .daidir next to the executable. Switch both links
# whenever a configuration is requested, even when switching back to 41.
FORCE:
%-test: $(BUILD)/%/simv FORCE
	ln -sfn $<.daidir $@.daidir
	ln -sfn $< $@

# Keep one compiled executable per module and physical register count.
PREG_FLAG := -pvalue+Top.p_preg_num=$(PREG_NUM)
# RenameTable-test uses the DUT defaults and has no top-level parameter.
$(BUILD)/RenameTable/simv: PREG_FLAG :=
.SECONDARY:
.DELETE_ON_ERROR:
$(BUILD)/%/simv: ../proc/test_sv/%-test.sv ../proc/%.sv ../util/ece2300-*.sv Makefile
	@mkdir -p $(@D)
	cd $(@D) && vcs -full64 -sverilog -top Top -timescale=1ns/1ps \
	  +incdir+$(abspath ..) $(PREG_FLAG) \
	  $(abspath $<) -o simv -l compile.log
