-- Keep the ssh pane next to this sidebar in the same directory (see plugins/pane-sync.yazi)
ps.sub("cd", function()
	ya.emit("plugin", { "pane-sync", "cd" })
end)
