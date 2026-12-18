-- Better Vice Dealerships controller input.
local M = {}

local aliases = {
  confirm = {"A", "CROSS"},
  cancel = {"B", "CIRCLE"},
  up = {"DPAD_UP"},
  down = {"DPAD_DOWN"},
  left = {"DPAD_LEFT"},
  right = {"DPAD_RIGHT"},
  garage = {"X", "SQUARE"},
}

function M.just_pressed(input, action)
  if input == nil or type(input.pad_just_pressed) ~= "function" then return false end
  for _, button in ipairs(aliases[action] or {}) do
    if input.pad_just_pressed(button) then return true end
  end
  return false
end

function M.axis(input, name)
  if input == nil or type(input.pad_axis) ~= "function" then return 0 end
  return input.pad_axis(name)
end

function M.navigation(input)
  return {
    up = M.just_pressed(input, "up"),
    down = M.just_pressed(input, "down"),
    left = M.just_pressed(input, "left"),
    right = M.just_pressed(input, "right"),
    confirm = M.just_pressed(input, "confirm"),
    cancel = M.just_pressed(input, "cancel"),
    garage = M.just_pressed(input, "garage"),
  }
end

return M
