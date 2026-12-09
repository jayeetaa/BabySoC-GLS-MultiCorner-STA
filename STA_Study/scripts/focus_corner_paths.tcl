set libdir "$::env(HOME)/open_pdks/sky130/sky130A/libs.ref/sky130_fd_sc_hd/lib"
set pll "$::env(HOME)/BabySoC-GLS-MultiCorner-STA/STA_Study/lib/avsdpll.lib"
set dac "$::env(HOME)/BabySoC-GLS-MultiCorner-STA/STA_Study/lib/avsddac.lib"

set corner "ss_100C_1v60"
set lib "$libdir/sky130_fd_sc_hd__${corner}.lib"
set scene "custom_${corner}"

puts "===== LOADING MACRO LIBRARIES ====="
read_liberty $pll
read_liberty $dac

puts "===== LOADING FOCUS CORNER ====="
read_liberty $lib

puts "===== DEFINING FOCUS SCENE ====="
define_scene $scene \
    -liberty_min [list $lib $pll $dac] \
    -liberty_max [list $lib $pll $dac]

puts "===== LOADING SYNTHESIZED BABYSOC ====="
read_verilog ../output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc /home/jayee/BabySoC-GLS-MultiCorner-STA/STA_Study/constraints/custom.sdc

set_scene $scene

puts "\n===== FOCUS CORNER: $corner ====="
puts "\n===== WORST SETUP PATH ====="
report_checks -scenes [list $scene] \
    -path_delay max \
    -fields {slew capacitance input_pins fanout} \
    -digits 3

puts "\n===== WORST HOLD PATH ====="
report_checks -scenes [list $scene] \
    -path_delay min \
    -fields {slew capacitance input_pins fanout} \
    -digits 3

puts "\n===== FOCUS CORNER PATH REPORT COMPLETE ====="
exit
