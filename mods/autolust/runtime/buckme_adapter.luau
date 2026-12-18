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
    print("[AutoLust][BuckMe] " .. message)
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
    if not BuckMe.is_available() or player_id == nil then
        log("Odczyt salda jest niedostępny.")
        return nil
    end

    -- TODO: podłączyć prawdziwy odczyt salda BuckMe.
    return nil
end

function BuckMe.debit(player_id, total, confirmation)
    if not BuckMe.can_debit() then
        log("Pobieranie środków jest wyłączone.")
        return nil
    end

    if player_id == nil
        or not BuckMe.validate_total(total)
        or confirmation ~= true then
        log("Odrzucono nieprawidłową lub niepotwierdzoną płatność.")
        return nil
    end

    -- TODO: odczytać saldo przed transakcją.
    -- TODO: pobrać dokładną kwotę tylko raz.
    -- TODO: odebrać transaction_id.
    -- TODO: odczytać saldo po transakcji.
    return nil
end

return BuckMe
