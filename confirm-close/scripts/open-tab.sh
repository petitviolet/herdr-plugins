#!/bin/sh
# action entrypoint (TTY なし)。確認オーバーレイを開き、閉じる対象の tab id を渡す。
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"
target="${HERDR_TAB_ID:-}"

exec "$herdr" plugin pane open \
  --plugin confirm-close \
  --entrypoint confirm \
  --placement overlay \
  --focus \
  --env "HERDR_TARGET_KIND=tab" \
  --env "HERDR_TARGET_ID=$target"
