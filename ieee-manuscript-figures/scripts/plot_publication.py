"""Shared Matplotlib publication style for IEEE conference and journal figures.

All manuscript figure scripts should import from this module so font family,
1:1 physical dimensions, three-tier font sizes (8 / 7 / 6 pt), line weights,
and semantic colors stay consistent across figures.

Normative reference:
- ``ieee-manuscript-figures/reference.md`` §1
"""

from __future__ import annotations

from pathlib import Path
from typing import Any, Final, Optional, Sequence, Union

import matplotlib.pyplot as plt
from matplotlib.axes import Axes
from matplotlib.colors import ListedColormap
from matplotlib.figure import Figure
from matplotlib.patches import Patch
import numpy as np

# IEEE Transactions / Conference exact column widths (inches)
SINGLE_COL_IN: Final[float] = 3.50   # 252.0 pt (\columnwidth)
DOUBLE_COL_IN: Final[float] = 7.16   # 515.5 pt (\textwidth)
PREVIEW_DPI: Final[int] = 300

# Strict 3-tier rendered typography hierarchy (1:1 print scale, pt)
FONT_TIER_TITLE: Final[float] = 8.0   # panel titles (a)/(b), axis titles
FONT_TIER_BODY: Final[float] = 7.0    # axis ticks, legends, primary labels
FONT_TIER_COMPACT: Final[float] = 6.0 # dense annotations, callouts, badges

# Canonical 1:1 physical IEEE stroke weights (scaled 0.394x from classic 8.89-in MATLAB lw=3.0 baseline)
SPINE_LW: Final[float] = 1.20
TICK_MAJOR_LW: Final[float] = 1.10
TICK_MINOR_LW: Final[float] = 0.80
CURVE_LW: Final[float] = 1.55
BAR_EDGE_LW: Final[float] = 0.80
MARKER_EDGE_LW: Final[float] = 1.00

GRID_KWARGS: Final[dict[str, Any]] = {
    "linestyle": "--",
    "linewidth": 0.55,
    "color": "#cccccc",
    "alpha": 0.85,
}

# Canonical IEEE IC/EDA semantic palettes split by visual element type:
#   1) Line / Curve / Schematic Callout Primaries (high-contrast MATLAB/JSSC primaries for 1-pt strokes & callouts)
#   2) Bar-Fill Harmonious Palettes (B1 single-hue blue progression & B4 gray/blue/red contrast; never clash neon fills)
PALETTE: Final[dict[str, str]] = {
    # Crisp line & schematic callout primaries
    "blue": "#0000FF",        # Primary curve / proposed subcircuit or pull-down callout
    "blue_dark": "#002299",
    "blue_light": "#D6E6F4",
    "red": "#FF0000",         # Primary contrast curve / fault loop / Ours Pareto highlight
    "red_dark": "#CC0000",
    "green": "#008000",       # Third curve / auxiliary or safe-path schematic highlight
    "green_dark": "#006400",
    "amber": "#EA700D",       # Fourth curve (lines only; avoid pairing with neon blue in bars)
    "amber_dark": "#B45309",
    "purple": "#7030A0",      # Fifth curve
    "gray": "#666666",        # Baseline curve / reference
    "gray_light": "#E0E0E0",  # Baseline bar fill
    "gray_off": "#CCCCCC",    # Dimmed inactive/off schematic devices & wires
    "black": "#000000",
    # Harmonious grouped-bar fills (B1 single-hue sequential & B4 gray/steel-blue/crimson)
    "bar_b1_light": "#D6E6F4",
    "bar_b1_mid": "#6BAED6",
    "bar_b1_dark": "#08519C",
    "bar_steel": "#3B73B9",
    "bar_crimson": "#CC2222",
}


