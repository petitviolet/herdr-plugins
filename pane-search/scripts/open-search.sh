#!/bin/sh
# action entrypoint (TTY なし)。検索オーバーレイを開き、検索対象の pane id を渡す。
set -eu

herdr="${HERDR_BIN_PATH:-herdr}"

exec "$herdr" plugin pane open \
  --plugin pane-search \
  --entrypoint picker \
  --placement overlay \
  --focus \
  --env "HERDR_SOURCE_PANE=${HERDR_PANE_ID:-}"
