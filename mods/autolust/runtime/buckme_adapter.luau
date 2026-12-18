-- AutoLust BuckMe adapter
-- Przygotowuje bezpieczny przepływ płatności.
-- Nie pobiera pieniędzy bez potwierdzonego API i zgody użytkownika.

local BuckMe = {}

BuckMe.config = {
    enabled = false,
    allow_debit = false,
    require_balance_readback = true,
    require_confirmation = true,
    require_transaction_id = true,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][BuckMe] " .. message)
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

function BuckMe.is_available()
    return BuckMe.config.enabled == true
end

function BuckMe.can_debit()
    return BuckMe.config.enabled == true
        and BuckMe.config.allow_debit == true
end

function BuckMe.validate_total(total)
    return type(total) == "number" and total > 0
end

function BuckMe.request_balance(player_id)
    if not BuckMe.is_available() then
        log("Odczyt salda jest niedostępny.")
        return result("API_UNAVAILABLE", "BuckMe nie jest podłączone.")
    end

    if player_id == nil then
        return result("INVALID_INPUT", "Brak identyfikatora gracza.")
    end

    return result("API_UNAVAILABLE", "Brak potwierdzonego odczytu salda BuckMe.")
end

function BuckMe.debit(player_id, total, confirmation)
    if not BuckMe.can_debit() then
        log("Pobieranie środków jest wyłączone.")
        return result("FEATURE_DISABLED", "Płatność jest wyłączona.")
    end

    if player_id == nil or not BuckMe.validate_total(total) then
        return result("INVALID_INPUT", "Nieprawidłowy gracz lub kwota.")
    end

    if confirmation ~= true then
        return result("NOT_CONFIRMED", "Zakup nie został potwierdzony.")
    end

    if BuckMe.config.require_balance_readback
        or BuckMe.config.require_transaction_id then
        return result("API_UNAVAILABLE", "Brakuje bezpiecznego mostu transakcji BuckMe.")
    end

    return result("TRANSACTION_UNCERTAIN", "Transakcja nie została wykonana.")
end

return BuckMe
