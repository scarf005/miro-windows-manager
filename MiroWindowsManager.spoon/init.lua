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

local obj = {}
obj.__index = obj

-- Metadata
obj.name = "MiroWindowsManager"
obj.version = "1.2"
obj.author = "Miro Mannino <miro.mannino@gmail.com>"
obj.homepage = "https://github.com/miromannino/miro-windows-management"
obj.license = "MIT - https://opensource.org/licenses/MIT"

--- MiroWindowsManager.GRID
--- Variable
--- The screen's size using `hs.grid.setGrid()`
--- This parameter is used at the spoon's `:init()`
obj.GRID = { w = 24, h = 24 }

obj._pressed = {
    up = false,
    down = false,
    left = false,
    right = false
}

-- Gets the window state: fullscreen, left half, right half, top half, bottom half, and quarters
function obj:_getWindowState(win)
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

function obj:_moveToScreen(win, nextScreen)
    local currentFrame = win:frame()
    local currentScreenFrame = win:screen():frame()
    local nextScreenFrame = nextScreen:frame()

    local state = self:_getWindowState(win)
    local newFrame = {}

    if state == "lefthalf" then
        newFrame = {
            x = nextScreenFrame.x + nextScreenFrame.w / 2,
            y = nextScreenFrame.y,
            w = nextScreenFrame.w / 2,
            h = nextScreenFrame.h
        }
    elseif state == "righthalf" then
        newFrame = {
            x = nextScreenFrame.x,
            y = nextScreenFrame.y,
            w = nextScreenFrame.w / 2,
            h = nextScreenFrame.h
        }
    elseif state == "tophalf" then -- Added state handling
        newFrame = {
            x = nextScreenFrame.x,
            y = nextScreenFrame.y + nextScreenFrame.h / 2,
            w = nextScreenFrame.w,
            h = nextScreenFrame.h / 2
        }
    elseif state == "bottomhalf" then -- Added state handling
        newFrame = {
            x = nextScreenFrame.x,
            y = nextScreenFrame.y,
            w = nextScreenFrame.w,
            h = nextScreenFrame.h / 2
        }
    elseif state == "topleft" then -- Added state handling
        newFrame = {
            x = nextScreenFrame.x + nextScreenFrame.w / 2,
            y = nextScreenFrame.y,
            w = nextScreenFrame.w / 2,
            h = nextScreenFrame.h / 2
        }
    elseif state == "topright" then -- Added state handling
        newFrame = {
            x = nextScreenFrame.x,
            y = nextScreenFrame.y,
            w = nextScreenFrame.w / 2,
            h = nextScreenFrame.h / 2
        }
    elseif state == "bottomleft" then -- Added state handling
        newFrame = {
            x = nextScreenFrame.x + nextScreenFrame.w / 2,
            y = nextScreenFrame.y + nextScreenFrame.h / 2,
            w = nextScreenFrame.w / 2,
            h = nextScreenFrame.h / 2
        }
    elseif state == "bottomright" then -- Added state handling
        newFrame = {
            x = nextScreenFrame.x,
            y = nextScreenFrame.y + nextScreenFrame.h / 2,
            w = nextScreenFrame.w / 2,
            h = nextScreenFrame.h / 2
        }
    else
        -- Scale coordinates proportionally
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
function obj:_cycleScreen(win, direction)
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

function obj:_fullScreen(win)
    local screen = win:screen()
    local screenFrame = screen:frame()

    win:setFrame({
        x = screenFrame.x,
        y = screenFrame.y,
        w = screenFrame.w,
        h = screenFrame.h
    })
end

function obj:_leftHalf(win)
    local screen = win:screen()
    local screenFrame = screen:frame()

    win:setFrame({
        x = screenFrame.x,
        y = screenFrame.y,
        w = screenFrame.w / 2,
        h = screenFrame.h
    })
end

function obj:_rightHalf(win)
    local screen = win:screen()
    local screenFrame = screen:frame()

    win:setFrame({
        x = screenFrame.x + screenFrame.w / 2,
        y = screenFrame.y,
        w = screenFrame.w / 2,
        h = screenFrame.h
    })
end

function obj:_topHalf(win)
    local screen = win:screen()
    local screenFrame = screen:frame()

    win:setFrame({
        x = screenFrame.x,
        y = screenFrame.y,
        w = screenFrame.w,
        h = screenFrame.h / 2
    })
end

