-- Every terminal gets a crack of its own in the glass.
--
-- The glass (assets/glass/whiteout.glsl, loaded by whiteout-ice) has to know which crack to draw in which window. Hyprland
-- hands it one number per window that can carry this: rounding_power, the shape of the corners. Its second and third
-- decimal say which crack: 2.000 = none, 2.001 to 2.064 = one of 16 shapes in one of 4 places. In the corners themselves
-- you cannot see such a small difference.
-- Only clean glass, without cracks:  whiteout-ice cracks off

local SHAPES = 16                         -- as many as whiteout-ice makes
-- 0, 1 = bottom right, 2, 3 = top right. Text starts on the left, and the bottom right stays empty the longest, so it
-- comes up most often.
local PLACES = { 0, 1, 0, 1, 0, 1, 2, 3 }
local CRACKED = { kitty = true }          -- which windows, by class (find a class with: hyprctl clients | grep class)

local state = (os.getenv("XDG_STATE_HOME") or ((os.getenv("HOME") or "") .. "/.local/state")) .. "/whiteout/"
local lately = {}                         -- the last few shapes, so two terminals side by side never look the same

local function switched_off()
    local file = io.open(state .. "no-cracks", "r")
    if file then
        file:close()
    end
    return file ~= nil
end

local function new_shape()
    while true do
        local shape, used = math.random(0, SHAPES - 1), false
        for _, other in ipairs(lately) do
            used = used or other == shape
        end
        if not used then
            table.insert(lately, 1, shape)
            lately[6] = nil
            return shape
        end
    end
end

-- whiteout-ice calls this for terminals that were open before the glass was there.
function whiteout_crack(window)
    if type(window) == "string" then
        window = hl.get_window("address:" .. window)
    end
    if not window or not CRACKED[window.class] or switched_off() then
        return
    end
    local corners = tonumber(hl.get_config("decoration.rounding_power")) or 2.0
    local code = PLACES[math.random(#PLACES)] * SHAPES + new_shape() + 1
    hl.dispatch(hl.dsp.window.set_prop({
        prop   = "rounding_power",
        value  = string.format("%.3f", math.floor(corners * 10 + 0.5) / 10 + code / 1000),
        window = "address:" .. window.address,
    }))
end

hl.on("window.open", whiteout_crack)
