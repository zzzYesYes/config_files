#!/usr/bin/env lua
-- Toggle bluetooth power, showing the same OSD bar as the volume keys.

-- Returns true (powered), false (off), or nil (could not read state).
local function power_state()
    local p = io.popen("bluetoothctl show 2>/dev/null")
    if not p then return nil end
    local out = p:read("*a") or ""
    p:close()
    if out:find("Powered: yes", 1, true) then return true end
    if out:find("Powered: no", 1, true) then return false end
    return nil
end

local function sleep(s)
    os.execute("sleep " .. s)
end

local function osd(msg, icon)
    -- swayosd is what draws the volume/brightness hint. If it is not running
    -- (or not installed), fall back to a Hyprland notification.
    local ok = os.execute(string.format(
        "swayosd-client --custom-message %q --custom-icon %s >/dev/null 2>&1",
        msg, icon))
    if ok == true or ok == 0 then return end
    os.execute(string.format(
        "hyprctl notify 5 1500 'rgb(cba6f7)' %q >/dev/null 2>&1", msg))
end

local before = power_state()
local target = not before

os.execute("bluetoothctl power " .. (target and "on" or "off"))

-- bluetoothctl is normally synchronous, but allow a moment for the adapter
-- to settle before reporting the result.
local after = power_state()
for _ = 1, 10 do
    if after == target then break end
    sleep("0.2")
    after = power_state()
end

if after == target then
    osd(target and "Bluetooth on" or "Bluetooth off",
        target and "bluetooth-active" or "bluetooth-disabled")
else
    osd("Bluetooth toggle failed", "dialog-error")
    os.exit(1)
end
