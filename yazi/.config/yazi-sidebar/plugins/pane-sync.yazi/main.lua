--- Drives the Zellij ssh pane next to this yazi sidebar (YAZI_SSH_PANE, set by the ssh wrapper):
---   cd   → cd the remote shell to yazi's directory
---   open → open the hovered file in vim there (directories are entered as usual)
--- It only types when the remote shell sits at an empty prompt, so it never lands inside vim,
--- a running program or a half-typed command.

local pane = os.getenv("YAZI_SSH_PANE")

local state = ya.sync(function()
	local h = cx.active.current.hovered
	return tostring(cx.active.current.cwd.path), h and tostring(h.url.path), h and h.cha.is_dir
end)

-- sftp paths come back absolute ("/var/www"); an empty or relative one lives under ~
local function remote(p)
	if p == nil or p == "" or p == "." then return "~" end
	if p:sub(1, 1) ~= "/" then return "~/" .. p end
	return p
end

-- quote for the remote shell, keeping a leading ~ unquoted so it still expands
local function quote(p)
	local home, rest = p:match("^(~/?)(.*)$")
	if not home then rest = p end
	local q = rest == "" and "" or ("'" .. (rest:gsub("'", "'\\''")) .. "'")
	return (home or "") .. q
end

-- idle = the last non-blank line of the pane is a bare prompt ("$ " or "# ")
local function idle()
	local out = Command("zellij"):arg({ "action", "dump-screen", "--pane-id", pane }):stdout(Command.PIPED):output()
	if not out or not out.status.success then return false end
	local last = ""
	for line in out.stdout:gmatch("[^\n]+") do
		if line:match("%S") then last = line end
	end
	return last:match("^[%$#]%s*$") ~= nil
end

-- leading space keeps it out of the remote history (HISTCONTROL=ignorespace)
local function send(cmd)
	Command("zellij"):arg({ "action", "write-chars", "--pane-id", pane, " " .. cmd .. "\r" }):output()
end

return {
	entry = function(_, job)
		local action = job.args[1]
		local cwd, hovered, is_dir = state()
		if action == "open" and (is_dir or not hovered) then
			return ya.emit("enter", {})
		end
		if not pane then return end
		if action == "cd" then
			if idle() then send("cd " .. quote(remote(cwd))) end
		elseif action == "open" then
			if idle() then
				send("vim " .. quote(remote(hovered)))
			else
				ya.notify({ title = "pane-sync", content = "The ssh pane is busy; finish or exit what's running first.", timeout = 3 })
			end
		end
	end,
}
