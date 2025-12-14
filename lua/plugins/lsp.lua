-- TY AI
--
-- ============================================================================
-- LSP Configuration for Neovim 0.11+
-- ============================================================================
-- This config provides LSP support for Lua and Python with autocompletion,
-- formatting, and progress notifications.
--
-- Requirements:
-- - Neovim 0.11+
-- - External formatters: stylua (Lua), black (Python)
--
-- Key Features:
-- - Automatic LSP server installation via Mason
-- - Code completion with nvim-cmp
-- - Snippet support with LuaSnip
-- - Code formatting with conform.nvim
-- - LSP progress notifications with fidget.nvim
-- ============================================================================

return {
	-- ========================================================================
	-- Mason: LSP Server Installer
	-- ========================================================================
	-- Provides a UI for installing and managing LSP servers, formatters,
	-- and linters. Access with :Mason command.
	{
		"mason-org/mason.nvim",
		opts = {},
	},

	-- ========================================================================
	-- Mason LSP Config: Bridges Mason and LSP
	-- ========================================================================
	-- Automatically installs LSP servers specified in ensure_installed.
	-- Ensures mason-installed servers work seamlessly with nvim-lspconfig.
	{
		"mason-org/mason-lspconfig.nvim",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			-- LSP servers to auto-install
			ensure_installed = { "lua_ls", "pylsp" },
			automatic_installation = true,
		},
	},

	-- ========================================================================
	-- LSP Configuration
	-- ========================================================================
	-- Configures language servers using the new vim.lsp.config API (0.11+).
	-- Sets up keybindings and server-specific settings.
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"mason-org/mason.nvim",
			"mason-org/mason-lspconfig.nvim",
		},
		config = function()
			-- Enable enhanced completion capabilities
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- ================================================================
			-- LSP Keybindings (Applied to all LSP-enabled buffers)
			-- ================================================================
			local on_attach = function(client, bufnr)
				local opts = { buffer = bufnr, noremap = true, silent = true }

				-- Navigation: Jump to definitions, declarations, implementations
				vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts) -- Go to definition
				vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts) -- Go to declaration
				vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts) -- Go to implementation
				vim.keymap.set("n", "gr", vim.lsp.buf.references, opts) -- Show all references
				vim.keymap.set("n", "gt", vim.lsp.buf.type_definition, opts) -- Go to type definition

				-- Documentation: View hover info and function signatures
				vim.keymap.set("n", "K", vim.lsp.buf.hover, opts) -- Show hover documentation
				vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, opts) -- Show function signature

				-- Code Actions: Refactoring and quick fixes
				vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts) -- Trigger code actions
				vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts) -- Rename symbol

				-- Diagnostics: Navigate and view errors/warnings
				vim.keymap.set("n", "[d", function()
					vim.diagnostic.jump({ count = -1 })
				end, opts) -- Jump to previous diagnostic
				vim.keymap.set("n", "]d", function()
					vim.diagnostic.jump({ count = 1 })
				end, opts) -- Jump to next diagnostic
				vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float, opts) -- Show diagnostic in floating window
				vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist, opts) -- Add diagnostics to location list

				-- Workspace: Manage multi-folder projects
				vim.keymap.set("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, opts) -- Add folder to workspace
				vim.keymap.set("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, opts) -- Remove folder from workspace
				vim.keymap.set("n", "<leader>wl", function()
					print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
				end, opts) -- List all workspace folders
			end

			-- ================================================================
			-- Lua Language Server Configuration
			-- ================================================================
			-- Configured for Neovim plugin development with vim global support
			vim.lsp.config("lua_ls", {
				cmd = { "lua-language-server" },
				-- Project root detection markers
				root_markers = {
					".luarc.json",
					".luarc.jsonc",
					".luacheckrc",
					".stylua.toml",
					"stylua.toml",
					"selene.toml",
					"selene.yml",
					".git",
				},
				capabilities = capabilities,
				on_attach = on_attach,
				settings = {
					Lua = {
						diagnostics = {
							globals = { "vim" }, -- Recognize 'vim' as a valid global
						},
						workspace = {
							library = vim.api.nvim_get_runtime_file("", true), -- Include Neovim runtime files
							checkThirdParty = false, -- Disable third-party library prompts
						},
						telemetry = {
							enable = false, -- Disable telemetry
						},
					},
				},
			})

			-- ================================================================
			-- Python Language Server Configuration
			-- ================================================================
			-- Uses python-lsp-server (pylsp) for Python development
			vim.lsp.config("pylsp", {
				cmd = { "pylsp" },
				-- Project root detection markers
				root_markers = {
					"pyproject.toml",
					"setup.py",
					"setup.cfg",
					"requirements.txt",
					"Pipfile",
					"pyrightconfig.json",
					".git",
				},
				capabilities = capabilities,
				on_attach = on_attach,
			})

			-- ================================================================
			-- Enable LSP Servers
			-- ================================================================
			-- Activates the configured language servers
			vim.lsp.enable("lua_ls")
			vim.lsp.enable("pylsp")
		end,
	},

	-- ========================================================================
	-- LuaSnip: Snippet Engine
	-- ========================================================================
	-- Provides snippet expansion and navigation support for nvim-cmp
	{
		"L3MON4D3/LuaSnip",
		build = "make install_jsregexp", -- Enables advanced regex features
	},

	-- ========================================================================
	-- nvim-cmp: Completion Engine
	-- ========================================================================
	-- Main completion plugin with sources for LSP, snippets, buffers, and paths.
	--
	-- Completion Keybindings:
	-- <Tab>      - Next completion item / Expand or jump snippet
	-- <S-Tab>    - Previous completion item / Jump back in snippet
	-- <CR>       - Confirm selection
	-- <C-Space>  - Manually trigger completion
	-- <C-e>      - Abort completion
	-- <C-b>      - Scroll docs up
	-- <C-f>      - Scroll docs down
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"hrsh7th/cmp-nvim-lsp", -- LSP completion source
			"hrsh7th/cmp-buffer", -- Buffer text completion
			"hrsh7th/cmp-path", -- File path completion
			"hrsh7th/cmp-cmdline", -- Command-line completion
			"L3MON4D3/LuaSnip",
			"saadparwaiz1/cmp_luasnip", -- LuaSnip completion source
		},
		config = function()
			local cmp = require("cmp")
			local luasnip = require("luasnip")

			cmp.setup({
				-- Snippet expansion configuration
				snippet = {
					expand = function(args)
						luasnip.lsp_expand(args.body)
					end,
				},
				-- Completion keybindings
				mapping = cmp.mapping.preset.insert({
					["<C-b>"] = cmp.mapping.scroll_docs(-4), -- Scroll documentation up
					["<C-f>"] = cmp.mapping.scroll_docs(4), -- Scroll documentation down
					["<C-Space>"] = cmp.mapping.complete(), -- Trigger completion manually
					["<C-e>"] = cmp.mapping.abort(), -- Close completion menu
					["<CR>"] = cmp.mapping.confirm({ select = true }), -- Confirm selection
					-- Tab: Navigate completion or expand/jump snippet
					["<Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_next_item()
						elseif luasnip.expand_or_jumpable() then
							luasnip.expand_or_jump()
						else
							fallback()
						end
					end, { "i", "s" }),
					-- Shift-Tab: Navigate backwards
					["<S-Tab>"] = cmp.mapping(function(fallback)
						if cmp.visible() then
							cmp.select_prev_item()
						elseif luasnip.jumpable(-1) then
							luasnip.jump(-1)
						else
							fallback()
						end
					end, { "i", "s" }),
				}),
				-- Completion sources (in priority order)
				sources = cmp.config.sources({
					{ name = "nvim_lsp" }, -- LSP completions (highest priority)
					{ name = "luasnip" }, -- Snippet completions
				}, {
					{ name = "buffer" }, -- Text from current buffer (fallback)
					{ name = "path" }, -- File path completions (fallback)
				}),
			})

			-- Command-line completion for search (/)
			cmp.setup.cmdline("/", {
				mapping = cmp.mapping.preset.cmdline(),
				sources = {
					{ name = "buffer" },
				},
			})

			-- Command-line completion for commands (:)
			cmp.setup.cmdline(":", {
				mapping = cmp.mapping.preset.cmdline(),
				sources = cmp.config.sources({
					{ name = "path" }, -- File paths first
				}, {
					{ name = "cmdline" }, -- Vim commands
				}),
			})
		end,
	},

	-- ========================================================================
	-- LuaSnip Completion Source
	-- ========================================================================
	-- Bridges LuaSnip with nvim-cmp for snippet completions
	{
		"saadparwaiz1/cmp_luasnip",
		dependencies = { "L3MON4D3/LuaSnip" },
	},

	-- ========================================================================
	-- Fidget: LSP Progress Notifications
	-- ========================================================================
	-- Shows LSP server progress (indexing, loading, etc.) in the bottom-right.
	-- Styled with a clean, modern Catppuccin-inspired theme.
	{
		"j-hui/fidget.nvim",
		opts = {
			notification = {
				window = {
					winblend = 0, -- No transparency
					border = "none", -- Borderless for clean look
					zindex = 45,
					max_width = 0, -- Auto-size
					max_height = 0, -- Auto-size
					x_padding = 1,
					y_padding = 0,
					align = "bottom", -- Bottom-aligned
					relative = "editor",
				},
			},
			progress = {
				display = {
					render_limit = 5, -- Show max 5 progress items
					done_ttl = 3, -- Auto-dismiss after 3 seconds
					done_icon = "✓", -- Checkmark for completed tasks
					done_style = "Constant", -- Highlight group for done items
					progress_ttl = math.huge, -- Keep in-progress items visible
					progress_icon = { pattern = "dots", period = 1 }, -- Animated dots
					progress_style = "WarningMsg", -- Highlight group for progress
					group_style = "Title", -- Highlight group for group names
					icon_style = "Question", -- Highlight group for icons
					priority = 30,
				},
			},
		},
	},

	-- ========================================================================
	-- Conform: Code Formatter
	-- ========================================================================
	-- Provides fast, async formatting with external formatters.
	-- Replaces LSP's built-in formatter for better performance.
	--
	-- Keybinding: <F3> - Format buffer (normal and visual mode)
	--
	-- Formatters Used:
	-- - stylua: Lua code formatter
	-- - black: Python code formatter
	--
	-- Note: Install formatters via Mason or system package manager
	{
		"stevearc/conform.nvim",
		opts = {
			formatters_by_ft = {
				lua = { "stylua" }, -- Lua formatter
				python = { "black" }, -- Python formatter
			},
		},
		keys = {
			{
				"<leader>=",
				function()
					require("conform").format({
						async = true, -- Format asynchronously (non-blocking)
						lsp_fallback = false, -- Don't use LSP formatter as fallback
					})
				end,
				mode = { "n", "v" }, -- Works in normal and visual mode
				desc = "Format buffer",
			},
		},
	},
}
