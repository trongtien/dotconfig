-- require("kelvin")
--
--[[

=====================================================================
==================== READ THIS BEFORE CONTINUING ====================
=====================================================================
========                                    .-----.          ========
========         .----------------------.   | === |          ========
========         |.-""""""""""""""""""-.|   |-----|          ========
========         ||                    ||   | === |          ========
========         ||   KICKSTART.NVIM   ||   |-----|          ========
========         ||                    ||   | === |          ========
========         ||                    ||   |-----|          ========
========         ||:Tutor              ||   |:::::|          ========
========         |'-..................-'|   |____o|          ========
========         `"")----------------(""`   ___________      ========
========        /::::::::::|  |::::::::::\  \ no mouse \     ========
========       /:::========|  |==hjkl==:::\  \ required \    ========
========      '""""""""""""'  '""""""""""""'  '""""""""""'   ========
========                                                     ========
=====================================================================
=====================================================================

What is Kickstart?

  Kickstart.nvim is *not* a distribution.

  Kickstart.nvim is a starting point for your own configuration.
    The goal is that you can read every line of code, top-to-bottom, understand
    what your configuration is doing, and modify it to suit your needs.

    Once you've done that, you can start exploring, configuring and tinkering to
    make Neovim your own! That might mean leaving Kickstart just the way it is for a while
    or immediately breaking it into modular pieces. It's up to you!

    If you don't know anything about Lua, I recommend taking some time to read through
    a guide. One possible example which will only take 10-15 minutes:
      - https://learnxinyminutes.com/docs/lua/

    After understanding a bit more about Lua, you can use `:help lua-guide` as a
    reference for how Neovim integrates Lua.
    - :help lua-guide
    - (or HTML version): https://neovim.io/doc/user/lua-guide.html

Kickstart Guide:

  TODO: The very first thing you should do is to run the command `:Tutor` in Neovim.

    If you don't know what this means, type the following:
      - <escape key>
      - :
      - Tutor
      - <enter key>

    (If you already know the Neovim basics, you can skip this step.)

  Once you've completed that, you can continue working through **AND READING** the rest
  of the kickstart init.lua.

  Next, run AND READ `:help`.
    This will open up a help window with some basic information
    about reading, navigating and searching the builtin help documentation.

    This should be the first place you go to look when you're stuck or confused
    with something. It's one of my favorite Neovim features.

    MOST IMPORTANTLY, we provide a keymap "<space>sh" to [s]earch the [h]elp documentation,
    which is very useful when you're not exactly sure of what you're looking for.

  I have left several `:help X` comments throughout the init.lua
    These are hints about where to find more information about the relevant settings,
    plugins or Neovim features used in Kickstart.

   NOTE: Look for lines like this

    Throughout the file. These are for you, the reader, to help you understand what is happening.
    Feel free to delete them once you know what you're doing, but they should serve as a guide
    for when you are first encountering a few different constructs in your Neovim config.

If you experience any errors while trying to install kickstart, run `:checkhealth` for more info.

I hope you enjoy your Neovim journey,
- TJ

P.S. You can delete this when you're done too. It's your config now! :)
--]]

-- ============================================================
-- SECTION 1: FOUNDATION
-- Core Neovim settings, leaders, options, basic keymaps, basic autocmds
-- ============================================================
do
	-- Enable faster startup by caching compiled Lua modules
	vim.loader.enable()
	vim.g.mapleader = " "
	vim.g.maplocalleader = " "
	vim.g.have_nerd_font = true
	vim.o.number = true
	vim.o.mouse = "a"
	vim.o.showmode = false
	vim.schedule(function()
		vim.o.clipboard = "unnamedplus"
	end)
	vim.o.breakindent = true
	vim.o.undofile = true
	vim.o.ignorecase = true
	vim.o.smartcase = true
	vim.o.signcolumn = "yes"
	vim.o.updatetime = 250
	vim.o.timeoutlen = 300
	vim.o.splitright = true
	vim.o.splitbelow = true
	vim.o.list = true
	vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
	vim.o.inccommand = "split"
	vim.o.cursorline = true
	vim.o.scrolloff = 10
	vim.o.confirm = true
	vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>")

	-- Diagnostic Config & Keymaps
	--  See `:help vim.diagnostic.Opts`
	vim.diagnostic.config({
		update_in_insert = false,
		severity_sort = true,
		float = { border = "rounded", source = "if_many" },
		underline = { severity = { min = vim.diagnostic.severity.WARN } },

		-- Can switch between these as you prefer
		virtual_text = true, -- Text shows up at the end of the line
		virtual_lines = false, -- Text shows up underneath the line, with virtual lines

		-- Auto open the float, so you can easily read the errors when jumping with `[d` and `]d`
		jump = {
			on_jump = function(_, bufnr)
				vim.diagnostic.open_float({
					bufnr = bufnr,
					scope = "cursor",
					focus = false,
				})
			end,
		},
	})

	vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Open diagnostic [Q]uickfix list" })

	-- Exit terminal mode in the builtin terminal with a shortcut that is a bit easier
	-- for people to discover. Otherwise, you normally need to press <C-\><C-n>, which
	-- is not what someone will guess without a bit more experience.
	--
	-- NOTE: This won't work in all terminal emulators/tmux/etc. Try your own mapping
	-- or just use <C-\><C-n> to exit terminal mode
	vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })

	-- TIP: Disable arrow keys in normal mode
	-- vim.keymap.set('n', '<left>', '<cmd>echo "Use h to move!!"<CR>')
	-- vim.keymap.set('n', '<right>', '<cmd>echo "Use l to move!!"<CR>')
	-- vim.keymap.set('n', '<up>', '<cmd>echo "Use k to move!!"<CR>')
	-- vim.keymap.set('n', '<down>', '<cmd>echo "Use j to move!!"<CR>')

	-- Keybinds to make split navigation easier.
	--  Use CTRL+<hjkl> to switch between windows
	--
	--  See `:help wincmd` for a list of all window commands
	vim.keymap.set("n", "<C-h>", "<C-w><C-h>", { desc = "Move focus to the left window" })
	vim.keymap.set("n", "<C-l>", "<C-w><C-l>", { desc = "Move focus to the right window" })
	vim.keymap.set("n", "<C-j>", "<C-w><C-j>", { desc = "Move focus to the lower window" })
	vim.keymap.set("n", "<C-k>", "<C-w><C-k>", { desc = "Move focus to the upper window" })

	-- [[ Basic Autocommands ]]
	--  See `:help lua-guide-autocommands`

	-- Highlight when yanking (copying) text
	--  Try it with `yap` in normal mode
	--  See `:help vim.hl.on_yank()`
	vim.api.nvim_create_autocmd("TextYankPost", {
		desc = "Highlight when yanking (copying) text",
		group = vim.api.nvim_create_augroup("kickstart-highlight-yank", { clear = true }),
		callback = function()
			vim.hl.on_yank()
		end,
	})
end

