set part xc7a35tcpg236-1
set top_module sap1
set script_dir [file dirname [file normalize [info script]]]
set root_dir   [file dirname $script_dir]
set out_dir    [file join $script_dir build]
file mkdir $out_dir

# Read core RTL (excluding Tang Nano 9K board wrapper)
read_verilog [list \
    [file join $root_dir src ALU.v] \
    [file join $root_dir src CU.v] \
    [file join $root_dir src IR.v] \
    [file join $root_dir src MAR.v] \
    [file join $root_dir src OR.v] \
    [file join $root_dir src PC.v] \
    [file join $root_dir src RAM.v] \
    [file join $root_dir src Register.v] \
    [file join $root_dir src SAP-1.v] \
]

read_xdc [file join $script_dir basys3.xdc]

synth_design -top $top_module -part $part
opt_design
place_design
route_design

report_utilization -file [file join $out_dir utilization.rpt]
report_timing_summary -file [file join $out_dir timing_summary.rpt]
report_drc -file [file join $out_dir drc.rpt]
report_power -file [file join $out_dir power.rpt]

write_checkpoint -force [file join $out_dir sap1_routed.dcp]
write_bitstream -force [file join $out_dir sap1_basys3.bit]

puts "SAP-1 Basys 3 full build (synth -> impl -> bitstream) completed."
exit
