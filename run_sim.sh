#!/usr/bin/env bash
set -e
iverilog -g2012 -Wall -s tb_round_robin_arbiter -o sim.out rtl/round_robin_arbiter.v tb/tb_round_robin_arbiter.v
vvp sim.out
echo
echo "Simulation completed. Open round_robin_arbiter.vcd with GTKWave."
