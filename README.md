# herdr-plugins

[herdr](https://herdr.dev)（ターミナルワークスペースマネージャ）向けのプラグイン集です。

プラグインごとにサブディレクトリを切り、各ディレクトリ直下に `herdr-plugin.toml` マニフェストを置きます。

## プラグイン一覧

| プラグイン | 説明 |
|------|------|
| [`confirm-close`](./confirm-close) | pane / tab を閉じる前に `y/n` 確認を挟む（tmux の `confirm-before` 相当） |
| [`equalize-panes`](./equalize-panes) | 現在の tab の pane サイズを均等化（tmux の `select-layout even-vertical` / `even-horizontal` 相当）。要 `python3` |
| [`swap-pane`](./swap-pane) | focus 中の pane を上下左右の隣と入れ替え（tmux の `swap-pane` 相当） |
| [`focus-unzoom`](./focus-unzoom) | pane 移動時にズーム(prefix+z)を解除してから移動（tmux の zoom 中移動で自動解除される挙動に合わせる） |
| [`focus-cycle`](./focus-cycle) | 上下の pane 移動を端でラップ（最上段で up → 最下段、最下段で down → 最上段）。ズーム解除も内包 |
| [`pane-search`](./pane-search) | pane の直近 scrollback を tmux copy-mode 風の一体型 UI で検索/コピー（検索入力→Enter/Shift+Enter 移動→Space 選択→Enter コピー、色も保持）。`prefix+e` より軽量。要 `nvim`（代替 `HERDR_SEARCH_VIEWER=less`） |
| [`tab-number`](./tab-number) | tab ラベルに位置番号を前置（tmux の window index 風）。`tab.created`/`tab.closed` イベントで自動更新。要 `python3` |

## 動作要件

- herdr `>= 0.7.0`
- Linux または macOS

## インストール

各プラグインはサブディレクトリ単位で、このリポジトリから直接インストールできます。

```sh
herdr plugin install petitviolet/herdr-plugins/confirm-close
```

ローカルで開発・利用する場合は、clone して link します。

```sh
git clone https://github.com/petitviolet/herdr-plugins.git
herdr plugin link ./herdr-plugins/confirm-close
```

登録の確認:

```sh
herdr plugin list
herdr plugin action list
```

削除:

```sh
herdr plugin uninstall confirm-close   # install した場合
herdr plugin unlink confirm-close      # link した場合
```

## 使い方

### confirm-close

`~/.config/herdr/config.toml` で組込みの close バインドを無効化し、プラグインの action にバインドします。

```toml
[keys]
close_pane = ""   # 組込みを無効化
close_tab = ""    # 組込みを無効化

[[keys.command]]
key = "prefix+x"
command = "confirm-close.confirm-close-pane"
type = "plugin_action"
description = "Close pane (with confirmation)"

[[keys.command]]
key = "prefix+k"
command = "confirm-close.confirm-close-tab"
type = "plugin_action"
description = "Close tab (with confirmation)"
```

設定を反映:

```sh
herdr server reload-config
```

バインドしたキーを押すと `Close this pane? (y/n):` / `Close this tab? (y/n):` のオーバーレイが表示されます。`y` で確定、それ以外のキーまたは `Esc` でキャンセルします。

### equalize-panes

`python3` が必要です。キーにアクションをバインドします。

```toml
[[keys.command]]
key = "prefix+h"
command = "equalize-panes.equalize-heights"
type = "plugin_action"
description = "Equalize pane heights"

[[keys.command]]
key = "prefix+v"
command = "equalize-panes.equalize-widths"
type = "plugin_action"
description = "Equalize pane widths"
```

分割ツリーの各 split の比率を、配下の葉 pane 数に比例させて均等化します。単一列/単一行や素直なネストでは各 pane がほぼ等サイズになります（グリッド状の複雑な配置はベストエフォート）。

### swap-pane

方向ごとにアクションをバインドします（pane 移動が `prefix+ctrl+h/j/k/l` なら、入れ替えは `prefix+shift+h/j/k/l` が対になって覚えやすい）。

```toml
[[keys.command]]
key = "prefix+shift+h"
command = "swap-pane.swap-left"
type = "plugin_action"

[[keys.command]]
key = "prefix+shift+j"
command = "swap-pane.swap-down"
type = "plugin_action"

[[keys.command]]
key = "prefix+shift+k"
command = "swap-pane.swap-up"
type = "plugin_action"

[[keys.command]]
key = "prefix+shift+l"
command = "swap-pane.swap-right"
type = "plugin_action"
```

focus 中の pane を、指定方向の隣の pane と入れ替えます。隣が無い方向では何もしません。

### focus-unzoom

組込みの `focus_pane_*` を無効化し、同じキーをこのプラグインに割り当てます。

```toml
[keys]
focus_pane_left = ""
focus_pane_down = ""
focus_pane_up = ""
focus_pane_right = ""

[[keys.command]]
key = "prefix+ctrl+h"
command = "focus-unzoom.focus-left"
type = "plugin_action"

# down/up/right も同様に focus-unzoom.focus-down/up/right を割当
```

`herdr pane zoom --off`（ズーム中でなければ no-op）でズームを解除してから `herdr pane focus` で移動します。

### focus-cycle

上下移動だけを「端でラップ」させたいとき用。`focus-unzoom` の up/down の代わりに
このプラグインへ割り当てます（left/right は `focus-unzoom` のままで両立します）。

```toml
[keys]
focus_pane_up = ""
focus_pane_down = ""

[[keys.command]]
key = "prefix+ctrl+k"
command = "focus-cycle.up"
type = "plugin_action"

[[keys.command]]
key = "prefix+j"
command = "focus-cycle.down"
type = "plugin_action"
```

`herdr pane edges` で現在の pane が上端/下端に接しているかを判定し、端にいる場合は
反対方向へ端まで `herdr pane focus` を繰り返してラップします。端でなければ通常移動です。
移動前のズーム解除は `focus-unzoom` と同じく行います。

### pane-search

`nvim`（既定）が必要です。`prefix+e`（**全** scrollback をエディタで開く）は長い session だと
重いので、その軽量な代替。`herdr pane read --source recent`（サーバ側で約1000行に制限）で
**直近のスクロールバックだけ**を読み、**tmux copy-mode 風の一体型 UI** で検索してそのまま
コピーします。fzf の行フィルタと違い、**マッチ前後の行も、端末の色も消えません**。

```toml
[[keys.command]]
key = "prefix+/"
command = "pane-search.search"
type = "plugin_action"
```

- `prefix+/` で copy モードが開き、**すぐ検索入力**（`/`）になる。単語 + `Enter` で最初のヒットへ。
- `Enter` = 次のヒット / `Shift+Enter`（または `Tab`）= 前のヒット。`n`/`N` も可。
- `Space` = その位置からコピー選択開始 → `Enter` = クリップボードへコピーして終了 / `Esc` = 選択取消。
- `q` = コピーモード終了。色は terminal バッファで ANSI 描画。
- 代替ビューア（`HERDR_SEARCH_VIEWER`）:
  - `less` — 色付きページャ（`/` incsearch・`n`/`N`・`?`。コピーは不可）。
  - `nvim` / `vim` — 通常バッファ（色なし・`-u NONE` 高速・選択 `y` でコピー）。
- 環境変数:
  - `HERDR_SEARCH_VIEWER` — `copymode`（既定）/ `less` / `nvim` / 任意コマンド。
  - `HERDR_SEARCH_LINES` — 読み込む行数（既定 2000。サーバ側上限内に丸められる）。
  - `HERDR_SEARCH_FORMAT` — 読み込み形式（既定 `ansi`。色不要なら `text`）。

### tab-number

`python3` が必要です。link するだけで `tab.created` / `tab.closed` イベントを購読し、tab
作成/削除のたびに自動で番号を振り直します（キーバインド不要）。

- 名前付き tab → `3: calendar-image`
- 無名 tab(自動生成の数字) → 位置番号のみ `1`, `2`

既存の `N: ` prefix は除去して付け直すので二重化しません。並べ替え(ドラッグ)は
イベントが無く自動更新されないため、手動更新アクション `tab-number.renumber` を
キーにバインドしておくとよいです。

```toml
[[keys.command]]
key = "prefix+i"
command = "tab-number.renumber"
type = "plugin_action"
```

link 直後は既存 tab が未採番なので、一度各 workspace で発火させる(tab を1つ作る等)か、
`HERDR_WORKSPACE_ID=<id> python3 tab-number/scripts/renumber.py` を手動実行する。

## プラグインの追加

1. `herdr-plugin.toml` マニフェストを持つサブディレクトリを作成する。
2. エントリポイントのスクリプトを `scripts/` に置き、実行権限を付与する。
3. `herdr plugin link ./<plugin-dir>` でローカル動作確認する。

マニフェストのスキーマは [herdr のプラグインドキュメント](https://herdr.dev/docs/) を参照してください。

## License

MIT License. 詳細は [LICENSE](./LICENSE) を参照してください。
