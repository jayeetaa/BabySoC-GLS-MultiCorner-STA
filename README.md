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

![Hand-drawn BabySoC GLS and STA flow diagram](STA_Study/screenshots/gls%20sta%20block%20diagram.jpeg)

The diagram shows the synthesized BabySoC, OpenSTA, the 13 PVT corners,
and timing analysis using `report_checks`.

## Step 2 - Reference Multi-Corner STA

### Reference constraints

The reference STA uses a 10 ns clock on `pll/CLK`, without clock uncertainty or I/O delays.

Constraint file: `STA_Study/constraints/reference.sdc`

The synthesized BabySoC netlist was analyzed using OpenSTA 3.2.0 across all 13 SKY130 process-voltage-temperature corners.

### Multi-corner results

| Corner | Worst setup slack (ns) | Worst hold slack (ns) | Setup WNS (ns) | Setup TNS (ns) |
|---|---:|---:|---:|---:|
| tt_025C_1v80 | 1.16 | 0.31 | 0.00 | 0.00 |
| ff_100C_1v65 | 2.23 | 0.25 | 0.00 | 0.00 |
| ff_100C_1v95 | 3.44 | 0.20 | 0.00 | 0.00 |
| ff_n40C_1v56 | 0.93 | 0.29 | 0.00 | 0.00 |
| ff_n40C_1v65 | 2.23 | 0.26 | 0.00 | 0.00 |
| ff_n40C_1v76 | 2.95 | 0.22 | 0.00 | 0.00 |
| ss_100C_1v40 | -13.21 | 0.91 | -13.21 | -8787.38 |
| ss_100C_1v60 | -5.79 | 0.64 | -5.79 | -3645.24 |
| ss_n40C_1v28 | -57.57 | 1.83 | -57.57 | -36352.76 |
| ss_n40C_1v35 | -36.39 | 1.35 | -36.39 | -23366.01 |
| ss_n40C_1v40 | -27.32 | 1.12 | -27.32 | -17448.94 |
| ss_n40C_1v44 | -22.33 | 0.99 | -22.33 | -13949.33 |
| ss_n40C_1v76 | -4.68 | 0.50 | -4.68 | -2393.55 |

All 13 corners reported zero hold WNS and zero hold TNS, indicating no hold violations.

Positive worst setup slack means no setup violation at that corner. Negative setup slack indicates a setup timing violation.

### Focus corner: ss_100C_1v60

- Worst setup slack: -5.79 ns (VIOLATED).
- Worst hold slack: +0.64 ns (MET).
- Setup WNS: -5.79 ns.
- Setup TNS: -3645.24 ns.
- Hold WNS: 0.00 ns.
- Hold TNS: 0.00 ns.

### Focus-corner timing paths

**Worst setup path:** Startpoint `_9493_`, endpoint `_8721_`, slack -5.79 ns.

![Focus corner setup path](STA_Study/screenshots/reference_focus_setup_path.png)

**Worst hold path:** Startpoint `_8641_`, endpoint `_9483_`, slack +0.64 ns.

![Focus corner hold path](STA_Study/screenshots/reference_focus_hold_path.png)

### Evidence and scripts

- `STA_Study/scripts/reference_mc_sta.tcl` - Multi-corner STA script.
- `STA_Study/scripts/corners.txt` - List of 13 corners.
- `STA_Study/constraints/reference.sdc` - Reference timing constraints.
- `STA_Study/reports/reference_mc_sta.log` - Complete STA report.
- `STA_Study/screenshots/` - Terminal evidence and timing-path screenshots.

### Step 2 conclusion

The reference analysis shows that setup timing is violated in the slow corners, with the most negative setup slack at `ss_n40C_1v28` (-57.57 ns). The assigned focus corner `ss_100C_1v60` has a setup violation of -5.79 ns but passes hold timing with +0.64 ns slack. These reference results will be used for the Step 3 hand prediction and subsequent custom-constraint analysis.

## Step 3 - Hand Prediction

**Focus corner:** `ss_100C_1v60`

The Step 2 reference results at the focus corner were:
- Reference clock period: 10.00 ns
- Worst setup slack: -5.79 ns
- Worst hold slack: +0.64 ns

The assigned custom constraints are:
- Clock period: 12.00 ns
- Setup uncertainty: 0.35 ns
- Hold uncertainty: 0.10 ns

### Predicted setup slack

The clock period increases by 2 ns. The setup uncertainty reduces the expected improvement.

\[
S_{\text{predicted}}=-5.79+(12-10)-0.35
\]

\[
\boxed{S_{\text{predicted}}=-4.14\text{ ns}}
\]

### Predicted hold slack

