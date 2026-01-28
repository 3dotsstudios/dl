--[[
    Utils.lua
    ==========
    Shared utility functions used across the game.

    Location: ReplicatedStorage/Shared/Utils.lua
]]

local Utils = {}

--============================================================================
-- STRING UTILITIES
--============================================================================

-- Trim whitespace from both ends of a string
function Utils.trim(str)
    return str:match("^%s*(.-)%s*$")
end

-- Split string by delimiter
function Utils.split(str, delimiter)
    local result = {}
    local pattern = string.format("([^%s]+)", delimiter)
    for match in str:gmatch(pattern) do
        table.insert(result, match)
    end
    return result
end

-- Check if string starts with prefix
function Utils.startsWith(str, prefix)
    return str:sub(1, #prefix) == prefix
end

-- Check if string ends with suffix
function Utils.endsWith(str, suffix)
    return suffix == "" or str:sub(-#suffix) == suffix
end

-- Count occurrences of pattern in string
function Utils.countOccurrences(str, pattern)
    local count = 0
    for _ in str:gmatch(pattern) do
        count = count + 1
    end
    return count
end

--============================================================================
-- TABLE UTILITIES
--============================================================================

-- Deep copy a table
function Utils.deepCopy(original)
    local copy
    if type(original) == "table" then
        copy = {}
        for key, value in next, original, nil do
            copy[Utils.deepCopy(key)] = Utils.deepCopy(value)
        end
        setmetatable(copy, Utils.deepCopy(getmetatable(original)))
    else
        copy = original
    end
    return copy
end

-- Merge two tables (second overwrites first)
function Utils.merge(t1, t2)
    local result = Utils.deepCopy(t1)
    for k, v in pairs(t2) do
        if type(v) == "table" and type(result[k]) == "table" then
            result[k] = Utils.merge(result[k], v)
        else
            result[k] = v
        end
    end
    return result
end

-- Check if value exists in array
function Utils.contains(array, value)
    for _, v in ipairs(array) do
        if v == value then
            return true
        end
    end
    return false
end

-- Get keys from table
function Utils.keys(tbl)
    local result = {}
    for k in pairs(tbl) do
        table.insert(result, k)
    end
    return result
end

-- Get values from table
function Utils.values(tbl)
    local result = {}
    for _, v in pairs(tbl) do
        table.insert(result, v)
    end
    return result
end

-- Find index of value in array
function Utils.indexOf(array, value)
    for i, v in ipairs(array) do
        if v == value then
            return i
        end
    end
    return nil
end

--============================================================================
-- MATH UTILITIES
--============================================================================

-- Clamp value between min and max
function Utils.clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

-- Linear interpolation
function Utils.lerp(a, b, t)
    return a + (b - a) * t
end

-- Round to decimal places
function Utils.round(value, decimals)
    decimals = decimals or 0
    local mult = 10 ^ decimals
    return math.floor(value * mult + 0.5) / mult
end

-- Map value from one range to another
function Utils.map(value, inMin, inMax, outMin, outMax)
    return outMin + (value - inMin) * (outMax - outMin) / (inMax - inMin)
end

--============================================================================
-- TIME UTILITIES
--============================================================================

-- Format seconds as MM:SS
function Utils.formatTime(seconds)
    local mins = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%02d:%02d", mins, secs)
end

-- Format seconds as human readable (e.g., "2 hours, 30 minutes")
function Utils.formatTimeHuman(seconds)
    if seconds < 60 then
        return string.format("%d seconds", seconds)
    elseif seconds < 3600 then
        local mins = math.floor(seconds / 60)
        return string.format("%d minute%s", mins, mins > 1 and "s" or "")
    else
        local hours = math.floor(seconds / 3600)
        local mins = math.floor((seconds % 3600) / 60)
        if mins > 0 then
            return string.format("%d hour%s, %d minute%s",
                hours, hours > 1 and "s" or "",
                mins, mins > 1 and "s" or "")
        else
            return string.format("%d hour%s", hours, hours > 1 and "s" or "")
        end
    end
end

--============================================================================
-- COLOR UTILITIES
--============================================================================

-- Convert HSV to RGB (all values 0-1)
function Utils.hsvToRgb(h, s, v)
    local r, g, b
    local i = math.floor(h * 6)
    local f = h * 6 - i
    local p = v * (1 - s)
    local q = v * (1 - f * s)
    local t = v * (1 - (1 - f) * s)

    i = i % 6

    if i == 0 then r, g, b = v, t, p
    elseif i == 1 then r, g, b = q, v, p
    elseif i == 2 then r, g, b = p, v, t
    elseif i == 3 then r, g, b = p, q, v
    elseif i == 4 then r, g, b = t, p, v
    elseif i == 5 then r, g, b = v, p, q
    end

    return Color3.new(r, g, b)
end

-- Lighten a color
function Utils.lightenColor(color, amount)
    return Color3.new(
        math.min(1, color.R + amount),
        math.min(1, color.G + amount),
        math.min(1, color.B + amount)
    )
end

-- Darken a color
function Utils.darkenColor(color, amount)
    return Color3.new(
        math.max(0, color.R - amount),
        math.max(0, color.G - amount),
        math.max(0, color.B - amount)
    )
end

--============================================================================
-- ROBLOX-SPECIFIC UTILITIES
--============================================================================

-- Wait for a child with timeout
function Utils.waitForChildWithTimeout(parent, name, timeout)
    timeout = timeout or 5
    local startTime = tick()

    while tick() - startTime < timeout do
        local child = parent:FindFirstChild(name)
        if child then
            return child
        end
        wait(0.1)
    end

    return nil
end

-- Safe require with error handling
function Utils.safeRequire(moduleScript)
    local success, result = pcall(function()
        return require(moduleScript)
    end)

    if success then
        return result
    else
        warn("Failed to require module:", moduleScript:GetFullName(), result)
        return nil
    end
end

-- Get character from player safely
function Utils.getCharacter(player)
    if not player then return nil end
    return player.Character or player.CharacterAdded:Wait()
end

-- Get humanoid from character
function Utils.getHumanoid(character)
    if not character then return nil end
    return character:FindFirstChildOfClass("Humanoid")
end

-- Get root part from character
function Utils.getRootPart(character)
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
end

--============================================================================
-- VALIDATION UTILITIES
--============================================================================

-- Check if value is a valid number
function Utils.isNumber(value)
    return type(value) == "number" and value == value  -- NaN check
end

-- Check if value is a valid string
function Utils.isString(value)
    return type(value) == "string"
end

-- Check if value is a valid table
function Utils.isTable(value)
    return type(value) == "table"
end

-- Check if value is nil or empty string
function Utils.isEmpty(value)
    if value == nil then return true end
    if type(value) == "string" and Utils.trim(value) == "" then return true end
    if type(value) == "table" and next(value) == nil then return true end
    return false
end

return Utils
