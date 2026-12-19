## HDMI
set_property PACKAGE_PIN Y9 [get_ports GCLK]
create_clock -period 10.000 -name gclk [get_ports GCLK]

set_property PACKAGE_PIN P16 [get_ports BTNC]
set_property PACKAGE_PIN T22 [get_ports LD0]
set_property PACKAGE_PIN T21 [get_ports LD1]

set_property PACKAGE_PIN W18 [get_ports HD_CLK]
set_property PACKAGE_PIN U16 [get_ports HD_DE]
set_property PACKAGE_PIN V17 [get_ports HD_HSYNC]
set_property PACKAGE_PIN W17 [get_ports HD_VSYNC]
set_property PACKAGE_PIN W16 [get_ports HD_INT]
set_property PACKAGE_PIN AA18 [get_ports HD_SCL]
set_property PACKAGE_PIN Y16 [get_ports HD_SDA]

set_property PACKAGE_PIN Y13  [get_ports {HD_D[0]}]
set_property PACKAGE_PIN AA13 [get_ports {HD_D[1]}]
set_property PACKAGE_PIN AA14 [get_ports {HD_D[2]}]
set_property PACKAGE_PIN Y14  [get_ports {HD_D[3]}]
set_property PACKAGE_PIN AB15 [get_ports {HD_D[4]}]
set_property PACKAGE_PIN AB16 [get_ports {HD_D[5]}]
set_property PACKAGE_PIN AA16 [get_ports {HD_D[6]}]
set_property PACKAGE_PIN AB17 [get_ports {HD_D[7]}]
set_property PACKAGE_PIN AA17 [get_ports {HD_D[8]}]
set_property PACKAGE_PIN Y15  [get_ports {HD_D[9]}]
set_property PACKAGE_PIN W13  [get_ports {HD_D[10]}]
set_property PACKAGE_PIN W15  [get_ports {HD_D[11]}]
set_property PACKAGE_PIN V15  [get_ports {HD_D[12]}]
set_property PACKAGE_PIN U17  [get_ports {HD_D[13]}]
set_property PACKAGE_PIN V14  [get_ports {HD_D[14]}]
set_property PACKAGE_PIN V13  [get_ports {HD_D[15]}]
# Note that the bank voltage for IO Bank 33 is fixed to 3.3V on ZedBoard. 
set_property IOSTANDARD LVCMOS33 [get_ports -of_objects [get_iobanks 33]];

# Set the bank voltage for IO Bank 34 to 1.8V by default.
# set_property IOSTANDARD LVCMOS33 [get_ports -of_objects [get_iobanks 34]];
# set_property IOSTANDARD LVCMOS25 [get_ports -of_objects [get_iobanks 34]];
set_property IOSTANDARD LVCMOS18 [get_ports -of_objects [get_iobanks 34]];

# Set the bank voltage for IO Bank 35 to 1.8V by default.
# set_property IOSTANDARD LVCMOS33 [get_ports -of_objects [get_iobanks 35]];
# set_property IOSTANDARD LVCMOS25 [get_ports -of_objects [get_iobanks 35]];
set_property IOSTANDARD LVCMOS18 [get_ports -of_objects [get_iobanks 35]];

# Note that the bank voltage for IO Bank 13 is fixed to 3.3V on ZedBoard. 
set_property IOSTANDARD LVCMOS33 [get_ports -of_objects [get_iobanks 13]];
less build/vivado/hdmi.runs/impl_1/top_timing_summary_routed.rpt