-- AutoLust BuckMe payment bridge.
-- Payment remains blocked unless the real BuckMe API confirms every step.

local M = {
  pending = {}
}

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

function M.purchase(request)
  if type(request) ~= "table" or request.player_id == nil or request.amount == nil then
    return { ok = false, code = "PAYMENT_REQUEST_REQUIRED" }
  end

  if request.amount <= 0 or request.transaction_key == nil then
    return { ok = false, code = "PAYMENT_DATA_INVALID" }
  end

  if M.pending[request.transaction_key] then
    return { ok = false, code = "PAYMENT_ALREADY_PENDING" }
  end

  local buckme = vise.gameui and vise.gameui.buckme
  local balance_before = call(buckme, "balance", request.player_id)

  if type(balance_before) ~= "number" then
    return { ok = false, code = "BUCKME_API_UNAVAILABLE" }
  end

  if balance_before < request.amount then
    return { ok = false, code = "INSUFFICIENT_FUNDS", balance = balance_before }
  end

  M.pending[request.transaction_key] = true
  local receipt = call(buckme, "debit", request.player_id, request.amount, request.transaction_key)
  M.pending[request.transaction_key] = nil

  if type(receipt) ~= "table" or receipt.success ~= true or receipt.transaction_id == nil then
    return { ok = false, code = "PAYMENT_NOT_CONFIRMED" }
  end

  local balance_after = call(buckme, "balance", request.player_id)
  if type(balance_after) ~= "number" then
    return { ok = false, code = "BALANCE_READBACK_FAILED", transaction_id = receipt.transaction_id }
  end

  return {
    ok = true,
    code = "PAYMENT_CONFIRMED",
    transaction_id = receipt.transaction_id,
    balance_before = balance_before,
    balance_after = balance_after
  }
end

return M
