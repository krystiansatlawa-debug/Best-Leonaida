-- AutoLust purchase adapter
-- Łączy katalog, personalizację, BuckMe i dostawę.
-- Domyślnie całkowicie wyłączony.

local Purchase = {}

Purchase.config = {
    enabled = false,
    require_confirmation = true,
    require_balance_readback = true,
    require_transaction_id = true,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Purchase] " .. message)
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

function Purchase.validate_request(request)
    if type(request) ~= "table" then
        return result("INVALID_INPUT", "Brak danych zakupu.")
    end

    if request.vehicle_id == nil or type(request.total) ~= "number" or request.total <= 0 then
        return result("INVALID_INPUT", "Nieprawidłowy pojazd lub cena.")
    end

    if request.player_id == nil then
        return result("INVALID_INPUT", "Brak identyfikatora gracza.")
    end

    if request.confirmation ~= true then
        return result("NOT_CONFIRMED", "Zakup nie został potwierdzony.")
    end

    return result("OK", "Dane zakupu są poprawne.", request)
end

function Purchase.begin(request, buckme)
    if not Purchase.config.enabled then
        return result("FEATURE_DISABLED", "Zakup pojazdu jest wyłączony.")
    end

    local validation = Purchase.validate_request(request)
    if not validation.ok then
        return validation
    end

    if buckme == nil or type(buckme.request_balance) ~= "function" then
        return result("API_UNAVAILABLE", "Brak adaptera BuckMe.")
    end

    local before = buckme.request_balance(request.player_id)
    if type(before) ~= "table" or before.ok ~= true then
        return result("API_UNAVAILABLE", "Nie udało się odczytać salda przed zakupem.")
    end

    if type(before.data) ~= "table" or type(before.data.balance) ~= "number"
        or before.data.balance < request.total then
        return result("INSUFFICIENT_FUNDS", "Niewystarczające środki.")
    end

    local debit = buckme.debit(
        request.player_id,
        request.total,
        request.confirmation
    )

    if type(debit) ~= "table" or debit.ok ~= true then
        return debit or result("TRANSACTION_UNCERTAIN", "Nieznany wynik płatności.")
    end

    if debit.data == nil or debit.data.transaction_id == nil then
        log("Płatność bez numeru transakcji — wynik niepewny.")
        return result("TRANSACTION_UNCERTAIN", "Brak numeru transakcji.")
    end

    local after = buckme.request_balance(request.player_id)
    if type(after) ~= "table" or after.ok ~= true then
        return result("TRANSACTION_UNCERTAIN", "Nie udało się potwierdzić salda po zakupie.")
    end

    return result("OK", "Zakup potwierdzony.", {
        transaction_id = debit.data.transaction_id,
        vehicle_id = request.vehicle_id,
        total = request.total,
        balance_after = after.data.balance,
        status = "paid_pending_delivery",
    })
end

return Purchase
