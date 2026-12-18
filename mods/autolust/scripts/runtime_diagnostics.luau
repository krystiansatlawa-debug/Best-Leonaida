-- AutoLust runtime capability diagnostics.

local function available(value)
  return value ~= nil
end

local function log(name, value)
  if type(vise.log) == "function" then
    vise.log("[AutoLust] " .. name .. ": " .. (value and "available" or "missing"))
  end
end

local function check()
  local phone = vise.gameui and vise.gameui.phone
  local map = vise.gameui and vise.gameui.map
  local spawn = vise.spawn
  local exports = vise.exports

  log("phone.app_add", phone and type(phone.app_add) == "function")
  log("phone.app_remove", phone and type(phone.app_remove) == "function")
  log("gameui.map", available(map))
  log("vise.spawn.vehicle", spawn and type(spawn.vehicle) == "function")
  log("vise.exports", exports and type(exports.call) == "function")
  log("vise.storage", vise.storage and type(vise.storage.set) == "function")
  log("vise.input", vise.input and type(vise.input.just_pressed) == "function")
  log("vise.mm3_64", type(vise.mm3_64) == "function")

  if exports and type(exports.call) == "function" then
    local ok, supported = pcall(exports.call, "wallet.bankCreditSupported")
    log("wallet.bankCreditSupported", ok and supported == true)
  end
end

if type(vise.on_tick) == "function" then
  local ran = false
  vise.on_tick(function()
    if not ran then
      ran = true
      check()
    end
  end)
else
  check()
end

return {
  check = check
}
