return {
	"nvim-treesitter/nvim-treesitter",
	opts = {
		auto_install = true,
		ensure_installed = {
			"lua",
			"python",
			"javascript",
			"typescript",
			"bash",
			"php",
		},
		highlight = { enable = true },
		indent = { enable = true },
	},
}
