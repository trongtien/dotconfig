-- =========================================
-- Java Development Environment
-- =========================================

vim.pack.add({
	{
		src = "https://github.com/JavaHello/spring-boot.nvim",
		version = "218c0c26c14d99feca778e4d13f5ec3e8b1b60f0",
	},
	"https://github.com/MunifTanjim/nui.nvim",
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/nvim-java/nvim-java",
})

-- Setup nvim-java
require("java").setup()

-- =========================================
-- JDK Configuration
-- =========================================

local java_home = vim.env.JAVA_HOME

if java_home then
	vim.lsp.config("jdtls", {
		settings = {
			java = {
				configuration = {
					runtimes = {
						{
							name = "JavaSE-25",
							path = java_home,
							default = true,
						},
					},
				},
				eclipse = {
					downloadSources = true,
				},
				maven = {
					downloadSources = true,
				},
				format = {
					enabled = true,
					settings = {
						url = "https://github.com/google/styleguide/blob/gh-pages/intellij-java-google-style.xml",
						profile = "GoogleStyle",
					},
				},
				signatureHelp = {
					enabled = true,
				},
				referencesCodeLens = {
					enabled = true,
				},
				implementationsCodeLens = {
					enabled = true,
				},
				references = {
					includeDecompiledSources = true,
				},
			},
		},
	})
end

-- Enable JDTLS
vim.lsp.enable("jdtls")
