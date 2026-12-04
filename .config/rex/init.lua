local home = os.getenv("HOME")

-- Tabs for a new project, in order. An empty command is a plain shell.
local tabs = {
  { label = "agent", command = "claude" },
  { label = "shell", command = "" },
}

-- Pick a project, then switch to its session, creating it if needed.
rex.action{
  name = "project",
  title = "Open Project…",
  run = function()
    local code = home .. "/code/"
    local found = rex.exec({
      "find", code .. "personal", code .. "work", code .. "misc",
      "-mindepth", "1", "-maxdepth", "1", "-type", "d",
    })
    local items = {}
    for dir in found.stdout:gmatch("[^\n]+") do
      local group, name = dir:match("([^/]+)/([^/]+)$")
      table.insert(items, { id = dir, title = name, subtitle = group, icon = "folder" })
    end
    table.sort(items, function(a, b) return a.title < b.title end)

    local dir = rex.ui.pick{ title = "Open project", items = items }
    if not dir then return end

    local name = dir:match("[^/]+$")
    for _, session in ipairs(rex.call("session.list").sessions or {}) do
      if session.label == name then
        return rex.client.queue("session.select", { session_id = session.session_id })
      end
    end

    local windows = {}
    for _, tab in ipairs(tabs) do
      local options = { cwd = dir }
      -- Typed into a shell, so quitting the program leaves the tab open.
      if tab.command ~= "" then options.initial_input = tab.command .. "\r" end
      table.insert(windows, {
        window_label = tab.label,
        layout = rex.layout.block{
          flavor = "com.superlogical.terminal.shell",
          options = options,
        },
      })
    end
    local session, err = rex.call("session.create", { label = name, initial_windows = windows })
    if err then error(err, 0) end
    rex.client.queue("session.select", {
      session_id = session.session_id,
      window_id = session.initial_windows[1].window_id,
    })
  end,
}

rex.bind("cmd+o", "project")

-- Pick from `fc -rl 1` output and return the entry's number.
-- Called by the Ctrl+R widget in ~/.zshrc.
rex.action{
  name = "history",
  title = "Search Shell History",
  args = { entries = "string" },
  run = function(_, args)
    local items = {}
    for line in args.entries:gmatch("[^\n]+") do
      local number, command = line:match("^%s*(%d+)%*?%s+(.+)$")
      if number and #items < 2000 then
        table.insert(items, { id = number, title = command })
      end
    end
    local choice = rex.ui.pick{ title = "History", items = items }
    return choice and tonumber(choice)
  end,
}
