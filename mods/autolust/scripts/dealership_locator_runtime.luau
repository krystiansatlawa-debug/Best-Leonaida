-- AutoLust dealership locator.
-- Finds existing world POIs at runtime; no guessed coordinates are shipped.

local M = {
  locations = {}
}

local function safe_call(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local ok, value = pcall(fn, ...)
  if ok then
    return value
  end
  return nil
end

function M.find(dealership)
  if type(dealership) ~= "table" or dealership.id == nil then
    return { ok = false, code = "DEALERSHIP_DATA_REQUIRED" }
  end

  local map = vise.gameui and vise.gameui.map
  local query = dealership.world_poi_query
  local result = nil

  if map ~= nil then
    result = safe_call(map.poi_find, query)
      or safe_call(map.search, query)
      or safe_call(map.find, query)
  end

  if type(result) ~= "table" or result.position == nil then
    return {
      ok = false,
      code = "DEALERSHIP_POI_NOT_FOUND",
      dealership_id = dealership.id
    }
  end

  M.locations[dealership.id] = {
    id = dealership.id,
    label = dealership.label,
    position = result.position,
    poi_id = result.id
  }

  return {
    ok = true,
    code = "DEALERSHIP_LOCATED",
    dealership_id = dealership.id,
    position = result.position,
    poi_id = result.id
  }
end

function M.get(dealership_id)
  return M.locations[dealership_id]
end

function M.clear()
  M.locations = {}
  return { ok = true, code = "DEALERSHIP_LOCATIONS_CLEARED" }
end

return M
