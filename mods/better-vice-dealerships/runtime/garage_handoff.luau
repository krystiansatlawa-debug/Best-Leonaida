-- Better Vice Dealerships -> Real Garages handoff.
-- Real Garages owns the Sunshine ledger. We leave a verified handoff record
-- instead of writing to its private data format.

local M = {}
local KEY = "better_dealerships_pending_garage"

function M.queue(vehicle_model, price, dealer_id)
  if type(vehicle_model) ~= "string" or type(price) ~= "number" then
    return false, "invalid_purchase"
  end
  local record = {
    model = vehicle_model,
    price = price,
    dealer = dealer_id or "unknown",
    created = os.clock(),
    status = "ready_for_sunshine_registration",
  }
  if not vise or not vise.storage then return false, "storage_unavailable" end
  local ok = pcall(vise.storage.set, KEY, record)
  if not ok then return false, "handoff_failed" end
  if vise.log then
    vise.log("[BetterDealerships] purchase queued for Sunshine: "..vehicle_model)
  end
  return true
end

function M.peek()
  if not vise or not vise.storage then return nil end
  local ok, value = pcall(vise.storage.get, KEY)
  if ok and type(value) == "table" then return value end
  return nil
end

function M.clear()
  if not vise or not vise.storage then return false end
  local ok = pcall(vise.storage.set, KEY, nil)
  return ok
end

function M.request_registration(request_id)
  if not vise or not vise.events then return false, "events_unavailable" end
  vise.events.emit("phone_kit.call", {
    id = request_id or ("bvc_" .. tostring(os.clock())),
    app = "sunshine",
    fn = "ssr.register",
    args = {},
  })
  return true
end

return M
