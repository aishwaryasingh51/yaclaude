--- claude-mark.yazi
--- Synchronous CLAUDE.md detection — no async fetcher, no pending tasks.
--- Checks for CLAUDE.md inside render callbacks with an in-memory cache
--- so that ya.emit("quit") fires immediately with no confirmation prompt.

local ORANGE    = "#c15f3c"
local ON_ORANGE = "#1e1c1a"   -- dark text on orange background
local BADGE     = "\xef\x83\xa7"  -- U+F0E7  nf-fa-bolt

local function setup(_, opts)
	opts = opts or {}
	local cache = {}  -- url-string → boolean, lives for the session

	local function is_project(url)
		local key = tostring(url)
		if cache[key] == nil then
			local path = key
			if path:sub(-1) ~= "/" then path = path .. "/" end
			local f = io.open(path .. "CLAUDE.md", "r")
			cache[key] = f ~= nil
			if f then f:close() end
		end
		return cache[key]
	end

	-- ── Right-side badge (Linemode, identical API to git.yazi) ─────────────
	Linemode:children_add(function(self)
		if not self._file.cha.is_dir then return ui.Line {} end
		if not is_project(self._file.url) then return ui.Line {} end

		if self._file.is_hovered then
			return ui.Line { " ", ui.Span(BADGE):style(ui.Style():fg(ON_ORANGE):bold()) }
		end
		return ui.Line { " ", ui.Span(BADGE):style(ui.Style():fg(ORANGE):bold()) }
	end, opts.order or 2000)

	-- ── Orange name + explicit orange bar on hover (Entity.redraw) ──────────
	local orig = Entity.redraw
	if type(orig) == "function" then
		Entity.redraw = function(self)
			local line = orig(self)
			if self._file.cha.is_dir and is_project(self._file.url) then
				if self._file.is_hovered then
					return line:style(ui.Style():fg(ON_ORANGE):bg(ORANGE):bold())
				end
				return line:style(ui.Style():fg(ORANGE):bold())
			end
			return line
		end
	end
end

return { setup = setup }
