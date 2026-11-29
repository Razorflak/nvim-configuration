-- Run from the config directory: nvim --clean -l tests/lsp.lua
local configs, enabled = {}, {}
package.loaded["blink.cmp"] = {
	get_lsp_capabilities = function()
		return {}
	end,
}
vim.lsp.config = function(name, config)
	configs[name] = config
end
vim.lsp.enable = function(name)
	enabled[name] = true
end

dofile("lua/plugins/lsp.lua")[3].config()
assert(enabled.cssls and enabled.jsonls)

for _, server in ipairs({ "biome", "eslint" }) do
	local detected, root
	vim.fs.root = function(bufnr, files)
		assert(bufnr == 42)
		assert(vim.tbl_contains(files, server == "biome" and "biome.jsonc" or "eslint.config.cts"))
		return root
	end
	local function on_dir(value)
		detected = value
	end
	configs[server].root_dir(42, on_dir)
	assert(detected == nil, "Do not attach without a project config")
	root = "/tmp/project"
	configs[server].root_dir(42, on_dir)
	assert(detected == root, "Pass the project root to the LSP callback")
end
print("LSP config checks passed")
