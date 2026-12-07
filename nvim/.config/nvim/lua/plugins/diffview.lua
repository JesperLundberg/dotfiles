local M = {}

M.spec = {
	{ src = "https://github.com/sindrets/diffview.nvim" },
}

function M.setup()
	require("diffview").setup({})

	local function toggle_diffview()
		if next(require("diffview.lib").views) == nil then
			vim.cmd("DiffviewOpen")
		else
			vim.cmd("DiffviewClose")
		end
	end

	vim.keymap.set("n", "<leader>dv", toggle_diffview, { desc = "Diffview: Toggle review of all changes" })
	vim.keymap.set("n", "<leader>dh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Diffview: Current file history" })
end

return M
