-- 2025/12/02 15:56 first stable-check ended
-- ==========================================================================
-- part 0. 最初に実行したいコマンド(キーマッピング関連の準備設定)
-- ==========================================================================
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- optionally enable 24-bit colour
vim.opt.termguicolors = true

-- ==========================================================================
-- part 1. mini.deps のインストール (ブートストラップ)
-- ==========================================================================
-- Clone 'mini.nvim' manually in a way that it gets managed by 'mini.deps'
local path_package = vim.fn.stdpath('data') .. '/site/'
local mini_path = path_package .. 'pack/deps/start/mini.nvim'
if not vim.uv.fs_stat(mini_path) then
	vim.cmd('echo "Installing `mini.nvim`" | redraw')
	local clone_cmd = {
		'git', 'clone', '--filter=blob:none',
		'https://github.com/echasnovski/mini.nvim', mini_path
	}
	vim.fn.system(clone_cmd)
	vim.cmd('packadd mini.nvim | helptags ALL')
	vim.cmd('echo "Installed `mini.nvim`" | redraw')
end

-- ==========================================================================
-- part 2. mini.deps のセットアップ
-- ==========================================================================
-- Set up 'mini.deps' (customize to your liking)
-- require('mini.deps').setup({ path = { package = path_package } })

local MiniDeps = require('mini.deps')
MiniDeps.setup({ path = { package = path_package } })

-- 一応他の追加方法も簡略化
local add, now, later = MiniDeps.add, MiniDeps.now, MiniDeps.later

-- ==========================================================================
-- part 3. プラグインの追加 (修正箇所)
-- ==========================================================================
-- !! プラグインの追加そのものは遅延しないこと !!

-- ==== mini.nvimのコアプラグイン
-- mini.deps 自身を管理下に置く
add('echasnovski/mini.deps')
-- mini.nvim (色々なminiモジュールを全部インストール?するプラグイン。require().setup()で任意呼び出そう)
-- ## もしかするとこれも mini.deps 配下にあるかも(つまり不要かもしれない) ##
-- ↳ 要るよ by Gemini (ありがとう Gemini)
add('echasnovski/mini.nvim')

-- ==== カラースキームのプラグイン群
-- サブ
add('folke/tokyonight.nvim')		-- 既存
add('rebelot/kanagawa.nvim')		-- 新規: 和風で目に優しい
add('sainnhe/everforest')		-- 新規: 森のようなアースカラー
add({ source = "catppuccin/nvim", name = "catppuccin" })	-- すごい盛況してるらしいカラースキーム開発のnvim支部(うおおマキモカ!)
add({ source = "rose-pine/neovim", name = "rose-pine" })	-- エモいカラースキーム。(なんか優しいvaporwave感する...しない...?)
-- 3. カラースキーム切り替えツール
add("zaldih/themery.nvim")

-- ステータスバーの拡張をするプラグイン
add({
	source = 'nvim-lualine/lualine.nvim',
	-- Supply dependencies near target plugin
	depends = { 'nvim-tree/nvim-web-devicons' },
})

-- ==== その他のプラグイン
-- 日本語ヘルプ
add("https://github.com/vim-jp/vimdoc-ja")

-- ==========================================================================
-- part 4. プラグインの設定(と基本設定)
-- ==========================================================================

-- 念のため、プラグインがダウンロードされるのを待ってから実行するように設定
-- (now() を使うと、ダウンロード済みであれば即座に実行してくれます)


-- ==== #### 優先読み込み #### ====
now(function()
	-- nerd font 依存のアイコン
	require('mini.icons').setup()
	vim.cmd('colorscheme rose-pine-main')

	-- mini.nvim の機能セットアップ
	require('mini.starter').setup()
	require('mini.basics').setup()

	-- lualine と mini.files も最初に読み込んどこう
	require('lualine').setup()
	-- mini.files の設定
	require('mini.files').setup({
		windows = {
			preview = true, -- ファイルの中身をプレビュー表示
			width_focus = 30,
			width_preview = 30,
		},
	})
	vim.api.nvim_create_user_command(
		'Files',
		function()
			MiniFiles.open()
		end,
		{ desc  = "エクスプローラを開く" }
	)
end)

-- 
-- ==== カラースキーム関連設定の遅延読み込み
later(function()
	local colorthemes = {
		-- 長くなりそうなので、変数であらかじめ定義
		{
		-- \nvim\colors\chalkboard.lua(自作カラースキーム)
			name = "prototype",
			colorscheme = "chalkboard",
		},
		{
		-- \nvim\colors\chalkboard-classic.lua(自作カラースキーム)
			name = "classic-class",
			colorscheme = "chalkboard-classic",
		},
		{
		-- \nvim\colors\chalkboard-modern.lua(自作カラースキーム)
			name = "modern-slate",
			colorscheme = "chalkboard-modern",
		},
		{
		-- \nvim\colors\chalkboard-matte.lua(自作カラースキーム)
			name = "dusty-matte",
			colorscheme = "chalkboard-matte",
		},
		{
			name = "rose-pine",
			colorscheme = "rose-pine-main",
		},
		{
			name = "moon",
			colorscheme = "rose-pine-moon",
		},
		{
			name = "macchi",
			colorscheme = "catppuccin-macchiato",
		},
		{
			name = "mocha",
			colorscheme = "catppuccin-mocha",
		},
		{
			name = "forest",
			colorscheme = "everforest",
		},
		{
			name = "night",
			colorscheme = "tokyonight",
		},
		{
			name = "wave",
			colorscheme = "kanagawa-wave",
		},
		{
			name = "dragon",
			colorscheme = "kanagawa-dragon",
		},
		"default",
	}
	-- Themery の設定 ( <Leader>t でテーマ切り替えメニューを開く)
	-- mini.cursorword -> themery の順だといいかも
	require('mini.cursorword').setup()
	require('themery').setup({
		themes = colorthemes,
		livePreview = true, -- 選択中にリアルタイムで色を変えて見せる
	})
end)

-- 便利形プラグイン集
later(function()
	require('mini.indentscope').setup()
	require('mini.pairs').setup()
	require('mini.surround').setup()
	require('mini.align').setup()
end)

-- mini.pick(ファジー検索系のプラグイン)
later(function()
	require('mini.pick').setup()
end)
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

