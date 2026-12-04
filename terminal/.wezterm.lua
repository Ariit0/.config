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
config.font = wezterm.font("Hack", { weight = "Regular" })
config.font_size = 16
config.color_scheme = 'Dracula'
config.window_frame = {
  font = wezterm.font("Hack", { weight = "Bold" })
}

config.window_background_opacity = 0.85

if is_macos then
  config.macos_window_background_blur = 25
elseif is_windows then
  config.window_background_opacity = 0.60 -- Acrylic looks better slightly more opaque
  config.win32_system_backdrop = 'Acrylic'
  config.default_prog = { 'wsl.exe', '--cd', '~' } -- always open the default WSL distro
  -- No title bar on Windows, so keep the tab bar visible as the drag handle, with min/max/close buttons in it
  config.window_decorations = 'INTEGRATED_BUTTONS|RESIZE'
  config.hide_tab_bar_if_only_one_tab = false
end



-- Finally, return the configuration to wezterm:
return config
