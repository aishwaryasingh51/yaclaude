require("claude-mark"):setup()

-- Replace ~ with home icon in the header CWD display (same as main config)
local HOME_ICON = "\xef\x80\x95" -- Nerd Font  (U+F015)
Header.cwd = function(self)
	local max = self._area.w - self._right_width
	if max <= 0 then return "" end
	local s = ya.readable_path(tostring(self._current.cwd)) .. self:flags()
	s = s:gsub("^~/", HOME_ICON .. " / ")
	s = s:gsub("^~$", HOME_ICON)
	return ui.Span(ui.truncate(s, { max = max, rtl = true })):style(th.mgr.cwd)
end
