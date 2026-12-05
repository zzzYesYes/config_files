#!/usr/bin/env lua
-- Toggle blue light filter (hyprsunset).
--
-- hyprsunset runs as a daemon controlled via `hyprctl hyprsunset`; the
-- temperature reverts to default (6500K) if the daemon dies, so we track
-- state in a per-session file ($XDG_RUNTIME_DIR resets on session restart,
-- which matches hyprsunset not being running after a fresh login).

local TEMP = 4000 -- warm evening temperature in K
local STATE_FILE = (os.getenv("XDG_RUNTIME_DIR") or "/tmp") .. "/toggle-bluelight.state"

local function notify(icon, msg)
    -- hyprctl notify <icon> <time_ms> <color> <message>
    os.execute(string.format("hyprctl notify %d 1500 'rgb(cba6f7)' '%s' > /dev/null 2>&1", icon, msg))
end

local function read_state()
    local f = io.open(STATE_FILE, "r")
    if not f then return false end
    local s = f:read("*l")
    f:close()
    return s == "on"
end

local function write_state(on)
    local f = io.open(STATE_FILE, "w")
    if f then f:write(on and "on\n" or "off\n") f:close() end
end

-- Ensure the hyprsunset daemon is running (socket appears asynchronously).
local function hyprsunset_ready()
    return os.execute("hyprctl hyprsunset temperature > /dev/null 2>&1")
end

if not hyprsunset_ready() then
    os.execute("hyprsunset > /dev/null 2>&1 &")
    for _ = 1, 50 do
        os.execute("sleep 0.1")
        if hyprsunset_ready() then break end
    end
end

if not hyprsunset_ready() then
    notify(3, "hyprsunset failed to start")
    os.exit(1)
end

if read_state() then
    os.execute("hyprctl hyprsunset identity")
    write_state(false)
    notify(1, "Blue light filter off")
else
    os.execute(string.format("hyprctl hyprsunset temperature %d", TEMP))
    write_state(true)
    notify(0, string.format("Blue light filter on (%dK)", TEMP))
end
