-- Rex config migrated from tmux (~/.tmux.conf), Herdr (~/.config/herdr/config.toml)
-- and Ghostty. Prefix in both tmux and Herdr: ctrl+space.

-- tmux
-- rex.bind("ctrl+space>ctrl+a", "pane.send_key", { key = "ctrl+space" }) -- ~/.tmux.conf:14 bind-key c-a send-prefix
rex.bind("ctrl+space>shift+r", "client.config.reload") -- ~/.tmux.conf:42
-- rex.bind("ctrl+space>s", "session.switch") -- ~/.tmux.conf:45
rex.bind("ctrl+space>c", "client.tab.new") -- ~/.tmux.conf:91
rex.bind("ctrl+space>-", "pane.split", { direction = "down" }) -- ~/.tmux.conf:92

-- Herdr
rex.bind("ctrl+h", "pane.focus", { direction = "left" }) -- config.toml:93
rex.bind("ctrl+j", "pane.focus", { direction = "down" }) -- config.toml:94
rex.bind("ctrl+k", "pane.focus", { direction = "up" }) -- config.toml:95
rex.bind("ctrl+l", "pane.focus", { direction = "right" }) -- config.toml:96
rex.bind("ctrl+space>shift+\\", "pane.split", { direction = "right" }) -- config.toml:100 (wins over ~/.tmux.conf:93)

-- Window (tab) cycling, like tmux next-window / previous-window
rex.bind("ctrl+space>n", "client.tab.next")
rex.bind("ctrl+space>p", "client.tab.previous")

-- Zoom toggle, like tmux resize-pane -Z
rex.bind("ctrl+space>z", "pane.zoom")
