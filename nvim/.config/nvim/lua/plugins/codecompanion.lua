local M = {}

M.spec = {
	{ src = "https://www.github.com/olimorris/codecompanion.nvim" },
	-- Dependencies
	{ src = "https://github.com/zbirenbaum/copilot.lua" },
	{ src = "https://github.com/nvim-lua/plenary.nvim" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter" },
}

-- Change this one value to switch the model everywhere
local adapter = { name = "copilot", model = "claude-sonnet-5.5" }

local safe_commands = {
	-- Code exploration
	"rg",
	"grep",
	"find",
	"fd",
	"cat",
	"head",
	"tail",
	"wc",
	"file",
	"stat",
	"realpath",

	-- General utilities
	"pwd",
	"which",
	"uname",
	"jq",
	"yq",

	-- Git
	"git status",
	"git diff",
	"git log",
	"git show",
	"git rev-parse",
	"git ls-files",
	"git blame",

	-- .NET
	"dotnet build",
	"dotnet test",
	"dotnet list",
	"dotnet sln list",
	"dotnet --info",
	"dotnet --list-sdks",
	"dotnet --list-runtimes",

	-- Azure
	"az bicep build",
	"az bicep lint",
	"az bicep version",
	"az account show",
	"az account list",
	"az deployment group what-if",
}

-- Copilot is only kept for authentication/token handling for CodeCompanion.
-- Everything user-facing (ghost text, panel, NES) is disabled.
local function setup_copilot()
	require("copilot").setup({
		panel = { enabled = false },
		suggestion = { enabled = false },
		nes = { enabled = false },
		filetypes = { ["*"] = false },
		should_attach = function()
			return false
		end,
	})
end

-- The `agent` tool group ignores the main system prompt and supplies its own.
-- Wrap the built-in one and append our working guidelines from rules.md.
-- The file is read on every new chat, so edits apply without restarting Neovim.
local function make_agent_system_prompt()
	local rules_path = vim.fn.expand("~/.config/codecompanion/rules.md")
	local default_prompt = require("codecompanion.config").config.interactions.chat.tools.groups.agent.system_prompt

	return function(group, ctx)
		local prompt = default_prompt(group, ctx)
		local ok, lines = pcall(vim.fn.readfile, rules_path)
		if not ok or #lines == 0 then
			return prompt
		end
		return prompt .. "\n<workingGuidelines>\n" .. table.concat(lines, "\n") .. "\n</workingGuidelines>"
	end
end

-- Native autocomplete in the chat buffer (#, /, @ triggers).
-- CodeCompanion sets 'omnifunc' itself; 'complete' needs "o" so autocomplete uses it.
local function setup_chat_autocomplete()
	vim.api.nvim_create_autocmd("FileType", {
		group = vim.api.nvim_create_augroup("codecompanion_autocomplete", { clear = true }),
		pattern = "codecompanion",
		callback = function()
			vim.opt_local.complete = "o"
			vim.opt_local.autocomplete = true
		end,
	})
end

local function setup_keymaps()
	local keymaps = {
		{ { "n", "v" }, "<leader>cp", "<cmd>CodeCompanionActions<cr>", "Actions" },
		{ { "n", "v" }, "<leader>cc", "<cmd>CodeCompanionChat Toggle<cr>", "Toggle chat" },
		{ "v", "<leader>cs", "<cmd>CodeCompanionChat Add<cr>", "Add selection to chat" },
		{ { "n", "v" }, "<leader>ci", ":CodeCompanion ", "Inline prompt" },
	}

	for _, km in ipairs(keymaps) do
		vim.keymap.set(km[1], km[2], km[3], { desc = "CodeCompanion: " .. km[4] })
	end
end

function M.setup()
	setup_copilot()

	require("codecompanion").setup({
		interactions = {
			chat = {
				adapter = adapter,
				tools = {
					opts = { approval_mode = "auto" },
					["run_command"] = { opts = { safe_commands = safe_commands } },
					groups = {
						agent = { system_prompt = make_agent_system_prompt() },
					},
				},
			},
			inline = { adapter = adapter },
		},
		display = {
			chat = {
				window = {
					layout = "float",
					border = "rounded",
					height = 0.9,
					width = 0.9,
					opts = {
						number = false,
						relativenumber = false,
						signcolumn = "no",
						foldcolumn = "0",
					},
				},
			},
		},
	})

	setup_chat_autocomplete()
	setup_keymaps()
end

return M
