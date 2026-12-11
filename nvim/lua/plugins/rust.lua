-- =========================================
-- Rust Development Environment
-- =========================================
-- Cần toolchain (cài 1 lần):
--   sudo pacman -S --needed rustup
--   rustup default stable
--   rustup component add rust-analyzer rust-src clippy rustfmt
-- Debug: Mason tự cài `codelldb` (xem ensure_installed trong init.lua).
--
-- rustaceanvim tự khởi động rust-analyzer khi mở file .rs,
-- KHÔNG gọi vim.lsp.enable("rust_analyzer") ở chỗ khác kẻo chạy 2 server.

-- Cấu hình phải đặt TRƯỚC khi plugin được load
vim.g.rustaceanvim = {
	tools = {
		float_win_config = { border = "rounded" },
		test_executor = "background", -- chạy test nền, kết quả hiện thành diagnostic
	},
	server = {
		on_attach = function(_, bufnr)
			local map = function(mode, keys, func, desc)
				vim.keymap.set(mode, keys, func, { buffer = bufnr, silent = true, desc = "Rust: " .. desc })
			end

			-- Ghi đè hover / code action mặc định bằng bản giàu tính năng của rustaceanvim
			map("n", "K", function()
				vim.cmd.RustLsp({ "hover", "actions" })
			end, "Hover actions")
			map({ "n", "x" }, "ca", function()
				vim.cmd.RustLsp("codeAction")
			end, "Code action (grouped)")
			map("n", "J", function()
				vim.cmd.RustLsp("joinLines")
			end, "Join lines")

			-- Chạy / test / debug
			map("n", "<leader>rr", function()
				vim.cmd.RustLsp("runnables")
			end, "[R]unnables")
			map("n", "<leader>rR", function()
				vim.cmd.RustLsp({ "runnables", bang = true })
			end, "[R]e-run last runnable")
			map("n", "<leader>rt", function()
				vim.cmd.RustLsp("testables")
			end, "[T]estables")
			map("n", "<leader>rT", function()
				vim.cmd.RustLsp({ "testables", bang = true })
			end, "Re-run last [T]est")
			map("n", "<leader>rd", function()
				vim.cmd.RustLsp("debuggables")
			end, "[D]ebuggables")
			map("n", "<leader>rD", function()
				vim.cmd.RustLsp({ "debuggables", bang = true })
			end, "Re-run last [D]ebug")

			-- Lỗi / điều hướng
			map("n", "<leader>re", function()
				vim.cmd.RustLsp("explainError")
			end, "[E]xplain error (rustc --explain)")
			map("n", "<leader>rk", function()
				vim.cmd.RustLsp("renderDiagnostic")
			end, "Render diagnostic (như cargo build)")
			map("n", "<leader>rc", function()
				vim.cmd.RustLsp("openCargo")
			end, "Open [C]argo.toml")
			map("n", "<leader>rp", function()
				vim.cmd.RustLsp("parentModule")
			end, "[P]arent module")
			map("n", "<leader>rm", function()
				vim.cmd.RustLsp("expandMacro")
			end, "Expand [M]acro")
			map("n", "<leader>ro", function()
				vim.cmd.RustLsp("openDocs")
			end, "[O]pen docs.rs")
			map("n", "<leader>ra", function()
				vim.cmd.RustLsp("relatedDiagnostics")
			end, "Rel[a]ted diagnostics")
			map("n", "<leader>rj", function()
				vim.cmd.RustLsp({ "moveItem", "down" })
			end, "Move item down")
			map("n", "<leader>ri", function()
				vim.cmd.RustLsp({ "moveItem", "up" })
			end, "Move item up")

			-- Inlay hint (kiểu dữ liệu, tên tham số) bật sẵn cho Rust, tắt bằng <leader>th
			vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
		end,
		default_settings = {
			["rust-analyzer"] = {
				cargo = {
					allFeatures = true,
					loadOutDirsFromCheck = true,
					buildScripts = { enable = true },
				},
				-- clippy khi lưu: nhiều gợi ý hay hơn `cargo check`
				check = { command = "clippy", extraArgs = { "--no-deps" } },
				checkOnSave = true,
				procMacro = { enable = true },
				imports = {
					granularity = { group = "module" },
					prefix = "self",
				},
				completion = {
					callable = { snippets = "fill_arguments" },
					postfix = { enable = true }, -- vd: expr.if, expr.match, expr.dbg
				},
				inlayHints = {
					bindingModeHints = { enable = false },
					chainingHints = { enable = true },
					closingBraceHints = { enable = true, minLines = 25 },
					closureReturnTypeHints = { enable = "with_block" },
					lifetimeElisionHints = { enable = "skip_trivial", useParameterNames = true },
					parameterHints = { enable = true },
					typeHints = { enable = true },
				},
				lens = {
					enable = true,
					run = { enable = true },
					debug = { enable = true },
					references = { adt = { enable = true }, method = { enable = true }, trait = { enable = true } },
					implementations = { enable = true },
				},
				hover = { actions = { enable = true, references = { enable = true } } },
				diagnostics = { enable = true, experimental = { enable = true } },
				files = { excludeDirs = { ".git", "target", "node_modules" } },
			},
		},
	},
}

vim.pack.add({
	"https://github.com/mrcjkb/rustaceanvim",
	"https://github.com/Saecki/crates.nvim",
})

-- init.lua có sẵn cấu hình gdb qua WSL (wslpath) cho rust, không dùng được trên Arch.
-- Để trống để rustaceanvim tự nạp cấu hình codelldb (F5 / <leader>rd).
require("dap").configurations.rust = {}

-- =========================================
-- Cargo.toml: gợi ý version/feature của crate
-- =========================================
require("crates").setup({
	completion = { crates = { enabled = true, max_results = 8, min_chars = 3 } },
	-- LSP nội bộ: blink.cmp nhận completion qua nguồn "lsp", có code action + hover
	lsp = { enabled = true, actions = true, completion = true, hover = true },
	popup = { border = "rounded" },
})

vim.api.nvim_create_autocmd("BufRead", {
	group = vim.api.nvim_create_augroup("KelvinCrates", { clear = true }),
	pattern = "Cargo.toml",
	callback = function(args)
		local crates = require("crates")
		local map = function(keys, func, desc)
			vim.keymap.set("n", keys, func, { buffer = args.buf, silent = true, desc = "Crates: " .. desc })
		end
		map("K", crates.show_popup, "Show info")
		map("<leader>cv", crates.show_versions_popup, "[V]ersions")
		map("<leader>cf", crates.show_features_popup, "[F]eatures")
		map("<leader>cd", crates.show_dependencies_popup, "[D]ependencies")
		map("<leader>cu", crates.update_crate, "[U]pdate crate")
		map("<leader>cU", crates.upgrade_crate, "[U]pgrade crate (major)")
		map("<leader>ca", crates.upgrade_all_crates, "Upgrade [a]ll crates")
		map("<leader>cD", crates.open_documentation, "Open docs.rs")
		map("<leader>cH", crates.open_homepage, "Open homepage")
	end,
})
