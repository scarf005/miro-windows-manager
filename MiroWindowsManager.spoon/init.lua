-- Copyright (c) 2018 Miro Mannino
-- Permission is hereby granted, free of charge, to any person obtaining a copy of this
-- software and associated documentation files (the "Software"), to deal in the Software
-- without restriction, including without limitation the rights to use, copy, modify, merge,
-- publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons
-- to whom the Software is furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all copies
-- or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED,
-- INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR
-- PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE
-- FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR
-- OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER
-- DEALINGS IN THE SOFTWARE.

--- === MiroWindowsManager ===
---
--- With this script you will be able to move the window in halves and in corners using your keyboard and mainly using arrows. You would also be able to resize them by thirds, quarters, or halves.
---
--- Official homepage for more info and documentation: [https://github.com/miromannino/miro-windows-manager](https://github.com/miromannino/miro-windows-manager)
---
--- Download: [https://github.com/miromannino/miro-windows-manager/raw/master/MiroWindowsManager.spoon.zip](https://github.com/miromannino/miro-windows-manager/raw/master/MiroWindowsManager.spoon.zip)
---

--- @alias WindowState "fullscreen" | "lefthalf" | "righthalf" | "tophalf" | "bottomhalf" | "topleft" | "topright" | "bottomleft" | "bottomright" | "other"
--- @alias Action "up" | "right" | "down" | "left" | "nextscreen"
--- @alias Frame {x: number, y: number, w: number, h: number}
--- @alias HotkeyMapping { mods: string[], key: string }
--- @alias Mapping table<"up" | "right" | "down" | "left" | "nextscreen", HotkeyMapping>
--- @class MiroWindowsManager
--- @field name string
--- @field version string
--- @field author string
--- @field homepage string
--- @field license string
--- @field GRID { w: number, h: number }
local MiroWindowsManager = {
    name = "MiroWindowsManager",
    version = "1.2",
    author = "Miro Mannino <miro.mannino@gmail.com>",
    homepage = "https://github.com/miromannino/miro-windows-management",
    license = "MIT - https://opensource.org/licenses/MIT",
}

--- MiroWindowsManager.GRID
--- Variable
--- The screen's size using `hs.grid.setGrid()`
--- This parameter is used at the spoon's `:init()`
--- @type { w: number, h: number }
MiroWindowsManager.GRID = { w = 24, h = 24 }

-- Gets the window state: fullscreen, left half, right half, top half, bottom half, and quarters
--- @param win hs.window
--- @return WindowState
function MiroWindowsManager:_getWindowState(win)
    local winFrame = win:frame()
    local screenFrame = win:screen():frame()
    local tolerance = 10

    local isFullScreen = math.abs(winFrame.x - screenFrame.x) < tolerance and
        math.abs(winFrame.y - screenFrame.y) < tolerance and
        math.abs(winFrame.w - screenFrame.w) < tolerance and
        math.abs(winFrame.h - screenFrame.h) < tolerance

    local isLeftHalf = math.abs(winFrame.x - screenFrame.x) < tolerance and
        math.abs(winFrame.y - screenFrame.y) < tolerance and
        math.abs(winFrame.w - screenFrame.w / 2) < tolerance and
        math.abs(winFrame.h - screenFrame.h) < tolerance

    local isRightHalf = math.abs(winFrame.x - (screenFrame.x + screenFrame.w / 2)) < tolerance and
        math.abs(winFrame.y - screenFrame.y) < tolerance and
        math.abs(winFrame.w - screenFrame.w / 2) < tolerance and
        math.abs(winFrame.h - screenFrame.h) < tolerance

    local isTopHalf = math.abs(winFrame.x - screenFrame.x) < tolerance and
        math.abs(winFrame.y - screenFrame.y) < tolerance and
        math.abs(winFrame.w - screenFrame.w) < tolerance and
        math.abs(winFrame.h - screenFrame.h / 2) < tolerance

    local isBottomHalf = math.abs(winFrame.x - screenFrame.x) < tolerance and
        math.abs(winFrame.y - (screenFrame.y + screenFrame.h / 2)) < tolerance and
        math.abs(winFrame.w - screenFrame.w) < tolerance and
        math.abs(winFrame.h - screenFrame.h / 2) < tolerance

    -- Add checks for quarter states
    local isTopLeft = math.abs(winFrame.x - screenFrame.x) < tolerance and
        math.abs(winFrame.y - screenFrame.y) < tolerance and
        math.abs(winFrame.w - screenFrame.w / 2) < tolerance and
        math.abs(winFrame.h - screenFrame.h / 2) < tolerance

    local isTopRight = math.abs(winFrame.x - (screenFrame.x + screenFrame.w / 2)) < tolerance and
        math.abs(winFrame.y - screenFrame.y) < tolerance and
        math.abs(winFrame.w - screenFrame.w / 2) < tolerance and
        math.abs(winFrame.h - screenFrame.h / 2) < tolerance

    local isBottomLeft = math.abs(winFrame.x - screenFrame.x) < tolerance and
        math.abs(winFrame.y - (screenFrame.y + screenFrame.h / 2)) < tolerance and
        math.abs(winFrame.w - screenFrame.w / 2) < tolerance and
        math.abs(winFrame.h - screenFrame.h / 2) < tolerance

    local isBottomRight = math.abs(winFrame.x - (screenFrame.x + screenFrame.w / 2)) < tolerance and
        math.abs(winFrame.y - (screenFrame.y + screenFrame.h / 2)) < tolerance and
        math.abs(winFrame.w - screenFrame.w / 2) < tolerance and
        math.abs(winFrame.h - screenFrame.h / 2) < tolerance

    if isFullScreen then return "fullscreen" end
    if isLeftHalf then return "lefthalf" end
    if isRightHalf then return "righthalf" end
    if isTopHalf then return "tophalf" end
    if isBottomHalf then return "bottomhalf" end
    if isTopLeft then return "topleft" end
    if isTopRight then return "topright" end
    if isBottomLeft then return "bottomleft" end
    if isBottomRight then return "bottomright" end
    return "other"
end

--- @type table<WindowState | string, fun(f: Frame): Frame>
local moveActions = {
    lefthalf = function(f) return { x = f.x + f.w / 2, y = f.y, w = f.w / 2, h = f.h } end,
    righthalf = function(f) return { x = f.x, y = f.y, w = f.w / 2, h = f.h } end,
    tophalf = function(f) return { x = f.x, y = f.y + f.h / 2, w = f.w, h = f.h / 2 } end,
    bottomhalf = function(f) return { x = f.x, y = f.y, w = f.w, h = f.h / 2 } end,
    topleft = function(f) return { x = f.x + f.w / 2, y = f.y, w = f.w / 2, h = f.h / 2 } end,
    topright = function(f) return { x = f.x, y = f.y, w = f.w / 2, h = f.h / 2 } end,
    bottomleft = function(f) return { x = f.x + f.w / 2, y = f.y + f.h / 2, w = f.w / 2, h = f.h / 2 } end,
    bottomright = function(f) return { x = f.x, y = f.y + f.h / 2, w = f.w / 2, h = f.h / 2 } end
}

--- @param win hs.window
--- @param nextScreen hs.screen
function MiroWindowsManager:_moveToScreen(win, nextScreen)
    local currentFrame = win:frame()
    local currentScreenFrame = win:screen():frame()
    local nextScreenFrame = nextScreen:frame()
    local state = self:_getWindowState(win)

    --- @type Frame
    local newFrame

    local action = moveActions[state]
    if action then
        newFrame = action(nextScreenFrame)
    else
        -- Fallback for "fullscreen", "other", or any unhandled state: Scale proportionally
        local xRatio = nextScreenFrame.w / currentScreenFrame.w
        local yRatio = nextScreenFrame.h / currentScreenFrame.h

        newFrame = {
            x = nextScreenFrame.x + (currentFrame.x - currentScreenFrame.x) * xRatio,
            y = nextScreenFrame.y + (currentFrame.y - currentScreenFrame.y) * yRatio,
            w = currentFrame.w * xRatio,
            h = currentFrame.h * yRatio
        }
    end

    win:setFrame(newFrame)
end

-- Helper function to cycle through screens
--- @param win hs.window
--- @param direction number # 1 for next, -1 for previous
function MiroWindowsManager:_cycleScreen(win, direction)
    local screens = hs.screen.allScreens()
    if #screens <= 1 then return end -- No other screen to move to

    local currentScreen = win:screen()
    local currentScreenIndex = -1

    for i, screen in ipairs(screens) do
        if screen:id() == currentScreen:id() then
            currentScreenIndex = i
            break
        end
    end

    if currentScreenIndex == -1 then return end -- Should not happen

    local targetScreenIndex
    if direction > 0 then -- Next screen
        targetScreenIndex = (currentScreenIndex % #screens) + 1
    else                  -- Previous screen
        targetScreenIndex = currentScreenIndex - 1
        if targetScreenIndex < 1 then
            targetScreenIndex = #screens
        end
    end

    local targetScreen = screens[targetScreenIndex]
    if targetScreen then
        self:_moveToScreen(win, targetScreen)
    end
end

--- @type table<WindowState | string, fun(f: Frame): Frame>
local resizeActions = {
    fullscreen = function(f) return { x = f.x, y = f.y, w = f.w, h = f.h } end,
    lefthalf = function(f) return { x = f.x, y = f.y, w = f.w / 2, h = f.h } end,
    righthalf = function(f) return { x = f.x + f.w / 2, y = f.y, w = f.w / 2, h = f.h } end,
    tophalf = function(f) return { x = f.x, y = f.y, w = f.w, h = f.h / 2 } end,
    bottomhalf = function(f) return { x = f.x, y = f.y + f.h / 2, w = f.w, h = f.h / 2 } end,
    topleft = function(f) return { x = f.x, y = f.y, w = f.w / 2, h = f.h / 2 } end,
    topright = function(f) return { x = f.x + f.w / 2, y = f.y, w = f.w / 2, h = f.h / 2 } end,
    bottomleft = function(f) return { x = f.x, y = f.y + f.h / 2, w = f.w / 2, h = f.h / 2 } end,
    bottomright = function(f) return { x = f.x + f.w / 2, y = f.y + f.h / 2, w = f.w / 2, h = f.h / 2 } end
}

-- Generic resize function that uses the lookup table
--- @param win hs.window
--- @param position WindowState | string
function MiroWindowsManager:_resizeWindow(win, position)
    local action = resizeActions[position]
    if not action then
        print("Invalid position: " .. position)
        return
    end

    local screen = win:screen()
    local screenFrame = screen:frame()
    win:setFrame(action(screenFrame))
end

--- MiroWindowsManager:bindHotkeys()
--- Method
--- Binds hotkeys for Miro's Windows Manager
--- Parameters:
---  * mapping - A table containing hotkey details for the following items:
---   * up: for the up action (usually {hyper, "up"})
---   * right: for the right action (usually {hyper, "right"})
---   * down: for the down action (usually {hyper, "down"})
---   * left: for the left action (usually {hyper, "left"})
---   * nextscreen: for the next screen action (e.g. {hyper, "n"})
---
--- A configuration example can be:
--- ```
--- local hyper = {"ctrl", "alt", "cmd"}
--- spoon.MiroWindowsManager:bindHotkeys({
---   up = {hyper, "up"},
---   right = {hyper, "right"},
---   down = {hyper, "down"},
---   left = {hyper, "left"},
---   nextscreen = {hyper, "n"}
--- })
--- ```
--- @param mapping Mapping
function MiroWindowsManager:bindHotkeys(mapping)
    hs.inspect(mapping)
    print("Bind Hotkeys for Miro's Windows Manager")

    --- @param action Action
    local function handleKeyEvent(action)
        local win = hs.window.focusedWindow()
        if not win then return end
        local state = self:_getWindowState(win)

        if action == "down" then
            if state == "fullscreen" or state == "tophalf" then
                self:_resizeWindow(win, "bottomhalf")
            elseif state == "topleft" then
                self:_resizeWindow(win, "lefthalf")
            elseif state == "topright" then
                self:_resizeWindow(win, "righthalf")
            elseif state == "lefthalf" then
                self:_resizeWindow(win, "bottomleft")
            elseif state == "righthalf" then
                self:_resizeWindow(win, "bottomright")
            elseif state == "bottomleft" or state == "bottomhalf" then
                self:_resizeWindow(win, "bottomleft")
            elseif state == "bottomright" then
                self:_resizeWindow(win, "bottomright")
            else
                self:_resizeWindow(win, "bottomhalf")
            end
        elseif action == "right" then
            if state == "fullscreen" or state == "lefthalf" then
                self:_resizeWindow(win, "righthalf")
            elseif state == "topleft" then
                self:_resizeWindow(win, "topright")
            elseif state == "bottomleft" then
                self:_resizeWindow(win, "bottomright")
            elseif state == "tophalf" then
                self:_resizeWindow(win, "topright")
            elseif state == "bottomhalf" then
                self:_resizeWindow(win, "bottomright")
            elseif state == "righthalf" or state == "topright" or state == "bottomright" then
                self:_cycleScreen(win, 1) -- Move to next screen
            else
                self:_resizeWindow(win, "righthalf")
            end
        elseif action == "left" then
            if state == "fullscreen" or state == "righthalf" then
                self:_resizeWindow(win, "lefthalf")
            elseif state == "topright" then
                self:_resizeWindow(win, "topleft")
            elseif state == "bottomright" then
                self:_resizeWindow(win, "bottomleft")
            elseif state == "tophalf" then
                self:_resizeWindow(win, "topleft")
            elseif state == "bottomhalf" then
                self:_resizeWindow(win, "bottomleft")
            elseif state == "lefthalf" or state == "topleft" or state == "bottomleft" then
                self:_cycleScreen(win, -1) -- Move to previous screen
            else
                self:_resizeWindow(win, "lefthalf")
            end
        elseif action == "up" then
            if state == "fullscreen" or state == "bottomhalf" then
                self:_resizeWindow(win, "tophalf")
            elseif state == "bottomleft" then
                self:_resizeWindow(win, "lefthalf")
            elseif state == "bottomright" then
                self:_resizeWindow(win, "righthalf")
            elseif state == "lefthalf" then
                self:_resizeWindow(win, "topleft")
            elseif state == "righthalf" then
                self:_resizeWindow(win, "topright")
            elseif state == "tophalf" or state == "topleft" or state == "topright" then
                self:_resizeWindow(win, "fullscreen") -- Go fullscreen if already top half/quarter
            else
                self:_resizeWindow(win, "tophalf")
            end
        elseif action == "nextscreen" then
            self:_cycleScreen(win, 1) -- Move to next screen
        end
    end

    if mapping.down then
        hs.hotkey.bind(mapping.down[1], mapping.down[2], function() handleKeyEvent("down") end)
    end
    if mapping.right then
        hs.hotkey.bind(mapping.right[1], mapping.right[2], function() handleKeyEvent("right") end)
    end
    if mapping.left then
        hs.hotkey.bind(mapping.left[1], mapping.left[2], function() handleKeyEvent("left") end)
    end
    if mapping.up then
        hs.hotkey.bind(mapping.up[1], mapping.up[2], function() handleKeyEvent("up") end)
    end
    if mapping.nextscreen then
        hs.hotkey.bind(mapping.nextscreen[1], mapping.nextscreen[2], function() handleKeyEvent("nextscreen") end)
    end
end

function MiroWindowsManager:init()
    print("Initializing Miro's Windows Manager")
    hs.grid.setGrid(MiroWindowsManager.GRID.w .. 'x' .. MiroWindowsManager.GRID.h)
    hs.grid.MARGINX = 0
    hs.grid.MARGINY = 0
end

return MiroWindowsManager
