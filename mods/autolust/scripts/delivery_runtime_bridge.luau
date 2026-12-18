-- AutoLust vehicle delivery bridge.
-- Delivery uses an already-confirmed ownership record and never charges BuckMe again.

local M = {
  active = {}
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

function M.request(order)
  if type(order) ~= "table" then
    return { ok = false, code = "DELIVERY_ORDER_REQUIRED" }
  end

  if order.ownership_key == nil or order.transaction_id == nil then
    return { ok = false, code = "OWNERSHIP_REFERENCE_REQUIRED" }
  end

  if order.delivery_point == nil or order.delivery_point == "" then
    return { ok = false, code = "DELIVERY_POINT_REQUIRED" }
  end

  if M.active[order.ownership_key] ~= nil then
    return { ok = false, code = "DELIVERY_ALREADY_ACTIVE" }
  end

  local delivery = vise.exports and call_first({
    function(...) return vise.exports.call("autolust.delivery", ...) end
  }, order)

  if type(delivery) ~= "table" or delivery.accepted ~= true then
    return {
      ok = false,
      code = "DELIVERY_SERVICE_UNAVAILABLE",
      charged = false
    }
  end

  M.active[order.ownership_key] = {
    transaction_id = order.transaction_id,
    delivery_point = order.delivery_point,
    status = "accepted"
  }

  return {
    ok = true,
    code = "DELIVERY_ACCEPTED",
    charged = false,
    ownership_key = order.ownership_key,
    delivery_point = order.delivery_point
  }
end

function M.status(ownership_key)
  return M.active[ownership_key] or {
    ok = false,
    code = "DELIVERY_NOT_FOUND"
  }
end

function M.cancel(ownership_key)
  if M.active[ownership_key] == nil then
    return { ok = false, code = "DELIVERY_NOT_FOUND" }
  end

  M.active[ownership_key] = nil
  return { ok = true, code = "DELIVERY_CANCELLED" }
end

return M
