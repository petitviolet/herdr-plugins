#!/bin/sh
# 上下(up/down)の pane フォーカス移動をラップ(サイクル)させる。
# - 最上段の pane で up  → 最下段の pane へ回る
# - 最下段の pane で down → 最上段の pane へ回る
# - 端でなければ通常の focus 移動
# 移動前にズーム(prefix+z)されていれば解除する(focus-unzoom と同じ配慮)。
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"
dir="${1:?direction required (up|down)}"

case "$dir" in
  up | down) ;;
  *)
    echo "focus-cycle: unsupported direction '$dir' (up|down only)" >&2
    exit 2
    ;;
esac

# zoom 中でなければ no-op (changed:false)。フォーカスも動かさない。
"$herdr" pane zoom --current --off >/dev/null 2>&1 || true

# 現在フォーカス中の pane が指定方向の端に接しているか (true|false)。
# pane edges の出力は {... "up":true,"down":false,"left":true,"right":true ...}。
# splits の "direction":"down" とはキー形が違う("down": のみ)ため grep で一意に取れる。
at_edge() {
  "$herdr" pane edges --current 2>/dev/null \
    | grep -o "\"$1\":[a-z]*" | head -1 | cut -d: -f2
}

if [ "$(at_edge "$dir")" = "true" ]; then
  # 端にいる → 反対方向へ端まで移動してラップする。
  [ "$dir" = "up" ] && opp=down || opp=up
  i=0
  while [ "$(at_edge "$opp")" != "true" ] && [ "$i" -lt 32 ]; do
    "$herdr" pane focus --direction "$opp" --current >/dev/null 2>&1 || break
    i=$((i + 1))
  done
  exit 0
fi

# 端でない → 通常移動。
exec "$herdr" pane focus --direction "$dir" --current
