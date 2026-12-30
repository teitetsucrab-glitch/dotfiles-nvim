# Nvy 対策・下線無効化アプローチのアーカイブ

WSL2（Windows Terminal 等）への移行時に、通常の `init.lua` から分離・退避した設定群です。
旧 Windows/Nvy 環境の完全な状態は `main` の移行前タグにも残っています（確認コマンド: `git show windows-edit-stop:init.lua`）。

## ファイル構成
- `nvy_config.lua`: Nvy 起動時専用の設定（元の配置先: `lua/nvy_config.lua`）
- `kill_underline.lua`: 下線・波線を無効化し、太字＋背景色に置換する関数、`init.lua`から切り出したコード

## 当時の課題と要点
- NvyでNeovimを動作させると、なぜか下線が純赤色の状態になってしまった
  - 色の設定を赤以外にしても例外なく同じ赤色になった
  - TUIでは同様の`init.lua`で問題なく下線描画が行われていた
  - 気にしなければいいことだが、不気味だったので下線描画を別の描画で上書きすることにした
- Nvy 上で下線・波線の表示を消すには、`underline = false` / `undercurl = false` だけでなく `sp = "NONE"` の指定が効いた
- 自作カラースキーム（`chalkboard*` 系）では、`kill_underline()` の前に `vim.api.nvim_set_hl(0, "MiniCursorword", { underline = false })` を実行する必要があった
- `everforest` / `tokyonight` / `default` は下線を持たない前提で適用をスキップしていた
- `kill_underline.lua`でのコードは、`themery`を使うことを前提としたコードである
- また、現バージョン(v0.13.0,2026/12/30)時点ではなぜかカラースキームを任意の方法で変更すると下線が戻ってきてしまう様子を確認しているため、流用するときは注意

## 別クライアントで再利用・復元するときの手順
1. `nvy_config.lua` を使う場合は `lua/` に戻し、`init.lua` に `if vim.g.nvy then loadModule('nvy_config') end` を追加する
2. 下線だけを消したい場合は `kill_underline.lua` の中身を `init.lua`（または別モジュール）へ戻し、テーマ切替時（Themery の `after` など）に呼ぶ

```lua
   after = [[
     vim.api.nvim_set_hl(0, "MiniCursorword", { underline = false })
     kill_underline()
   ]],

```

