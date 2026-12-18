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

local function result(code, message, data)
    return {
        ok = code == "OK",
        code = code,
        message = message,
        data = data,
    }
end

function Ownership.validate_record(record)
    if type(record) ~= "table" then
        return result("INVALID_INPUT", "Brak rekordu własności.")
    end

    local purchase = record.purchase or {}
    local delivery = record.delivery or {}

    if record.player_id == nil
        or record.vehicle_id == nil
        or record.game_model == nil
        or record.model_hash == nil
        or record.plate == nil then
        return result("INVALID_INPUT", "Brak danych samochodu lub gracza.")
    end

    if Ownership.config.require_transaction_id and purchase.transaction_id == nil then
        return result("TRANSACTION_UNCERTAIN", "Brak numeru transakcji.")
    end

    if Ownership.config.require_paid_status and purchase.status ~= "paid" then
        return result("INVALID_INPUT", "Zakup nie ma statusu paid.")
    end

    if delivery.point_id == nil then
        return result("INVALID_DELIVERY_POINT", "Brak punktu dostawy.")
    end

    return result("OK", "Rekord własności jest kompletny.", record)
end

function Ownership.save_record(record)
    if not Ownership.config.enabled or not Ownership.config.allow_save then
        return result("FEATURE_DISABLED", "Zapis własności jest wyłączony.")
    end

    local validation = Ownership.validate_record(record)
    if not validation.ok then
        return validation
    end

    log("Zapis własności oczekuje na potwierdzone API VISE.")
    return result("API_UNAVAILABLE", "Brak API zapisu własności.")
end

return Ownership
