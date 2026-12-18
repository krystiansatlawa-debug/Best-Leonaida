-- Better Vice Dealerships rebuild entrypoint.
-- Safe coordinator for controller, dealership proximity and adapters.

local Dealers = require("dealerships")
local Input = require("controller")
local BuckMe = require("buckme_adapter")
local Spawn = require("spawn_adapter")
local Garage = require("garage_handoff")

local last_dealer = nil
local elapsed = 0

local function log(message)
  if vise and vise.log then vise.log("[BetterDealerships] "..message) end
end

local function player_position()
  local n = vise and vise.native and vise.native.call
  if not n then return nil end
  local ok, ped = pcall(n, "PLAYER::PLAYER_PED_ID", "->h")
  if not ok or not ped then return nil end
  local ok2, pos = pcall(n, "ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
  if ok2 and type(pos) == "table" then return pos end
  return nil
end

local function tick(dt)
  elapsed += dt or 0.016
  if elapsed < 0.25 then return end
  elapsed = 0

  local pos = player_position()
  local dealer = pos and Dealers.nearest(pos, 8.0) or nil
  if dealer and dealer.id ~= last_dealer then
    last_dealer = dealer.id
    log("near "..dealer.label.." ["..dealer.filter.."]; press A to open catalog")
  elseif not dealer then
    last_dealer = nil
  end

  local nav = Input.navigation(vise.input)
  if dealer and nav.confirm then
    local balance, reason = BuckMe.balance()
    if balance then
      log("catalog requested at "..dealer.id.." (BuckMe $"..tostring(balance)..")")
    else
      log("catalog unavailable: "..tostring(reason))
    end
  end
end

vise.on_tick(function(dt)
  local ok, err = pcall(tick, dt)
  if not ok then log("runtime error: "..tostring(err)) end
end)

log("rebuild entrypoint loaded; safe integration mode")
