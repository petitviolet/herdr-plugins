#!/bin/sh
# 実 pane(TTY あり)で動く。元 pane の scrollback(直近ぶんに制限)を開き、
# tmux copy-mode 同等の「色を保ったまま・検索してそのまま選択コピー」を提供する。
#
# 既定(copymode): nvim で copymode.vim を読み込み、起動直後に検索入力。
#   Enter/Shift+Enter でヒット移動、Space で選択開始、Enter でコピー確定、Esc で取消、q で終了。
#   色は terminal バッファで ANSI 描画。
# 代替: HERDR_SEARCH_VIEWER=less (色付きページャ) / nvim (通常バッファ) / 任意コマンド。
#
# prefix+e(全 scrollback をエディタで開く)が重いのに対し、--source recent
# (herdr サーバ側で約1000行に制限)だけ読むため長い session でも軽い。
set -u

herdr="${HERDR_BIN_PATH:-herdr}"
src="${HERDR_SOURCE_PANE:-}"
lines="${HERDR_SEARCH_LINES:-2000}"
viewer="${HERDR_SEARCH_VIEWER:-copymode}"
dir=$(dirname "$0")

if [ -z "$src" ]; then
  printf 'pane-search: 検索対象の pane が不明です。\n' >&2
  sleep 1
  exit 1
fi

# copymode / less は ANSI 色を描画するので色付き(ansi)。plain nvim は raw escape になるため text。
case "$viewer" in
  nvim | vim) fmt=text ;;
  *) fmt="${HERDR_SEARCH_FORMAT:-ansi}" ;;
esac

tmp=$(mktemp "${TMPDIR:-/tmp}/herdr-search.XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT INT TERM

"$herdr" pane read "$src" --source recent --lines "$lines" --format "$fmt" >"$tmp" 2>/dev/null
if [ ! -s "$tmp" ]; then
  printf 'pane-search: scrollback が空です。\n'
  sleep 1
  exit 0
fi

case "$viewer" in
  copymode)
    if ! command -v nvim >/dev/null 2>&1; then
      printf 'pane-search: copymode には nvim が必要です (HERDR_SEARCH_VIEWER=less で回避可)。\n' >&2
      sleep 1.5
      exit 1
    fi
    HERDR_SEARCH_FILE="$tmp" nvim -n -u "$dir/copymode.vim"
    ;;
  nvim | vim)
    # 通常バッファ版(色なし)。incsearch + 選択 y でコピー。
    "$viewer" -R -n -u NONE \
      -c 'set incsearch hlsearch ignorecase smartcase clipboard=unnamedplus' \
      -c 'nnoremap <buffer> q <Cmd>qa!<CR>' \
      -c 'normal! G' \
      "$tmp"
    ;;
  less)
    # -R: ANSI 色 / --incsearch: インクリメンタル / -i: smartcase / +G: 最新から
    less -R --incsearch -i +G "$tmp"
    ;;
  *)
    "$viewer" "$tmp"
    ;;
esac
