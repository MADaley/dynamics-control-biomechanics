"""Daley data-visualization house style for matplotlib (portable, standalone).

Prof. Monica Daley's locked figure style: colorblind-safe Wong/Tol palette (navy
primary), spines top+right OFF (no box / no mirror), gridlines off, redundant
color+marker+linestyle per series, white background, Roboto font, vector output
with editable text. Reference lines and separate-vs-overlaid panels are the
caller's choice, drawn only where physically informative.

This is the Python companion to daleyStyle.m in the MATLAB_Activities folder, so
that every figure in this study group matches the lab house style whichever
language you run. It is the same styler shipped by the daley-data-vis skill, with
one convenience added for the activity scripts: finish() at the end of a script
either shows the figures (interactive use) or saves them to example_figures/
(when the DALEY_SAVEFIG environment variable is set).

Usage in an activity script:
    from daley_style import apply_style, finish, NAVY, MAGENTA, TEAL, GREY
    apply_style()
    fig, ax = plt.subplots()
    ax.plot(x, y, "-", color=NAVY)
    ax.axhline(0, ls=":", color=GREY)   # only if 0 is physically informative
    finish("w03_phase_plane")           # show, or save the figures for reference
"""
from __future__ import annotations
import os
import matplotlib as mpl

# When saving reference figures we must not open interactive windows.
if os.environ.get("DALEY_SAVEFIG"):
    mpl.use("Agg")

import matplotlib.pyplot as plt   # noqa: E402  (import after backend choice)
from pathlib import Path          # noqa: E402

# ---- palette (single source: daley-data-vis references/palette.md) ----
NAVY      = "#1f3a68"   # primary
MAGENTA   = "#AA4499"
TEAL      = "#009E73"
BLUE      = "#0072B2"
ORANGE    = "#E69F00"
PURPLE    = "#CC79A7"
SKYBLUE   = "#56B4E9"
GREY      = "#6c757d"
LIGHTGREY = "#cfd4dc"
RAWGREY   = "#9e9e9e"

SERIES_COLORS     = [NAVY, MAGENTA, TEAL, BLUE, ORANGE, PURPLE, SKYBLUE]
SERIES_MARKERS    = ["o", "s", "^", "D", "v", "p", "X"]
SERIES_LINESTYLES = ["-", "--", "-.", ":", "-", "--", "-."]


def apply_style():
    """Set Daley house-style rcParams globally (call once at the top of a script)."""
    mpl.rcParams.update({
        "figure.facecolor": "white",
        "axes.facecolor":   "white",
        "savefig.facecolor": "white",
        "savefig.transparent": False,

        "font.family":      "sans-serif",
        "font.sans-serif":  ["Roboto", "Helvetica Neue", "Helvetica", "Arial", "DejaVu Sans"],
        "mathtext.fontset": "dejavusans",
        "mathtext.default": "regular",
        "font.size":        13,
        "axes.titlesize":   14,
        "axes.titleweight": "bold",
        "axes.labelsize":   13,
        "xtick.labelsize":  11,
        "ytick.labelsize":  11,
        "legend.fontsize":  11,
        "legend.frameon":   False,          # no legend box

        "axes.edgecolor":   NAVY,
        "axes.labelcolor":  NAVY,
        "axes.titlecolor":  NAVY,
        "xtick.color":      NAVY,
        "ytick.color":      NAVY,
        "text.color":       NAVY,

        "axes.linewidth":   1.0,
        "axes.spines.top":   False,         # no mirrored axes / box
        "axes.spines.right": False,
        "axes.grid":        False,          # no gridlines
        "xtick.direction":  "out",
        "ytick.direction":  "out",

        "lines.linewidth":  1.6,
        "lines.markersize": 6,
        "lines.markeredgewidth": 0,

        "figure.figsize":   (7.5, 5.0),
        "figure.dpi":       110,

        "svg.fonttype":     "none",
        "pdf.fonttype":     42,
        "ps.fonttype":      42,
    })
    mpl.rcParams["axes.prop_cycle"] = mpl.cycler(color=SERIES_COLORS)


def style_series(ax_lines):
    """Apply redundant marker + linestyle to a list of Line2D handles in order."""
    for i, ln in enumerate(ax_lines):
        ln.set_color(SERIES_COLORS[i % len(SERIES_COLORS)])
        ln.set_marker(SERIES_MARKERS[i % len(SERIES_MARKERS)])
        ln.set_linestyle(SERIES_LINESTYLES[i % len(SERIES_LINESTYLES)])


def save(fig, basename, outdir="figures", formats=("pdf", "svg", "png")):
    """Save one figure as vector (PDF/SVG) + PNG with editable text, white bg."""
    base = Path(outdir)
    base.mkdir(parents=True, exist_ok=True)
    for ext in formats:
        fig.savefig(base / f"{basename}.{ext}", dpi=200, bbox_inches="tight")
    plt.close(fig)


def finish(prefix):
    """End an activity script.

    Interactive default: show every open figure (plt.show). When the environment
    variable DALEY_SAVEFIG names a directory, instead save each open figure there
    as <prefix>_fig1.png, <prefix>_fig2.png, ... in creation order (used to
    regenerate the reference images in example_figures/).
    """
    outdir = os.environ.get("DALEY_SAVEFIG")
    if outdir:
        Path(outdir).mkdir(parents=True, exist_ok=True)
        for i, num in enumerate(plt.get_fignums(), start=1):
            fig = plt.figure(num)
            fig.savefig(Path(outdir) / f"{prefix}_fig{i}.png", dpi=150, bbox_inches="tight")
        plt.close("all")
    else:
        plt.show()
