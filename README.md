# herdr-plugins

petitviolet 専用の [herdr](https://herdr.dev) プラグイン集。プラグインごとにサブディレクトリを切り、各ディレクトリ直下に `herdr-plugin.toml` を置く。

## プラグイン一覧

| ディレクトリ | 説明 |
|------|------|
| [`confirm-close`](./confirm-close) | pane / tab を閉じる前に y/n 確認を挟む (tmux の `confirm-before` 相当) |

## ローカル開発 / インストール

このリポジトリはローカルで `herdr plugin link` して使う。ネットワーク install は不要。

```sh
# プラグイン(サブディレクトリ)ごとに link する
herdr plugin link ~/.ghq/github.com/petitviolet/herdr-plugins/confirm-close

# 確認
herdr plugin list
herdr plugin action list
```

link を外す場合:

```sh
herdr plugin unlink confirm-close
```

## confirm-close の使い方

`~/.config/herdr/config.toml` で組込みの close を無効化し、プラグイン action にバインドする。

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

反映: `herdr server reload-config`。

キーを押すと `Close this pane? (y/n):` / `Close this tab? (y/n):` のオーバーレイが表示され、`y` で確定、それ以外/Esc でキャンセルする。

## License

MIT License. See [LICENSE](./LICENSE).
