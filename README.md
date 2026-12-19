# Round Robin Bus Arbiter (Verilog)

A parameterized round-robin arbiter for `N` requesters. The default testbench uses four requesters.

## Features

- One-hot grant output (at most one requester is granted at a time).
- Rotating priority to avoid fixed-priority starvation.
- Wrap-around priority selection.
- Active-high synchronous reset.
- Self-checking testbench and VCD waveform output.

## Project structure

```text
round-robin-bus-arbiter/
├── rtl/
│   └── round_robin_arbiter.v
├── tb/
│   └── tb_round_robin_arbiter.v
├── run_sim.bat
├── run_sim.sh
└── README.md
```

## How it works

The priority pointer identifies the first requester considered by the combinational arbiter. The arbiter scans from that requester upward, wraps around at `N-1`, and grants the first active request. At the next rising clock edge, the pointer moves to the requester after the one that received the grant.

When reset is asserted at a rising edge, the priority pointer returns to requester 0.

## Run on Windows

Install Icarus Verilog and ensure both `iverilog` and `vvp` are available in the terminal PATH. Open a terminal in this project folder and run:

```bat
run_sim.bat
```

Or run the commands manually:

```bat
iverilog -g2012 -Wall -s tb_round_robin_arbiter -o sim.out rtl/round_robin_arbiter.v tb/tb_round_robin_arbiter.v
vvp sim.out
```

## Run on Linux / macOS

```bash
chmod +x run_sim.sh
./run_sim.sh
```

## View the waveform

The testbench creates `round_robin_arbiter.vcd`. Open it with GTKWave:

```bash
gtkwave round_robin_arbiter.vcd
```

## Testbench checks

- No grant when there are no requests.
- A single active requester receives the grant.
- Grant is one-hot-or-zero.
- A grant is never asserted for an inactive requester.
- With all four requesters continuously active, grants rotate in the order 0, 1, 2, 3, then repeat.

## Important note

The RTL and testbench are provided as a starter project. Run the simulation in your own environment and confirm the PASS message and waveform before describing the project as simulation-verified on GitHub.
