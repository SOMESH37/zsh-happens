-- Gestures for a mouse with a middle button. Needs desktops.lua.
local desktops = require("desktops")
local evt = hs.eventtap.event

-- Hold the middle button and swipe:
--   left/right = next/previous desktop, up = Mission Control,
--   down = the window under the pointer follows the mouse until release; hold it
--   against the left/right screen edge to take it to the next desktop.
-- Released without a swipe, it is an ordinary middle click.
local SWIPE = 50 -- pixels before a swipe counts
local EDGE_HOLD = 0.4 -- seconds at the screen edge before the window changes desktop
local EDGE_REPEAT = 1.3 -- seconds between further desktops while it stays at the edge
local REPLAY = 0x4D42 -- marks our own replayed clicks so the tap lets them through
local T, P = evt.types, evt.properties
local press -- the current middle press, nil when the button is up

local function windowAt(p)
  local el = hs.axuielement.systemElementAtPosition(p.x, p.y)
  if not el then return nil end
  if el:attributeValue("AXRole") ~= "AXWindow" then el = el:attributeValue("AXWindow") end
  return el and el:asHSWindow()
end

-- -1 at the left edge, 1 at the right edge, nil elsewhere or if another display is there
local function screenEdge(p)
  local screen = hs.mouse.getCurrentScreen()
  if not screen then return nil end
  local f = screen:fullFrame()
  if p.x <= f.x + 1 and not screen:toWest() then return -1 end
  if p.x >= f.x + f.w - 2 and not screen:toEast() then return 1 end
end

local function startDrag(g)
  local win = windowAt(g.downAt)
  if press ~= g or not win or win:isFullScreen() then return end
  win:focus()
  local from, origin, last = g.at, win:topLeft(), g.at
  local edge, edgeSince
  g.timer = hs.timer.doEvery(1 / 120, function()
    if desktops.isMoving() then return end -- the title bar is held for a desktop change
    local p = g.at
    if p.x ~= last.x or p.y ~= last.y then
      last = p
      win:setTopLeft({ x = origin.x + p.x - from.x, y = origin.y + p.y - from.y })
      local e = screenEdge(p)
      if e ~= edge then edge, edgeSince = e, hs.timer.secondsSinceEpoch() end
    end
    if press ~= g then g.timer:stop() return end
    if edge and hs.timer.secondsSinceEpoch() - edgeSince >= EDGE_HOLD then
      edgeSince = hs.timer.secondsSinceEpoch() + EDGE_REPEAT - EDGE_HOLD -- keep going while held there
      desktops.moveWindow(edge, edge < 0 and "left" or "right", win)
    end
  end)
end

local function swipe(g)
  if math.abs(g.dy) > math.abs(g.dx) then
    if g.dy > 0 then startDrag(g) else hs.application.launchOrFocus("Mission Control") end
  else
    hs.eventtap.keyStroke({ "ctrl", "fn" }, g.dx < 0 and "right" or "left", 0)
  end
end

local function replayClick(g, up)
  g.down:setProperty(P.eventSourceUserData, REPLAY):post()
  up:setProperty(P.eventSourceUserData, REPLAY)
  g.clickTimer = hs.timer.doAfter(0.015, function() up:post() end)
end

middleTap = hs.eventtap.new({ T.otherMouseDown, T.otherMouseDragged, T.otherMouseUp }, function(e)
  if e:getProperty(P.mouseEventButtonNumber) ~= 2 or e:getProperty(P.eventSourceUserData) == REPLAY then return false end
  local kind = e:getType()
  if kind == T.otherMouseDown then
    local at = e:location()
    press = { down = e:copy(), downAt = at, at = at, dx = 0, dy = 0 }
    return true
  end
  local g = press
  if not g then return false end
  g.at = e:location()
  if kind == T.otherMouseUp then
    press = nil
    if not g.swiped then
      local up = e:copy()
      g.upTimer = hs.timer.doAfter(0, function() replayClick(g, up) end)
    end
    return true
  end
  g.dx = g.dx + e:getProperty(P.mouseEventDeltaX)
  g.dy = g.dy + e:getProperty(P.mouseEventDeltaY)
  if not g.swiped and math.max(math.abs(g.dx), math.abs(g.dy)) >= SWIPE then
    g.swiped = true
    g.swipeTimer = hs.timer.doAfter(0, function() swipe(g) end)
  end
  e:setType(T.mouseMoved) -- keep the pointer moving without apps seeing a middle drag
  return false
end):start()

-- Scroll wheel in Mission Control: one desktop per scroll.
-- macOS 27 no longer exposes Mission Control to accessibility, but while it is open the
-- Dock shows a screen-sized window on layer 20.
local function missionControlOpen()
  for _, w in ipairs(hs.window.list() or {}) do
    if w.kCGWindowOwnerName == "Dock" and w.kCGWindowLayer == 20 and w.kCGWindowBounds.Height > 500 then return true end
  end
  return false
end
missionControlOpen() -- load what it needs now, so the first scroll isn't delayed

local lastScroll, inMissionControl, switched = 0, false, false
scrollTap = hs.eventtap.new({ hs.eventtap.event.types.scrollWheel }, function(e)
  local now = hs.timer.secondsSinceEpoch()
  if now - lastScroll > 0.15 then -- new scroll: check once, not on every event
    inMissionControl, switched = missionControlOpen(), false
  end
  lastScroll = now
  if not inMissionControl then return false end
  local dy = e:getProperty(hs.eventtap.event.properties.scrollWheelEventPointDeltaAxis1)
  if dy ~= 0 and not switched then
    switched = true
    local key = dy > 0 and "left" or "right"
    scrollKeyTimer = hs.timer.doAfter(0, function() hs.eventtap.keyStroke({ "ctrl", "fn" }, key, 0) end)
  end
  return true
end):start()
