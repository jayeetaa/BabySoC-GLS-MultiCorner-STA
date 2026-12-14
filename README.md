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

- `GLS_Study/code/yosys.ys` - Copy of the synthesis script included as assignment evidence; it is not evidence of a successful synthesis run.
- `GLS_Study/code/testbench.v` - Testbench used for the recorded GLS comparison.
- `GLS_Study/code/vsdbabysoc_synth.v` - Scalar-port synthesis wrapper included as project evidence; its use in generating the existing netlist is not verified.
- Original source synthesis script: `src/script/yosys.ys` in the `VSDBabySoC` source repository. This script reads the original RTL and the recorded Yosys log reports a parsing error at the `real` declaration.
- Existing synthesized netlist: `output/synth/vsdbabysoc.synth.v` in the `VSDBabySoC` source repository.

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

The digital `RV_TO_DAC` value matches at the checkpoint. The testbench-only `DAC_REFERENCE_OUT` calculation independently matches the pre-synthesis analog output; it is not the synthesized DAC output.

The actual post-synthesis `OUT` does not match the pre-synthesis analog output. There are limitations in the original RTL interface as well as in the synthesis flow. In the top-level BabySoC interface, `VREFH` is a scalar 1-bit input port; it does not provide a multi-bit representation of an arbitrary analog reference voltage. The DAC module also initially declares `VREFH` and `VREFL` as scalar inputs and subsequently redeclares them as `wire real`. These declarations do not establish a consistent analog interface for digital synthesis.

Yosys does not support the real-valued declarations used by the original RTL. The recorded Yosys log reports a parsing error at the `real` declaration. The existing synthesized netlist represents `OUT`, `VREFH`, and `VREFL` as scalar digital ports. Consequently, the synthesized digital interface cannot be assumed to preserve the original analog voltage-conversion behavior. The post-synthesis testbench connects real-valued reference signals to these scalar ports, so the actual post-synthesis `OUT` is not a valid demonstration of analog DAC equivalence.

The testbench-only `DAC_REFERENCE_OUT` is calculated independently from `RV_TO_DAC` and the reference voltages. It is not the synthesized DAC output. At the checkpoint, `RV_TO_DAC` matches in both simulations, the separate reference calculation gives 0.00322580645 V, and the actual post-synthesis `OUT` is 0 V. This confirms that the digital input code matches, but it does not establish analog output equivalence.

There is also an important limitation in the synthesis evidence. The recorded Yosys log reports a parsing error at the original RTL's `real` declaration. The current `src/script/yosys.ys` script reads the original `vsdbabysoc.v`; it does not invoke the separate `vsdbabysoc_synth.v` wrapper. Although an existing synthesized netlist is present and was used for the recorded post-synthesis simulation, its generation cannot be verified from the available script and log. Therefore, these results document the existing netlist simulation, but should not be presented as proof of a reproducible successful Yosys synthesis run.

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

Each PVT corner was analyzed in a separate OpenSTA process. Each process loaded only that corner's standard-cell Liberty file, together with the PLL and DAC macro Liberty files, before reading the applicable SDC and reporting timing metrics. This avoids treating global multi-scene WNS/TNS summaries as if they were individual per-corner results. The per-corner reports include worst setup slack, worst hold slack, setup WNS/TNS, and hold WNS/TNS.

### Multi-corner results

| Corner | Worst setup slack (ns) | Worst hold slack (ns) | Setup WNS (ns) | Setup TNS (ns) |
|---|---:|---:|---:|---:|
| tt_025C_1v80 | 1.1624 | 0.3096 | 0.0000 | 0.0000 |
| ff_100C_1v65 | 2.2258 | 0.2491 | 0.0000 | 0.0000 |
| ff_100C_1v95 | 3.4394 | 0.1960 | 0.0000 | 0.0000 |
| ff_n40C_1v56 | 0.9307 | 0.2915 | 0.0000 | 0.0000 |
| ff_n40C_1v65 | 2.2281 | 0.2551 | 0.0000 | 0.0000 |
| ff_n40C_1v76 | 2.9488 | 0.2243 | 0.0000 | 0.0000 |
| ss_100C_1v40 | -13.2133 | 0.9053 | -13.2133 | -8787.3848 |
| ss_100C_1v60 | -5.7858 | 0.6420 | -5.7858 | -3645.2351 |
| ss_n40C_1v28 | -57.5673 | 1.8296 | -57.5673 | -36352.7539 |
| ss_n40C_1v35 | -36.3905 | 1.3475 | -36.3905 | -23366.0137 |
| ss_n40C_1v40 | -27.3174 | 1.1249 | -27.3174 | -17448.9375 |
| ss_n40C_1v44 | -22.3277 | 0.9909 | -22.3277 | -13949.3311 |
| ss_n40C_1v76 | -4.6786 | 0.5038 | -4.6786 | -2393.5452 |

