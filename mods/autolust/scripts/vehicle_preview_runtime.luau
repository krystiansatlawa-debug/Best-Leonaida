-- AutoLust temporary showroom preview.
-- The preview is never an ownership or payment operation.

local M = {
  current_handle = nil
}

local function call_first(candidates, ...)
  for _, fn in ipairs(candidates) do
    if type(fn) == "function" then
      local ok, value = pcall(fn, ...)
      if ok and value ~= nil then
        return value
      end
    end
  end
  return nil
end

function M.clear()
  if M.current_handle == nil then
    return { ok = true, code = "NO_PREVIEW_ACTIVE" }
  end

  local deleted = call_first({
    vise.gameui and vise.gameui.deleteVehicle,
    vise.vehicle and vise.vehicle.delete,
    vise.entity and vise.entity.delete
  }, M.current_handle)

  M.current_handle = nil

  if deleted == nil then
    return { ok = false, code = "PREVIEW_CLEANUP_REQUIRED" }
  end

  return { ok = true, code = "PREVIEW_CLEARED" }
end

function M.show(model_hash, position, heading)
  if model_hash == nil or position == nil then
    return { ok = false, code = "PREVIEW_INPUT_REQUIRED" }
  end

  M.clear()

  local handle = nil

  if vise.exports and type(vise.exports.call) == "function" then
    local ok, value = pcall(vise.exports.call, "spawnVehicle", model_hash, position, heading or 0.0)
    if ok then
      handle = value
    end
  end

  if handle == nil then
    handle = call_first({
      vise.spawn and vise.spawn.vehicle,
      vise.gameui and vise.gameui.spawnVehicle
    }, model_hash, position, heading or 0.0)
  end

  if handle == nil then
    return { ok = false, code = "SPAWN_API_UNAVAILABLE" }
  end

  if vise.native and type(vise.native.handle_valid) == "function" then
    local valid_ok, valid = pcall(vise.native.handle_valid, handle)
    if not valid_ok or valid ~= true then
      M.current_handle = nil
      return { ok = false, code = "INVALID_VEHICLE_HANDLE" }
    end
  end

  M.current_handle = handle
  return {
    ok = true,
    code = "PREVIEW_ACTIVE",
    handle = handle,
    persistent = false,
    owned = false
  }
end

function M.on_catalog_closed()
  return M.clear()
end

return M
