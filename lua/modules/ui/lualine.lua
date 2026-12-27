local clients_lsp = function()
	local bufnr = vim.api.nvim_get_current_buf()

	local clients = vim.lsp.buf_get_clients(bufnr)
	if next(clients) == nil then
		return ''
	end

	local c = {}
	for _, client in pairs(clients) do
		table.insert(c, client.name)
	end

	return '🧪 ' .. table.concat(c, '|')
end

-- Load the colorscheme-derived "auto" theme and clear the middle section's
-- background. Lualine builds the separator (arrow) highlights from the theme
-- itself, so the transparency has to live here, not in a later :hi override.
local transparent_auto_theme = function()
	-- The outer arrows blend into StatusLine, so it must be cleared before
	-- lualine reads it (this runs on every setup, including ColorScheme reloads).
	for _, group in ipairs({ "StatusLine", "StatusLineNC" }) do
		vim.api.nvim_set_hl(0, group, { bg = "NONE", ctermbg = "NONE" })
	end

	local theme = require("lualine.utils.loader").load_theme("auto")
	for _, mode in pairs(theme) do
		if type(mode) == "table" and mode.c then
			mode.c.bg = "None"
		end
	end
	return theme
end

-- █          

return {
	'nvim-lualine/lualine.nvim',
	dependencies = { "echasnovski/mini.icons" },
	opts = {
		options = {
			icons_enabled = true,
			theme = transparent_auto_theme,
			component_separators = '',
			section_separators = { left = '', right = '' },
			disabled_filetypes = {
				-- statusline = { "NvimTree" },
				-- winbar = { "NvimTree" },
			},
			ignore_focus = {},
			always_divide_middle = true,
			globalstatus = true,
			refresh = {
				statusline = 100,
				tabline = 100,
				winbar = 100,
			}
		},
		sections = { -- 'diff', 'diagnostics'
			lualine_a = { { icon = "", "mode", right_padding = 1, separator = { left = '', right = '' } } },
			lualine_b = { { 'filename', separator = { right = '' } } },
			lualine_c = { { 'branch', icon = '󰊢', separator = { right = '' } } },
			lualine_x = {
				clients_lsp,
				'encoding',
				{
					function()
						local expandtab = vim.api.nvim_buf_get_option(0, 'expandtab')
						local tabsize = vim.api.nvim_buf_get_option(0, 'shiftwidth')
						if expandtab then
							return 'spaces: ' .. tabsize
						else
							return 'tabs: ' .. tabsize
						end
					end,
					-- Customize the color as needed, e.g., color = { bg = nil }
				}, 'filetype'
			},
			lualine_y = { { 'progress', separator = { left = '' } } },
			lualine_z = { { 'location', left_padding = 1, separator = { left = '', right = '' } } }
		},
		inactive_sections = {
			lualine_a = {},
			lualine_b = { 'branch' },
			lualine_c = { },
			lualine_x = { },
			lualine_y = { 'progress' },
			lualine_z = { 'location' }
		},
		tabline = {},
		winbar = {},
		inactive_winbar = {},
		extensions = {}
	},
	config = function(_, opts)
		require("lualine").setup(opts)
		vim.cmd("set laststatus=3")

		local hl = require("shared.highlights")
		hl.register_transparent({
			"StatusLine",
			"StatusLineNC",
			"TabLineFill",
			"TabLine",
		})
		hl.apply_transparent()
	end
}
