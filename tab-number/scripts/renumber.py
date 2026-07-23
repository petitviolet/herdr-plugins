#!/usr/bin/env python3
"""workspace 内の tab ラベルに位置番号を前置する(tmux の window index 風)。

  - 名前付き tab : "3: calendar-image"
  - 無名 tab(数字だけ) : "1" (位置番号のみ)

tab.created / tab.closed イベントで自動実行される(events)。手動アクションでも実行可。
既存の "N: " prefix は除去して付け直すので、何度走っても二重化しない。
変化が無い tab は rename しない(無駄な再描画/イベントを避ける)。
"""
import json
import os
import re
import subprocess
import sys

HERDR = os.environ.get("HERDR_BIN_PATH", "herdr")
PREFIX_RE = re.compile(r"^\d+:\s*")


def run(args):
    return subprocess.run(args, capture_output=True, text=True, timeout=5)


def workspace_id():
    # イベント env 優先。無ければ JSON から、それも無ければ現在のフォーカス。
    ws = os.environ.get("HERDR_WORKSPACE_ID", "")
    if ws:
        return ws
    raw = os.environ.get("HERDR_PLUGIN_EVENT_JSON", "")
    if raw:
        try:
            d = json.loads(raw)
            return (d.get("data") or {}).get("workspace_id") or ""
        except Exception:
            pass
    return ""


def list_tabs(ws):
    args = [HERDR, "tab", "list"]
    if ws:
        args += ["--workspace", ws]
    out = run(args).stdout
    try:
        return json.loads(out)["result"]["tabs"]
    except Exception:
        return []


def main():
    ws = workspace_id()
    tabs = list_tabs(ws)
    for i, t in enumerate(tabs, start=1):
        label = t.get("label", "") or ""
        base = PREFIX_RE.sub("", label)
        if base.isdigit():
            # 無名(自動生成の数字) -> 位置番号のみ
            new = str(i)
        else:
            new = f"{i}: {base}"
        if new != label:
            run([HERDR, "tab", "rename", t["tab_id"], new])


if __name__ == "__main__":
    main()