\[
H_{\text{predicted}}=+0.64-0.10
\]

\[
\boxed{H_{\text{predicted}}=+0.54\text{ ns}}
\]

These are first-order hand predictions, assuming the same critical paths remain worst. The actual custom STA results are compared with these predictions in Step 4.

### Handwritten prediction

![Step 3 handwritten setup and hold prediction](STA_Study/screenshots/step3_hand_prediction.jpeg)

### Expected setup-slack-versus-corner graph

The handwritten graph shows the expected trend across all 13 PVT corners. The custom curve is a prediction, not measured Step 4 data.

![Step 3 expected setup slack graph](STA_Study/screenshots/step3_expected_setup_slack_graph.jpeg)

## Step 4 - Custom Multi-Corner STA

### Custom timing constraints

The custom analysis uses the assigned constraints on `pll/CLK`:

- Clock period: 12.00 ns
- Setup uncertainty: 0.35 ns
- Hold uncertainty: 0.10 ns
- PVT corners analyzed: 13

The custom SDC is saved at `STA_Study/constraints/custom.sdc`.

### Custom STA results

| PVT Corner | Worst Setup Slack (ns) | Worst Hold Slack (ns) | Setup WNS (ns) | Setup TNS (ns) |
|---|---:|---:|---:|---:|
| tt_025C_1v80 | 2.81 | 0.21 | 0.00 | 0.00 |
| ff_100C_1v65 | 3.88 | 0.15 | 0.00 | 0.00 |
| ff_100C_1v95 | 5.09 | 0.10 | 0.00 | 0.00 |
| ff_n40C_1v56 | 2.58 | 0.19 | 0.00 | 0.00 |
| ff_n40C_1v65 | 3.88 | 0.16 | 0.00 | 0.00 |
| ff_n40C_1v76 | 4.60 | 0.12 | 0.00 | 0.00 |
| ss_100C_1v40 | -11.56 | 0.81 | -11.56 | -7326.51 |
| ss_100C_1v60 | -4.14 | 0.54 | -4.14 | -2432.02 |
| ss_n40C_1v28 | -55.92 | 1.73 | -55.92 | -34720.10 |
| ss_n40C_1v35 | -34.74 | 1.25 | -34.74 | -21760.56 |
| ss_n40C_1v40 | -25.67 | 1.02 | -25.67 | -15869.89 |
| ss_n40C_1v44 | -20.68 | 0.89 | -20.68 | -12396.65 |
| ss_n40C_1v76 | -3.03 | 0.40 | -3.03 | -1248.37 |

All 13 corners have zero hold WNS and zero hold TNS, indicating no hold violations.

### Reference versus custom comparison

The following graphs compare the Step 2 reference constraints against the Step 4 custom constraints across all 13 PVT corners.

**1. Worst setup slack**

![Worst setup slack comparison](STA_Study/graphs/worst_setup_slack_comparison.png)

**2. Worst hold slack**

![Worst hold slack comparison](STA_Study/graphs/worst_hold_slack_comparison.png)

**3. Setup WNS**

![Setup WNS comparison](STA_Study/graphs/setup_wns_comparison.png)

**4. Setup TNS**

![Setup TNS comparison](STA_Study/graphs/setup_tns_comparison.png)

### Focus-corner prediction versus actual result

Focus corner: `ss_100C_1v60`

| Metric | Hand prediction (ns) | Actual custom STA (ns) |
|---|---:|---:|
| Worst setup slack | -4.14 | -4.14 |
| Worst hold slack | +0.54 | +0.54 |

The actual custom STA results match the handwritten first-order predictions at the displayed precision. Setup timing remains violated at this corner, while hold timing passes.

### Evidence and scripts

- `STA_Study/constraints/custom.sdc` - Custom clock and uncertainty constraints.
- `STA_Study/scripts/custom_mc_sta.tcl` - Custom multi-corner STA script.
- `STA_Study/scripts/plot_sta_comparison.py` - Python script used to generate the four comparison graphs.
- `STA_Study/reports/custom_mc_sta.log` - Complete custom STA report.
- `STA_Study/graphs/` - Four reference-versus-custom comparison graphs.

### Step 4 conclusion

Increasing the clock period from 10 ns to 12 ns improves setup slack across all 13 corners. At the focus corner, setup slack improves from -5.79 ns to -4.14 ns, while hold slack decreases from +0.64 ns to +0.54 ns. The 0.35 ns setup uncertainty and 0.10 ns hold uncertainty are included in these results. Both focus-corner results match the hand predictions at the displayed precision.

---

## Step 5 - Focus-Corner Timing Path Analysis

