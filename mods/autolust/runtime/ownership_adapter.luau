-- AutoLust ownership adapter
-- Zapisuje własność dopiero po opłaconej transakcji i potwierdzonym API.

local Ownership = {}

Ownership.config = {
    enabled = false,
    require_paid_status = true,
    require_transaction_id = true,
    allow_save = false,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Ownership] " .. message)
    end
end

function Ownership.save(vehicle_id, player_id, transaction_id, status)
    if not Ownership.config.enabled or not Ownership.config.allow_save then
        return {
            ok = false,
            code = "FEATURE_DISABLED",
            message = "Zapis własności jest wyłączony.",
        }
    end

    if vehicle_id == nil or player_id == nil then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Brak pojazdu lub gracza.",
        }
    end

    if Ownership.config.require_paid_status and status ~= "paid_pending_delivery" then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Pojazd nie ma potwierdzonego statusu płatności.",
        }
    end

    if Ownership.config.require_transaction_id and transaction_id == nil then
        return {
            ok = false,
            code = "TRANSACTION_UNCERTAIN",
            message = "Brak numeru transakcji.",
        }
    end

    log("Zapis własności oczekuje na potwierdzone API VISE.")
    return {
        ok = false,
        code = "API_UNAVAILABLE",
        message = "Brak API zapisu własności.",
    }
end

return Ownership
