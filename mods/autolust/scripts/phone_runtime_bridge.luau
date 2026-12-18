-- AutoLust phone bridge.
-- Uses VISE phone registration when available and degrades safely otherwise.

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

function M.register(preview_handler, close_handler)
  local phone = vise.gameui and vise.gameui.phone
  local register_fn = phone and phone.app_add

  if type(register_fn) ~= "function" then
    return {
      ok = false,
      code = "PHONE_API_UNAVAILABLE"
    }
  end

  local ok = safe_call(register_fn, {
    id = M.app_id,
    title = "AutoLust",
    icon = "autolust",
    on_preview = preview_handler,
    on_close = close_handler
  })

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

function M.status()
  return {
    registered = M.registered,
    app_id = M.app_id
  }
end

return M
