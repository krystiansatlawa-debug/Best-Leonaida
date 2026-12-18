-- AutoLust dealership runtime coordinator.

local Locator = require("dealership_locator_runtime")
local Map = require("map_runtime_bridge")
local Showroom = require("showroom_runtime_bridge")

local M = {
  active = {}
}

function M.activate(dealership)
  local located = Locator.find(dealership)
  if located.ok ~= true then
    return located
  end

  local marker = Map.register({
    id = dealership.id,
    name = dealership.label,
    position = located.position,
    icon = dealership.marker_icon or "car_dealership",
    logo = dealership.logo,
    color = dealership.color
  })

  if marker.ok ~= true then
    return {
      ok = false,
      code = "DEALERSHIP_MARKER_FAILED",
      dealership_id = dealership.id
    }
  end

  local prompt = Showroom.register(located.position)
  if prompt.ok ~= true then
    Map.remove(dealership.id)
    return {
      ok = false,
      code = "DEALERSHIP_PROMPT_FAILED",
      dealership_id = dealership.id
    }
  end

  M.active[dealership.id] = {
    position = located.position,
    marker_id = marker.marker_id,
    prompt_id = prompt.prompt_id
  }

  return {
    ok = true,
    code = "DEALERSHIP_ACTIVE",
    dealership_id = dealership.id,
    marker_id = marker.marker_id,
    prompt_id = prompt.prompt_id
  }
end

function M.deactivate(dealership_id)
  local active = M.active[dealership_id]
  if active == nil then
    return { ok = true, code = "DEALERSHIP_NOT_ACTIVE" }
  end

  Showroom.remove()
  Map.remove(dealership_id)
  M.active[dealership_id] = nil

  return { ok = true, code = "DEALERSHIP_DEACTIVATED" }
end

function M.clear()
  for dealership_id in pairs(M.active) do
    M.deactivate(dealership_id)
  end
  return { ok = true, code = "DEALERSHIPS_CLEARED" }
end

return M
