-- Bars and menus. Noctalia animates itself, so Hyprland must not do it too.
local noctalia = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$"

hl.layer_rule({
  name = "noctalia",
  match = { namespace = noctalia },
  no_anim = true,
  ignore_alpha = 0.5,
  blur = true,
  blur_popups = true,
})
