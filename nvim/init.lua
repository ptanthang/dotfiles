-- ============================================================================
-- Leader
-- ============================================================================
vim.g.mapleader = " "

-- ============================================================================
-- Options
-- ============================================================================
local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.showcmd = false
opt.cursorline = false
opt.wrap = true
opt.scrolloff = 4
opt.termguicolors = true
opt.ignorecase = true

opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true
opt.backspace = { "start", "eol", "indent" }

opt.undofile = true
opt.undodir = os.getenv("HOME") .. "/.local/state/nvim/undo"
opt.swapfile = false

opt.shell = "zsh"
opt.clipboard = "unnamedplus"

-- ============================================================================
-- Clipboard (OSC 52)
-- ============================================================================
-- local osc52 = require("vim.ui.clipboard.osc52")
-- vim.g.clipboard = {
-- 	name = "OSC 52",
-- 	copy = {
-- 		["+"] = osc52.copy("+"),
-- 		["*"] = osc52.copy("*"),
-- 	},
-- 	paste = {
-- 		["+"] = osc52.paste("+"),
-- 		["*"] = osc52.paste("*"),
-- 	},
-- }

-- ============================================================================
-- Diagnostics
-- ============================================================================
local severity = vim.diagnostic.severity

vim.diagnostic.config({
	signs = {
		text = {
			[severity.ERROR] = "",
			[severity.WARN] = "",
			[severity.INFO] = "",
			[severity.HINT] = "",
		},
	},
	virtual_text = { prefix = " " },
})

-- ============================================================================
-- Autocommands
-- ============================================================================
vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("YankHighlight", { clear = true }),
	callback = function()
		vim.hl.on_yank({ timeout = 200 })
	end,
})

-- ============================================================================
-- Keymap helper
-- ============================================================================
local function km(mode, keys, action, desc)
	vim.keymap.set(mode, keys, action, {
		noremap = true,
		silent = true,
		desc = desc or "",
	})
end

-- ============================================================================
-- Keymaps: editing
-- ============================================================================
km("i", "jk", "<esc>")
km("i", "<c-l>", "<C-o>A")
km("v", "<Tab>", ">gv")
km("v", "<S-Tab>", "<gv")

-- ============================================================================
-- Keymaps: navigation and windows
-- ============================================================================
km("n", "<Esc><Esc>", ":nohlsearch<CR>")
km("n", "<leader>a", "gg<S-v>G")
km("n", "<C-u>", "<C-u>zz")
km("n", "<C-d>", "<C-d>zz")
km("n", "ss", ":split<Return><C-w>w")
km("n", "sv", ":vsplit<Return><C-w>w")
km("n", "<C-h>", "<C-w>h")
km("n", "<C-j>", "<C-w>j")
km("n", "<C-k>", "<C-w>k")
km("n", "<C-l>", "<C-w>l")

-- ============================================================================
-- Plugins
-- ============================================================================
local function gh(repo)
	return { src = "https://github.com/" .. repo }
end

vim.pack.add({
	gh("nvim-lua/plenary.nvim"),
	gh("saghen/blink.lib"),
	gh("nvchad/base46"),
	gh("nvim-telescope/telescope.nvim"),
	gh("saghen/blink.cmp"),
	gh("neovim/nvim-lspconfig"),
	gh("mason-org/mason.nvim"),
	gh("mason-org/mason-lspconfig.nvim"),
	gh("WhoIsSethDaniel/mason-tool-installer.nvim"),
	gh("nvzone/volt"),
	gh("nvzone/floaterm"),
	gh("nvim-tree/nvim-web-devicons"),
	gh("NvChad/ui"),
	gh("nvim-tree/nvim-tree.lua"),
	gh("lukas-reineke/indent-blankline.nvim"),
	gh("lewis6991/gitsigns.nvim"),
	gh("windwp/nvim-autopairs"),
	gh("stevearc/conform.nvim"),
	gh("esmuellert/codediff.nvim"),
})

-- ============================================================================
-- Theme (base46)
-- ============================================================================
vim.g.base46_cache = vim.fn.stdpath("data") .. "/base46_cache/"
vim.fn.mkdir(vim.g.base46_cache, "p")

if vim.fn.readdir(vim.g.base46_cache)[1] == nil then
	require("base46").compile()
end

for _, file in ipairs(vim.fn.readdir(vim.g.base46_cache)) do
	dofile(vim.g.base46_cache .. file)
