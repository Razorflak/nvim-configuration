return {
	{
		"stevearc/oil.nvim",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			local oil = require("oil")
			local copy_path_desc = "Copier le chemin absolu dans le presse-papiers"
			vim.api.nvim_create_user_command("OilCopyPath", function()
				local dir = oil.get_current_dir()
				local entry = dir and oil.get_cursor_entry()
				if entry then
					vim.fn.setreg("+", dir .. entry.name)
				end
			end, { desc = copy_path_desc })

			oil.setup({
				use_default_keymaps = false,
				default_file_explorer = true,
				watch_for_changes = true,
				delete_to_trash = true,
				columns = {
					"icon",
					"permissions",
					"size",
					"mtime",
				},
				keymaps = {
					["g?"] = "actions.show_help",
					["<CR>"] = "actions.select",
					["<C-s>"] = "actions.select_vsplit",
					["<C-v>"] = "actions.select_split",
					["<C-t>"] = "actions.select_tab",
					["<C-i>"] = "actions.preview",
					["<C-c>"] = "actions.close",
					["<C-r>"] = "actions.refresh",
					["-"] = "actions.parent",
					["_"] = "actions.open_cwd",
					["`"] = "actions.cd",
					["~"] = "actions.tcd",
					["gs"] = "actions.change_sort",
					["gy"] = { "<cmd>OilCopyPath<CR>", desc = copy_path_desc, mode = "n" },
					["gx"] = "actions.open_external",
					["g."] = "actions.toggle_hidden",
					["gt"] = "actions.toggle_trash",
					["<leader>sr"] = {
						desc = "GrugFar depuis le dossier Oil",
						callback = function()
							local path = vim.fn.expand("%")
							path = path:gsub("^oil://", "")

							require("grug-far").open({
								paths = { path },
								prefills = {
									paths = path,
								},
							})
						end,
					},
				},
				view_options = {
					show_hidden = true,
				},
				win_options = {
					winbar = "%#@attribute.builtin#%{substitute(v:lua.require('oil').get_current_dir(), '^' . $HOME, '~', '')}",
				},
				skip_confirm_for_simple_edits = true,
				git = {
					-- Return true to automatically git add/mv/rm files
					add = function(path)
						return false
					end,
					mv = function(src_path, dest_path)
						return false
					end,
					rm = function(path)
						return false
					end,
				},
			})

			-- Open parent directory in floating window
			vim.keymap.set("n", "<space>-", require("oil").toggle_float)
		end,
	},
}
