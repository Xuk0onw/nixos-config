---@class utils.editor
local M = {}

-- Root detection markers
local root_patterns = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml" }

--- Get the current working directory
---@return string
local function get_cwd()
	return vim.uv.cwd() or vim.fn.getcwd()
end

--- Normalize a path (resolve symlinks, ensure consistent format)
---@param path string
---@return string
local function normalize(path)
	if path:sub(1, 1) == "~" then
		path = vim.fn.expand(path)
	end
	path = vim.uv.fs_realpath(path) or path
	return path:gsub("/$", "")
end

--- Find the project root directory
---@return string
local function get_root()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		path = get_cwd()
	end
	path = vim.fs.dirname(path)

	local root = vim.fs.find(root_patterns, { path = path, upward = true })[1]
	if root then
		return normalize(vim.fs.dirname(root))
	end

	return normalize(get_cwd())
end

--- Check if a file exists
---@param filepath string
---@return boolean
local function file_exists(filepath)
	local stat = vim.uv.fs_stat(filepath)
	return stat ~= nil and stat.type == "file"
end

--- Open package.json in a floating window with 80% width and height
function M.open_package_json()
	local root = get_root()
	local package_json = root .. "/package.json"

	if not file_exists(package_json) then
		vim.notify("package.json not found in project root: " .. root, vim.log.levels.WARN)
		return
	end

	-- Calculate 80% dimensions
	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor(vim.o.lines * 0.8)

	-- Center the window
	local col = math.floor((vim.o.columns - width) / 2)
	local row = math.floor((vim.o.lines - height) / 2)

	-- Create buffer and load file
	local buf = vim.fn.bufadd(package_json)
	vim.fn.bufload(buf)

	-- Create floating window
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		col = col,
		row = row,
		style = "minimal",
		border = "rounded",
		title = " package.json ",
		title_pos = "center",
	})

	-- Set window options
	vim.wo[win].winblend = 0
	vim.wo[win].cursorline = true

	-- Close on q or <Esc>
	vim.keymap.set("n", "q", function()
		vim.api.nvim_win_close(win, true)
	end, { buffer = buf, silent = true })
	vim.keymap.set("n", "<Esc>", function()
		vim.api.nvim_win_close(win, true)
	end, { buffer = buf, silent = true })
end