end

-- ============================================================================
-- Telescope
-- ============================================================================
local telescope_builtin = require("telescope.builtin")

require("telescope").setup({
	defaults = {
		layout_strategy = "horizontal",
		layout_config = {
			prompt_position = "top",
			preview_width = 0.5,
			width = 0.8,
			height = 0.6,
		},
		sorting_strategy = "ascending",
		file_ignore_patterns = { "^%.git/" },
		vimgrep_arguments = {
			"rg",
			"--color=never",
			"--no-heading",
			"--with-filename",
			"--line-number",
			"--column",
			"--smart-case",
			"--hidden",
			"--glob=!.git/",
		},
	},
	pickers = {
		find_files = {
			hidden = true,
			find_command = {
				"rg",
				"--files",
				"--hidden",
				"--glob=!.git/",
			},
		},
	},
})

km("n", "<C-p>", telescope_builtin.find_files)
km("n", "<C-g>", telescope_builtin.live_grep)
km("n", "<leader>fb", telescope_builtin.buffers)
km("n", "<leader>fs", telescope_builtin.resume)

-- ============================================================================
-- Completion (blink.cmp)
-- ============================================================================
require("blink.cmp").setup({
	keymap = {
		preset = "default",
		["<CR>"] = { "accept", "fallback" },
		["<Tab>"] = { "snippet_forward", "fallback" },
		["<S-Tab>"] = { "snippet_backward", "fallback" },
		["<C-k>"] = { "show_signature", "hide_signature", "fallback" },
		["<C-u>"] = { "scroll_documentation_up", "fallback" },
		["<C-d>"] = { "scroll_documentation_down", "fallback" },
		["<C-p>"] = { "select_prev", "fallback_to_mappings" },
		["<C-n>"] = { "select_next", "fallback_to_mappings" },
	},

	completion = {
		menu = {
			border = "rounded",
			draw = {
				padding = 1,
				columns = {
					{ "label", "label_description", gap = 1 },
					{ "kind_icon", "kind", gap = 1 },
				},
				components = {
					label = { width = { fill = true, max = 60 } },
				},
			},
		},
		documentation = {
			auto_show = false,
			auto_show_delay_ms = 200,
		},
	},

	signature = {
		enabled = false,
		trigger = {
			enabled = false,
			show_on_keyword = false,
			show_on_trigger_character = false,
			show_on_insert = false,
			show_on_insert_on_trigger_character = false,
		},
		window = {
			treesitter_highlighting = true,
			show_documentation = false,
		},
	},

	appearance = { use_nvim_cmp_as_default = true },
	fuzzy = { implementation = "prefer_rust" },

	sources = {
		default = { "lsp", "path", "snippets", "buffer" },
		providers = {
			snippets = {
				opts = {
					friendly_snippets = true,
					search_paths = { vim.fn.stdpath("config") .. "/snippets" },
				},
			},
		},
	},
})

-- ============================================================================
-- Statusline (nvchad)
-- ============================================================================
vim.o.statusline = "%!v:lua.require('nvchad.stl.default')()"
vim.o.showmode = false
vim.o.laststatus = 3

require("nvchad.stl.utils").autocmds()

-- ============================================================================
-- LSP + Mason
-- ============================================================================
local LSP_SERVERS = {
	lua_ls = {
		Lua = {
			workspace = { library = vim.api.nvim_get_runtime_file("lua", true) },
		},
	},
	bashls = {},
	clangd = {},
	rust_analyzer = {},
	terraform = {},
	gopls = {},
	vtsls = {},
}

local FORMATTERS = { "stylua" }

require("mason").setup()
require("mason-lspconfig").setup()
require("mason-tool-installer").setup({
	ensure_installed = vim.list_extend(vim.tbl_keys(LSP_SERVERS), FORMATTERS),
})

local function lsp_on_attach(_, bufnr)
	vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Go to definition" })
	vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = bufnr, desc = "Hover docs" })
	vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, { buffer = bufnr, desc = "Signature help" })
	km("n", "[d", function()
		vim.diagnostic.jump({ count = -1 })
	end, "Previous diagnostic")
	km("n", "]d", function()
		vim.diagnostic.jump({ count = 1 })
	end, "Next diagnostic")
	km("n", "<C-e>", vim.diagnostic.open_float, "Line diagnostics")
	km("n", "<leader>q", vim.diagnostic.setloclist, "Diagnostics to loclist")
