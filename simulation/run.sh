#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v iverilog >/dev/null || { echo "Install Icarus Verilog first." >&2; exit 127; }
mkdir -p build
iverilog -g2012 -Wall -s tb_evm -o build/tb_evm.vvp rtl/evm.sv testbench/tb_evm.sv
(cd build && vvp tb_evm.vvp)
