#!/usr/bin/env lua
-- Toggle built-in touchpad (ThinkPad T480)
-- Hyprland >= 0.55 with Lua config: `hyprctl keyword` is rejected and device
-- state can't be read back, so we toggle via `hyprctl eval` (Lua) and track
-- state in a per-session file ($XDG_RUNTIME_DIR resets on session restart,
-- which matches the device defaulting back to enabled on config reload).
--
-- Device targeting is exact on purpose. A previous version matched any name
-- containing "ps/2", which also matches the TrackPoint ("tpps/2-ibm-trackpoint"),
-- so on a bad enumeration order it disabled the TrackPoint and left the
-- touchpad live.

local STATE_FILE = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/toggle-touchpad.state"

-- Normalized name as reported by `hyprctl devices` (lowercase, spaces -> dashes).
local TOUCHPAD_NAME = "synaptics-tm3276-022"

local function notify(icon, msg)
    -- hyprctl notify <icon> <time_ms> <color> <message>
    os.execute(string.format("hyprctl notify %d 1500 'rgb(cba6f7)' '%s' > /dev/null 2>&1", icon, msg))
end

-- Collect pointer (mouse) device names. `hyprctl devices` nests them under
-- "mice:" as "<tab><tab>name"; per-device properties sit three tabs deep.
-- The section ends at the next column-0 header ("Keyboards:"), which keeps
-- keyboards out of the candidate pool entirely.
local function pointers()
    local names = {}
    local p = io.popen("hyprctl devices 2>/dev/null")
    if not p then return names end
    local in_mice = false
    for line in p:lines() do
        if line:match("^mice:") then
            in_mice = true
        elseif line:match("^%S") then
            in_mice = false
        elseif in_mice then
            local name = line:match("^%s%s(%S.*)$")
            if name then
                names[#names + 1] = (name:gsub("%s+$", ""))
            end
        end
    end
    p:close()
    return names
end

local function is_trackpoint(name)
    local l = name:lower()
    return l:find("trackpoint", 1, true) ~= nil
        or l:find("pointingstick", 1, true) ~= nil
        or l:find("pointing-stick", 1, true) ~= nil
end

local function look_like_touchpad(name)
    if is_trackpoint(name) then return false end
    local l = name:lower()
    return l:find("touchpad", 1, true) ~= nil
        or l:match("^synaptics%-") ~= nil
        or l:match("^elan%-") ~= nil
end

local function find_touchpad()
    local names = pointers()

    -- Exact match wins, always.
    for _, n in ipairs(names) do
        if n == TOUCHPAD_NAME then return n end
    end

    local candidates = {}
    for _, n in ipairs(names) do
        if look_like_touchpad(n) then candidates[#candidates + 1] = n end
    end

    if #candidates == 1 then return candidates[1] end
    if #candidates > 1 then
        notify(3, "Ambiguous touchpad: " .. table.concat(candidates, ", "))
        os.stderr:write("ambiguous touchpad candidates: " .. table.concat(candidates, ", ") .. "\n")
        os.exit(1)
    end
    return nil
end

local function set_enabled(name, enable)
    local cmd = string.format(
        'hyprctl eval "hl.device({ name = \\"%s\\", enabled = %s })" > /dev/null 2>&1',
        name, enable and "true" or "false")
    return os.execute(cmd) and true or false
end

local device = find_touchpad()
if not device then
    notify(3, "Touchpad not found")
    os.stderr:write("touchpad not found; devices: " .. table.concat(pointers(), ", ") .. "\n")
    os.exit(1)
end

-- arg[1]: "on" | "off" | nil (toggle)
local mode = (arg and arg[1] or ""):lower()
local disabled = io.open(STATE_FILE, "r") ~= nil

local function enable()
    if not set_enabled(device, true) then notify(3, "Failed to enable touchpad"); os.exit(1) end
    os.remove(STATE_FILE)
    notify(5, "Touchpad enabled")
end

local function disable()
    if not set_enabled(device, false) then notify(3, "Failed to disable touchpad"); os.exit(1) end
    local f = assert(io.open(STATE_FILE, "w"))
    f:write(device, "\n")
    f:close()
    notify(0, "Touchpad disabled")
end

if mode == "on" then
    enable()
elseif mode == "off" then
    disable()
elseif disabled then
    enable()
else
    disable()
end
