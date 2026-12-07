RECONSTRUCTION (RC) FILTER MODEL FOR VSDBABYSOC

Task 24: Design, Verilog Modeling, Simulation, and Analysis of a First-Order RC Low-Pass Reconstruction Filter



PROJECT OVERVIEW

In mixed-signal Systems-on-Chip (SoCs) like VSDBabySoC, the Digital-to-Analog Converter (DAC) translates discrete 10-bit digital values from the RISC-V core into analog voltage levels. Because the DAC updates at discrete clock intervals, its raw output exhibits sharp, staircase-like transitions.

This project models and integrates a first-order RC Low-Pass Reconstruction Filter after the avsddac module using Icarus Verilog and GTKWave. The goal is to attenuate high-frequency switching steps and reconstruct a smooth, continuous-like analog waveform across three distinct time constants (tau = 2 ns, 10 ns, and 50 ns).



SYSTEM ARCHITECTURE

The PLL (avsdpll) supplies the system clock (CLK) to the RVMYTH (RISC-V) processor, which drives 10-bit digital data (RV_TO_DAC[9:0]) into the DAC (avsddac). The internal analog output (OUT) is routed into the RC Low-Pass Filter (rc_filter.v) to generate the smoothed output (rc_out).

Block Diagram: 
<img width="3348" height="1732" alt="blockdiagram" src="https://github.com/user-attachments/assets/27b3ab73-d9db-4c46-8298-a0ec881b6be6" />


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

Handwritten Calculations:



<img width="835" height="1280" alt="Calculations" src="https://github.com/user-attachments/assets/bca3e858-8927-4784-af56-a33e137c3d82" />
<img width="816" height="1280" alt="Calculations-2" src="https://github.com/user-attachments/assets/1fd6c374-5045-49e3-9a62-806f8151f945" />
<img width="880" height="1280" alt="think_further_answer" src="https://github.com/user-attachments/assets/ca3a2392-1a7c-41b9-b78e-a8f54237a9d3" />




SIMULATION RESULTS AND WAVEFORM ANALYSIS

Baseline Simulation (Unfiltered DAC Output):
Prior to adding the RC filter, the unmodified VSDBabySoC pre-synthesis simulation was executed to establish the baseline staircase output.

<img width="1920" height="923" alt="baseline_simulation_waveform" src="https://github.com/user-attachments/assets/70da9a2d-4606-40f1-9f38-536cb2380327" />
<img width="1920" height="923" alt="baseline_simulation_waveform_zoomed" src="https://github.com/user-attachments/assets/99fe55d5-c9b7-4750-9257-0c7e04a27ac5" />


RC Filter Performance Comparison:

tau = 20 ns

Cutoff Frequency (fc): ~79.6 MHz

Response Speed: Very Fast

Smoothing Level: Minimal

Observation: rc_out reacts almost immediately, closely hugging the sharp DAC steps.

Waveform: 
<img width="1920" height="923" alt="rc_20ns" src="https://github.com/user-attachments/assets/b6a75a2d-3e96-4a2c-9ef6-8136f36c15c2" />
<img width="1920" height="923" alt="rc_20ns_zoomed" src="https://github.com/user-attachments/assets/af3d0887-ed74-4f47-873c-d0bb8cabef36" />



tau = 500 ns 

Cutoff Frequency (fc): ~15.9 MHz

Response Speed: Moderate

Smoothing Level: Balanced

Observation: Smooth exponential transitions at each step while accurately tracking the overall ramp.

Waveform:
<img width="1920" height="923" alt="rc_500ns" src="https://github.com/user-attachments/assets/83f88674-05e3-47f0-8b81-82fc57f87293" />
<img width="1920" height="923" alt="rc_500ns_zoomed" src="https://github.com/user-attachments/assets/e587c19d-9006-4723-acdb-0d1d37abd408" />



tau = 5000 ns

Cutoff Frequency (fc): ~3.18 MHz

Response Speed: Slow

Smoothing Level: Strong

Observation: Heavy smoothing of high-frequency steps with a gradual rise and fall response.

Waveform: 
<img width="1920" height="923" alt="rc_5000ns" src="https://github.com/user-attachments/assets/3d7f188c-fd96-486f-884e-ee8e4df78201" />
<img width="1920" height="923" alt="rc_5000ns_zoomed" src="https://github.com/user-attachments/assets/155401ca-ab75-4a32-a45f-255dc8074216" />




DESIGN ANALYSIS QUESTIONS

What happens when tau is too small?
The filter reacts very fast. It does not smooth out the sharp steps from the DAC, so rc_out closely follows the original DAC output.

What happens when tau is too large?
The filter reacts very slowly. The output takes a long time to reach the target voltage, causing heavy lag and potential distortion of important signal variations.

Why is time-step (dt) accuracy important?
The filter uses a discrete-time numerical approximation (Euler's method) of a continuous RC circuit. If dt is too large compared to tau, the approximation becomes inaccurate or unstable. Keeping dt = 1.0 ns ensures clean, stable results.

Handwritten Answers:
<img width="2444" height="3784" alt="STEP4_ANSWERS" src="https://github.com/user-attachments/assets/48acfe61-6f8d-4542-a091-ffa877d3058c" />
<img width="2816" height="1644" alt="STEP4_ANSWERS-2" src="https://github.com/user-attachments/assets/5921a85e-a8b5-43e3-8f5c-07c6f782aa01" />




HOW TO RUN THE SIMULATION

cd ~/VSDBabySoC

make pre_synth_sim

iverilog -g2012 -o output/pre_synth_sim/rc_sim_2ns.out -DPRE_SYNTH_SIM -I src/include -I src/module -I output/compiled_tlv src/module/testbench.v src/module/rc_filter.v

vvp output/pre_synth_sim/rc_sim_2ns.out

gtkwave output/pre_synth_sim/rc_2ns.vcd



CONCLUSION

The discrete-time RC low-pass filter was successfully modeled in Verilog and verified against the avsddac output of VSDBabySoC. The simulated waveforms confirm theoretical expectations: smaller time constants preserve fast edges with minimal filtering, while larger time constants provide stronger smoothing at the expense of response speed. Maintaining a fine simulation step size (dt = 1.0 ns) ensured numerical stability and accurate exponential tracking across all test cases.
