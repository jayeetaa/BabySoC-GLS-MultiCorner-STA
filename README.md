# BabySoC GLS and Multi-Corner STA

**Project:** VSDBabySoC Gate-Level Simulation and Multi-Corner Static Timing Analysis

**Tools:** Yosys, Icarus Verilog, GTKWave, OpenSTA

## Assignment Parameters

| Parameter | Value |
|---|---|
| PLL clock period | 12.00 ns |
| Setup uncertainty | 0.35 ns |
| Hold uncertainty | 0.10 ns |
| Focus corner | ss_100C_1v60 |
| GLS checkpoint | 30.15 us |
| Synthesis library | tt_025C_1v80 |

## Step 1 - Gate-Level Simulation

### Synthesis and simulation files

- `GLS_Study/code/yosys.ys` - Yosys synthesis script
- `GLS_Study/code/testbench.v` - Simulation testbench
- `GLS_Study/code/vsdbabysoc_synth.v` - Synthesis wrapper

### Checkpoint waveforms

**Pre-synthesis waveform**

![Pre-synthesis checkpoint](GLS_Study/screenshots/pre_synth_checkpoint_30_15us.png)

**Post-synthesis waveform**

![Post-synthesis checkpoint](GLS_Study/screenshots/post_synth_checkpoint_30_15us.png)

### Terminal comparison

![GLS terminal comparison](GLS_Study/screenshots/pre_post_terminal_values.png)

### Checkpoint results

Checkpoint: 30.15 us (30150000 ps)

| Signal | Pre-synthesis | Post-synthesis |
|---|---:|---:|
| RV_TO_DAC | 1 | 1 |
| OUT | 0.00322580645 | 0 |
| DAC_REFERENCE_OUT | — | 0.00322580645 |

The digital `RV_TO_DAC` value matches at the checkpoint. The testbench-only `DAC_REFERENCE_OUT` calculation also matches the pre-synthesis analog output.

The actual post-synthesis `OUT` does not match. The real-valued analog DAC interface is reduced to scalar digital ports during synthesis. Therefore, analog output equivalence is not claimed.

### Startup behaviour

Both simulations initially show unknown (`X`) values on `RV_TO_DAC` before the sequential logic settles. The testbench applies reset during startup. The first observed transition to code 17 occurs at approximately 141.665 ns in pre-synthesis and 163.5 ns in post-synthesis simulation.

Detailed values: [GLS checkpoint results](GLS_Study/checkpoint_results.txt)

### Hand-drawn GLS and STA flow diagram

*To be added: photograph of the required hand-drawn paper diagram.*

## Steps 2-6

Pending completion.

