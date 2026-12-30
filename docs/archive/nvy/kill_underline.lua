-- 2025/12/02 15:56 first stable-check ended
-- ==========================================================================
-- part 0. 最初に実行したいコマンド(キーマッピング関連の準備設定)
-- part 1. mini.deps のインストール (ブートストラップ)
-- part 2. mini.deps のセットアップ
-- part 3. プラグインの追加 (修正箇所)
-- part 4. プラグインの設定(と基本設定)
-- ==========================================================================

-- 念のため、プラグインがダウンロードされるのを待ってから実行するように設定
-- (now() を使うと、ダウンロード済みであれば即座に実行してくれます)


-- ==== #### 優先読み込み #### ====
now(function() end)

-- globalにアンダーラインを消し飛ばすコマンドを定義
-- 多少負荷がかかるかもしれないが、致し方ない
-- もしかしたら、これが他プラグインの同名関数と干渉するかもしれないので注意
-- グローバル関数: 下線抹殺 & Nvy最適化
function kill_underline()
	-- 1. 安全に CursorLine の背景色を取得
	local cursorline = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
	-- 背景色が取得できなかった場合のフォールバック色（例: Normalの背景、あるいは無指定）
	local bg_color = cursorline.bg or vim.api.nvim_get_hl(0, { name = "Normal" }).bg

	-- 2. 設定を適用する対象グループの定義
	local target_groups = {
		"Underlined",
		"MatchParen",
		"@markup.underline",
		"MiniCursorwordCurrent",
		"MiniCursorword",
		-- 念の為、診断系の下線もここに入れておくと安心です
		-- "DiagnosticUnderlineError", 
	}

	-- 3. ループで適用
	for _, name in ipairs(target_groups) do
		-- 既存の設定を取得
		local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
		
		-- 下線属性を強制剥奪する処理
		-- どうしてもうまく行かないときの奥の手
		-- でも、gui=true だけを実行したほうが体感上手くいきやすい
		hl.underline = false
		hl.undercurl = false
		hl.sp = "NONE" -- Nvy対策の核心

		-- 代わりの装飾 (MiniCursorwordCurrent以外は背景色追従など)
		if name == "MiniCursorwordCurrent" then
			hl.bold = true
			-- minicursorword 系はこの方が上手く行った
			-- hl = { bg = bg_color, bold = true }
		else
			hl.bold = true
			if bg_color then
				hl.bg = bg_color
			end
		end

		-- 強制適用
		vim.api.nvim_set_hl(0, name, hl)
	end
end
-- 
-- ==== カラースキーム関連設定の遅延読み込み
later(function()
	-- global定義にしたのは、カラースキームの変化ごとに対応するため
	-- カラースキームはThemeryのみで変えるので、create_autocmdは不要と判断(重い処理を入れたくない!)
	-- 自作カラースキームだと、何故かMiniCursorwordからあらかじめunderlineを剥奪しないと上手く行かないので、
	-- 消してからにしてね
	local colorthemes = {
		-- 長くなりそうなので、変数であらかじめ定義
		{
		-- \nvim\colors\chalkboard.lua(自作カラースキームの例)
			name = "prototype",
			colorscheme = "chalkboard",
			after = [[
				vim.api.nvim_set_hl(0, "MiniCursorword", { underline = false })
				kill_underline()
			]],
		},
		{
		-- (インストールしたカラースキームの例)
			name = "rose-pine",
			colorscheme = "rose-pine-main",
			after = [[ kill_underline() ]],
		},
		-- defaultは文字通り"デフォルト"としてこのまま
		"default",
	}
	-- Themery の設定 ( <Leader>t でテーマ切り替えメニューを開く)
	-- mini.cursorword -> themery の順だといいかも
	require('mini.cursorword').setup()
	require('themery').setup({
		themes = colorthemes,
		livePreview = true, -- 選択中にリアルタイムで色を変えて見せる
	})
	-- 仕上げにカラースキーム確定直後に下線消去
	vim.api.nvim_set_hl(0, "MiniCursorword", { underline = false })
	kill_underline()
end)

-- ==== #### 遅延読み込み #### ====
later(function() end)
-- ==== vimdoc-ja
later(function()
	-- 基本は日本語ヘルプを優先
	vim.opt.helplang:prepend('ja')
end)

-- ==========================================================================
-- part 5. NEOVIMの設定
-- ==========================================================================
-- 設定ファイルの保護下実行関数
local loadModule = function(module)
  local ok, _ = pcall(require, module)
  if not ok then
    print('unloadable module: '..module)
  end
end

-- Neovim本体の基本設定ファイルの読み込み
loadModule('options')
loadModule('keymaps')

-- Nvyが起動している場合のみ実行されるブロック
if vim.g.nvy then
	loadModule('nvy_config')
end

