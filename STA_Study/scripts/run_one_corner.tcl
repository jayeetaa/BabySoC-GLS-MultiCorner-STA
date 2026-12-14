if {![info exists ::env(CORNER_NAME)] ||
    ![info exists ::env(SDC_FILE)] ||
    ![info exists ::env(RESULT_TYPE)]} {
    error "CORNER_NAME, SDC_FILE and RESULT_TYPE must be set"
}

set corner $::env(CORNER_NAME)
set result_type $::env(RESULT_TYPE)

set libdir "$::env(HOME)/open_pdks/sky130/sky130A/libs.ref/sky130_fd_sc_hd/lib"
set project "$::env(HOME)/BabySoC-GLS-MultiCorner-STA"

puts "CORNER: $corner"
puts "RESULT_TYPE: $result_type"

read_liberty "$libdir/sky130_fd_sc_hd__${corner}.lib"
read_liberty "$project/STA_Study/lib/avsdpll.lib"
read_liberty "$project/STA_Study/lib/avsddac.lib"

read_verilog "$::env(HOME)/VSDBabySoC/output/synth/vsdbabysoc.synth.v"
link_design vsdbabysoc
read_sdc $::env(SDC_FILE)

puts "\n--- SETUP PATH ---"
report_checks -path_delay max

puts "\n--- HOLD PATH ---"
report_checks -path_delay min

puts "\n--- WORST SETUP SLACK ---"
report_worst_slack -max -digits 4

puts "\n--- WORST HOLD SLACK ---"
report_worst_slack -min -digits 4

puts "\n--- SETUP WNS ---"
report_wns -max -digits 4

puts "\n--- SETUP TNS ---"
report_tns -max -digits 4

puts "\n--- HOLD WNS ---"
report_wns -min -digits 4

puts "\n--- HOLD TNS ---"
report_tns -min -digits 4

exit
