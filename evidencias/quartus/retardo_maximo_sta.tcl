project_open [lindex $quartus(args) 0]
create_timing_netlist -model slow
read_sdc
update_timing_netlist
set r [report_path -from [all_inputs] -to [all_outputs] -npaths 1 -panel_name "maxpath"]
puts "MAXDELAY [lindex $r 1]"
delete_timing_netlist
project_close
