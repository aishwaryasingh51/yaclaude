--- @sync entry
--- claude-enter.yazi — Enter key handler for yc.
--- Ensures Enter navigates into directories (not open in editor).
--- Claude launch is handled entirely by yc() reading the cwd-file on exit.

local function entry()
	local h = cx.active.current.hovered
	if not h then return end
	if h.cha.is_dir then
		local path = tostring(h.url)
		if path:sub(-1) ~= "/" then path = path .. "/" end
		local f = io.open(path .. "CLAUDE.md", "r")
		if f then
			f:close()
			local out = io.open(os.getenv("HOME") .. "/.yazi_last_dir", "w")
			if out then
				out:write(tostring(h.url))
				out:close()
			end
			ya.emit("quit", {})
		else
			ya.emit("enter", {})
		end
	else
		ya.emit("open", { hovered = true })
	end
end

return { entry = entry }
