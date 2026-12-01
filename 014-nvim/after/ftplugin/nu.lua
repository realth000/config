vim.b.custom_command_format_code_and_write = function ()
	-- Remember the cursor position to restore it after formatted.
	local cursor_pos = vim.api.nvim_win_get_cursor(0)
	if vim.fn.executable('nufmt') ~= 1 then
		return 'nufmt command not found'
	end

	vim.cmd('%! nufmt --stdin')
	vim.cmd('write')

	if cursor_pos ~= nil then
		vim.api.nvim_win_set_cursor(0, cursor_pos)
	end

	return nil
end
