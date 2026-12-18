-- AutoLust phone bridge for VISE 0.4+.
-- VISE phone.app_add signature: name, words, icon?, screen?.

local M = {
  registered = false,
  app_id = "autolust"
}

local function safe_call(fn, ...)
  if type(fn) ~= "function" then
    return false, nil
  end
  local ok, value = pcall(fn, ...)
  return ok, value
end

function M.register()
  local phone = vise.gameui and vise.gameui.phone
  local app_add = phone and phone.app_add

  if type(app_add) ~= "function" then
    return {
      ok = false,
      code = "PHONE_API_UNAVAILABLE"
    }
  end

  local ok = safe_call(app_add, M.app_id, "AutoLust", "autolust", nil)
  if not ok then
    return {
      ok = false,
      code = "PHONE_APP_REGISTRATION_FAILED"
    }
  end

  M.registered = true
  return {
    ok = true,
    code = "PHONE_APP_REGISTERED",
    app_id = M.app_id
  }
end

function M.remove()
  local phone = vise.gameui and vise.gameui.phone
  local app_remove = phone and phone.app_remove
  if type(app_remove) ~= "function" then
    return { ok = false, code = "PHONE_API_UNAVAILABLE" }
  end

  local ok = safe_call(app_remove, M.app_id)
  M.registered = false
  return {
    ok = ok,
    code = ok and "PHONE_APP_REMOVED" or "PHONE_APP_REMOVE_FAILED"
  }
end

function M.status()
  return {
    registered = M.registered,
    app_id = M.app_id
  }
end

return M
