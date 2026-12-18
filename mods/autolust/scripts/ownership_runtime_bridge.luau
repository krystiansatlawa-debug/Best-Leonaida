-- AutoLust ownership persistence.
-- An ownership record is created only after verified payment and delivery data.

local M = {}

local function call(api, name, ...)
  local fn = api and api[name]
  if type(fn) ~= "function" then
    return nil
  end
  local ok, value = pcall(fn, ...)
  if ok then
    return value
  end
  return nil
end

function M.save(record)
  if type(record) ~= "table" then
    return { ok = false, code = "OWNERSHIP_RECORD_REQUIRED" }
  end

  local required = {
    "player_id",
    "catalog_id",
    "game_model",
    "model_hash",
    "plate",
    "transaction_id",
    "delivery_point"
  }

  for _, key in ipairs(required) do
    if record[key] == nil or record[key] == "" then
      return { ok = false, code = "OWNERSHIP_FIELD_REQUIRED", field = key }
    end
  end

  if record.payment_status ~= "confirmed" or record.model_verified ~= true then
    return { ok = false, code = "OWNERSHIP_PREREQUISITES_FAILED" }
  end

  local storage = vise.storage
  if type(storage) ~= "table" then
    return { ok = false, code = "STORAGE_API_UNAVAILABLE" }
  end

  local key = "autolust.vehicle." .. tostring(record.transaction_id)
  local saved = call(storage, "set", key, record)

  if saved == false then
    return { ok = false, code = "OWNERSHIP_SAVE_FAILED" }
  end

  return {
    ok = true,
    code = "OWNERSHIP_SAVED",
    ownership_key = key
  }
end

return M
