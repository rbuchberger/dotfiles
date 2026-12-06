-- Continue bullet lists on <CR> and o; <CR> on an empty bullet ends the list.
-- Done with mappings because the 'comments' route also makes J and gq treat
-- "- " as a comment leader, stripping or repeating it.
local bullet_pattern = "^(%s*[-*+]%s+)"

vim.keymap.set("i", "<CR>", function()
	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local line = vim.api.nvim_get_current_line()
	local marker = line:match(bullet_pattern)
	if not marker or col < #marker then
		vim.api.nvim_feedkeys(vim.keycode("<CR>"), "n", false)
		return
	end

	if line:match("^%s*[-*+]%s*$") then
		vim.api.nvim_buf_set_lines(0, row - 1, row, false, { "", "" })
		vim.api.nvim_win_set_cursor(0, { row + 1, 0 })
		return
	end

	local rest = line:sub(col + 1):gsub("^%s+", "")
	vim.api.nvim_buf_set_lines(0, row - 1, row, false, { line:sub(1, col), marker .. rest })
	vim.api.nvim_win_set_cursor(0, { row + 1, #marker })
end, { buffer = true })

vim.keymap.set("n", "o", function()
	local marker = vim.api.nvim_get_current_line():match(bullet_pattern)
	if not marker then
		return "o"
	end
	return "o<C-u>" .. marker
end, { buffer = true, expr = true })