def figsize_publication(
    columns: int = 1,
    *,
    height_in: Optional[float] = None,
    aspect: float = 0.68,
    nrows: int = 1,
    ncols: int = 1,
) -> tuple[float, float]:
    """Return exact 1:1 physical IEEE ``(width_in, height_in)`` in inches.

    Args:
        columns: ``1`` for single-column (3.50 in) or ``2`` for double-column
            (7.16 in). Ignored only if ``ncols > 1`` and ``columns == 1`` was
            left default, in which case ``columns = 2`` is inferred.
        height_in: Explicit height in inches; overrides ``aspect`` / ``nrows``.
        aspect: Height-to-width ratio per row when ``height_in`` is omitted.
        nrows: Number of stacked subplot rows (scales auto height).
        ncols: Number of side-by-side subplot columns.
    """
    eff_cols = 2 if (columns >= 2 or ncols >= 2) else 1
    w = DOUBLE_COL_IN if eff_cols == 2 else SINGLE_COL_IN
    if height_in is not None:
        return (w, float(height_in))
    per_row_h = (w / max(int(ncols), 1)) * float(aspect)
    h = min(max(per_row_h * max(int(nrows), 1), 1.8), 8.5)
    return (round(w, 2), round(h, 2))


def apply_publication_style(**overrides: Any) -> None:
    """Configure Matplotlib for 1:1 IEEE vector export (Bold Arial, 8/7/6 pt, 1.2-pt spines).

    Restores the classic IEEE/JSSC bold axis/label/curve weight hierarchy at 1:1 physical
    column widths (3.50 in / 7.16 in), uses ``pdf.fonttype = 42`` (TrueType embedding)
    with ``mathtext.fallback = 'stixsans'`` (zero CM/LM font leaks), and omits
    ``savefig.bbox='tight'`` so exported PDF widths match ``\\columnwidth`` / ``\\textwidth``.
    """
    base: dict[str, Any] = {
        "font.family": "sans-serif",
        "font.sans-serif": ["Arial", "Liberation Sans", "DejaVu Sans", "sans-serif"],
        "font.weight": "bold",
        "axes.labelweight": "bold",
        "axes.titleweight": "bold",
        "mathtext.fontset": "custom",
        "mathtext.fallback": "stixsans",
        "mathtext.rm": "Arial:bold",
        "mathtext.it": "Arial:italic:bold",
        "mathtext.bf": "Arial:bold",
        "mathtext.sf": "Arial:bold",
        "mathtext.cal": "STIXGeneral:italic:bold",
        "mathtext.default": "it",
        "font.size": FONT_TIER_BODY,
        "axes.titlesize": FONT_TIER_TITLE,
        "axes.labelsize": FONT_TIER_TITLE,
        "xtick.labelsize": FONT_TIER_BODY,
        "ytick.labelsize": FONT_TIER_BODY,
        "legend.fontsize": FONT_TIER_COMPACT,
        "axes.linewidth": SPINE_LW,
        "axes.grid": True,
        "grid.linestyle": GRID_KWARGS["linestyle"],
        "grid.linewidth": GRID_KWARGS["linewidth"],
        "grid.color": GRID_KWARGS["color"],
        "grid.alpha": GRID_KWARGS["alpha"],
        "xtick.direction": "in",
        "ytick.direction": "in",
        "xtick.top": True,
        "ytick.right": True,
        "xtick.major.size": 3.0,
        "ytick.major.size": 3.0,
        "xtick.minor.size": 1.8,
        "ytick.minor.size": 1.8,
        "xtick.major.width": TICK_MAJOR_LW,
        "ytick.major.width": TICK_MAJOR_LW,
        "xtick.minor.width": TICK_MINOR_LW,
        "ytick.minor.width": TICK_MINOR_LW,
        "lines.linewidth": CURVE_LW,
        "lines.markersize": 4.6,
        "pdf.fonttype": 42,
        "ps.fonttype": 42,
        "svg.fonttype": "none",
    }
    base.update(overrides)
    plt.rcParams.update(base)


