-- ==========================================
-- カラースキーム確認用テストファイル (test_color.lua)
-- ==========================================

-- 1. 基本的な構文（コメント、変数、数値、文字列、真偽値）
local config = {
  enabled = true,
  max_count = 100,
  message = "Hello, Neovim!\nEscape sequence test",
  pattern = [[\d+\.\d+]],
}

-- 2. 関数定義・制御構文・演算子
---@param name string ユーザー名
---@return string
local function greet_user(name)
  if name == nil or name == "" then
    return "Guest"
  end

  for i = 1, 3 do
    print(string.format("[%d] Welcome, %s!", i, name))
  end

  return "Done"
end

-- 3. 組み込み関数やテーブル操作
local items = { "apple", "banana", "cherry" }
table.insert(items, "date")
greet_user("Developer")

-- 4. TODOコメント（プラグイン導入時の確認用）
-- TODO: 後でリファクタリングする
-- FIXME: バグ修正が必要
-- NOTE: 重要なメモ

-- 5. 意図的なエラー・警告（LSP診断の表示確認用）
local unused_variable = 123             -- 警告 (Warning) の表示確認
undefined_function_call()               -- エラー (Error) の表示確認
