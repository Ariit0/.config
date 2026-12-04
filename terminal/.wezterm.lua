-- Pull in the wezterm API
local wezterm = require 'wezterm'

-- This will hold the configuration.
local config = wezterm.config_builder()

local is_windows = os.getenv("OS") and os.getenv("OS"):lower():find("windows")
local is_macos = wezterm.target_triple:lower():find("darwin") ~= nil

-- For example, changing the initial geometry for new windows:
config.initial_cols = 120
config.initial_rows = 28

-- ui.
config.max_fps = 144
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.window_decorations = 'RESIZE'
config.font = wezterm.font_with_fallback({ "Hack", "JetBrains Mono" }) -- JetBrains Mono ships with WezTerm, used if Hack is missing
config.font_size = 16
config.color_scheme = 'Dracula'
-- Tab bar in Dracula colours to match the colour scheme
local dracula = { bg = '#282a36', line = '#44475a', fg = '#f8f8f2', comment = '#6272a4', purple = '#bd93f9' }
config.window_frame = {
  font = wezterm.font_with_fallback({ { family = "Hack", weight = "Bold" }, { family = "JetBrains Mono", weight = "Bold" } }),
  active_titlebar_bg = dracula.bg,
  inactive_titlebar_bg = dracula.bg,
}
config.colors = {
  tab_bar = {
    inactive_tab_edge = dracula.bg,
    active_tab = { bg_color = dracula.purple, fg_color = dracula.bg },
    inactive_tab = { bg_color = dracula.line, fg_color = dracula.fg },
    inactive_tab_hover = { bg_color = dracula.comment, fg_color = dracula.fg },
    new_tab = { bg_color = dracula.bg, fg_color = dracula.fg },
    new_tab_hover = { bg_color = dracula.comment, fg_color = dracula.fg },
  },
}

config.window_background_opacity = 0.85

-- Open every window in tmux, attaching to the "main" session if it's already running.
-- Falls back to a plain shell if tmux isn't installed.
local tmux = 'command -v tmux >/dev/null && exec tmux new -A -s main || exec "$SHELL" -l'
config.default_prog = { os.getenv('SHELL') or '/bin/bash', '-lc', tmux }

if is_macos then
  config.macos_window_background_blur = 25
elseif is_windows then
  config.window_background_opacity = 0.60 -- Acrylic looks better slightly more opaque
  config.win32_system_backdrop = 'Acrylic'
  config.default_prog = { 'wsl.exe', '--cd', '~', '--', 'bash', '-lc', tmux } -- always open the default WSL distro
  -- No title bar on Windows, so keep the tab bar visible as the drag handle, with min/max/close buttons in it
  config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
  config.hide_tab_bar_if_only_one_tab = false
end



-- Finally, return the configuration to wezterm:
return config
