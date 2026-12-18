-- AutoLust BuckMe bridge.
-- Payment flow follows the confirmed Brian's Marina pattern:
-- preview price -> confirm -> debit active account -> receipt -> ownership.

local M = {
  pending = {}
}

local function export_call(name, ...)
  local exports = vise.exports
  if type(exports) ~= "table" or type(exports.call) ~= "function" then
    return nil
  end
  local ok, value = pcall(exports.call, name, ...)
  if ok then
    return value
  end
  return nil
end

local function fallback_call(api, name, ...)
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

local function balance(player_id)
  local value = export_call("buckme.balance", player_id)
  if type(value) == "number" then
    return value
  end

  local buckme = vise.gameui and vise.gameui.buckme
  return fallback_call(buckme, "balance", player_id)
end

local function debit(player_id, amount, transaction_key)
  local receipt = export_call("buckme.debit", player_id, amount, transaction_key)
  if receipt ~= nil then
    return receipt
  end

  receipt = export_call("wallet.guardedBankPay", player_id, amount, transaction_key)
  if receipt ~= nil then
    return receipt
  end

  receipt = export_call("wallet.topUpBank", player_id, amount, transaction_key)
  if receipt ~= nil then
    return receipt
  end

  local buckme = vise.gameui and vise.gameui.buckme
  return fallback_call(buckme, "debit", player_id, amount, transaction_key)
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

  local before = balance(request.player_id)
  if type(before) ~= "number" then
    return { ok = false, code = "BUCKME_BALANCE_UNAVAILABLE" }
  end

  if before < request.amount then
    return { ok = false, code = "INSUFFICIENT_FUNDS", balance = before }
  end

  M.pending[request.transaction_key] = true
  local receipt = debit(request.player_id, request.amount, request.transaction_key)
  M.pending[request.transaction_key] = nil

  if type(receipt) ~= "table" or receipt.success ~= true or receipt.transaction_id == nil then
    return { ok = false, code = "PAYMENT_NOT_CONFIRMED" }
  end

  local after = balance(request.player_id)
  if type(after) ~= "number" then
    return {
      ok = false,
      code = "BALANCE_READBACK_FAILED",
      transaction_id = receipt.transaction_id
    }
  end

  return {
    ok = true,
    code = "PAYMENT_CONFIRMED",
    transaction_id = receipt.transaction_id,
    balance_before = before,
    balance_after = after
  }
end

return M
