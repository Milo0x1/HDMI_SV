set root [file normalize [file dirname [info script]]/..]

create_project hdmi $root/build/vivado -part xc7z020clg484-1 -force

add_files [glob -nocomplain $root/src/*.sv]
add_files -fileset constrs_1 [glob -nocomplain $root/cst/*.xdc]

update_compile_order -fileset sources_1
