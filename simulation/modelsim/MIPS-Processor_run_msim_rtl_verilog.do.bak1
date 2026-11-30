transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/seven_seg.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/memory {C:/MIPS-Processor/rtl/memory/data_memory.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/register_file.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/pc.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/mux.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/alu.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/adder.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl {C:/MIPS-Processor/rtl/mips_processor.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/datapath.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/alu_control.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/control.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/clock_divider.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/board_top_file.v}
vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/memory {C:/MIPS-Processor/rtl/memory/instruction_memory.v}

vlog -vlog01compat -work work +incdir+C:/MIPS-Processor/rtl/core {C:/MIPS-Processor/rtl/core/adder_tb.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L fiftyfivenm_ver -L rtl_work -L work -voptargs="+acc"  adder_tb

add wave *
view structure
view signals
run -all
