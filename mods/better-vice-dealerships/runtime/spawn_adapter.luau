-- Better Vice Dealerships vehicle spawn/delivery adapter.
local M = {}

local function call()
  return vise and vise.native and vise.native.call
end

function M.spawn(model, spot)
  if type(model) ~= "string" or type(spot) ~= "table" then
    return nil, "invalid_spawn_request"
  end
  local n = call()
  if not n then return nil, "native_unavailable" end
  local hash = vise.mm3_64(model)
  local ok, handle = pcall(n, "VEHICLE::CREATE_VEHICLE", "u64,f32,f32,f32,f32,b,b->h",
    hash, spot.x, spot.y, spot.z, spot.heading or 0, true, false)
  if not ok or type(handle) ~= "string" then
    if vise.log then vise.log("[BetterDealerships] spawn rejected for "..model) end
    return nil, "spawn_failed"
  end
  if vise.log then vise.log("[BetterDealerships] spawned "..model) end
  return handle
end

function M.delivery_spot(dealer)
  if not dealer then return nil end
  return {
    x = dealer.x,
    y = dealer.y,
    z = dealer.z + 0.5,
    heading = 0,
  }
end

return M
