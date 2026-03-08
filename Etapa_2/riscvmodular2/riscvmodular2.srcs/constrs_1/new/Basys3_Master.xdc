## This file is a general .xdc for the Basys3 rev B board
## Proyecto: uniciclo_soc (RISC-V + UART + LEDs + 7seg)
## Top ports usados:
##   input  CLK
##   input  reset_core
##   input  view
##   input  uart_rx
##   output uart_tx
##   output [15:0] led
##   output [6:0]  seg
##   output [3:0]  an
##   output [7:0]  debug_pc
##   output        active_flag
##   input  [5:0]  mando_btns

## =========================================================
## Clock signal -> CLK (entrada del uniciclo_soc)
## =========================================================
set_property PACKAGE_PIN W5 [get_ports CLK]
    set_property IOSTANDARD LVCMOS33 [get_ports CLK]
    create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports CLK]
 
## =========================================================
## Switches
##   Usado:
##     sw[0] (V17) -> view (para el banco de registros)
##   Además:
##     sw[1] (V16) -> mando_btns[4]
##     sw[2] (W16) -> mando_btns[5]
## =========================================================
set_property PACKAGE_PIN V17 [get_ports view]
    set_property IOSTANDARD LVCMOS33 [get_ports view]

set_property PACKAGE_PIN V16 [get_ports {mando_btn[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {mando_btn[4]}]
set_property PACKAGE_PIN W16 [get_ports {mando_btn[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {mando_btn[5]}]

## El resto de switches siguen sin usarse:
##set_property PACKAGE_PIN W17 [get_ports {sw[3]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[3]}]
##set_property PACKAGE_PIN W15 [get_ports {sw[4]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[4]}]
##set_property PACKAGE_PIN V15 [get_ports {sw[5]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[5]}]
##set_property PACKAGE_PIN W14 [get_ports {sw[6]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[6]}]
##set_property PACKAGE_PIN W13 [get_ports {sw[7]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[7]}]
##set_property PACKAGE_PIN V2 [get_ports {sw[8]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[8]}]
##set_property PACKAGE_PIN T3 [get_ports {sw[9]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[9]}]
##set_property PACKAGE_PIN T2 [get_ports {sw[10]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[10]}]
##set_property PACKAGE_PIN R3 [get_ports {sw[11]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[11]}]
##set_property PACKAGE_PIN W2 [get_ports {sw[12]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[12]}]
##set_property PACKAGE_PIN U1 [get_ports {sw[13]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[13]}]
##set_property PACKAGE_PIN T1 [get_ports {sw[14]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[14]}]
##set_property PACKAGE_PIN R2 [get_ports {sw[15]}]
##    set_property IOSTANDARD LVCMOS33 [get_ports {sw[15]}]
 

## =========================================================
## LEDs de usuario (Basys3)
##   led[15:0] -> los 16 LEDs de la placa (para periph_leds)
## =========================================================
set_property PACKAGE_PIN U16 [get_ports {led[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]
set_property PACKAGE_PIN E19 [get_ports {led[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]
set_property PACKAGE_PIN U19 [get_ports {led[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[2]}]
set_property PACKAGE_PIN V19 [get_ports {led[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[3]}]
set_property PACKAGE_PIN W18 [get_ports {led[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[4]}]
set_property PACKAGE_PIN U15 [get_ports {led[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[5]}]
set_property PACKAGE_PIN U14 [get_ports {led[6]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[6]}]
set_property PACKAGE_PIN V14 [get_ports {led[7]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[7]}]
set_property PACKAGE_PIN V13 [get_ports {led[8]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[8]}]
set_property PACKAGE_PIN V3 [get_ports {led[9]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[9]}]
set_property PACKAGE_PIN W3 [get_ports {led[10]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[10]}]
set_property PACKAGE_PIN U3 [get_ports {led[11]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[11]}]
set_property PACKAGE_PIN P3 [get_ports {led[12]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[12]}]
set_property PACKAGE_PIN N3 [get_ports {led[13]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[13]}]
set_property PACKAGE_PIN P1 [get_ports {led[14]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[14]}]
set_property PACKAGE_PIN L1 [get_ports {led[15]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {led[15]}]


## =========================================================
## Display de 7 segmentos (Basys3)
## =========================================================
set_property PACKAGE_PIN W7 [get_ports {seg[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]
set_property PACKAGE_PIN W6 [get_ports {seg[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property PACKAGE_PIN U8 [get_ports {seg[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property PACKAGE_PIN U5 [get_ports {seg[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property PACKAGE_PIN V5 [get_ports {seg[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property PACKAGE_PIN U7 [get_ports {seg[6]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]

set_property PACKAGE_PIN U2 [get_ports {an[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]


## =========================================================
## Buttons
##   Usado:
##     btnC (U18) -> reset_core
##   Además:
##     btnU (T18) -> mando_btns[0]
##     btnL (W19) -> mando_btns[1]
##     btnR (T17) -> mando_btns[2]
##     btnD (U17) -> mando_btns[3]
## =========================================================
set_property PACKAGE_PIN U18 [get_ports reset_core]
    set_property IOSTANDARD LVCMOS33 [get_ports reset_core]

set_property PACKAGE_PIN T18 [get_ports {mando_btn[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {mando_btn[0]}]
set_property PACKAGE_PIN W19 [get_ports {mando_btn[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {mando_btn[1]}]
set_property PACKAGE_PIN T17 [get_ports {mando_btn[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {mando_btn[2]}]
set_property PACKAGE_PIN U17 [get_ports {mando_btn[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {mando_btn[3]}]


## =========================================================
## Pmod Header JA -> debug_pc[7:0]
## =========================================================
set_property PACKAGE_PIN J1 [get_ports {debug_pc[0]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[0]}]
set_property PACKAGE_PIN L2 [get_ports {debug_pc[1]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[1]}]
set_property PACKAGE_PIN J2 [get_ports {debug_pc[2]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[2]}]
set_property PACKAGE_PIN G2 [get_ports {debug_pc[3]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[3]}]
set_property PACKAGE_PIN H1 [get_ports {debug_pc[4]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[4]}]
set_property PACKAGE_PIN K2 [get_ports {debug_pc[5]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[5]}]
set_property PACKAGE_PIN H2 [get_ports {debug_pc[6]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[6]}]
set_property PACKAGE_PIN G3 [get_ports {debug_pc[7]}]
    set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[7]}]


## =========================================================
## Pmod Header JB -> active_flag
## =========================================================
set_property PACKAGE_PIN A14 [get_ports active_flag]
    set_property IOSTANDARD LVCMOS33 [get_ports active_flag]


## =========================================================
## USB-RS232 Interface (UART USB)
## =========================================================
set_property PACKAGE_PIN B18 [get_ports uart_rx]
    set_property IOSTANDARD LVCMOS33 [get_ports uart_rx]
set_property PACKAGE_PIN A18 [get_ports uart_tx]
    set_property IOSTANDARD LVCMOS33 [get_ports uart_tx]



## =========================================================
## VGA (Basys3) - uniciclo_soc
## Puertos del top:
##   output vga_hsync
##   output vga_vsync
##   output [11:0] vga_rgb   ; [11:8]=R, [7:4]=G, [3:0]=B
## =========================================================

## HSYNC
set_property PACKAGE_PIN P19 [get_ports vga_hsync]
set_property IOSTANDARD LVCMOS33 [get_ports vga_hsync]

## VSYNC
set_property PACKAGE_PIN R19 [get_ports vga_vsync]
set_property IOSTANDARD LVCMOS33 [get_ports vga_vsync]

## ROJO (vga_rgb[11:8])
## Basys3: VGA_R[3:0] = N19, J19, H19, G19
set_property PACKAGE_PIN G19 [get_ports {vga_rgb[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[8]}]

set_property PACKAGE_PIN H19 [get_ports {vga_rgb[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[9]}]

set_property PACKAGE_PIN J19 [get_ports {vga_rgb[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[10]}]

set_property PACKAGE_PIN N19 [get_ports {vga_rgb[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[11]}]

## VERDE (vga_rgb[7:4])
## Basys3: VGA_G[3:0] = D17, G17, H17, J17
set_property PACKAGE_PIN J17 [get_ports {vga_rgb[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[4]}]

set_property PACKAGE_PIN H17 [get_ports {vga_rgb[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[5]}]

set_property PACKAGE_PIN G17 [get_ports {vga_rgb[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[6]}]

set_property PACKAGE_PIN D17 [get_ports {vga_rgb[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[7]}]

## AZUL (vga_rgb[3:0])
## Basys3: VGA_B[3:0] = J18, K18, L18, N18
set_property PACKAGE_PIN N18 [get_ports {vga_rgb[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[0]}]

set_property PACKAGE_PIN L18 [get_ports {vga_rgb[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[1]}]

set_property PACKAGE_PIN K18 [get_ports {vga_rgb[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[2]}]

set_property PACKAGE_PIN J18 [get_ports {vga_rgb[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {vga_rgb[3]}]
