local log = require("hack.log")
local monitor = require("hack.hypr.monitor")
local proc = require("hack.proc")
local strings = require("hack.strings")
local utils = require("hack.utils")

local M = {}

function M.get_monitors()
  local out, status = proc.run("hyprctl monitors all -j")
  log:assert(status == 0, "failed to get monitors from hyprctl", "status", status)
  local monitors = monitor.Monitor:from_hyprctl(out)
  return monitors
end

---Compute
---@param monitor_string string
function M.arrange_monitors(monitor_string)
  local base_idx
  local mons = M.get_monitors()
  local monitors = {}
  for idx, name in ipairs(strings.split(monitor_string, ",")) do
    if name:find("e", nil, true) == 1 then
      base_idx = idx
    end
    for _, mon in ipairs(mons) do
      if mon.name == name then
        monitors[#monitors + 1] = mon
        break
      end
    end
    log:assert(#monitors == idx, "could not find monitor", "name", name)
  end
  log:assert(base_idx, "could not find main monitor in arrangement", "input", monitor_string)
  log:debug("main monitor", "idx", base_idx)
  -- compute to left
  local x = 0
  for idx = base_idx - 1, 1, -1 do
    local m = monitors[idx]
    x = x - m:width()
    log:debug("positioning monitor", "name", m.name, "x", x, "y", 0)
    m:apply_position(utils.Vector:new(x, 0))
  end
  -- compute to right
  x = 0
  for idx = base_idx + 1, #monitors do
    x = x + monitors[idx - 1]:width()
    log:debug("positioning monitor", "name", monitors[idx].name, "x", x, "y", 0)
    monitors[idx]:apply_position(utils.Vector:new(x, 0))
  end
end

return M
