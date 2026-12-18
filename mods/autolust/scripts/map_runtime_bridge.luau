-- AutoLust dealership map markers.
-- VISE exposes the GameUI.map facade with persistent POIs and blips.
-- Calls remain guarded because exact host builds may expose different aliases.

local M = {
  markers = {}
}

local function add_marker(api, data)
  if type(api) ~= "table" then
    return nil
  end

  local fn = api.poi_add or api.marker_add or api.add
  if type(fn) ~= "function" then
    return nil
  end

  local ok, value = pcall(fn, data)
  if ok then
    return value or data.id
  end
  return nil
end

function M.register(dealership)
  if type(dealership) ~= "table" or dealership.id == nil or dealership.position == nil then
    return { ok = false, code = "DEALERSHIP_DATA_REQUIRED" }
  end

  local map_api = vise.gameui and vise.gameui.map
  local marker_id = add_marker(map_api, {
    id = dealership.id,
    title = dealership.name or "AutoLust",
    position = dealership.position,
    icon = dealership.icon or "car_dealership",
    logo = dealership.logo,
    color = dealership.color or "#B56CFF"
  })

  if marker_id == nil then
    return { ok = false, code = "MAP_API_UNAVAILABLE", dealership_id = dealership.id }
  end

  M.markers[dealership.id] = marker_id
  return { ok = true, code = "MAP_MARKER_REGISTERED", marker_id = marker_id }
end

function M.remove(dealership_id)
  local marker_id = M.markers[dealership_id]
  if marker_id == nil then
    return { ok = true, code = "MAP_MARKER_NOT_REGISTERED" }
  end

  local map_api = vise.gameui and vise.gameui.map
  local fn = map_api and (map_api.poi_remove or map_api.marker_remove or map_api.remove)
  local ok = false

  if type(fn) == "function" then
    ok = pcall(fn, marker_id)
  end

  M.markers[dealership_id] = nil
  return { ok = ok, code = ok and "MAP_MARKER_REMOVED" or "MAP_MARKER_CLEANUP_REQUIRED" }
end

function M.clear()
  for dealership_id in pairs(M.markers) do
    M.remove(dealership_id)
  end
  return { ok = true, code = "MAP_MARKERS_CLEARED" }
end

return M
