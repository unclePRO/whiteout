-- Animations: short, snappy and clean. Nothing bounces, everything starts fast and settles softly.
-- Reference: https://wiki.hypr.land/configuring/core/animations/
--
-- Every speed below is in deciseconds (3 = 300 ms) and is multiplied by SPEED.
-- Feel it is too fast or too slow? Change only this number:  0.7 = snappier, 1.4 = relaxed, 0 would be instant.
local SPEED = 1.0

local function s(x) return x * SPEED end

hl.config({
    animations = {
        enabled = true,
    },
})

-- Curves. "out" curves are fast at the start and land softly, which is what makes things feel responsive.
hl.curve("outExpo",  { type = "bezier", points = { {0.16, 1},    {0.3, 1}    } })  -- opening, moving, switching
hl.curve("outQuart", { type = "bezier", points = { {0.25, 1},    {0.5, 1}    } })  -- fades, borders
hl.curve("inQuad",   { type = "bezier", points = { {0.11, 0},    {0.5, 0}    } })  -- closing: quick and out of the way
hl.curve("linear",   { type = "bezier", points = { {0, 0},       {1, 1}      } })
hl.curve("quick",    { type = "bezier", points = { {0.15, 0},    {0.1, 1}    } })

-- Windows: open with a small pop, close faster than they opened, glide when tiles rearrange.
hl.animation({ leaf = "global",        enabled = true, speed = s(10),  bezier = "default" })
hl.animation({ leaf = "windows",       enabled = true, speed = s(3),   bezier = "outExpo" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = s(3.2), bezier = "outExpo",  style = "popin 90%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = s(2.2), bezier = "inQuad",   style = "popin 92%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = s(3),   bezier = "outExpo" })

-- Fades and borders.
hl.animation({ leaf = "fade",          enabled = true, speed = s(2.5), bezier = "outQuart" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = s(2.5), bezier = "outQuart" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = s(1.8), bezier = "outQuart" })
hl.animation({ leaf = "fadeSwitch",    enabled = true, speed = s(2.5), bezier = "outQuart" })
hl.animation({ leaf = "fadeShadow",    enabled = true, speed = s(2.5), bezier = "outQuart" })
hl.animation({ leaf = "fadeDim",       enabled = true, speed = s(2.5), bezier = "outQuart" })
hl.animation({ leaf = "border",        enabled = true, speed = s(3),   bezier = "outQuart" })

-- Layers: the launcher, notifications, menus and the bar.
hl.animation({ leaf = "layers",        enabled = true, speed = s(2.8), bezier = "outExpo" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = s(2.8), bezier = "outExpo",  style = "popin 94%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = s(2),   bezier = "inQuad",   style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = s(2.5), bezier = "outQuart" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = s(1.8), bezier = "outQuart" })
hl.animation({ leaf = "fadePopupsIn",  enabled = true, speed = s(2.2), bezier = "outQuart" })
hl.animation({ leaf = "fadePopupsOut", enabled = true, speed = s(1.6), bezier = "outQuart" })

-- Workspaces: a short slide (15% of the screen) mixed with a fade. Keeps the sense of direction
-- without the whole screen flying past. Use "slide" for a full slide or "fade" for none.
hl.animation({ leaf = "workspaces",    enabled = true, speed = s(3),   bezier = "outExpo",  style = "slidefade 15%" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = s(3),   bezier = "outExpo",  style = "slidefade 15%" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = s(3),   bezier = "outExpo",  style = "slidefade 15%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = s(3), bezier = "outExpo", style = "slidefadevert 15%" })

hl.animation({ leaf = "zoomFactor",    enabled = true, speed = s(7),   bezier = "quick" })
