-- AutoLust purchase pipeline.
-- Payment must be confirmed before ownership or delivery is persisted.

local Payment = require("buckme_runtime_bridge")
local Ownership = require("ownership_runtime_bridge")
local Delivery = require("delivery_runtime_bridge")

local M = {}

local function make_plate(transaction_id)
  local suffix = tostring(transaction_id):sub(-6):upper()
  return "AL-" .. suffix
end

function M.execute(request)
  if type(request) ~= "table" then
    return { ok = false, code = "PURCHASE_REQUEST_REQUIRED" }
  end

  if request.model_verified ~= true or request.model_hash == nil then
    return { ok = false, code = "MODEL_NOT_VERIFIED" }
  end

  if request.delivery_point == nil or request.delivery_point == "" then
    return { ok = false, code = "DELIVERY_POINT_REQUIRED" }
  end

  local payment = Payment.purchase({
    player_id = request.player_id,
    amount = request.amount,
    transaction_key = request.transaction_key
  })

  if payment.ok ~= true then
    return payment
  end

  local plate = request.plate or make_plate(payment.transaction_id)
  local ownership = Ownership.save({
    player_id = request.player_id,
    catalog_id = request.catalog_id,
    game_model = request.game_model,
    model_hash = request.model_hash,
    plate = plate,
    transaction_id = payment.transaction_id,
    delivery_point = request.delivery_point,
    payment_status = "confirmed",
    model_verified = true
  })

  if ownership.ok ~= true then
    return {
      ok = false,
      code = "OWNERSHIP_NOT_SAVED",
      transaction_id = payment.transaction_id,
      payment_confirmed = true,
      recovery_required = true
    }
  end

  local delivery = Delivery.request({
    ownership_key = ownership.ownership_key,
    transaction_id = payment.transaction_id,
    delivery_point = request.delivery_point
  })

  return {
    ok = delivery.ok == true,
    code = delivery.ok == true and "PURCHASE_COMPLETED_DELIVERY_PENDING" or "PURCHASE_COMPLETED_DELIVERY_UNAVAILABLE",
    delivery_status = delivery.code,
    charged = true,
    transaction_id = payment.transaction_id,
    plate = plate,
    ownership_key = ownership.ownership_key,
    balance_after = payment.balance_after,
    delivery_point = request.delivery_point
  }
end

return M
