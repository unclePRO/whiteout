-- Monitors. See https://wiki.hypr.land/configuring/core/monitors/
-- "highrr" picks the highest refresh rate the panel offers (e.g. 144 Hz).
-- If the resolution looks lower than before, set it explicitly, e.g. mode = "WIDTHxHEIGHT@144".
hl.monitor({
    output   = "",
    mode     = "highrr",
    position = "auto",
    scale    = 1.25,
})