-- Custom user options and keymaps
vim.keymap.set("n", "<leader>ww", "<cmd>:w<CR>", { desc = "Save file" })
vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>", { desc = "Toggle nvimtree" })
vim.keymap.set("n", "<leader>l", "<cmd>lua vim.pack.update()<CR>", { desc = "Update plugins" })
vim.keymap.set("n", "<leader>p", "<cmd>Telescope commands<CR>", { desc = "Command pallete" })
vim.keymap.set("n", "<C-W><C-V>[", ':exec "vert norm <C-V><C-W>["<CR>', { desc = "Vertical split tag" })
vim.keymap.set("v", "<leader>cn", ":CarbonNow<CR>", { silent = true })

vim.opt.foldlevel = 99
vim.opt.foldlevelstart = 99
vim.opt.foldenable = true

-- ============================================================
-- SECTION 2: PLUGIN MANAGER INTRO
-- vim.pack intro, build hooks
-- ============================================================
do
	local function run_build(name, cmd, cwd)
		local result = vim.system(cmd, { cwd = cwd }):wait()
		if result.code ~= 0 then
			local stderr = result.stderr or ""
			local stdout = result.stdout or ""
			local output = stderr ~= "" and stderr or stdout
			if output == "" then
				output = "No output from build command."
			end
			vim.notify(("Build failed for %s:\n%s"):format(name, output), vim.log.levels.ERROR)
		end
	end

	-- This autocommand runs after a plugin is installed or updated and
	--  runs the appropriate build command for that plugin if necessary.
	--
	-- See `:help vim.pack-events`
	vim.api.nvim_create_autocmd("PackChanged", {
		callback = function(ev)
			local name = ev.data.spec.name
			local kind = ev.data.kind
			if kind ~= "install" and kind ~= "update" then
				return
			end

			if name == "telescope-fzf-native.nvim" and vim.fn.executable("make") == 1 then
				run_build(name, { "make" }, ev.data.path)
				return
			end

			if name == "LuaSnip" then
				if vim.fn.has("win32") ~= 1 and vim.fn.executable("make") == 1 then
					run_build(name, { "make", "install_jsregexp" }, ev.data.path)
				end
				return
			end

			if name == "nvim-treesitter" then
				if not ev.data.active then
					vim.cmd.packadd("nvim-treesitter")
				end
				vim.cmd("TSUpdate")
				return
			end
		end,
	})
end

---Because most plugins are hosted on GitHub, you can use the helper
---function to have less repetition in the following sections.
---@param repo string
---@return string
local function gh(repo)
	return "https://github.com/" .. repo
end

-- ============================================================
-- SECTION 3: UI / CORE UX PLUGINS
-- guess-indent, gitsigns, which-key, colorscheme, todo-comments, mini modules
-- ============================================================
do
	-- [[ Installing and Configuring Plugins ]]
	--
	-- To install a plugin simply call `vim.pack.add` with its git url.
	-- This will download the default branch of the plugin, which will usually be `main` or `master`
	-- You can also have more advanced specs, which we will talk about later.
	--
	-- For most plugins its not enough to install them, you also need to call their `.setup()` to start them.
	--
	-- For example, lets say we want to install `guess-indent.nvim` - a plugin for
	-- automatically detecting and setting the indentation.
	--
	-- We first install it from https://github.com/NMAC427/guess-indent.nvim
	-- and then call its `setup()` function to start it with default settings.
	vim.pack.add({ gh("NMAC427/guess-indent.nvim") })
	require("guess-indent").setup({})
	if vim.g.have_nerd_font then
		vim.pack.add({ gh("nvim-tree/nvim-web-devicons") })
	end

	vim.pack.add({ gh("lewis6991/gitsigns.nvim") })
	require("gitsigns").setup({
		signs = {
			add = { text = "+" }, ---@diagnostic disable-line: missing-fields
			change = { text = "~" }, ---@diagnostic disable-line: missing-fields
			delete = { text = "_" }, ---@diagnostic disable-line: missing-fields
			topdelete = { text = "‾" }, ---@diagnostic disable-line: missing-fields
			changedelete = { text = "~" }, ---@diagnostic disable-line: missing-fields
		},
	})

	-- Useful plugin to show you pending keybinds.
	vim.pack.add({ gh("folke/which-key.nvim") })
	require("which-key").setup({
		-- Delay between pressing a key and opening which-key (milliseconds)
		delay = 0,
		icons = { mappings = vim.g.have_nerd_font },
		-- Document existing key chains
		spec = {
			{ "<leader>s", group = "[S]earch", mode = { "n", "v" } },
			{ "<leader>t", group = "[T]oggle" },
			{ "<leader>h", group = "Git [H]unk", mode = { "n", "v" } }, -- Enable gitsigns recommended keymaps first
			{ "gr", group = "LSP Actions", mode = { "n" } },
		},
	})

	-- [[ Oil ]]
	vim.pack.add({ gh("stevearc/oil.nvim") })
	require("oil").setup({
		default_file_explorer = true, -- thay netrw: `nvim .` mở oil
		delete_to_trash = true, -- xoá nhầm vẫn khôi phục được
		skip_confirm_for_simple_edits = true, -- chỉ thêm/đổi tên thì lưu luôn, không hỏi
		view_options = {
			show_hidden = true,
			is_always_hidden = function(name)
				return name == ".git" or name == ".."
			end,
		},
	})

	vim.keymap.set("n", "<leader>pv", "<cmd>Oil<CR>", { desc = "Oil: Open folder tree edit" })

	-- [[ Colorscheme ]]
	-- You can easily change to a different colorscheme.
	-- Change the name of the colorscheme plugin below, and then
	-- change the command under that to load whatever the name of that colorscheme is.
	--
	-- If you want to see what colorschemes are already installed, you can use `:Telescope colorscheme`.
	vim.pack.add({ gh("Mofiqul/dracula.nvim") })
	-- Load the colorscheme here.
	vim.cmd.colorscheme("dracula")
	vim.cmd.hi("Comment gui=none")

	-- Highlight todo, notes, etc in comments
	vim.pack.add({ gh("folke/todo-comments.nvim") })
	require("todo-comments").setup({ signs = false })

	-- Indent scope guides (cursor region only), with rainbow colouring synced to rainbow-delimiters
	vim.pack.add({ gh("lukas-reineke/indent-blankline.nvim") })
	vim.pack.add({ gh("HiPhish/rainbow-delimiters.nvim") })

	local rainbow_highlight = {
		"RainbowRed",
		"RainbowOrange",
		"RainbowYellow",
		"RainbowGreen",
		"RainbowCyan",
		"RainbowPurple",
		"RainbowPink",
	}

	local ibl_hooks = require("ibl.hooks")
	-- Re-register colours on every colorscheme change so they survive :colorscheme reloads
	ibl_hooks.register(ibl_hooks.type.HIGHLIGHT_SETUP, function()
		vim.api.nvim_set_hl(0, "RainbowRed", { fg = "#FF5555" })
		vim.api.nvim_set_hl(0, "RainbowOrange", { fg = "#FFB86C" })
		vim.api.nvim_set_hl(0, "RainbowYellow", { fg = "#F1FA8C" })
		vim.api.nvim_set_hl(0, "RainbowGreen", { fg = "#50FA7B" })
		vim.api.nvim_set_hl(0, "RainbowCyan", { fg = "#8BE9FD" })
		vim.api.nvim_set_hl(0, "RainbowPurple", { fg = "#BD93F9" })
		vim.api.nvim_set_hl(0, "RainbowPink", { fg = "#FF79C6" })
		vim.api.nvim_set_hl(0, "IblIndent", { nocombine = true, fg = "NONE", bg = "NONE" })
	end)

	-- rainbow-delimiters uses the same highlight table for brackets
	vim.g.rainbow_delimiters = { highlight = rainbow_highlight }

	require("ibl").setup({
		indent = { highlight = "IblIndent", char = "│" },
		scope = { highlight = rainbow_highlight },
	})

	ibl_hooks.register(ibl_hooks.type.SCOPE_HIGHLIGHT, ibl_hooks.builtin.scope_highlight_from_extmark)
	-- [[ mini.nvim ]]
	--  A collection of various small independent plugins/modules
	vim.pack.add({ gh("nvim-mini/mini.nvim") })

	-- Better Around/Inside textobjects
	--
	-- Examples:
	--  - va)  - [V]isually select [A]round [)]paren
	--  - yiiq - [Y]ank [I]nside [I]+1 [Q]uote
	--  - ci'  - [C]hange [I]nside [']quote
	require("mini.ai").setup({
		-- NOTE: Avoid conflicts with the built-in incremental selection mappings on Neovim>=0.12 (see `:help treesitter-incremental-selection`)
		mappings = {
			around_next = "aa",
			inside_next = "ii",
		},
		n_lines = 500,
	})

	-- Add/delete/replace surroundings (brackets, quiaotes, etc.)
	--
	-- - saiw) - [S]urround [A]dd [I]nner [W]ord [)]Paren
	-- - sd'   - [S]urround [D]elete [']quotes
	-- - sr)'  - [S]urround [R]eplace [)] [']
	require("mini.surround").setup()

	-- Simple and easy statusline.
	--  You could remove this setup call if you don't like it,
	--  and try some other statusline plugin
	local statusline = require("mini.statusline")
	-- Set `use_icons` to true if you have a Nerd Font
	statusline.setup({ use_icons = vim.g.have_nerd_font })

	-- You can configure sections in the statusline by overriding their
	-- default behavior. For example, here we set the section for
	-- cursor location to LINE:COLUMN
	---@diagnostic disable-next-line: duplicate-set-field
	statusline.section_location = function()
		return "%2l:%-2v"
	end

	-- ... and there is more!
	--  Check out: https://github.com/nvim-mini/mini.nvim