The custom timing analysis was examined at the assigned focus corner,
`ss_100C_1v60`, using the 12 ns clock and the assigned setup and hold
uncertainties.

### Custom timing constraints

- Clock period: 12.00 ns
- Setup uncertainty: 0.35 ns
- Hold uncertainty: 0.10 ns
- Timing corner: `ss_100C_1v60`

The detailed path report was generated using OpenSTA
`report_checks` with the `slew`, `capacitance`, `input_pins`, and
`fanout` fields.

### Worst setup path

- Startpoint: `_9493_`
- Endpoint: `_8721_`
- Path type: Maximum (setup)
- Data arrival time: 15.434 ns
- Data required time: 11.299 ns
- Setup slack: **-4.136 ns (VIOLATED)**

There are eight combinational cells between the launching and capturing
flip-flops:

| Cell | Cell delay (ns) |
|---|---:|
| NOR4 | 4.870 |
| CLKINV | 3.406 |
| O21AI | 1.445 |
| NAND3 | 0.440 |
| NOR2 | 2.666 |
| CLKINV | 1.284 |
| O21AI | 0.519 |
| A21OI | 0.267 |

The negative setup slack indicates that this path does not meet the
required setup timing at this corner.

Hand-drawn setup path:

![Custom worst setup path](STA_Study/screenshots/step5_custom_setup_path.jpeg)

### Worst hold path

- Startpoint: `_8641_`
- Endpoint: `_9483_`
- Path type: Minimum (hold)
- Data arrival time: 0.531 ns
- Data required time: -0.011 ns
- Hold slack: **+0.542 ns (MET)**

This is a direct flip-flop-to-flip-flop path with no combinational cells
between the two registers. The positive hold slack indicates that the
path meets the hold requirement.

Hand-drawn hold path:

![Custom worst hold path](STA_Study/screenshots/step5_custom_hold_path.jpeg)

### Step 5 conclusion

At `ss_100C_1v60`, the worst setup path violates timing by 4.136 ns,
while the worst hold path meets timing with 0.542 ns of positive slack.
The setup path contains eight combinational cells, whereas the hold path
is a direct register-to-register connection.

### Evidence and scripts

- `STA_Study/scripts/focus_corner_paths.tcl` - Detailed focus-corner path report script.
- `STA_Study/reports/focus_corner_paths.log` - OpenSTA detailed setup and hold reports.
- `STA_Study/screenshots/step5_custom_setup_path.jpeg` - Hand-drawn setup path.
- `STA_Study/screenshots/step5_custom_hold_path.jpeg` - Hand-drawn hold path.

---

## Step 6 - PLL/DAC Timing Constraints

### Why PLL and DAC do not appear in reg2reg reports

The default `report_checks` reg2reg analysis focuses on timing paths
between sequential elements controlled by defined clocks.

- **PLL:** The PLL is a clock-generation macro. Its internal circuitry
  is not ordinary sequential logic in the synthesized BabySoC netlist.
- **DAC:** The DAC is a mixed-signal macro. Its analog output is not
  an ordinary digital register endpoint.

Therefore, their interface paths are not automatically included in
the default register-to-register timing reports.

### What is needed to time paths into or out of these macros?

- `create_clock` defines the reference clock.
- `create_generated_clock` defines a PLL-generated clock.
- `set_input_delay` constrains input interface paths.
- `set_output_delay` constrains output interface paths.
- Liberty timing models describe available macro timing arcs.
- Appropriate clock relationships define synchronous or asynchronous
  clock domains.

For the analog DAC output, an appropriate analog/interface model is
also needed. Ordinary digital STA alone cannot characterize its analog
behavior. These constraints and models must reflect the actual
interfaces and timing relationships.

### Handwritten Step 6 explanation

![Step 6 handwritten explanation - page 1](STA_Study/screenshots/step6_pll_dac_constraints1.jpeg)

![Step 6 handwritten explanation - page 2](STA_Study/screenshots/step6_pll_dac_constraints2.jpeg)

### Step 6 conclusion

PLL and DAC interface paths are not automatically covered by default
reg2reg reports. Analyzing them requires suitable macro timing models,
clock definitions, clock relationships, and interface constraints.

---

## Overall Conclusion

The GLS comparison confirmed that `RV_TO_DAC` matches at the
30.15 us checkpoint, although the synthesized digital DAC output
does not preserve the pre-synthesis analog `OUT` interface.
The hand-predicted setup and hold slacks at `ss_100C_1v60`
matched the custom STA results at the displayed precision.
Increasing the clock period improved setup slack, while the
assigned uncertainties reduced the available setup and hold margins.
The multi-corner analysis identified setup violations in the slow
corners, demonstrating the importance of PVT-aware timing analysis.
