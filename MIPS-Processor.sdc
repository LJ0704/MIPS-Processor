# MIPS-Processor.sdc
# Timing constraints for the 32-bit single-cycle MIPS processor.
#
# Without this file Quartus falls back to its default script and assigns a
# bogus 1.000 ns period to every clock, which produces the false violations.

# ---------------------------------------------------------------
# Board oscillator: 50 MHz -> 20 ns period, 50% duty.
# The whole design runs directly on CLOCK_50; the processor advances only
# when its clock enable (ce) is asserted.
# ---------------------------------------------------------------
create_clock -name CLOCK_50 -period 20.000 -waveform {0.000 10.000} [get_ports {CLOCK_50}]

# ---------------------------------------------------------------
# The processor and the debug register update only when ce is high, and ce is
# guaranteed to never be asserted on two consecutive CLOCK_50 edges.  Every
# register inside the CPU (and the board-level last_result debug register)
# therefore has two full cycles to settle, so declare a 2-cycle setup and the
# matching 1-cycle hold for those paths.
# ---------------------------------------------------------------
set_multicycle_path -setup -to [get_registers {*cpu|* *last_result*}] 2
set_multicycle_path -hold  -to [get_registers {*cpu|* *last_result*}] 1

# ---------------------------------------------------------------
# Human-interfaced I/O (buttons, switches, LEDs, seven-segment)
# is not timing critical.
# ---------------------------------------------------------------
set_false_path -from [get_ports {KEY[*] SW[*]}]
set_false_path -to   [get_ports {LEDR[*] HEX0[*] HEX1[*] HEX2[*] HEX3[*] HEX4[*] HEX5[*]}]

derive_clock_uncertainty