end

-- ============================================================
-- SECTION 4: SEARCH & NAVIGATION
-- Telescope setup, keymaps, LSP picker mappings
-- ============================================================
do
	-- [[ Fuzzy Finder (files, lsp, etc) ]]
	---@type (string|vim.pack.Spec)[]
	local telescope_plugins = {
		gh("nvim-lua/plenary.nvim"),
		gh("nvim-telescope/telescope.nvim"),
		gh("nvim-telescope/telescope-ui-select.nvim"),
	}
	if vim.fn.executable("make") == 1 then
		table.insert(telescope_plugins, gh("nvim-telescope/telescope-fzf-native.nvim"))
	end

	-- NOTE: You can install multiple plugins at once
	vim.pack.add(telescope_plugins)

	-- See `:help telescope` and `:help telescope.setup()`
	require("telescope").setup({
		-- defaults = {
		--   mappings = {
		--     i = { ['<c-enter>'] = 'to_fuzzy_refine' },
		--   },
		-- },
		-- pickers = {}
		extensions = {
			["ui-select"] = { require("telescope.themes").get_dropdown() },
		},
	})

	-- Enable Telescope extensions if they are installed
	pcall(require("telescope").load_extension, "fzf")
	pcall(require("telescope").load_extension, "ui-select")

	-- See `:help telescope.builtin`
	local builtin = require("telescope.builtin")
	vim.keymap.set("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
	vim.keymap.set("n", "<leader>sk", builtin.keymaps, { desc = "[S]earch [K]eymaps" })
	vim.keymap.set("n", "<leader>sf", builtin.find_files, { desc = "[S]earch [F]iles" })
	vim.keymap.set("n", "<leader>ss", builtin.builtin, { desc = "[S]earch [S]elect Telescope" })
	vim.keymap.set({ "n", "v" }, "<leader>sw", builtin.grep_string, { desc = "[S]earch current [W]ord" })
	vim.keymap.set("n", "<leader>sg", builtin.live_grep, { desc = "[S]earch by [G]rep" })
	vim.keymap.set("n", "<leader>sd", builtin.diagnostics, { desc = "[S]earch [D]iagnostics" })
	vim.keymap.set("n", "<leader>sr", builtin.resume, { desc = "[S]earch [R]esume" })
	vim.keymap.set("n", "<leader>s.", builtin.oldfiles, { desc = '[S]earch Recent Files ("." for repeat)' })
	vim.keymap.set("n", "<leader>sc", builtin.commands, { desc = "[S]earch [C]ommands" })
	vim.keymap.set("n", "<leader><leader>", builtin.buffers, { desc = "[ ] Find existing buffers" })

	-- Add Telescope-based LSP pickers when an LSP attaches to a buffer.
	-- If you later switch picker plugins, this is where to update these mappings.
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("telescope-lsp-attach", { clear = true }),
		callback = function(event)
			local buf = event.buf
			vim.keymap.set("n", "gr", builtin.lsp_references, { buffer = buf, desc = "[G]oto [R]eferences" })
			vim.keymap.set("n", "gi", builtin.lsp_implementations, { buffer = buf, desc = "[G]oto [I]mplementation" })
			vim.keymap.set("n", "gd", builtin.lsp_definitions, { buffer = buf, desc = "[G]oto [D]efinition" })
			vim.keymap.set("n", "gO", builtin.lsp_document_symbols, { buffer = buf, desc = "Open Document Symbols" })
			vim.keymap.set(
				"n",
				"gW",
				builtin.lsp_dynamic_workspace_symbols,
				{ buffer = buf, desc = "Open Workspace Symbols" }
			)
			vim.keymap.set("n", "gt", builtin.lsp_type_definitions, { buffer = buf, desc = "[G]oto [T]ype Definition" })
		end,
	})

	-- Override default behavior and theme when searching
	vim.keymap.set("n", "<leader>/", function()
		-- You can pass additional configuration to Telescope to change the theme, layout, etc.
		builtin.current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
			winblend = 10,
			previewer = false,
		}))
	end, { desc = "[/] Fuzzily search in current buffer" })

	-- It's also possible to pass additional configuration options.
	--  See `:help telescope.builtin.live_grep()` for information about particular keys
	vim.keymap.set("n", "<leader>s/", function()
		builtin.live_grep({
			grep_open_files = true,
			prompt_title = "Live Grep in Open Files",
		})
	end, { desc = "[S]earch [/] in Open Files" })

	-- Shortcut for searching your Neovim configuration files
	vim.keymap.set("n", "<leader>sn", function()
		builtin.find_files({ cwd = vim.fn.stdpath("config") })
	end, { desc = "[S]earch [N]eovim files" })
