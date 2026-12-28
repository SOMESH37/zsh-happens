-- Option+1…9: open or focus the Nth app in the Dock, like Super+1…9 on GNOME.
-- Reads the Dock's current order on every press, so rearranging the Dock just works.
local MODS = { "alt" } -- Option; leaves Cmd+1…9 for tabs in browsers
local DOCK_PLIST = os.getenv("HOME") .. "/Library/Preferences/com.apple.dock.plist"

local function dockBundleID(n)
  local dock = hs.plist.read(DOCK_PLIST)
  local tile = dock and dock["persistent-apps"] and dock["persistent-apps"][n]
  return tile and tile["tile-data"] and tile["tile-data"]["bundle-identifier"]
end

-- Start apps only once Option is released: Firefox-based browsers (Zen) enter
-- Troubleshoot Mode, with all extensions disabled, if Option is held at launch.
local function launch(id)
  local function go() hs.application.launchOrFocusByBundleID(id) end
  local function released() return not hs.eventtap.checkKeyboardModifiers().alt end
  if #hs.application.applicationsForBundleID(id) > 0 or released() then
    go()
  else
    launchTimer = hs.timer.waitUntil(released, go, 0.02)
  end
end

for n = 1, 9 do
  hs.hotkey.bind(MODS, tostring(n), function()
    local id = dockBundleID(n)
    if id then
      launch(id)
    else
      hs.alert.show("No Dock app at position " .. n)
    end
  end)
end
