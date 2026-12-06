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



<img width="2144" height="3252" alt="calculations" src="https://github.com/user-attachments/assets/494b895c-8c3c-498c-8d00-677c76608ddd" />
<img width="2520" height="3952" alt="calculations-2" src="https://github.com/user-attachments/assets/4f87ce23-36a9-4cde-88e4-1c658fb857ff" />



SIMULATION RESULTS AND WAVEFORM ANALYSIS

Baseline Simulation (Unfiltered DAC Output):
Prior to adding the RC filter, the unmodified VSDBabySoC pre-synthesis simulation was executed to establish the baseline staircase output.

<img width="1920" height="923" alt="baseline_simulation_waveform" src="https://github.com/user-attachments/assets/70da9a2d-4606-40f1-9f38-536cb2380327" />
<img width="1920" height="923" alt="baseline_simulation_waveform_zoomed" src="https://github.com/user-attachments/assets/99fe55d5-c9b7-4750-9257-0c7e04a27ac5" />


RC Filter Performance Comparison:

tau = 2 ns

Cutoff Frequency (fc): ~79.6 MHz

Response Speed: Very Fast

Smoothing Level: Minimal

Observation: rc_out reacts almost immediately, closely hugging the sharp DAC steps.

Waveform: 
<img width="1920" height="923" alt="rc_2ns_output" src="https://github.com/user-attachments/assets/5e13831c-334c-49ae-9971-ea499a1438cf" />
<img width="1920" height="923" alt="rc_2ns_ouput_zoomed" src="https://github.com/user-attachments/assets/23724a66-0348-4fb3-9f01-8f4c7e50076e" />


tau = 10 ns

Cutoff Frequency (fc): ~15.9 MHz

Response Speed: Moderate

Smoothing Level: Balanced

Observation: Smooth exponential transitions at each step while accurately tracking the overall ramp.

Waveform:
<img width="1920" height="923" alt="rc_10ns_output" src="https://github.com/user-attachments/assets/1e5fae37-ef9b-4a4a-8cf7-4aea9e213225" />
<img width="1920" height="923" alt="rc_10ns_output_zoomed" src="https://github.com/user-attachments/assets/58f10b98-f64c-4b1f-a10a-c1a2f5e01424" />


tau = 50 ns

Cutoff Frequency (fc): ~3.18 MHz

Response Speed: Slow

Smoothing Level: Strong

Observation: Heavy smoothing of high-frequency steps with a gradual rise and fall response.

Waveform: 
<img width="1920" height="923" alt="rc_50ns_output" src="https://github.com/user-attachments/assets/58e4f14a-dcf6-4dd3-8b6a-ca010342fae3" />
<img width="1920" height="923" alt="rc_50ns_output_zoomed" src="https://github.com/user-attachments/assets/fa40f3e6-85d9-4432-be55-7a1929d8882a" />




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
