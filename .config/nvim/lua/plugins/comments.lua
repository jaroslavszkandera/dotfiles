vim.filetype.add({ extension = { slint = "slint" } })

vim.api.nvim_create_autocmd("FileType", {
	pattern = "slint",
	callback = function()
		vim.bo.commentstring = "// %s"
	end,
	desc = "Use // comments for slint",
})

return {
	{
		"folke/todo-comments.nvim",
		event = "VimEnter",
		dependencies = { "nvim-lua/plenary.nvim" },
		opts = { signs = false },
	},
}
