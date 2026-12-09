set libdir "$::env(HOME)/open_pdks/sky130/sky130A/libs.ref/sky130_fd_sc_hd/lib"
set pll "$::env(HOME)/BabySoC-GLS-MultiCorner-STA/STA_Study/lib/avsdpll.lib"
set dac "$::env(HOME)/BabySoC-GLS-MultiCorner-STA/STA_Study/lib/avsddac.lib"

set fp [open "$::env(HOME)/BabySoC-GLS-MultiCorner-STA/STA_Study/scripts/corners.txt" r]
set corners [split [string trim [read $fp]] "\n"]
close $fp

puts "===== LOADING MACRO LIBRARIES ====="
read_liberty $pll
read_liberty $dac

puts "\n===== LOADING 13 STANDARD-CELL CORNERS ====="
foreach corner $corners {
    set lib "$libdir/sky130_fd_sc_hd__${corner}.lib"
    puts "Loading $corner"
    read_liberty $lib
}

puts "\n===== DEFINING REFERENCE SCENES ====="
foreach corner $corners {
    set lib "$libdir/sky130_fd_sc_hd__${corner}.lib"
    set scene "reference_${corner}"

    define_scene $scene \
        -liberty_min [list $lib $pll $dac] \
        -liberty_max [list $lib $pll $dac]

    puts "Defined $scene"
}

puts "\n===== LOADING SYNTHESIZED BABYSOC ====="
read_verilog ../output/synth/vsdbabysoc.synth.v
link_design vsdbabysoc
read_sdc /home/jayee/BabySoC-GLS-MultiCorner-STA/STA_Study/constraints/reference.sdc

puts "\n===== REFERENCE MULTI-CORNER STA RESULTS ====="

foreach corner $corners {
    set scene "reference_${corner}"
    puts "\n=============================================="
    puts "CORNER: $corner"
    puts "SCENE: $scene"
    puts "=============================================="

    set_scene $scene

    puts "\n--- SETUP PATH ---"
    report_checks -scenes [list $scene] -path_delay max

    puts "\n--- HOLD PATH ---"
    report_checks -scenes [list $scene] -path_delay min

    puts "\n--- WORST SETUP SLACK ---"
    puts [format "%.2f ns" [worst_slack -scene $scene -max]]

    puts "\n--- WORST HOLD SLACK ---"
    puts [format "%.2f ns" [worst_slack -scene $scene -min]]

    puts "\n--- SETUP WNS ---"
    puts [format "%.2f ns" [worst_negative_slack -scene $scene -max]]

    puts "\n--- SETUP TNS ---"
    puts [format "%.2f ns" [total_negative_slack -scene $scene -max]]

    puts "\n--- HOLD WNS ---"
    puts [format "%.2f ns" [worst_negative_slack -scene $scene -min]]

    puts "\n--- HOLD TNS ---"
    puts [format "%.2f ns" [total_negative_slack -scene $scene -min]]
}

puts "\n===== REFERENCE MULTI-CORNER STA COMPLETE ====="
exit
