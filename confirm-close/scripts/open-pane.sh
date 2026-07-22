#!/bin/sh
# action entrypoint (TTY なし)。確認オーバーレイを開き、閉じる対象の pane id を渡す。
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"
target="${HERDR_PANE_ID:-}"

exec "$herdr" plugin pane open \
  --plugin confirm-close \
  --entrypoint confirm \
  --placement overlay \
  --focus \
  --env "HERDR_TARGET_KIND=pane" \
  --env "HERDR_TARGET_ID=$target"
