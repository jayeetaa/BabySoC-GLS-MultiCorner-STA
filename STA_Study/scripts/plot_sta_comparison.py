import re
from pathlib import Path
import matplotlib.pyplot as plt

BASE = Path.home() / "BabySoC-GLS-MultiCorner-STA"
REPORTS = BASE / "STA_Study" / "reports"
OUT = BASE / "STA_Study" / "graphs"

METRICS = {
    "WORST SETUP SLACK": (
        "worst_setup_slack_comparison.png",
        "Worst Setup Slack",
        "Slack (ns)",
        r"worst slack max",
    ),
    "WORST HOLD SLACK": (
        "worst_hold_slack_comparison.png",
        "Worst Hold Slack",
        "Slack (ns)",
        r"worst slack min",
    ),
    "SETUP WNS": (
        "setup_wns_comparison.png",
        "Setup WNS",
        "WNS (ns)",
        r"wns max",
    ),
    "SETUP TNS": (
        "setup_tns_comparison.png",
        "Setup TNS",
        "TNS (ns)",
        r"tns max",
    ),
}


def read_log(path):
    content = path.read_text()
    corners = {}
    blocks = re.split(r"(?m)(?=^CORNER: )", content)

    for block in blocks:
        match = re.search(r"(?m)^CORNER:\s*(\S+)", block)
        if not match:
            continue

        corner = match.group(1)
        if corner in corners:
            raise ValueError(f"Duplicate corner {corner} in {path}")

        values = {}

        for metric, (_, _, _, report_key) in METRICS.items():
            pattern = (
                r"(?m)^" + report_key +
                r"\s+([-+]?(?:\d+(?:\.\d*)?|\.\d+))\s*$"
            )
            value_match = re.search(pattern, block, re.IGNORECASE)

            if not value_match:
                raise ValueError(
                    f"Missing {metric} ({report_key}) "
                    f"for {corner} in {path}"
                )

            values[metric] = float(value_match.group(1))

        corners[corner] = values

    if len(corners) != 13:
        raise ValueError(
            f"Expected 13 corners in {path}, found {len(corners)}"
        )

    return corners


reference = read_log(REPORTS / "reference_mc_sta.log")
custom = read_log(REPORTS / "custom_mc_sta.log")

if list(reference) != list(custom):
    raise ValueError("Reference and custom corner order does not match")

corner_names = list(reference)
x = range(len(corner_names))

OUT.mkdir(parents=True, exist_ok=True)

for metric, (filename, title, ylabel, _) in METRICS.items():
    ref_values = [reference[c][metric] for c in corner_names]
    custom_values = [custom[c][metric] for c in corner_names]

    fig, ax = plt.subplots(figsize=(15, 6))
    ax.plot(x, ref_values, marker="o", linewidth=2, label="Reference")
    ax.plot(x, custom_values, marker="s", linewidth=2, label="Custom")

    ax.axhline(0, linewidth=1, linestyle="--")
    ax.set_title(title + " Across 13 PVT Corners")
    ax.set_xlabel("PVT Corner")
    ax.set_ylabel(ylabel)
    ax.set_xticks(list(x))
    ax.set_xticklabels(corner_names, rotation=45, ha="right")
    ax.grid(True, linestyle=":", alpha=0.6)
    ax.legend()
    fig.tight_layout()

    output_path = OUT / filename
    fig.savefig(output_path, dpi=300)
    plt.close(fig)
    print(f"Saved: {output_path}")

print("\nAll four comparison graphs generated successfully.")