end

-- ============================================================
-- SECTION 5: LSP
-- LSP keymaps, server configuration, Mason tools installations
-- ============================================================
do
	-- [[ LSP Configuration ]]
	vim.pack.add({ gh("j-hui/fidget.nvim") })
	require("fidget").setup({})

	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
		callback = function(event)
			local map = function(keys, func, desc, mode)
				mode = mode or "n"
				vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
			end

			map("grn", vim.lsp.buf.rename, "[R]e[n]ame")
			map("gra", vim.lsp.buf.code_action, "[G]oto Code [A]ction", { "n", "x" })
			map("grD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
			-- When you move your cursor, the highlights will be cleared (the second autocommand).
			local client = vim.lsp.get_client_by_id(event.data.client_id)
			if client and client:supports_method("textDocument/documentHighlight", event.buf) then
				local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
				vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.document_highlight,
				})

				vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
					buffer = event.buf,
					group = highlight_augroup,
					callback = vim.lsp.buf.clear_references,
				})

				vim.api.nvim_create_autocmd("LspDetach", {
					group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
					callback = function(event2)
						vim.lsp.buf.clear_references()
						vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event2.buf })
					end,
				})
			end

			if client and client:supports_method("textDocument/inlayHint", event.buf) then
				map("<leader>th", function()
					vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf }))
				end, "[T]oggle Inlay [H]ints")
			end

			-- Switch between header and source file (clangd only)
			if client and client.name == "clangd" then
				map("<leader>ko", "<cmd>ClangdSwitchSourceHeader<CR>", "Switch Header/Source")
				map("<leader>kv", function()
					local params = { uri = vim.uri_from_bufnr(0) }
					vim.lsp.buf_request(0, "textDocument/switchSourceHeader", params, function(err, result)
						if err or not result then
							return
						end
						vim.cmd("vsplit " .. vim.uri_to_fname(result))
					end)
				end, "Switch Header/Source (vsplit)")
			end
		end,
	})

	-- Enable the following language servers
	--  Feel free to add/remove any LSPs that you want here. They will automatically be installed.
	--  See `:help lsp-config` for information about keys and how to configure
	---@type table<string, vim.lsp.Config>
	local servers = {
		clangd = {},
		gopls = {},
		eslint = {},
		omnisharp = {},
		pyright = {},
		ts_ls = {},
		stylua = {}, -- Used to format Lua code
		lua_ls = {
			on_init = function(client)
				client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

				if client.workspace_folders then
					local path = client.workspace_folders[1].name
					if
						path ~= vim.fn.stdpath("config")
						and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
					then
						return
					end
				end

				client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
					runtime = {
						version = "LuaJIT",
						path = { "lua/?.lua", "lua/?/init.lua" },
					},
					workspace = {
						checkThirdParty = false,
						-- NOTE: this is a lot slower and will cause issues when working on your own configuration.
						--  See https://github.com/neovim/nvim-lspconfig/issues/3189
						library = vim.tbl_extend("force", vim.api.nvim_get_runtime_file("", true), {
							"${3rd}/luv/library",
							"${3rd}/busted/library",
						}),
					},
				})
			end,
			---@type lspconfig.settings.lua_ls
			settings = {
				Lua = {
					format = { enable = false }, -- Disable formatting (formatting is done by stylua)
				},
			},
		},
	}

	vim.pack.add({
		gh("neovim/nvim-lspconfig"),
		gh("mason-org/mason.nvim"),
		gh("mason-org/mason-lspconfig.nvim"),
		gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
		gh("dchinmay2/clangd_extensions.nvim"),
	})

	-- Automatically install LSPs and related tools to stdpath for Neovim
	require("mason").setup({})
	local ensure_installed = vim.tbl_keys(servers or {})
	vim.list_extend(ensure_installed, {
		"lua_ls",
		"gopls",
		"ts_ls",
		"basedpyright",
		"bashls",
		"lemminx",
	})

	require("mason-tool-installer").setup({ ensure_installed = ensure_installed })
	require("clangd_extensions").setup({})

	for name, server in pairs(servers) do
		vim.lsp.config(name, server)
		vim.lsp.enable(name)
	end
end

-- ============================================================
-- SECTION 6: FORMATTING
-- conform.nvim setup and keymap
-- ============================================================
do
	-- [[ Formatting ]]
	vim.pack.add({ gh("stevearc/conform.nvim") })
	require("conform").setup({
		notify_on_error = false,
		format_on_save = function(bufnr)
			local disable_filetypes = {}
			return {
				timeout_ms = 2500,
				lsp_fallback = not disable_filetypes[vim.bo[bufnr].filetype],
			}
		end,
		default_format_opts = {
			lsp_format = "fallback", -- Use external formatters if configured below, otherwise use LSP formatting. Set to `false` to disable LSP formatting entirely.
		},
		-- You can also specify external formatters in here.
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_format" },
			javascript = { "prettier" },
			typescript = { "prettier" },
			javascriptreact = { "prettier" },
			typescriptreact = { "prettier" },
		},
	})

	vim.keymap.set({ "n", "v" }, "<leader>f", function()
		require("conform").format({ async = true })
	end, { desc = "[F]ormat buffer" })
end

-- minuet-ai chỉ chạy khi đã đặt đủ biến môi trường (key, host, model);
-- thiếu thì tắt hẳn để khỏi báo lỗi "attempt to concatenate a nil value"
local function env_set(name)
	return (vim.env[name] or "") ~= ""
end
local minuet_ready = env_set("OPENAI_API_KEY") and env_set("OPENAI_API_HOST") and env_set("MINUET_AUTOCOMPLETE_MODEL")