--- Copy selected lines as a Markdown codeblock with filename and line number
function M.copy_as_codeblock()
	local start_line = vim.fn.line("'<")
	local end_line = vim.fn.line("'>")
	local lines = vim.api.nvim_buf_get_lines(0, start_line - 1, end_line, false)

	local filepath = vim.api.nvim_buf_get_name(0)
	if filepath == "" then
		vim.notify("Buffer has no file name", vim.log.levels.WARN)
		return
	end

	local root = get_root()
	local relative = filepath:sub(#root + 2)
	local ft_to_lang = {
		typescriptreact = "tsx",
		javascriptreact = "jsx",
		typescript = "ts",
		javascript = "js",
	}
	local lang = ft_to_lang[vim.bo.filetype] or vim.bo.filetype

	local result = {}
	table.insert(result, "```" .. lang .. ' filename="' .. relative .. '" line=' .. start_line)
	for _, line in ipairs(lines) do
		table.insert(result, line)
	end
	table.insert(result, "```")

	local text = table.concat(result, "\n")
	vim.fn.setreg("+", text)
	vim.notify("Copied " .. #lines .. " lines as codeblock", vim.log.levels.INFO)
end

--- Delete all listed buffers that are not shown in any window
function M.delete_hidden_buffers()
	local visible_bufs = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		visible_bufs[vim.api.nvim_win_get_buf(win)] = true
	end

	local deleted = 0
	local skipped = 0
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].buflisted and not visible_bufs[buf] then
			if vim.bo[buf].modified then
				skipped = skipped + 1
			else
				vim.api.nvim_buf_delete(buf, {})
				deleted = deleted + 1
			end
		end
	end

	local msg = "Deleted " .. deleted .. " hidden buffer" .. (deleted == 1 and "" or "s")
	if skipped > 0 then
		msg = msg .. " (" .. skipped .. " skipped, unsaved changes)"
	end
	vim.notify(msg, vim.log.levels.INFO)
end

--- Enable or disable the current buffer's formatter
function M.toggle_formatter()
	local bufnr = vim.api.nvim_get_current_buf()
	local disabled = vim.b[bufnr].disable_autoformat

	if disabled then
		vim.b[bufnr].disable_autoformat = false
		vim.notify("Formatter enabled for this buffer", vim.log.levels.INFO)
	else
		vim.b[bufnr].disable_autoformat = true
		vim.notify("Formatter disabled for this buffer", vim.log.levels.WARN)
	end
end

function M.project_dir()
	local terminal = vim.b.snacks_terminal
	if terminal and terminal.cwd then
		return terminal.cwd
	end
	local explorer = Snacks.picker.get({ source = "explorer" })[1]
	if explorer and explorer:is_focused() then
		return explorer:cwd()
	end
	local buf = vim.api.nvim_get_current_buf()
	if vim.bo[buf].buftype ~= "" then
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			local candidate = vim.api.nvim_win_get_buf(win)
			if vim.bo[candidate].buftype == "" and vim.api.nvim_buf_get_name(candidate) ~= "" then
				buf = candidate
				break
			end
		end
	end
	local file = vim.api.nvim_buf_get_name(buf)
	if vim.bo[buf].buftype ~= "" or file == "" then
		return vim.fn.getcwd()
	end
	local dir = vim.fn.isdirectory(file) == 1 and file or vim.fs.dirname(file)
	return Snacks.git.get_root(dir) or dir
end

function M.toggle_terminal()
	Snacks.terminal(nil, { cwd = M.project_dir() })
end

function M.toggle_explorer()
	local cwd = M.project_dir()
	local explorer = Snacks.picker.get({ source = "explorer" })[1]
	if explorer and explorer:cwd() ~= cwd then
		explorer:set_cwd(cwd)
		explorer:find()
		explorer:focus()
		return
	end
	Snacks.explorer({ cwd = cwd })
end

function M.setup_focus_scroll()
	for _, direction in ipairs({ "Up", "Down", "Left", "Right" }) do
		local key = "<ScrollWheel" .. direction .. ">"
		vim.keymap.set({ "n", "v", "i", "t" }, key, function()
			if vim.fn.getmousepos().winid == vim.api.nvim_get_current_win() then
				return key
			end
			local cursor = vim.api.nvim_win_get_cursor(0)
			local pos = vim.fn.screenpos(vim.api.nvim_get_current_win(), cursor[1], cursor[2] + 1)
			if pos.row > 0 and pos.col > 0 then
				-- Re-send inside the focused pane so terminal apps receive native mouse events.
				vim.schedule(function()
					vim.api.nvim_input_mouse("wheel", direction:lower(), "", 0, pos.row - 1, pos.col - 1)
				end)
			end
			return ""
		end, { expr = true, desc = "Scroll focused pane" })
	end
end

function M.switch_terminal()
	local target_type = vim.bo.buftype == "terminal" and "" or "terminal"
	local wins = vim.api.nvim_tabpage_list_wins(0)
	local previous = vim.fn.win_getid(vim.fn.winnr("#"))
	if previous ~= 0 then
		table.insert(wins, 1, previous)
	end
	for _, win in ipairs(wins) do
		local buf = vim.api.nvim_win_get_buf(win)
		if vim.bo[buf].buftype == target_type and vim.api.nvim_win_get_config(win).relative == "" then
			vim.api.nvim_set_current_win(win)
			if target_type == "terminal" then
				vim.cmd.startinsert()
			end
			return
		end
	end
end

function M.yank_relative_path_with_line()
	local path = vim.fn.expand("%:.") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

function M.yank_absolute_path_with_line()
	local path = vim.fn.expand("%:p") .. "#L" .. vim.fn.line(".")
	vim.fn.setreg("+", path)
	vim.notify("Yanked: " .. path, vim.log.levels.INFO)
end

return M
