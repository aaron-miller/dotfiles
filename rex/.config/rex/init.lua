-- Rex keys follow tmux/.tmux.conf. The prefix is ctrl+a, as in tmux.

-- ctrl+hjkl moves between Rex panes. When the focused pane runs Neovim or Vim,
-- the key goes to the editor instead, which moves between its own splits and
-- calls `rex focus` at the edge (see nvim/.config/nvim/lua/config/keymaps.lua).
local terminal_block = "com.superlogical.terminal"

-- Matches the editor names tmux's vim-tmux-navigator matches.
local function is_vim_name(name)
  name = (name or ""):match("[^/]*$"):gsub("^g", ""):gsub("diff$", "")
  return name == "view" or name:match("^n?vim?x?$") ~= nil
end

local function is_vim(block_id)
  local p = rex.block.call(terminal_block, "process", { block_id = block_id })
  local fg = p and p.foreground
  if not fg then return false end
  return is_vim_name(fg.argv0) or is_vim_name(fg.name)
end

local function navigate(direction)
  return function(ctx)
    if is_vim(ctx.block_id) then return false end
    rex.session.focus_direction{ session_id = ctx.session_id, direction = direction }
    return true
  end
end

rex.bind("ctrl+h", navigate("left"))
rex.bind("ctrl+j", navigate("down"))
rex.bind("ctrl+k", navigate("up"))
rex.bind("ctrl+l", navigate("right"))

local terminal = "com.superlogical.terminal.shell"

-- Opens a floating terminal running `command`, in the focused pane's directory.
local function popup(command)
  return function(ctx)
    local pwd = rex.block.call("com.superlogical.terminal", "pwd", { block_id = ctx.block_id })
    rex.session.new_layer{
      session_id = ctx.session_id,
      bounds = { 0.075, 0.075, 0.85, 0.85 },
      focus = true,
      layout = rex.layout.block{
        flavor = terminal,
        options = { command = command, cwd = pwd and pwd.pwd },
      },
    }
    return true
  end
end

rex.bind("ctrl+a>g", popup({ "lazygit" }))
rex.bind("ctrl+a>o", popup({ "opencode" }))
rex.bind("ctrl+a>shift+p", popup({ "pi" }))
rex.bind("ctrl+a>t", popup({ "zsh" }))

-- Windows (tabs)
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("alt+0", "client.tab.goto", { index = 10 })
for i = 1, 9 do
  rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
  rex.bind("alt+" .. i, "client.tab.goto", { index = i })
end

-- Panes
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>[", "pane.copy_mode.enter")
rex.bind("ctrl+a>f", "pane.go_to")

rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

rex.bind("ctrl+a>shift+h", "pane.resize", { direction = "left" })
rex.bind("ctrl+a>shift+j", "pane.resize", { direction = "down" })
rex.bind("ctrl+a>shift+k", "pane.resize", { direction = "up" })
rex.bind("ctrl+a>shift+l", "pane.resize", { direction = "right" })

-- Sessions and config
rex.bind("ctrl+a>space", "session.switch")
rex.bind("ctrl+a>shift+r", "client.config.reload")
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Pick a project in ~/src and open it as a tab in the current session.
rex.action{
  name = "src_window",
  title = "Open Project in ~/src as Tab",
  run = function(ctx)
    local out = rex.exec({ "find", os.getenv("HOME") .. "/src", "-mindepth", "1", "-maxdepth", "1", "-type", "d" })
    if not out or not out.ok then return nil end
    local items = {}
    for dir in out.stdout:gmatch("[^\n]+") do
      table.insert(items, { id = dir, title = dir:match("[^/]+$") })
    end
    local dir = rex.ui.pick{ title = "Project", items = items }
    if not dir then return nil end
    return rex.session.new_window{
      session_id = ctx.session_id,
      layout = rex.layout.block{
        flavor = terminal,
        options = { cwd = dir },
      },
    }
  end,
}
rex.bind("ctrl+a>-", "src_window")