All 13 corners reported zero hold WNS and zero hold TNS, indicating no hold violations.

Positive worst setup slack means no setup violation at that corner. Negative setup slack indicates a setup timing violation.

### Focus corner: ss_100C_1v60

- Worst setup slack: -5.7858 ns (VIOLATED).
- Worst hold slack: +0.6420 ns (MET).
- Setup WNS: -5.7858 ns.
- Setup TNS: -3645.2351 ns.
- Hold WNS: 0.0000 ns.
- Hold TNS: 0.0000 ns.

### Focus-corner timing paths

**Worst setup path:** Startpoint `_9493_`, endpoint `_8721_`, slack -5.7858 ns.

![Focus corner setup path](STA_Study/screenshots/reference_focus_setup_path.png)

**Worst hold path:** Startpoint `_8641_`, endpoint `_9483_`, slack +0.6420 ns.

![Focus corner hold path](STA_Study/screenshots/reference_focus_hold_path.png)

### Evidence and scripts

- `STA_Study/scripts/reference_mc_sta.tcl` - Multi-corner STA script.
- `STA_Study/scripts/corners.txt` - List of 13 corners.
- `STA_Study/scripts/run_one_corner.tcl` - Runs STA for one PVT corner in an independent OpenSTA process.
- `STA_Study/constraints/reference.sdc` - Reference timing constraints.
- `STA_Study/reports/reference_mc_sta.log` - Complete STA report.
- `STA_Study/screenshots/` - Terminal evidence and timing-path screenshots.

### Step 2 conclusion

The reference analysis shows that setup timing is violated in the slow corners, with the most negative setup slack at `ss_n40C_1v28` (-57.5673 ns). The assigned focus corner `ss_100C_1v60` has a setup violation of -5.7858 ns but passes hold timing with +0.6420 ns slack. These reference results will be used for the Step 3 hand prediction and subsequent custom-constraint analysis.

## Step 3 - Hand Prediction

**Focus corner:** `ss_100C_1v60`

The Step 2 reference results at the focus corner were:
- Reference clock period: 10.00 ns
- Worst setup slack: -5.7858 ns
- Worst hold slack: +0.6420 ns

The assigned custom constraints are:
- Clock period: 12.00 ns
- Setup uncertainty: 0.35 ns
- Hold uncertainty: 0.10 ns

### Predicted setup slack

The clock period increases by 2 ns. The setup uncertainty reduces the expected improvement.

\[
S_{\text{predicted}}=-5.7858+(12.00-10.00)-0.35
\]

\[
\boxed{S_{\text{predicted}}=-4.1358\text{ ns}}
\]

### Predicted hold slack

\[
H_{\text{predicted}}=+0.6420-0.10
\]