def annotate_focal_ellipse(
    ax: Axes,
    center_axes: tuple[float, float],
    size_axes: tuple[float, float],
    text: str,
    text_axes: tuple[float, float],
    *,
    arrow_target_axes: Optional[tuple[float, float]] = None,
    ellipse_color: str = "#666666",
    text_color: str = "#111111",
    lw: float = 1.25,
    arrow_lw: float = 1.05,
    fontsize: float = FONT_TIER_COMPACT,
    ha: str = "center",
    va: str = "center",
    angle: float = 0.0,
    zorder: int = 8,
) -> None:
    """Draw a JSSC Fig. 16-style dashed focal ellipse + bold takeaway callout in axes-fraction coords.

    Using ``ax.transAxes`` guarantees crisp, undistorted ellipses on linear, semilog, and log-log axes alike.
    """
    from matplotlib.patches import Ellipse

    ell = Ellipse(
        center_axes,
        width=size_axes[0],
        height=size_axes[1],
        angle=angle,
        transform=ax.transAxes,
        facecolor="none",
        edgecolor=ellipse_color,
        linestyle="--",
        linewidth=lw,
        zorder=zorder,
    )
    ax.add_patch(ell)
    tgt = arrow_target_axes if arrow_target_axes is not None else center_axes
    ax.annotate(
        text,
        xy=tgt,
        xycoords="axes fraction",
        xytext=text_axes,
        textcoords="axes fraction",
        fontsize=fontsize,
        fontweight="bold",
        color=text_color,
        ha=ha,
        va=va,
        bbox=dict(fc="white", ec="none", alpha=0.88, pad=0.12),
        arrowprops=dict(arrowstyle="-|>", lw=arrow_lw, color=ellipse_color, shrinkA=1.5, shrinkB=2.0),
        zorder=zorder + 1,
    )


def annotate_span_arrow(
    ax: Axes,
    xy_low: tuple[float, float],
    xy_high: tuple[float, float],
    text: str,
    xy_text: tuple[float, float],
    *,
    coords: str = "data",
    color: str = "#08519C",
    lw: float = 1.05,
    fontsize: float = FONT_TIER_COMPACT,
    ha: str = "center",
    va: str = "center",
    bidirectional: bool = True,
    zorder: int = 8,
) -> None:
    """Draw a crisp bidirectional (<->) or directional (-|>) quantitative delta/gain span arrow."""
    style = "<->" if bidirectional else "-|>"
    ax.annotate(
        "",
        xy=xy_high,
        xycoords=coords,
        xytext=xy_low,
        textcoords=coords,
        arrowprops=dict(arrowstyle=style, lw=lw, color=color, shrinkA=0.5, shrinkB=0.5),
        zorder=zorder,
    )
    ax.text(
        xy_text[0],
        xy_text[1],
        text,
        transform=ax.transAxes if coords == "axes fraction" else ax.transData,
        fontsize=fontsize,
        fontweight="bold",
        color=color,
        ha=ha,
        va=va,
        bbox=dict(fc="white", ec="none", alpha=0.90, pad=0.10),
        zorder=zorder + 1,
    )


def axes_grid(ax: Axes, **kwargs: Any) -> None:
    """Apply the standard subtle IEEE background grid to one axes."""
    merged = {**GRID_KWARGS, **kwargs}
    ax.grid(True, **merged)


def point_label_ha(
    x: float,
    x_min: float,
    x_max: float,
    *,
    left_frac: float = 1.0 / 3.0,
    right_frac: float = 2.0 / 3.0,
) -> str:
    """Choose Matplotlib text ``ha`` from a marker's relative x position.

    - Marker in the left third -> ``"left"`` (grows rightward into the axes).
    - Marker in the right third -> ``"right"`` (grows leftward into the axes).
    - Otherwise -> ``"center"``.
    """
    span = float(x_max) - float(x_min)
    if span <= 0.0:
        return "left"
    t = (float(x) - float(x_min)) / span
    if t <= left_frac:
        return "left"
    if t >= right_frac:
        return "right"
    return "center"


def pass_fail_codes(
    values: np.ndarray,
    *,
    pass_mask: Optional[np.ndarray] = None,
    zero_atol: float = 0.0,
) -> np.ndarray:
    """Return float array with ``0.0`` (FAIL) / ``1.0`` (PASS) for discrete maps."""
    if pass_mask is not None:
        mask = np.asarray(pass_mask, dtype=bool)
    else:
        mask = np.isclose(
            np.asarray(values, dtype=float),
            0.0,
            atol=max(float(zero_atol), 0.0),
            rtol=0.0,
        )
    return np.where(mask, 1.0, 0.0)


