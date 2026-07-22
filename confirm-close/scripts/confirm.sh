#!/bin/sh
# 実 pane(TTY あり)で動く。y/n を一度だけ問い合わせ、"y" なら対象を閉じて終了する。
# 終了するとこのオーバーレイは自動的に閉じる。
set -u

herdr="${HERDR_BIN_PATH:-herdr}"
kind="${HERDR_TARGET_KIND:-pane}"
target="${HERDR_TARGET_ID:-}"

printf 'Close this %s? (y/n): ' "$kind"

# エコーせず 1 キーだけ読む。どの終了経路でも端末設定を復元する。
saved=''
if saved=$(stty -g 2>/dev/null); then
  trap 'stty "$saved" 2>/dev/null || true' EXIT INT TERM
  stty -echo -icanon min 1 time 0 2>/dev/null || true
  key=$(dd bs=1 count=1 2>/dev/null)
else
  # TTY が無い場合は通常の行読みにフォールバック。
  key=$(read line && printf '%s' "$line")
fi
printf '\n'

case "$key" in
  y|Y)
    if [ -n "$target" ]; then
      "$herdr" "$kind" close "$target" >/dev/null 2>&1 || true
      printf 'closed.\n'
    fi
    ;;
  *)
    printf 'cancelled.\n'
    ;;
esac