end

for server, settings in pairs(LSP_SERVERS) do
	vim.lsp.config(server, {
		settings = settings,
		on_attach = lsp_on_attach,
	})
end

-- ============================================================================
-- Floating terminal
-- ============================================================================
require("floaterm").setup({
	terminals = {
		{ name = "Terminal" },
	},
	border = false,
	size = { h = 80, w = 90 },
	mappings = { sidebar = nil, term = nil },
})

km({ "n", "t" }, "<C-\\>", "<cmd>FloatermToggle<cr>", "Toggle floating terminal")

-- ============================================================================
-- Tabufline (buffer tabs)
-- ============================================================================
require("nvchad.tabufline.lazyload")

local tabufline = require("nvchad.tabufline")
km("n", "<Tab>", tabufline.next, "Next buffer")
km("n", "<S-Tab>", tabufline.prev, "Previous buffer")
km("n", "<C-w>", tabufline.close_buffer, "Close current buffer")

-- ============================================================================
-- Indent guides
-- ============================================================================
require("ibl").setup({
	indent = { char = "│" },
	scope = { show_start = false, show_end = false },
	exclude = {
		filetypes = {
			"help",
			"NvimTree",
			"nvdash",
			"nvcheatsheet",
			"terminal",
			"lazy",
			"mason",
			"TelescopePrompt",
			"TelescopeResults",
		},
	},
})

-- ============================================================================
-- Gitsigns
-- ============================================================================
require("gitsigns").setup({
	on_attach = function(bufnr)
		local gs = require("gitsigns")
		km("n", "]c", function()
			if vim.wo.diff then
				return "]c"
			end
			vim.schedule(function()
				gs.nav_hunk("next")
			end)
			return "<Ignore>"
		end, "Next hunk")
		km("n", "[c", function()
			if vim.wo.diff then
				return "[c"
			end
			vim.schedule(function()
				gs.nav_hunk("prev")
			end)
			return "<Ignore>"
		end, "Previous hunk")
		km("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
		km("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
		km("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
		km("n", "<leader>hb", function()
			gs.blame_line({ full = true })
		end, "Blame line")
		km("n", "<leader>hd", gs.diffthis, "Diff this")
	end,
})

-- ============================================================================
-- Autopairs (treesitter-aware)
-- ============================================================================
require("nvim-autopairs").setup({
	check_ts = true,
	ts_config = { lua = { "string" }, javascript = { "template_string" } },
})

-- ============================================================================
-- File explorer
-- ============================================================================
require("nvim-tree").setup({
	disable_netrw = true,
	hijack_netrw = true,
	hijack_cursor = true,
	sync_root_with_cwd = true,
	view = {
		width = 30,
		side = "left",
		preserve_window_proportions = true,
	},
	renderer = {
		root_folder_label = false,
		highlight_git = "none",
		indent_markers = { enable = true },
		icons = {
			glyphs = {
				git = { unmerged = "" },
			},
		},
	},
	filters = { dotfiles = false },
	git = { enable = true },
})

km("n", "<leader>e", "<cmd>NvimTreeToggle<cr>", "Toggle file explorer")

-- ============================================================================
-- Formatter (conform.nvim)
-- ============================================================================
require("conform").setup({
	formatters_by_ft = {
		lua = { "stylua" },
		rust = { "rustfmt" },
	},
	format_on_save = {
		timeout_ms = 5000,
		lsp_format = "fallback",
	},
})

vim.o.formatexpr = "v:lua.require('conform').formatexpr()"

-- ============================================================================
-- Code diff
-- ============================================================================
require("codediff").setup({
	explorer = {
		auto_open_on_cursor = true,
	},
})

km("n", "<C-S-d>", "<cmd>CodeDiff<cr>", "Code diff")

-- ============================================================================
-- Claude Code (local module)
-- ============================================================================
vim.keymap.set("n", "<C-f>", function()
	require("claude-code").toggle()
end, { desc = "Claude Code floating terminal" })

vim.keymap.set("n", "gP", function()
	require("claude-code").copy_path()
end, { desc = "Copy current file path" })

vim.keymap.set({ "n", "x" }, "gp", function()
	require("claude-code").copy_path_with_position()
end, { desc = "Copy file path with range or position" })
