" pane-search copy-mode: ANSI 色を保ったまま scrollback を検索し、選択してコピーする。
" 操作:
"   起動直後に検索入力(/)。単語を打って Enter で最初のヒットへ。
"   Enter       … 次のヒットへジャンプ
"   Shift+Enter … 前のヒットへ戻る (端末が Shift+Enter を送れない場合は Tab でも可)
"   Space       … その位置からコピー選択を開始 (visual)
"   Enter (選択中) … 選択範囲をクリップボードへコピーして終了
"   Esc   (選択中) … コピー選択をキャンセル
"   n / N       … 次 / 前のヒット (vim 標準も使える)
"   Esc / q     … コピーモードを終了 (検索入力中でも通常モードでも即閉じる)

function! s:Maps() abort
  " ヒット移動
  nnoremap <buffer><silent> <CR>   n
  nnoremap <buffer><silent> <S-CR> N
  nnoremap <buffer><silent> <Tab>  N
  " コピー選択の開始 / 確定 / キャンセル
  nnoremap <buffer><silent> <Space> v
  " 選択中の Enter でヤンク(→ clipboard=unnamedplus でシステムクリップボードへ)して終了
  xnoremap <buffer><silent> <CR> y<Cmd>qa!<CR>
  " 選択中の Esc は既定でビジュアル解除(=キャンセル)なので追加マップ不要
  " 終了(通常モードで留まらず、Esc / q でそのまま閉じる)
  nnoremap <buffer><silent> <Esc> <Cmd>qa!<CR>
  nnoremap <buffer><silent> q     <Cmd>qa!<CR>
endfunction

function! s:Enter() abort
  " terminal ジョブ(cat)終了後に呼ばれる。コピー(通常)モードでキーを整え、
  " 最下段(最新)へ移動してから検索プロンプトを開く。
  call s:Maps()
  call feedkeys("G", 'n')
  call feedkeys("/", 'n')
endfunction

" --- 構文チェック用ガード: 対象ファイル未指定なら関数定義だけで終了 ---
if empty($HERDR_SEARCH_FILE)
  finish
endif

set nocompatible
set laststatus=0 noshowmode noruler noshowcmd
set incsearch hlsearch ignorecase smartcase
set clipboard=unnamedplus
set scrolloff=3
" Esc をすばやく認識する(エスケープシーケンス待ちで固まらないように)。
set ttimeout ttimeoutlen=20
" 検索入力(/ や ? のプロンプト)で Esc を押したら、通常モードに留まらずそのまま閉じる。
cnoremap <Esc> <C-c><Cmd>qa!<CR>

" ANSI 色を描画するため terminal バッファで cat して表示する。
autocmd TermClose * ++once call timer_start(10, {-> s:Enter()})
execute 'terminal cat -- ' . fnameescape($HERDR_SEARCH_FILE)