function obj:_bottomHalf(win)
    local screen = win:screen()
    local screenFrame = screen:frame()

    win:setFrame({
        x = screenFrame.x,
        y = screenFrame.y + screenFrame.h / 2,
        w = screenFrame.w,
        h = screenFrame.h / 2
    })
end

-- Add functions for quarter screen positions
function obj:_topLeft(win)
    local screen = win:screen()
    local screenFrame = screen:frame()
    win:setFrame({
        x = screenFrame.x,
        y = screenFrame.y,
        w = screenFrame.w / 2,
        h = screenFrame.h / 2
    })
end

function obj:_topRight(win)
    local screen = win:screen()
    local screenFrame = screen:frame()
    win:setFrame({
        x = screenFrame.x + screenFrame.w / 2,
        y = screenFrame.y,
        w = screenFrame.w / 2,
        h = screenFrame.h / 2
    })
end

function obj:_bottomLeft(win)
    local screen = win:screen()
    local screenFrame = screen:frame()
    win:setFrame({
        x = screenFrame.x,
        y = screenFrame.y + screenFrame.h / 2,
        w = screenFrame.w / 2,
        h = screenFrame.h / 2
    })
end

function obj:_bottomRight(win)
    local screen = win:screen()
    local screenFrame = screen:frame()
    win:setFrame({
        x = screenFrame.x + screenFrame.w / 2,
        y = screenFrame.y + screenFrame.h / 2,
        w = screenFrame.w / 2,
        h = screenFrame.h / 2
    })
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
function obj:bindHotkeys(mapping)
    hs.inspect(mapping)
    print("Bind Hotkeys for Miro's Windows Manager")

    local function handleKeyEvent(action)
        local win = hs.window.focusedWindow()
        if not win then return end
        local state = self:_getWindowState(win)

        if action == "down" then
            if state == "fullscreen" or state == "tophalf" then
                self:_bottomHalf(win)
            elseif state == "topleft" then
                self:_leftHalf(win)
            elseif state == "topright" then
                self:_rightHalf(win)
            elseif state == "lefthalf" then
                self:_bottomLeft(win)
            elseif state == "righthalf" then
                self:_bottomRight(win)
            elseif state == "bottomleft" or state == "bottomhalf" then
                self:_bottomLeft(win)
            elseif state == "bottomright" then
                self:_bottomRight(win)
            else
                self:_bottomHalf(win)
            end
        elseif action == "right" then
            if state == "fullscreen" or state == "lefthalf" then
                self:_rightHalf(win)
            elseif state == "topleft" then
                self:_topRight(win)
            elseif state == "bottomleft" then
                self:_bottomRight(win)
            elseif state == "tophalf" then
                self:_topRight(win)
            elseif state == "bottomhalf" then
                self:_bottomRight(win)
            elseif state == "righthalf" or state == "topright" or state == "bottomright" then
                self:_cycleScreen(win, 1) -- Move to next screen
            else
                self:_rightHalf(win)
            end
        elseif action == "left" then
            if state == "fullscreen" or state == "righthalf" then
                self:_leftHalf(win)
            elseif state == "topright" then
                self:_topLeft(win)
            elseif state == "bottomright" then
                self:_bottomLeft(win)
            elseif state == "tophalf" then
                self:_topLeft(win)
            elseif state == "bottomhalf" then
                self:_bottomLeft(win)
            elseif state == "lefthalf" or state == "topleft" or state == "bottomleft" then
                self:_cycleScreen(win, -1) -- Move to previous screen
            else
                self:_leftHalf(win)
            end
        elseif action == "up" then
            if state == "fullscreen" or state == "bottomhalf" then
                self:_topHalf(win)
            elseif state == "bottomleft" then
                self:_leftHalf(win)
            elseif state == "bottomright" then
                self:_rightHalf(win)
            elseif state == "lefthalf" then
                self:_topLeft(win)
            elseif state == "righthalf" then
                self:_topRight(win)
            elseif state == "tophalf" or state == "topleft" or state == "topright" then
                self:_fullScreen(win) -- Go fullscreen if already top half/quarter
            else
                self:_topHalf(win)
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

function obj:init()
    print("Initializing Miro's Windows Manager")
    hs.grid.setGrid(obj.GRID.w .. 'x' .. obj.GRID.h)
    hs.grid.MARGINX = 0
    hs.grid.MARGINY = 0
end

return obj