-- ============================================================
-- SECTION 7: AUTOCOMPLETE & SNIPPETS
-- blink.cmp and luasnip setup
-- ============================================================
do
	-- [[ Snippet Engine ]]

	-- NOTE: You can also specify plugin using a version range for its git tag.
	--  See `:help vim.version.range()` for more info
	vim.pack.add({ { src = gh("L3MON4D3/LuaSnip"), version = vim.version.range("2.*") } })
	require("luasnip").setup({})

	-- [[ Autocomplete Engine ]]
	vim.pack.add({ { src = gh("saghen/blink.cmp"), version = vim.version.range("1.*") } })
	require("blink.cmp").setup({
		keymap = {
			preset = "enter",
			["<C-y>"] = { "select_and_accept", "fallback" },
			["<Tab>"] = { "snippet_forward", "select_next", "fallback" },
			["<S-Tab>"] = { "snippet_backward", "select_prev", "fallback" },
		},

		appearance = {
			-- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
			-- Adjusts spacing to ensure icons are aligned
			nerd_font_variant = "mono",
		},

		completion = {
			-- By default, you may press `<c-space>` to show the documentation.
			-- Optionally, set `auto_show = true` to show the documentation after a delay.
			documentation = { auto_show = false, auto_show_delay_ms = 500 },
		},

		sources = {
			default = minuet_ready and { "lsp", "path", "snippets", "minuet", "buffer" }
				or { "lsp", "path", "snippets", "buffer" },
			providers = {
				minuet = {
					name = "minuet",
					module = "minuet.blink",
					async = true,
					timeout_ms = 3000,
					score_offset = 50,
				},
			},
		},

		snippets = { preset = "luasnip" },
		-- fuzzy = { implementation = "lua" },
		fuzzy = { implementation = "prefer_rust_with_warning" },
		signature = { enabled = true },
	})
end

