-- Monitors. See https://wiki.hypr.land/configuring/core/monitors/
-- TODO: "preferred" may pick 60 Hz on a 144 Hz panel; once we know the panel's mode,
-- set it explicitly here, e.g. mode = "WIDTHxHEIGHT@144".
hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = 1.25,
})
