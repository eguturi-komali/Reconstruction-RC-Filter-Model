RECONSTRUCTION (RC) FILTER MODEL FOR VSDBABYSOC

Task 24: Design, Verilog Modeling, Simulation, and Analysis of a First-Order RC Low-Pass Reconstruction Filter

PROJECT OVERVIEW

In mixed-signal Systems-on-Chip (SoCs) like VSDBabySoC, the Digital-to-Analog Converter (DAC) translates discrete 10-bit digital values from the RISC-V core into analog voltage levels. Because the DAC updates at discrete clock intervals, its raw output exhibits sharp, staircase-like transitions.
This project models and integrates a first-order RC Low-Pass Reconstruction Filter after the avsddac module using Icarus Verilog and GTKWave. The goal is to attenuate high-frequency switching steps and reconstruct a smooth, continuous-like analog waveform across three distinct time constants (tau = 2 ns, 10 ns, and 50 ns).

SYSTEM ARCHITECTURE

The PLL (avsdpll) supplies the system clock (CLK) to the RVMYTH (RISC-V) processor, which drives 10-bit digital data (RV_TO_DAC[9:0]) into the DAC (avsddac). The internal analog output (OUT) is routed into the RC Low-Pass Filter (rc_filter.v) to generate the smoothed output (rc_out).

Discrete-Time Filter Equation:
y_new = y_old + (dt / tau) * (x - y_old)

Where:

x     : Incoming DAC voltage (uut.dac.OUT)

y_old : Previous filtered output

y_new : Updated filtered output

dt    : Simulation time step (1.0 ns)

tau   : RC time constant (R * C)

THEORETICAL CALCULATIONS AND PREDICTIONS

From the baseline GTKWave simulation, the clock period (T_CLK) was measured at 50 ns and the DAC waveform period (T_wave) at 16,000 ns (16 us). Following the design rule T_CLK << tau << T_wave, three test values (2 ns, 10 ns, and 50 ns) were selected to evaluate fast, moderate, and slow filter responses.

SIMULATION RESULTS AND WAVEFORM ANALYSIS

Baseline Simulation (Unfiltered DAC Output):
Prior to adding the RC filter, the unmodified VSDBabySoC pre-synthesis simulation was executed to establish the baseline staircase output.

RC Filter Performance Comparison:

tau = 2 ns

Cutoff Frequency (fc): ~79.6 MHz

Response Speed: Very Fast

Smoothing Level: Minimal

Observation: rc_out reacts almost immediately, closely hugging the sharp DAC steps.

tau = 10 ns

Cutoff Frequency (fc): ~15.9 MHz

Response Speed: Moderate

Smoothing Level: Balanced

Observation: Smooth exponential transitions at each step while accurately tracking the overall ramp.

tau = 50 ns

Cutoff Frequency (fc): ~3.18 MHz

Response Speed: Slow

Smoothing Level: Strong

Observation: Heavy smoothing of high-frequency steps with a gradual rise and fall response.

DESIGN ANALYSIS QUESTIONS

What happens when tau is too small?
The filter reacts very fast. It does not smooth out the sharp steps from the DAC, so rc_out closely follows the original DAC output.

What happens when tau is too large?
The filter reacts very slowly. The output takes a long time to reach the target voltage, causing heavy lag and potential distortion of important signal variations.

Why is time-step (dt) accuracy important?
The filter uses a discrete-time numerical approximation (Euler's method) of a continuous RC circuit. If dt is too large compared to tau, the approximation becomes inaccurate or unstable. Keeping dt = 1.0 ns ensures clean, stable results.

HOW TO RUN THE SIMULATION

cd ~/VSDBabySoC

make pre_synth_sim

iverilog -g2012 -o output/pre_synth_sim/rc_sim_2ns.out -DPRE_SYNTH_SIM -I src/include -I src/module -I output/compiled_tlv src/module/testbench.v src/module/rc_filter.v

vvp output/pre_synth_sim/rc_sim_2ns.out

gtkwave output/pre_synth_sim/rc_2ns.vcd

CONCLUSION

The discrete-time RC low-pass filter was successfully modeled in Verilog and verified against the avsddac output of VSDBabySoC. The simulated waveforms confirm theoretical expectations: smaller time constants preserve fast edges with minimal filtering, while larger time constants provide stronger smoothing at the expense of response speed. Maintaining a fine simulation step size (dt = 1.0 ns) ensured numerical stability and accurate exponential tracking across all test cases.
