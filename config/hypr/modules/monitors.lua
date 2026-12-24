-- Monitors. See https://wiki.hypr.land/configuring/core/monitors/
-- "highrr" picks the highest refresh rate the panel offers (e.g. 144 Hz).
-- If the resolution looks lower than before, set it explicitly, e.g. mode = "WIDTHxHEIGHT@144".
hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "auto",
    scale    = 1.25,
})

-- Optional: "whiteout-battery on" writes a slower mode for the laptop screen here while you run on battery.
local state = os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")
local slow = io.open(state .. "/whiteout/battery-screen", "r")
if slow then
    for line in slow:lines() do
        local name, mode, scale = line:match("^([%w%-]+) (%d+x%d+@[%d%.]+) ([%d%.]+)$")
        if name then
            hl.monitor({ output = name, mode = mode, position = "auto", scale = tonumber(scale) })
        end
    end
    slow:close()
end
