# HDMI — ZedBoard / ADV7511
 
[Polski](#polski) | [English](#english)
 
---
 
## Polski
 
Projekt z przedmiotu Języki Opisu Sprzętu: system wyświetlania obrazu przez HDMI na płytce ZedBoard (Zynq XC7Z020) z nadajnikiem ADV7511. Część modułów jest testowana również na Tang Nano (Gowin).
 
### Struktura repozytorium
 
| Katalog | Zawartość |
|---|---|
| `src/` | źródła SystemVerilog (`.sv`) |
| `cst/` | ograniczenia (`.xdc` dla Vivado, `.cst` dla Gowina) |
| `tcl/` | skrypty Tcl odtwarzające projekty |
| `doc/` | dokumentacja |
| `ext/` | moduły zewnętrzne |
| `sw/` | oprogramowanie po stronie PC |
| `build/` | wygenerowane projekty (nie commitować) |
 
### Tworzenie projektu Vivado
 
Wymagania: Vivado 2025.x lub 2026.x.
 
Z katalogu głównego repozytorium:
 
```bash
vivado -mode batch -source tcl/create_vivado.tcl
vivado build/vivado/hdmi.xpr
```
 
Albo w Tcl Console w Vivado:
 
```tcl
cd /sciezka/do/repo
source tcl/create_vivado.tcl
```
 
Skrypt tworzy projekt w `build/vivado/` dla układu `xc7z020clg484-1`, dodaje wszystkie pliki `.sv` z `src/` oraz `.xdc` z `cst/`. Pliki są podpinane, nie kopiowane — edytuje się je bezpośrednio w repozytorium. Ponowne uruchomienie skryptu nadpisuje projekt.
 
Jeśli `vivado` nie jest w `PATH`:
 
```bash
source /tools/Xilinx/Vivado/<wersja>/settings64.sh
```
 
---
 
## English
 
Project for the Hardware Description Languages course: an HDMI video display system on the ZedBoard (Zynq XC7Z020) using the ADV7511 transmitter. Some modules are also tested on Tang Nano (Gowin).
 
### Repository layout
 
| Directory | Contents |
|---|---|
| `src/` | SystemVerilog sources (`.sv`) |
| `cst/` | constraints (`.xdc` for Vivado, `.cst` for Gowin) |
| `tcl/` | Tcl scripts recreating the projects |
| `doc/` | documentation |
| `ext/` | external modules |
| `sw/` | PC-side software |
| `build/` | generated projects (do not commit) |
 
### Creating the Vivado project
 
Requirements: Vivado 2025.x or 2026.x.
 
From the repository root:
 
```bash
vivado -mode batch -source tcl/create_vivado.tcl
vivado build/vivado/hdmi.xpr
```
 
Or in the Vivado Tcl Console:
 
```tcl
cd /path/to/repo
source tcl/create_vivado.tcl
```
 
The script creates the project in `build/vivado/` for `xc7z020clg484-1` and adds all `.sv` files from `src/` and `.xdc` files from `cst/`. Files are referenced, not copied — edit them directly in the repository. Re-running the script overwrites the project.
 
If `vivado` is not in your `PATH`:
 
```bash
source /tools/Xilinx/Vivado/<version>/settings64.sh
```
 
