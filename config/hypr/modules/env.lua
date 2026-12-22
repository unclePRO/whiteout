-- Environment variables. See https://wiki.hypr.land/configuring/core/environment-variables/
hl.env("XCURSOR_SIZE", "20")
hl.env("HYPRCURSOR_SIZE", "20")

-- Where whiteout-ice keeps the ice picture of terminals that were not opened with whiteout-terminal (kitty reads it).
local state = os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")
hl.env("WHITEOUT_ICE_CONF", state .. "/whiteout/ice.conf")

-- App colors, only inside Hyprland (your KDE Plasma session never sees these variables).
-- Qt apps take colors, font, icons and light/dark from the GTK settings (a plugin that comes with Qt).
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")

-- KDE apps such as Dolphin look for color schemes and defaults in these folders first.
-- (After `hyprctl reload` the variables already have our folder in front, so it is not added twice.)
local function put_first(name, folder, default)
    local now = os.getenv(name)
    if now == nil or now == "" then now = default end
    if now:sub(1, #folder) ~= folder then
        hl.env(name, folder .. ":" .. now)
    end
end
put_first("XDG_DATA_DIRS", state .. "/whiteout/hyprland/data", "/usr/local/share:/usr/share")
put_first("XDG_CONFIG_DIRS", state .. "/whiteout/hyprland/config", "/etc/xdg")

-- The mouse cursor of the current mode (dark on white, light on black). whiteout-apps changes it live.
local ok, colors = pcall(require, "whiteout-colors")
if ok and type(colors) == "table" and colors.cursor then
    hl.env("XCURSOR_THEME", colors.cursor)
end
