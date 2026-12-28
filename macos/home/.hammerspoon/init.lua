-- Loads the parts that are installed; take any of them.
--   dock.lua      Option+1…9 opens the Nth app in the Dock
--   desktops.lua  Ctrl+Option+Shift+Left/Right moves a window between desktops
--   mouse.lua     middle-button gestures; needs desktops.lua
for _, part in ipairs({ "dock", "desktops", "mouse" }) do
  if hs.fs.attributes(hs.configdir .. "/" .. part .. ".lua") then
    local ok, err = pcall(require, part)
    if not ok then hs.alert.show(part .. ".lua: " .. tostring(err)) end
  end
end

-- Reload automatically when a .lua file here changes.
configWatcher = hs.pathwatcher.new(hs.configdir, function(files)
  for _, f in ipairs(files) do
    if f:sub(-4) == ".lua" then hs.reload() return end
  end
end):start()

hs.menuIcon(true)
