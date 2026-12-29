#!/usr/bin/env python3
"""Starter template for IEEE 1:1 vector figure scripts.

Copy to ``figures/generate_figures.py`` (or ``paper/scripts/generate_figures.py``)
and adapt data paths. Resolves ``plot_publication.py`` via ``SKILL_ROOT``,
``AGENT_SKILLS``, or ``~/.agents/skills/ieee-manuscript-figures/scripts``.
"""

from __future__ import annotations

import os
import sys
from pathlib import Path


def _resolve_style_dir() -> Path:
    candidates: list[Path] = []
    if os.environ.get("SKILL_ROOT"):
        candidates.append(Path(os.environ["SKILL_ROOT"]) / "scripts")
    if os.environ.get("AGENT_SKILLS"):
        candidates.append(
            Path(os.environ["AGENT_SKILLS"])
            / "ieee-writing/ieee-manuscript-figures/scripts"
        )
    candidates.append(Path.home() / ".agents/skills/ieee-manuscript-figures/scripts")
    for p in candidates:
        if (p / "plot_publication.py").is_file():
            return p
    raise FileNotFoundError(
        "Could not locate plot_publication.py; set AGENT_SKILLS or SKILL_ROOT."
    )


sys.path.insert(0, str(_resolve_style_dir()))

import matplotlib.pyplot as plt  # noqa: E402
from plot_publication import (  # noqa: E402
    FONT_TIER_TITLE,
    PALETTE,
    apply_publication_style,
    figsize_publication,
    point_label_ha,
    savefig_publication,
)

REPO_ROOT = Path(__file__).resolve().parents[1]
FIGURES_DIR = (
    REPO_ROOT / "paper/figures"
    if (REPO_ROOT / "paper").is_dir()
    else REPO_ROOT / "figures"
)


def main() -> None:
    """Generate 1:1 vector PDF + 300-dpi PNG preview under figures/."""
    apply_publication_style()

    fig, ax = plt.subplots(figsize=figsize_publication(columns=1, height_in=2.45))
    fig.subplots_adjust(left=0.17, right=0.96, top=0.86, bottom=0.22)

    xs = [0.2, 0.5, 0.8]
    ys = [1.0, 2.1, 3.4]
    ax.plot(xs, ys, marker="o", color=PALETTE["blue"], label="Proposed")
    ax.set_xlabel("Delay (ns)")
    ax.set_ylabel("Power (nW)")
    ax.legend(loc="lower center", bbox_to_anchor=(0.5, 1.02), ncol=2, frameon=True)

    # Generation-time label alignment keeps text inside axes spines
    for x, y, name in zip(xs, ys, ["A", "B", "C"]):
        ax.text(
            x,
            y + 0.15,
            name,
            ha=point_label_ha(x, *ax.get_xlim()),
            va="bottom",
        )

    fig.text(
        0.5,
        0.02,
        "(a) Example single-column panel",
        ha="center",
        va="bottom",
        fontsize=FONT_TIER_TITLE,
    )
    savefig_publication(fig, FIGURES_DIR / "fig_example.pdf")
    plt.close(fig)


if __name__ == "__main__":
    main()
