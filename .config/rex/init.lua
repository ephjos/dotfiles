-- Rex config, migrated from ~/.tmux.conf and Ghostty configs.
-- cmd+k: kept on the Rex session picker by user decision (option 1).

-- From ~/.tmux.conf (prefix ctrl+a). The macOS Control/Command swap makes the
-- physical ^ keycap send Command, so the prefix is bound on cmd+a; the physical
-- ⌘ keycap sends Control, so ctrl+a sends the ctrl+a byte into the pane.
rex.bind("cmd+a>cmd+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("cmd+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("cmd+a>-", "pane.split", { direction = "down" })
rex.bind("cmd+a>r", "client.config.reload")
rex.bind("ctrl+left", "pane.focus", { direction = "left" })
rex.bind("ctrl+right", "pane.focus", { direction = "right" })
rex.bind("ctrl+up", "pane.focus", { direction = "up" })
rex.bind("ctrl+down", "pane.focus", { direction = "down" })
rex.bind("ctrl+shift+left", "pane.resize", { direction = "left" })
rex.bind("ctrl+shift+right", "pane.resize", { direction = "right" })
rex.bind("ctrl+shift+up", "pane.resize", { direction = "up" })
rex.bind("ctrl+shift+down", "pane.resize", { direction = "down" })
rex.bind("alt+0", "client.tab.goto", { index = 0 })
rex.bind("alt+1", "client.tab.goto", { index = 1 })
rex.bind("alt+2", "client.tab.goto", { index = 2 })
rex.bind("alt+3", "client.tab.goto", { index = 3 })
rex.bind("alt+4", "client.tab.goto", { index = 4 })
rex.bind("alt+5", "client.tab.goto", { index = 5 })
rex.bind("alt+6", "client.tab.goto", { index = 6 })
rex.bind("alt+7", "client.tab.goto", { index = 7 })
rex.bind("alt+8", "client.tab.goto", { index = 8 })
rex.bind("alt+9", "client.tab.goto", { index = 9 })
rex.bind("cmd+a>h", "pane.focus", { direction = "left" })
rex.bind("cmd+a>l", "pane.focus", { direction = "right" })
rex.bind("cmd+a>k", "pane.focus", { direction = "up" })
rex.bind("cmd+a>j", "pane.focus", { direction = "down" })
rex.bind("cmd+a>n", "client.tab.rename")
-- prefix + N renames the session (the name in the sidebar/status),
-- mirroring prefix + n for tabs
rex.bind("cmd+a>shift+n", "session.rename")
-- tmux default binding (no bind line in ~/.tmux.conf): prefix + c = new window
rex.bind("cmd+a>c", "client.tab.new")
-- tmux defaults (no bind lines in ~/.tmux.conf): prefix + digit selects that
-- window inside the current session
rex.bind("cmd+a>0", "client.tab.goto", { index = 0 })
rex.bind("cmd+a>1", "client.tab.goto", { index = 1 })
rex.bind("cmd+a>2", "client.tab.goto", { index = 2 })
rex.bind("cmd+a>3", "client.tab.goto", { index = 3 })
rex.bind("cmd+a>4", "client.tab.goto", { index = 4 })
rex.bind("cmd+a>5", "client.tab.goto", { index = 5 })
rex.bind("cmd+a>6", "client.tab.goto", { index = 6 })
rex.bind("cmd+a>7", "client.tab.goto", { index = 7 })
rex.bind("cmd+a>8", "client.tab.goto", { index = 8 })
rex.bind("cmd+a>9", "client.tab.goto", { index = 9 })

-- From Ghostty
rex.bind("alt+c", "pane.copy")
rex.bind("alt+v", "pane.paste")
-- cmd+letter keys send their control character to the pane,
-- as in the Ghostty config; cmd+h, cmd+m, cmd+q are macOS keys,
-- and cmd+k stays on the session picker, so those four are not bound.
rex.bind("ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("cmd+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("cmd+c", "pane.send_key", { key = "ctrl+c" })
rex.bind("cmd+d", "pane.send_key", { key = "ctrl+d" })
rex.bind("cmd+e", "pane.send_key", { key = "ctrl+e" })
rex.bind("cmd+f", "pane.send_key", { key = "ctrl+f" })
rex.bind("cmd+g", "pane.send_key", { key = "ctrl+g" })
rex.bind("cmd+i", "pane.send_key", { key = "ctrl+i" })
rex.bind("cmd+j", "pane.send_key", { key = "ctrl+j" })
rex.bind("cmd+l", "pane.send_key", { key = "ctrl+l" })
rex.bind("cmd+n", "pane.send_key", { key = "ctrl+n" })
rex.bind("cmd+o", "pane.send_key", { key = "ctrl+o" })
rex.bind("cmd+p", "pane.send_key", { key = "ctrl+p" })
rex.bind("cmd+r", "pane.send_key", { key = "ctrl+r" })
rex.bind("cmd+s", "pane.send_key", { key = "ctrl+s" })
rex.bind("cmd+t", "pane.send_key", { key = "ctrl+t" })
rex.bind("cmd+u", "pane.send_key", { key = "ctrl+u" })
rex.bind("cmd+v", "pane.send_key", { key = "ctrl+v" })
rex.bind("cmd+w", "pane.send_key", { key = "ctrl+w" })
rex.bind("cmd+x", "pane.send_key", { key = "ctrl+x" })
rex.bind("cmd+y", "pane.send_key", { key = "ctrl+y" })
rex.bind("cmd+z", "pane.send_key", { key = "ctrl+z" })
rex.bind("cmd+6", "pane.send_key", { key = "ctrl+6" })
