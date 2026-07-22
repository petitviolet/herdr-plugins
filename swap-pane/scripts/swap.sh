#!/bin/sh
# focus 中の pane を指定方向の隣の pane と入れ替える。
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"
dir="${1:?direction required (left|right|up|down)}"
pane="${HERDR_PANE_ID:-}"

if [ -n "$pane" ]; then
  exec "$herdr" pane swap --direction "$dir" --pane "$pane"
else
  exec "$herdr" pane swap --direction "$dir" --current
fi
