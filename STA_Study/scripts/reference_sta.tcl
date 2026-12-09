read_liberty -min $::env(CORNER_LIB)
read_liberty -max $::env(CORNER_LIB)

read_liberty -min ./lib/avsdpll.lib
read_liberty -max ./lib/avsdpll.lib

read_liberty -min ./lib/avsddac.lib
read_liberty -max ./lib/avsddac.lib

read_verilog ../output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc

read_sdc $::env(REFERENCE_SDC)

puts "\n===== REFERENCE STA RESULTS ====="
puts "Corner: $::env(CORNER_NAME)"

report_checks -path_delay max
report_checks -path_delay min

report_worst_slack -max
report_worst_slack -min
report_wns
report_tns
