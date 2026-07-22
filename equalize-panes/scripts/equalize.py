#!/usr/bin/env python3
"""Equalize pane sizes along one axis in the current tab.

axis = "down"  -> equalize heights (vertical stack)
axis = "right" -> equalize widths  (horizontal row)

Approach: read the split tree, and for every split whose direction matches the
axis, drive its ratio toward leaves(first_child) / leaves(both_children) by
issuing `herdr pane resize` on the pane bordering that split. Iterate with
read-back so it converges regardless of the exact resize unit.
"""
import json
import os
import subprocess
import sys

AXIS = sys.argv[1] if len(sys.argv) > 1 else "down"
HERDR = os.environ.get("HERDR_BIN_PATH", "herdr")
PANE = os.environ.get("HERDR_PANE_ID", "")
DRYRUN = os.environ.get("HERDR_EQUALIZE_DRYRUN", "") not in ("", "0")

MAX_PASSES = 16
EPS = 0.01


def run(args):
    return subprocess.run(args, capture_output=True, text=True)


def get_layout():
    args = [HERDR, "pane", "layout"]
    args += (["--pane", PANE] if PANE else ["--current"])
    out = run(args).stdout
    return json.loads(out)["result"]["layout"]


def center_in(rect, region):
    cx = rect["x"] + rect["width"] / 2.0
    cy = rect["y"] + rect["height"] / 2.0
    return (
        region["x"] <= cx < region["x"] + region["width"]
        and region["y"] <= cy < region["y"] + region["height"]
    )


def child_regions(rect, ratio, axis):
    if axis == "down":
        first_h = rect["height"] * ratio
        first = {"x": rect["x"], "y": rect["y"], "width": rect["width"], "height": first_h}
        second = {
            "x": rect["x"],
            "y": rect["y"] + first_h,
            "width": rect["width"],
            "height": rect["height"] - first_h,
        }
    else:  # right
        first_w = rect["width"] * ratio
        first = {"x": rect["x"], "y": rect["y"], "width": first_w, "height": rect["height"]}
        second = {
            "x": rect["x"] + first_w,
            "y": rect["y"],
            "width": rect["width"] - first_w,
            "height": rect["height"],
        }
    return first, second


def equalize_pass():
    layout = get_layout()
    panes = layout["panes"]
    changed = False
    for split in layout["splits"]:
        if split["direction"] != AXIS:
            continue
        rect, ratio = split["rect"], split["ratio"]
        first_region, second_region = child_regions(rect, ratio, AXIS)
        first = [p for p in panes if center_in(p["rect"], first_region)]
        second = [p for p in panes if center_in(p["rect"], second_region)]
        if not first or not second:
            continue
        target = len(first) / float(len(first) + len(second))
        delta = target - ratio
        if abs(delta) < EPS:
            continue
        # 境界に接する pane(first_child の末尾)を選び、その境界を動かす。
        if AXIS == "down":
            border = max(first, key=lambda p: p["rect"]["y"] + p["rect"]["height"])
            direction = "down" if delta > 0 else "up"
        else:
            border = max(first, key=lambda p: p["rect"]["x"] + p["rect"]["width"])
            direction = "right" if delta > 0 else "left"
        amount = round(abs(delta) * 0.9, 4)  # 少し弱めて振動を防ぐ
        cmd = [
            HERDR, "pane", "resize",
            "--direction", direction,
            "--amount", str(amount),
            "--pane", border["pane_id"],
        ]
        if DRYRUN:
            print(f"[dryrun] split={split['id']} ratio={ratio:.3f} target={target:.3f} "
                  f"delta={delta:+.3f} -> {' '.join(cmd[3:])}")
        else:
            run(cmd)
        changed = True
    return changed


def main():
    if AXIS not in ("down", "right"):
        print(f"unknown axis: {AXIS}", file=sys.stderr)
        return 1
    for _ in range(MAX_PASSES):
        if not equalize_pass():
            break
    return 0


if __name__ == "__main__":
    sys.exit(main())
