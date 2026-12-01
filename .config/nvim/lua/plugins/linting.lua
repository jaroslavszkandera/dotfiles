return {
	{
		"mfussenegger/nvim-lint",
		event = { "BufReadPre", "BufNewFile" },
		config = function()
			local lint = require("lint")

			lint.linters_by_ft = {
				-- cpp = { "cpplint" }, -- not ready for this
			}

			local sarif = require("lint.parser").for_sarif()
			lint.linters.checkstyle.parser = function(output, bufnr, cwd)
				return sarif((output:gsub('"file:/([^/])', '"file:///%1')), bufnr, cwd)
			end

			local function java_linters()
				local file = vim.api.nvim_buf_get_name(0)
				local names = {}
				local checkstyle = vim.fs.find("checkstyle.xml", { upward = true, path = vim.fs.dirname(file) })[1]
				if checkstyle then
					lint.linters.checkstyle.config_file = checkstyle
					table.insert(names, "checkstyle")
				end
				local root = vim.fs.root(file, { "pom.xml", "build.gradle", "build.gradle.kts" })
				if root then
					for _, rel in ipairs({
						"pmd-ruleset.xml",
						"pmd.xml",
						"src/main/resources/pmd-ruleset.xml",
						"config/pmd/ruleset.xml",
					}) do
						if vim.uv.fs_stat(root .. "/" .. rel) then
							lint.linters.pmd.rulesets = root .. "/" .. rel
							table.insert(names, "pmd")
							break
						end
					end
				end
				return names
			end

			local function try_lint()
				lint.try_lint()
				if vim.bo.filetype == "java" then
					lint.try_lint(java_linters())
				end
			end

			local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

			vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
				group = lint_augroup,
				callback = try_lint,
			})

			vim.keymap.set("n", "<leader>l", try_lint, { desc = "Trigger linting for current file" })
		end,
	},
}
