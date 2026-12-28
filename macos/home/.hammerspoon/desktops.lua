-- Ctrl+Option+Shift+Left/Right: move the active window one desktop over and follow it.
-- macOS 27.3.1 ignores requests from other apps to move a window (hs.spaces.moveWindowToSpace and
-- the private calls behind it). So do what a hand would: hold the title bar, press Ctrl+arrow, let go.
-- Needs Ctrl+Left/Right for switching desktops, which is on by default in macOS.
local evt = hs.eventtap.event
local GRAB = 0.04 -- seconds for the title bar to notice the press, and again for the drag
local GIVE_UP = 1.5 -- seconds to wait for the window to arrive
local moving, queued = false, nil

-- No modifiers on these events, even while the shortcut's keys are down: Ctrl plus a click is a right-click.
local function mouse(kind, point) evt.newMouseEvent(kind, point):setFlags({}):post() end

local function titleBarPoint(win)
  local f, zoom = win:frame(), win:zoomButtonRect()
  if zoom and zoom.w > 0 then return { x = zoom.x + zoom.w + 5, y = zoom.y + zoom.h / 2 } end
  return { x = f.x + f.w / 2, y = f.y + 5 }
end

-- How far to shift a window so that its grab point is on the screen: a window dragged past the
-- left edge has its title bar buttons outside, where the pointer can't go.
local function shiftIntoView(point, s)
  local x = math.max(s.x + 20, math.min(point.x, s.x + s.w - 20))
  local y = math.max(s.y + 5, math.min(point.y, s.y + s.h - 20))
  return x - point.x, y - point.y
end

local function isOn(win, space)
  local on = hs.spaces.windowSpaces(win) or {}
  return #on == 1 and on[1] == space
end

local moveWindow
function moveWindow(step, key, win)
  if moving then queued = { step, key, win } return end -- pressed again during a move: do it next
  win = win or hs.window.focusedWindow()
  if not win or win:isFullScreen() then return end
  local screen = win:screen()
  local spaces = hs.spaces.spacesForScreen(screen) or {}
  local index = hs.fnutils.indexOf(spaces, hs.spaces.activeSpaceOnScreen(screen))
  local target = index and spaces[index + step]
  if not target or hs.spaces.spaceType(target) ~= "user" then return end
  moving = true
  win:focus()
  local before, grab, place = hs.mouse.absolutePosition(), titleBarPoint(win), win:topLeft()
  local dx, dy = shiftIntoView(grab, screen:frame())
  local shifted = dx ~= 0 or dy ~= 0
  if shifted then
    win:setTopLeft({ x = place.x + dx, y = place.y + dy })
    grab = { x = grab.x + dx, y = grab.y + dy }
  end
  local held = { x = grab.x + 3, y = grab.y }
  local started = hs.timer.secondsSinceEpoch()

  local function letGo()
    print(string.format("move %s: %.2f s, %s", key, hs.timer.secondsSinceEpoch() - started, isOn(win, target) and "ok" or "failed"))
    mouse(evt.types.leftMouseUp, held)
    hs.mouse.absolutePosition(before)
    win:setTopLeft(place) -- undo the shift and the 3-pixel drag
    win:focus()
    moving = false
    local nextMove = queued
    queued = nil
    if nextMove then
      moveWindow(nextMove[1], nextMove[2], nextMove[3] or win)
    elseif not isOn(win, target) then
      hs.alert.show("The window did not move to the next desktop")
    end
  end

  local function pickUp()
    mouse(evt.types.leftMouseDown, grab)
    moveTimer = hs.timer.doAfter(GRAB, function()
      mouse(evt.types.leftMouseDragged, held)
      moveTimer = hs.timer.doAfter(GRAB, function()
        hs.eventtap.keyStroke({ "ctrl", "fn" }, key, 0)
        -- let go as soon as both the screen and the window are on the new desktop
        local deadline = hs.timer.secondsSinceEpoch() + GIVE_UP
        moveTimer = hs.timer.waitUntil(function()
          return hs.timer.secondsSinceEpoch() > deadline
            or (hs.spaces.activeSpaceOnScreen(screen) == target and isOn(win, target))
        end, letGo, 0.02)
      end)
    end)
  end
  if shifted then moveTimer = hs.timer.doAfter(GRAB, pickUp) else pickUp() end
end

hs.hotkey.bind({ "ctrl", "alt", "shift" }, "left", function() moveWindow(-1, "left") end)
hs.hotkey.bind({ "ctrl", "alt", "shift" }, "right", function() moveWindow(1, "right") end)

return { moveWindow = moveWindow, isMoving = function() return moving end }
