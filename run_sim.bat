@echo off
setlocal
iverilog -g2012 -Wall -s tb_round_robin_arbiter -o sim.out rtl/round_robin_arbiter.v tb/tb_round_robin_arbiter.v
if errorlevel 1 exit /b 1
vvp sim.out
if errorlevel 1 exit /b 1
echo.
echo Simulation completed. Open round_robin_arbiter.vcd with GTKWave.
endlocal
