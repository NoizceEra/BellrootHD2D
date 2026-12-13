#!/usr/bin/env python3
"""Render the Wave 4 field cards and pose loop from the checked-in atlases."""
import argparse
from pathlib import Path

from preview_regional_wave03 import render

RECORDS = [
    ("cobblepeck", "Cobblepeck", "CHIMECROSS", "Loose Slate Cog", "loose_slate_cog", "#e5e5d7", "#686c48"),
    ("thundercomb_roc", "Thundercomb Roc", "CLOUDGROVE", "Comb Plume", "comb_plume", "#e1e9f2", "#516e9b"),
    ("lilyglass_lurker", "Lilyglass Lurker", "WILLOWMERE", "Glasslily Film", "glasslily_film", "#e8e0ef", "#69508c"),
    ("hedge_herald", "Hedge Herald", "LEBELLIA", "Gilt Hedge Sprig", "gilt_hedge_sprig", "#dee9d9", "#517556"),
    ("veinlight_borewyrm", "Veinlight Borewyrm", "UNDERROOT", "Veinlight Scale", "veinlight_scale", "#dee5db", "#46706a"),
    ("prairie_dustcloak", "Prairie Dustcloak", "GREAT PLAINS", "Sunseed Floss", "sunseed_floss", "#f0e2d4", "#916430"),
]

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    render(args.output, records=RECORDS, wave="IV", title="Read the warning", file_tag="04")