-- ============================================================
-- SECTION 8: TREESITTER
-- Parser installation, syntax highlighting, folds, indentation
-- ============================================================
do
	-- [[ Configure Treesitter ]]
	--  Used to highlight, edit, and navigate code
	--
	--  See `:help nvim-treesitter-intro`

	-- NOTE: You can also specify a branch or a specific commit
	vim.pack.add({ { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" } })

	-- Ensure basic parsers are installed
	local parsers = {
		"bash",
		"c",
		"diff",
		"html",
		"lua",
		"luadoc",
		"markdown",
		"markdown_inline",
		"query",
		"vim",
		"vimdoc",
		"css",
		"go",
		"javascript",
		"json",
		"python",
		"query",
		"rust",
		"tsx",
		"typescript",
		"yaml",
		"java",
		"xml",
		"groovy",
		"properties",
		"sql", -- Java/Spring: pom.xml, build.gradle, application.properties
	}
	require("nvim-treesitter").install(parsers)

	---@param buf integer
	---@param language string
	local function treesitter_try_attach(buf, language)
		if not vim.treesitter.language.add(language) then
			return
		end
		vim.treesitter.start(buf, language)
		local has_indent_query = vim.treesitter.query.get(language, "indents") ~= nil

		if has_indent_query then
			vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end
	end

	local available_parsers = require("nvim-treesitter").get_available()
	vim.api.nvim_create_autocmd("FileType", {
		callback = function(args)
			local buf, filetype = args.buf, args.match

			local language = vim.treesitter.language.get_lang(filetype)
			if not language then
				return
			end

			local installed_parsers = require("nvim-treesitter").get_installed("parsers")

			if vim.tbl_contains(installed_parsers, language) then
				-- Enable the parser if it is already installed
				treesitter_try_attach(buf, language)
			elseif vim.tbl_contains(available_parsers, language) then
				-- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
				require("nvim-treesitter").install(language):await(function()
					treesitter_try_attach(buf, language)
				end)
			else
				-- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
				treesitter_try_attach(buf, language)
			end
		end,
	})
end

-- ============================================================
-- SECTION 8: CUSTOM USER PLUGINS
-- ============================================================
do
	vim.pack.add({ gh("akinsho/toggleterm.nvim") })
	require("toggleterm").setup({ open_mapping = [[<c-\>]], direction = "float" })

	vim.pack.add({ gh("kdheepak/lazygit.nvim") })
	vim.keymap.set("n", "<leader>lg", "<cmd>LazyGit<cr>", { desc = "LazyGit" })

	vim.pack.add({ gh("stevearc/overseer.nvim") })
	require("overseer").setup()

	vim.pack.add({ gh("Civitasv/cmake-tools.nvim") })
	require("cmake-tools").setup({ cmake_kits_path = "~/.local/share/CMakeTools" })

	vim.pack.add({ gh("nvim-tree/nvim-tree.lua") })
	require("nvim-tree").setup({ view = { side = "right" }, hijack_netrw = false, disable_netrw = false })

	vim.pack.add({ gh("tikhomirov/vim-glsl") })

	vim.pack.add({ gh("ellisonleao/carbon-now.nvim") })
	require("carbon-now").setup({
		base_url = "https://carbon.now.sh/",
		options = {
			bg = "gray",
			drop_shadow_blur = "68px",
			drop_shadow = false,
			drop_shadow_offset_y = "20px",
			font_family = "Fira Code",
			font_size = "18px",
			line_height = "133%",
			line_numbers = true,
			theme = "dracula-pro",
			titlebar = "Made with carbon-now.nvim",
			watermark = false,
			width = "680",
			window_theme = "sharp",
			padding_horizontal = "0px",
			padding_vertical = "0px",
		},
	})

	vim.pack.add({ gh("obsidian-nvim/obsidian.nvim") })
	pcall(function()
		require("obsidian").setup({
			legacy_commands = false,
			workspaces = {
				{
					name = "YouTube",
					path = "/mnt/c/Users/hiphish/OneDrive/Documents/Youtube",
				},
			},
		})
	end)

	require("mini.starter").setup()

	vim.pack.add({ gh("FabianWirth/search.nvim") })

	vim.pack.add({ gh("f-person/git-blame.nvim") })
	vim.g.gitblame_enabled = 0

	-- [[ nvim-ufo: modern folds via LSP/treesitter ]]
	vim.pack.add({ gh("kevinhwang91/promise-async") })
	vim.pack.add({ gh("kevinhwang91/nvim-ufo") })
	require("ufo").setup({
		provider_selector = function(_, _, _)
			return { "treesitter", "indent" }
		end,
		fold_virt_text_handler = function(virtText, lnum, endLnum, width, truncate)
			local diags = vim.diagnostic.get(0, { lnum = lnum })
			for l = lnum + 1, endLnum - 1 do
				vim.list_extend(diags, vim.diagnostic.get(0, { lnum = l }))
			end
			local diag_str = #diags > 0 and string.format(" ⚠ %d", #diags) or ""
			local last_line = vim.api.nvim_buf_get_lines(0, endLnum - 1, endLnum, false)[1] or ""
			local closing = last_line:match("^%s*(.-)%s*$") -- strip leading/trailing whitespace
			local suffix = string.format("  ↙ %d lines%s  %s ", endLnum - lnum, diag_str, closing)
			local targetWidth = width - vim.fn.strdisplaywidth(suffix)
			local newVirt = {}
			local curWidth = 0
			for _, chunk in ipairs(virtText) do
				local text = chunk[1]
				local hl = chunk[2]
				local w = vim.fn.strdisplaywidth(text)
				if curWidth + w > targetWidth then
					text = truncate(text, targetWidth - curWidth)
					w = vim.fn.strdisplaywidth(text)
				end
				table.insert(newVirt, { text, hl })
				curWidth = curWidth + w
				if curWidth >= targetWidth then
					break
				end
			end
			table.insert(newVirt, { suffix, "MoreMsg" })
			return newVirt
		end,
	})
	vim.keymap.set("n", "zR", require("ufo").openAllFolds, { desc = "Open all folds" })
	vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { desc = "Close all folds" })
	vim.keymap.set("n", "zp", require("ufo").peekFoldedLinesUnderCursor, { desc = "Peek fold" })
end

-- ============================================================
-- SECTION 8b: AI COMPLETION (minuet-ai)
-- Ghost-text FIM-style autocomplete via LiteLLM proxy
-- ============================================================
do
	vim.pack.add({ gh("milanglacier/minuet-ai.nvim") })

	require("minuet").setup({
		provider = "openai_compatible",
		throttle = 1000,
		debounce = 300,
		request_timeout = 3,
		n_completions = 1,
		add_single_line_entry = true,

		virtualtext = {
			-- Trigger automatically in all filetypes
			auto_trigger_ft = minuet_ready and { "*" } or {},
			auto_trigger_ignore_ft = { "TelescopePrompt", "ministarterstart", "gitcommit", "help" },
			keymap = {
				accept = false,
				accept_line = "<S-Tab>",
				next = "<M-]>",
				prev = "<M-[>",
				dismiss = "<M-e>",
				toggle_auto_trigger = "<leader>at",
			},
		},

		-- Disable blink auto-complete (we use virtualtext); keep manual trigger
		blink = { enable_auto_complete = false },

		provider_options = {
			openai_compatible = {
				name = "litellm",
				model = vim.env.MINUET_AUTOCOMPLETE_MODEL,
				end_point = (vim.env.OPENAI_API_HOST or "") .. "/v1/chat/completions",
				api_key = "OPENAI_API_KEY",
				stream = true,
				optional = {
					max_tokens = 512,
					top_p = 0.9,
				},
			},
		},
	})
end

vim.g.minuet_virtual_text_enabled = minuet_ready -- tracks global toggle state; matches auto_trigger_ft

-- Augroup used to suppress minuet's own FileType autocmd when globally disabled.
-- Registered after minuet.setup(), so it fires last and wins.
local minuet_suppress_aug = vim.api.nvim_create_augroup("minuet_global_suppress", { clear = true })

local function minuet_apply_global_state(enabled)
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_loaded(buf) then
			vim.b[buf].minuet_virtual_text_auto_trigger = enabled
		end
	end
	vim.api.nvim_clear_autocmds({ group = minuet_suppress_aug })
	if not enabled then
		vim.api.nvim_create_autocmd("FileType", {
			group = minuet_suppress_aug,
			pattern = "*",
			callback = function()
				vim.b.minuet_virtual_text_auto_trigger = false
			end,
			desc = "minuet global disable: suppress auto trigger on new buffers",
		})
	end
end

-- Toggle minuet AI completions globally
vim.keymap.set("n", "<leader>ai", function()
	if not minuet_ready then
		vim.notify(
			"Minuet: chưa đặt OPENAI_API_KEY / OPENAI_API_HOST / MINUET_AUTOCOMPLETE_MODEL nên không bật được",
			vim.log.levels.WARN
		)
		return
	end
	local new_state = not vim.g.minuet_virtual_text_enabled
	vim.g.minuet_virtual_text_enabled = new_state
	minuet_apply_global_state(new_state)
	vim.notify("Minuet virtual text " .. (new_state and "enabled" or "disabled") .. " globally", vim.log.levels.INFO)
end, { desc = "[A]I toggle [i]nline completions (global)" })

-- Smart Tab in insert mode: accept minuet suggestion if one is showing,
-- otherwise fall through to normal indent behaviour (<C-t>).
vim.keymap.set("i", "<Tab>", function()
	local vt = require("minuet.virtualtext")
	if vt.action.is_visible() then
		vt.action.accept()
	else
		vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-t>", true, true, true), "n", false)
	end
end, { desc = "Tab: accept minuet suggestion or indent", silent = true })

-- ============================================================
-- SECTION 9: OPTIONAL EXAMPLES / NEXT STEPS
-- kickstart.plugins.* examples
-- ============================================================
do
	vim.pack.add({ gh("mfussenegger/nvim-dap") })
	vim.pack.add({ gh("rcarriga/nvim-dap-ui") })
	vim.pack.add({ gh("nvim-neotest/nvim-nio") })

	local dap = require("dap")

	dap.adapters.gdb = {
		type = "executable",
		command = "python3",
		args = { vim.fn.expand("~/.config/nvim/gdb_wrapper.py") },
	}

	-- Get the windows absolute path of the root to help gdb find the sources
	local win_root
	local handle = io.popen("wslpath -w /")
	if handle then
		local result = handle:read("*a")
		handle:close()
		-- Remove trailing newline and trailing backslash
		win_root = result:gsub("[\n\r]", ""):gsub("\\$", "")
	end
	win_root = win_root or "\\\\wsl.localhost\\Ubuntu"

	-- Ensure the root ends with a backslash for substitute-path
	local win_root_slash = win_root
	if not win_root_slash:match("\\$") then
		win_root_slash = win_root_slash .. "\\"
	end

	-- Get the windows absolute path of the root to help gdb find the sources
	local win_root
	local handle = io.popen("wslpath -w /")
	if handle then
		local result = handle:read("*a")
		handle:close()
		-- Remove trailing newline and trailing backslash
		win_root = result:gsub("[\n\r]", ""):gsub("\\$", "")
	end
	win_root = win_root or "\\\\wsl.localhost\\Ubuntu"

	-- Ensure the root ends with a backslash for substitute-path
	local win_root_slash = win_root
	if not win_root_slash:match("\\$") then
		win_root_slash = win_root_slash .. "\\"
	end

	-- We need to tell Neovim how to handle UNC paths!
	-- If Neovim is asked to open a file starting with \\wsl.localhost\Ubuntu\,
	-- we can define an autocmd to strip it.
	vim.api.nvim_create_autocmd("BufReadCmd", {
		pattern = "\\\\wsl.localhost\\Ubuntu\\*",
		callback = function(args)
			local linux_path = args.file:gsub("\\\\wsl%.localhost\\Ubuntu", ""):gsub("\\", "/")
			vim.cmd("edit " .. linux_path)
		end,
	})
	vim.api.nvim_create_autocmd("BufReadCmd", {
		pattern = "\\\\wsl$\\Ubuntu\\*",
		callback = function(args)
			local linux_path = args.file:gsub("\\\\wsl%$\\Ubuntu", ""):gsub("\\", "/")
			vim.cmd("edit " .. linux_path)
		end,
	})
	vim.api.nvim_create_autocmd("BufReadCmd", {
		pattern = "//wsl.localhost/Ubuntu/*",
		callback = function(args)
			local linux_path = args.file:gsub("//wsl%.localhost/Ubuntu", "")
			vim.cmd("edit " .. linux_path)
		end,
	})
	vim.api.nvim_create_autocmd("BufReadCmd", {
		pattern = "//wsl$/Ubuntu/*",
		callback = function(args)
			local linux_path = args.file:gsub("//wsl%$/Ubuntu", "")
			vim.cmd("edit " .. linux_path)
		end,
	})

	-- Cache the last used executable path
	local last_exe = nil
	dap.configurations.c = {
		{
			name = "Launch with Windows gdb.exe",
			type = "gdb",
			request = "launch",
			program = function()
				local default = last_exe or (vim.fn.getcwd() .. "/build/src/Debug/ufps.exe")
				local exe_path = vim.fn.input("Path to executable: ", default, "file")
				last_exe = exe_path
				local handle_exe = io.popen("wslpath -w " .. exe_path)
				if handle_exe then
					local win_exe = handle_exe:read("*a"):gsub("[\n\r]", "")
					handle_exe:close()
					return win_exe
				end
				return exe_path
			end,
			stopAtBeginningOfMainSubprogram = false,
			setupCommands = {
				{
					text = "-enable-pretty-printing",
					description = "enable pretty printing",
					ignoreFailures = false,
				},
			},
		},
		{
			name = "Attach to Windows gdbserver",
			type = "gdb",
			request = "attach",
			target = "localhost:1234",
			program = function()
				local exe_path = vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
				local handle_exe = io.popen("wslpath -w " .. exe_path)
				if handle_exe then
					local win_exe = handle_exe:read("*a"):gsub("[\n\r]", "")
					handle_exe:close()
					return win_exe
				end
				return exe_path
			end,
			cwd = win_root .. "${workspaceFolder}",
		},
	}
	-- We need to deepcopy the config to avoid reference issues across different filetypes
	dap.configurations.cpp = vim.deepcopy(dap.configurations.c)
	dap.configurations.rust = vim.deepcopy(dap.configurations.c)

	vim.keymap.set("n", "<F5>", function()
		require("dap").continue()
	end, { desc = "Debug: Start/Continue" })
	vim.keymap.set("n", "<F9>", function()
		require("dap").continue()
	end, { desc = "Debug: Start/Continue" })
	vim.keymap.set("n", "<F8>", function()
		require("dap").step_over()
	end, { desc = "Debug: Step Over" })
	vim.keymap.set("n", "<F7>", function()
		require("dap").step_into()
	end, { desc = "Debug: Step Into" })
	vim.keymap.set("n", "<F12>", function()
		require("dap").step_out()
	end, { desc = "Debug: Step Out" })
	vim.keymap.set("n", "<leader>b", function()
		require("dap").toggle_breakpoint()
	end, { desc = "Debug: Toggle Breakpoint" })
	vim.keymap.set("n", "<leader>dr", function()
		require("dap").repl.open()
	end, { desc = "Debug: Open REPL" })
	vim.keymap.set("n", "<leader>dw", function()
		require("dap").widgets.hover()
	end, { desc = "Debug: Hover widget" })
	vim.keymap.set("n", "<leader>du", function()
		require("dap").widgets.centered_float(require("dap.ui.variables").scopes)
	end, { desc = "Debug: Scopes" })
	vim.keymap.set("n", "<leader>de", function()
		require("dap.ui.widgets").hover()
	end, { desc = "Debug: Evaluate" })
	-- Disable automatic reading of launch.json which is crashing due to invalid trailing commas

	-- Show variable values on hover
	vim.keymap.set({ "n", "v" }, "<C-k>", function()
		require("dap.ui.widgets").hover()
	end, { desc = "Debug: Show variable value" })
	require("dap.ext.vscode").load_launchjs = function() end

	-- Configure nvim-dap-ui
	local dapui = require("dapui")
	dapui.setup()

	-- Open UI automatically when debugging starts
	dap.listeners.before.attach.dapui_config = function()
		dapui.open()
	end
	dap.listeners.before.launch.dapui_config = function()
		dapui.open()
	end
	dap.listeners.before.event_terminated.dapui_config = function()
		dapui.close()
	end
	dap.listeners.before.event_exited.dapui_config = function()
		dapui.close()
	end

	-- Keymaps for dapui
	vim.keymap.set("n", "<leader>dt", function()
		dapui.toggle()
	end, { desc = "Debug: Toggle UI" })
	vim.keymap.set("n", "<leader>de", function()
		dapui.eval()
	end, { desc = "Debug: Eval" })
	require("dap").providers.configs["dap.launch.json"] = nil
end

-- The line beneath this is called `modeline`. See `:help modeline`
-- vim: ts=2 sts=2 sw=2 et
--
-- ============================================================
-- SECTION 9: Setting java
-- ============================================================
local mason = vim.env.MASON or vim.fs.joinpath(vim.fn.stdpath("data"), "mason")
local packages = { "jdtls", "java-debug-adapter", "java-test", "vscode-spring-boot-tools" }

-- Tự cài gói Mason còn thiếu (bỏ qua khi chạy headless), giống plugins/format.lua
if #vim.api.nvim_list_uis() > 0 then
	local registry = require("mason-registry")
	registry.refresh(function()
		for _, name in ipairs(packages) do
			local ok, pkg = pcall(registry.get_package, name)
			if ok and not pkg:is_installed() and not pkg:is_installing() then
				pkg:install()
			end
		end
	end)
end

-- Các JDK đã cài (/usr/lib/jvm/java-<N>-openjdk...), sắp theo version tăng dần
local function find_jdks()
	local jdks = {}
	local default = vim.uv.fs_realpath("/usr/lib/jvm/default")
	for name in vim.fs.dir("/usr/lib/jvm") do
		local version = tonumber(name:match("^java%-(%d+)%-"))
		local path = vim.fs.joinpath("/usr/lib/jvm", name)
		if version and vim.fn.executable(path .. "/bin/java") == 1 then
			table.insert(jdks, {
				version = version,
				path = path,
				default = vim.uv.fs_realpath(path) == default,
			})
		end
	end
	table.sort(jdks, function(a, b)
		return a.version < b.version
	end)
	return jdks
end

-- Thư mục gốc project: ưu tiên chỗ có mvnw/gradlew/settings.gradle; không có thì lấy
-- pom.xml/build.gradle ngoài cùng (project nhiều module); cuối cùng là .git
local build_files = { "pom.xml", "build.gradle", "build.gradle.kts" }
local function has_build_file(dir)
	for _, f in ipairs(build_files) do
		if vim.uv.fs_stat(vim.fs.joinpath(dir, f)) then
			return true
		end
	end
	return false
end

local function find_root(buf)
	local root = vim.fs.root(buf, { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" })
	if root then
		return root
	end
	root = vim.fs.root(buf, build_files)
	if root then
		local parent = vim.fs.dirname(root)
		while parent ~= root and has_build_file(parent) do
			root, parent = parent, vim.fs.dirname(parent)
		end
		return root
	end
	return vim.fs.root(buf, ".git")
end

local function glob(pattern)
	return vim.fn.glob(pattern, true, true)
end

-- Jar mở rộng nạp vào jdtls: debug, test, Spring Boot
local function bundles()
	local list = glob(mason .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar")
	for _, jar in ipairs(glob(mason .. "/packages/java-test/extension/server/*.jar")) do
		local name = vim.fs.basename(jar)
		-- 2 jar này không phải plugin của jdtls, nạp vào sẽ lỗi
		if name ~= "com.microsoft.java.test.runner-jar-with-dependencies.jar" and name ~= "jacocoagent.jar" then
			table.insert(list, jar)
		end
	end
	local ok, spring = pcall(require, "spring_boot")
	if ok then
		vim.list_extend(list, spring.java_extensions())
	end
	return list
end

local warned = {}
local function warn_once(key, msg)
	if warned[key] then
		return
	end
	warned[key] = true
	vim.notify(msg, vim.log.levels.WARN)
end

-- Spring Boot LS cũng cần JDK 21+, và phải setup trước khi jdtls nạp project
local spring_ready = false
local function setup_spring(java_home)
	if spring_ready then
		return
	end
	local spring = require("spring_boot")
	if not spring.get_ls_from_mason() then
		return
	end -- Mason chưa cài xong
	spring.setup({
		java_cmd = java_home .. "/bin/java",
		project_filter = require("spring_boot.util").has_spring_boot_dependency,
	})
	spring_ready = true
end

local function on_attach(_, buf)
	local jdtls = require("jdtls")
	local map = function(mode, lhs, rhs, desc)
		vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "Java: " .. desc })
	end
	map("n", "<leader>co", jdtls.organize_imports, "organize imports")
	map("n", "<leader>cv", jdtls.extract_variable, "extract variable")
	map("x", "<leader>cv", function()
		jdtls.extract_variable({ visual = true })
	end, "extract variable")
	map("n", "<leader>cc", jdtls.extract_constant, "extract constant")
	map("x", "<leader>cc", function()
		jdtls.extract_constant({ visual = true })
	end, "extract constant")
	map("x", "<leader>cm", function()
		jdtls.extract_method({ visual = true })
	end, "extract method")
	map("n", "<leader>tc", jdtls.test_class, "test class")
	map("n", "<leader>tm", jdtls.test_nearest_method, "test method")
	map("n", "<leader>tp", jdtls.pick_test, "chọn test")
end

local function start_jdtls(buf)
	-- jdtls chỉ làm việc với file thật trên đĩa (class decompile jdt:// do nvim-jdtls tự lo)
	if not vim.startswith(vim.uri_from_bufnr(buf), "file://") then
		return
	end

	local jdks = find_jdks()
	local server_jdk
	for _, jdk in ipairs(jdks) do
		if jdk.version >= 21 then
			server_jdk = jdk
		end
	end
	if not server_jdk then
		warn_once("jdk", "jdtls cần JDK 21+: sudo pacman -S jdk21-openjdk")
		return
	end

	local jdtls_bin = mason .. "/bin/jdtls"
	if vim.fn.executable(jdtls_bin) == 0 then
		warn_once("jdtls", "jdtls chưa cài xong (xem :Mason), mở lại file .java sau khi cài xong")
		return
	end

	setup_spring(server_jdk.path)

	local root = find_root(buf) or vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
	-- Mỗi project một thư mục dữ liệu riêng (index, cache build) để jdtls không lẫn project
	local data_dir =
		vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", vim.fs.basename(root) .. "-" .. vim.fn.sha256(root):sub(1, 8))

	local runtimes = {}
	for _, jdk in ipairs(jdks) do
		table.insert(runtimes, {
			name = jdk.version == 8 and "JavaSE-1.8" or ("JavaSE-" .. jdk.version),
			path = jdk.path,
			default = jdk.default or nil,
		})
	end

	local extended = vim.deepcopy(require("jdtls").extendedClientCapabilities)
	extended.resolveAdditionalTextEditsSupport = true -- auto import khi chọn gợi ý

	require("jdtls").start_or_attach({
		cmd = {
			jdtls_bin,
			"--jvm-arg=-javaagent:" .. mason .. "/packages/jdtls/lombok.jar",
			"--jvm-arg=-Xmx2g",
			"-data",
			data_dir,
		},
		cmd_env = { JAVA_HOME = server_jdk.path }, -- jdtls chạy bằng JDK >= 21
		root_dir = root,
		capabilities = require("blink.cmp").get_lsp_capabilities(),
		init_options = { bundles = bundles(), extendedClientCapabilities = extended },
		on_attach = on_attach,
		settings = {
			java = {
				configuration = {
					updateBuildConfiguration = "interactive", -- hỏi khi pom.xml/build.gradle đổi
					runtimes = runtimes,
				},
				eclipse = { downloadSources = true },
				maven = { downloadSources = true },
				references = { includeDecompiledSources = true },
				contentProvider = { preferred = "fernflower" }, -- decompile class không có source
				signatureHelp = { enabled = true, description = { enabled = true } },
				inlayHints = { parameterNames = { enabled = "literals" } },
				format = { enabled = true }, -- format khi lưu dùng jdtls (conform lsp_format fallback)
				completion = {
					favoriteStaticMembers = {
						"org.junit.jupiter.api.Assertions.*",
						"org.assertj.core.api.Assertions.*",
						"org.mockito.Mockito.*",
						"org.mockito.ArgumentMatchers.*",
						"org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*",
						"org.springframework.test.web.servlet.result.MockMvcResultMatchers.*",
					},
					-- không gợi ý import mấy package nội bộ này
					filteredTypes = { "com.sun.*", "io.micrometer.shaded.*", "java.awt.*", "jdk.*", "sun.*" },
					importOrder = { "java", "javax", "jakarta", "org", "com", "" },
				},
				sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
				codeGeneration = {
					useBlocks = true,
					toString = { template = "${object.className}{${member.name()}=${member.value}, ${otherMembers}}" },
				},
			},
		},
	}, {
		dap = { hotcodereplace = "auto" }, -- debug: sửa code + lưu là áp dụng luôn (nếu được)
	}, { bufnr = buf })
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("KelvinJava", { clear = true }),
	pattern = "java",
	callback = function(args)
		start_jdtls(args.buf)
	end,
})

--  debug using <F5> and pick class in @SpringBootApplication.
vim.api.nvim_create_user_command("SpringRun", function()
	local root = find_root(0) or vim.fn.getcwd()
	local has = function(f)
		return vim.uv.fs_stat(vim.fs.joinpath(root, f)) ~= nil
	end
	local cmd
	if has("mvnw") then
		cmd = "./mvnw spring-boot:run"
	elseif has("gradlew") then
		cmd = "./gradlew bootRun"
	elseif has("pom.xml") then
		cmd = "mvn spring-boot:run"
	elseif has("build.gradle") or has("build.gradle.kts") then
		cmd = "gradle bootRun"
	else
		return vim.notify("Not config pom.xml / build.gradle in config " .. root, vim.log.levels.ERROR)
	end
	vim.cmd("botright 15new")
	vim.fn.jobstart(cmd, { term = true, cwd = root })
end, { desc = "Start Spring Boot app (mvnw spring-boot:run / gradlew bootRun)" })
