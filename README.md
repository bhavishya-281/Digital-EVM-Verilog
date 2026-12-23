# Digital Electronic Voting Machine (RTL)

Educational four-candidate voting-machine RTL, reconstructed from the CV specification with AI assistance in December 2026. This is a new reference implementation, not a recovered original project.

## Design
- Mode 0 logs votes; Mode 1 selects and displays a tally without incrementing it.
- Two-flop input synchronization and 31-bit parameterized stable-state debounce counters.
- Each debounced button rising edge creates one pulse. A new vote requires a debounced release.
- When multiple pulses coincide, candidate 0 has highest priority, then 1, 2, and 3.
- 32-bit saturating vote counters; tally output is hidden in voting mode.

## Directory structure
- `rtl/evm.sv`: synthesizable SystemVerilog design
- `testbench/tb_evm.sv`: directed self-checking simulation
- `simulation/run.sh`: Icarus Verilog simulation runner
- `docs/architecture.md`: interface and test plan

## Run the test
Install Icarus Verilog with SystemVerilog support, then run:
```sh
bash simulation/run.sh
```
The testbench checks debounce, long holds, priority, mode isolation and vote totals. It generates a VCD for waveform inspection if successful. For Vivado, add the RTL and testbench as separate design and simulation sources; select `tb_evm` as simulation top.

**Verification status:** Testbench authored; simulation and synthesis have not been run in the authoring environment. No FPGA implementation or timing results are claimed.

**Scope:** This is a classroom RTL exercise, not an election-grade secure voting system. No authentication, audit trail, tamper resistance, or certification is implemented.