\[
\boxed{H_{\text{predicted}}=+0.5420\text{ ns}}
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
| tt_025C_1v80 | 2.8124 | 0.2096 | 0.0000 | 0.0000 |
| ff_100C_1v65 | 3.8758 | 0.1491 | 0.0000 | 0.0000 |
| ff_100C_1v95 | 5.0894 | 0.0960 | 0.0000 | 0.0000 |
| ff_n40C_1v56 | 2.5807 | 0.1915 | 0.0000 | 0.0000 |
| ff_n40C_1v65 | 3.8781 | 0.1551 | 0.0000 | 0.0000 |
| ff_n40C_1v76 | 4.5988 | 0.1243 | 0.0000 | 0.0000 |
| ss_100C_1v40 | -11.5633 | 0.8053 | -11.5633 | -7326.5073 |
| ss_100C_1v60 | -4.1358 | 0.5420 | -4.1358 | -2432.0159 |
| ss_n40C_1v28 | -55.9173 | 1.7296 | -55.9173 | -34720.0977 |
| ss_n40C_1v35 | -34.7405 | 1.2475 | -34.7405 | -21760.5645 |
| ss_n40C_1v40 | -25.6674 | 1.0249 | -25.6674 | -15869.8867 |
| ss_n40C_1v44 | -20.6777 | 0.8909 | -20.6777 | -12396.6475 |
| ss_n40C_1v76 | -3.0286 | 0.4038 | -3.0286 | -1248.3687 |

### Custom focus corner: ss_100C_1v60

- Worst setup slack: -4.1358 ns (VIOLATED).
- Worst hold slack: +0.5420 ns (MET).
- Setup WNS: -4.1358 ns.
- Setup TNS: -2432.0159 ns.
- Hold WNS: 0.0000 ns.
- Hold TNS: 0.0000 ns.

All 13 corners have zero hold WNS and zero hold TNS, indicating no hold violations.

### Reference versus custom comparison

The following graphs compare the Step 2 reference constraints against the Step 4 custom constraints across all 13 PVT corners. This is a comparison of two constraint configurations: the reference uses a 10.00 ns clock without uncertainty, while the custom configuration uses a 12.00 ns clock with 0.35 ns setup uncertainty and 0.10 ns hold uncertainty. The improvement must not be interpreted as an isolated library-speed comparison.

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
| Worst setup slack | -4.1358 | -4.1358 |
| Worst hold slack | +0.5420 | +0.5420 |

The actual custom STA results match the handwritten first-order predictions at the displayed precision. Setup timing remains violated at this corner, while hold timing passes.

### Evidence and scripts

- `STA_Study/constraints/custom.sdc` - Custom clock and uncertainty constraints.
- `STA_Study/scripts/custom_mc_sta.tcl` - Custom multi-corner STA driver.
- `STA_Study/scripts/run_one_corner.tcl` - Per-corner OpenSTA analysis script.
- `STA_Study/scripts/plot_sta_comparison.py` - Python script used to generate the four comparison graphs.
- `STA_Study/reports/custom_mc_sta.log` - Complete custom STA report.
- `STA_Study/graphs/` - Four reference-versus-custom comparison graphs.

### Step 4 conclusion

Increasing the clock period from 10 ns to 12 ns improves setup slack across all 13 corners. At the focus corner, setup slack improves from -5.7858 ns to -4.1358 ns, while hold slack decreases from +0.6420 ns to +0.5420 ns. The 0.35 ns setup uncertainty and 0.10 ns hold uncertainty are included in these results. Both focus-corner results match the hand predictions at the displayed precision.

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
- Setup slack: **-4.1358 ns (VIOLATED)**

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
- Hold slack: **+0.5420 ns (MET)**

This is a direct flip-flop-to-flip-flop path with no combinational cells
between the two registers. The positive hold slack indicates that the
path meets the hold requirement.

Hand-drawn hold path:

![Custom worst hold path](STA_Study/screenshots/step5_custom_hold_path.jpeg)

### Step 5 conclusion

At `ss_100C_1v60`, the worst setup path violates timing by 4.1358 ns,
while the worst hold path meets timing with 0.5420 ns of positive slack.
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

The default `report_checks` reg2reg analysis focuses on paths between
sequential elements controlled by defined clocks.

- **PLL:** The PLL is a clock-generation macro. Its output `CLK` is
  declared in the Liberty model, but the current `avsdpll.lib` contains
  no clock-to-output timing arcs or delay/transition tables.
- **DAC:** The DAC is a mixed-signal macro. Its analog `OUT` is not an
  ordinary digital register endpoint. The current `avsddac.lib` declares
  the `D[9:0]` input bus and pin capacitances, but contains no setup/hold
  timing arcs for a synchronous DAC interface.

Therefore, the current macro models are insufficient to fully time
PLL-generated clock paths or synchronous core-to-DAC input paths.
The existing reg2reg results should not be interpreted as complete
PLL/DAC interface timing analysis.

### Liberty timing information needed

**PLL model (`avsdpll.lib`):**

- The `CLK` output needs valid clock-to-output timing arcs.
- The arcs need appropriate `timing_type`, `related_pin`, and
  rise/fall delay and transition tables.
- A generated clock should be defined on the PLL output when the
  actual PLL frequency and clock relationship are known.
- The numerical timing values must come from the characterized PLL
  model or its specification; they must not be guessed.

**DAC model (`avsddac.lib`):**

- The digital input bus `D[9:0]` already has pin declarations and
  input capacitance entries.
- If the DAC captures data synchronously, its Liberty model needs
  setup and hold timing arcs relative to the actual capture clock,
  with characterized timing tables.
- If the DAC interface is asynchronous, appropriate interface
  constraints, such as output delays for the driving core paths,
  must be based on the DAC interface specification.
- The analog `OUT` requires analog/interface characterization;
  ordinary digital STA cannot model the analog conversion behavior.

### SDC constraints and clock relationships

- `create_clock` defines a reference clock.
- `create_generated_clock` defines a derived clock when the PLL
  output relationship is known.
- `set_input_delay` and `set_output_delay` constrain external
  interface timing relative to defined clocks.
- Liberty timing models provide characterized cell and macro
  timing arcs.
- Clock groups and relationships must reflect whether domains
  are synchronous or asynchronous.

The present PLL and DAC Liberty files are simplified interface
models. They do not contain enough characterized timing information
to claim complete timing coverage through these macros.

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
