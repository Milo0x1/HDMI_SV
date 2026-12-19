set root [file normalize [file dirname [info script]]/../..]

create_project hdmi $root/build/vivado -part xc7z020clg484-1 -force

add_files [glob -nocomplain $root/src/zedboard/*.sv]
add_files -fileset constrs_1 [glob -nocomplain $root/cst/zedboard/*.xdc]

source [file join $root scripts/vivado/axi_sys_bd.tcl]
generate_target all [get_files axi_sys.bd]

set_property top top [current_fileset]
update_compile_order -fileset sources_1