def draw_pass_fail_heatmap(
    ax: Axes,
    values: np.ndarray,
    *,
    x_tick_labels: Sequence[str],
    y_tick_labels: Sequence[str],
    xlabel: str,
    ylabel: str,
    title: str = "",
    show_title: bool = False,
    pass_mask: Optional[np.ndarray] = None,
    zero_atol: float = 0.0,
    overlay_text: Optional[np.ndarray] = None,
    overlay_color: str = "#ffffff",
    overlay_fontsize: float = FONT_TIER_COMPACT,
    legend_title: str = "Result",
    pass_label: str = "PASS",
    fail_label: str = "FAIL",
    legend_bbox: tuple[float, float] = (0.5, 1.02),
    show_legend: bool = True,
) -> None:
    """Draw a binary PASS/FAIL heatmap with discrete red/green patch legend.

    Policy: if every entry passes, prefer reporting the all-pass result in text
    or a table rather than spending figure space on a uniform green grid.
    """
    arr = np.asarray(values, dtype=float)
    codes = pass_fail_codes(arr, pass_mask=pass_mask, zero_atol=zero_atol)
    cmap = ListedColormap([PALETTE["red"], PALETTE["green"]])
    ax.imshow(codes, cmap=cmap, vmin=0.0, vmax=1.0, interpolation="nearest", aspect="auto")
    ax.grid(False)
    ax.set_xticks(np.arange(len(x_tick_labels)))
    ax.set_xticklabels(list(x_tick_labels))
    ax.set_yticks(np.arange(len(y_tick_labels)))
    ax.set_yticklabels(list(y_tick_labels))
    ax.set_xlabel(xlabel)
    ax.set_ylabel(ylabel)
    if show_title and title:
        ax.set_title(title)
    if overlay_text is not None:
        text_arr = np.asarray(overlay_text)
        if text_arr.shape != arr.shape:
            raise ValueError("overlay_text must match values shape")
        for row in range(arr.shape[0]):
            for col in range(arr.shape[1]):
                ax.text(
                    col,
                    row,
                    str(text_arr[row, col]),
                    ha="center",
                    va="center",
                    color=overlay_color,
                    fontsize=overlay_fontsize,
                )
    if show_legend:
        ax.legend(
            handles=[
                Patch(facecolor=PALETTE["green"], edgecolor="none", label=pass_label),
                Patch(facecolor=PALETTE["red"], edgecolor="none", label=fail_label),
            ],
            title=legend_title if legend_title else None,
            loc="lower center",
            bbox_to_anchor=legend_bbox,
            ncol=2,
            frameon=True,
            facecolor="white",
            edgecolor="#cccccc",
        )


def style_colorbar(
    colorbar: Any,
    *,
    label: str | None = None,
    label_fontsize: float = FONT_TIER_TITLE,
    tick_labelsize: float = FONT_TIER_BODY,
) -> None:
    """Apply consistent 3-tier sizing to a Matplotlib colorbar."""
    colorbar.ax.tick_params(labelsize=tick_labelsize)
    if label is not None:
        colorbar.set_label(label, fontsize=label_fontsize)


def savefig_publication(
    fig: Figure,
    path: Union[str, Path],
    *,
    preview_png: bool = True,
    preview_dpi: int = PREVIEW_DPI,
    strip_titles: bool = False,
    **kwargs: Any,
) -> None:
    """Save figure at exact 1:1 physical canvas dimensions (no tight-bbox width crop).

    Writes the requested target (typically ``.pdf``) and, when ``preview_png=True``
    and the target is a vector format, also exports a sibling 300-dpi ``.png``
    preview for visual inspection.
    """
    out_path = Path(path)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    if strip_titles:
        for axis in fig.axes:
            axis.set_title("")
    fig.savefig(out_path, **kwargs)
    if preview_png and out_path.suffix.lower() in {".pdf", ".svg", ".eps"}:
        fig.savefig(out_path.with_suffix(".png"), dpi=preview_dpi, **kwargs)
