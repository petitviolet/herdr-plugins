#!/bin/sh
# ズーム(prefix+z)されていれば解除してから、指定方向の pane へフォーカス移動する。
# tmux は zoom 中に pane 移動すると自動で zoom 解除するが、herdr の focus は
# zoom を維持したまま移動するため、その挙動を補う。
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"
dir="${1:?direction required (left|right|up|down)}"
pane="${HERDR_PANE_ID:-}"

if [ -n "$pane" ]; then
  # zoom 中でなければ no-op (changed:false)。フォーカスも動かさない。
  "$herdr" pane zoom "$pane" --off >/dev/null 2>&1 || true
  exec "$herdr" pane focus --direction "$dir" --pane "$pane"
else
  "$herdr" pane zoom --current --off >/dev/null 2>&1 || true
  exec "$herdr" pane focus --direction "$dir" --current
fi
