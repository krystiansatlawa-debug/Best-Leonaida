-- Better Vice Dealerships BuckMe adapter.
-- Uses VISE's verified _ADD_CASH call and never charges before validation.

local M = {}
local BANK_KEY = 0x545AA73A

local function native()
  return vise and vise.native and vise.native.call
end

function M.balance()
  local call = native()
  if not call then return nil, "native_unavailable" end
  local ok, value = pcall(call, "VISE::_ADD_CASH", "u32,i64->i64", BANK_KEY, 0)
  if not ok or type(value) ~= "number" then return nil, "balance_unavailable" end
  return value
end

function M.can_afford(amount)
  if type(amount) ~= "number" or amount < 0 then return false, "invalid_amount" end
  local balance, reason = M.balance()
  if not balance then return false, reason end
  if balance < amount then return false, "insufficient_funds" end
  return true, balance
end

function M.charge(amount)
  if type(amount) ~= "number" or amount <= 0 then return nil, "invalid_amount" end
  local before, reason = M.balance()
  if not before then return nil, reason end
  if before < amount then return nil, "insufficient_funds" end
  local call = native()
  local ok, after = pcall(call, "VISE::_ADD_CASH", "u32,i64->i64", BANK_KEY, -amount)
  if not ok or type(after) ~= "number" or after ~= before - amount then
    return nil, "payment_unconfirmed"
  end
  return after
end

function M.refund(amount)
  if type(amount) ~= "number" or amount <= 0 then return false, "invalid_amount" end
  local call = native()
  if not call then return false, "native_unavailable" end
  local ok, value = pcall(call, "VISE::_ADD_CASH", "u32,i64->i64", BANK_KEY, amount)
  if not ok or type(value) ~= "number" then return false, "refund_unconfirmed" end
  return true, value
end

return M
