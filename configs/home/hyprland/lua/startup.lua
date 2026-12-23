local cfg = DOOM or {}

hl.on("hyprland.start", function()
  for _, cmd in ipairs(cfg.execOnce or {}) do
    hl.exec_cmd(cmd)
  end
end)
