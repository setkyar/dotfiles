-- Deterministic Control+1 through Control+9 macOS Space switching.
-- Native symbolic hotkeys are also configured as a fallback, but macOS may
-- ignore programmatically-created entries on newer releases.

local spaces = require("hs.spaces")
require("hs.ipc")
hs.allowAppleScript(true)

local function userSpacesForScreen(screen)
  local result = {}
  for _, spaceID in ipairs(spaces.spacesForScreen(screen) or {}) do
    if spaces.spaceType(spaceID) == "user" then
      table.insert(result, spaceID)
    end
  end
  return result
end

local function desktopScreenAndSpaces()
  local bestScreen = nil
  local bestSpaces = {}

  -- Choose the display containing the most regular Spaces. This keeps the
  -- bindings stable when the focused window is on an external display.
  for _, screen in ipairs(hs.screen.allScreens()) do
    local screenSpaces = userSpacesForScreen(screen)
    if #screenSpaces > #bestSpaces then
      bestScreen = screen
      bestSpaces = screenSpaces
    end
  end

  return bestScreen, bestSpaces
end

local function focusDesktop(index)
  local _, desktopSpaces = desktopScreenAndSpaces()
  local target = desktopSpaces[index]
  if not target then
    hs.alert.show(string.format("Desktop %d does not exist", index))
    return
  end

  if not spaces.gotoSpace(target) then
    hs.alert.show(string.format("Could not switch to Desktop %d", index))
  end
end

-- Expose small hooks so the setup script can verify the loaded configuration.
dotfilesFocusDesktop = focusDesktop
dotfilesDesktopCount = function()
  local _, desktopSpaces = desktopScreenAndSpaces()
  return #desktopSpaces
end

for desktop = 1, 9 do
  hs.hotkey.bind({"ctrl"}, tostring(desktop), function()
    focusDesktop(desktop)
  end)
end

hs.autoLaunch(true)
