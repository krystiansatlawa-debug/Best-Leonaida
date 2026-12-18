-- AutoLust VISE adapter
-- Etap 1: punkt wejścia i bezpieczne guardy.
-- Zakupy oraz spawn pozostają wyłączone do czasu potwierdzenia API runtime.

local AutoLust = {}

AutoLust.config = {
    enabled = true,
    purchasesEnabled = false,
    mapMarkersEnabled = false,
    showroomInteractionEnabled = false,
    phoneRegistrationEnabled = true,
}

local function log(message)
    print("[AutoLust] " .. message)
end

local function register_phone_app()
    if not AutoLust.config.phoneRegistrationEnabled then
        log("Rejestracja aplikacji telefonu wyłączona.")
        return false
    end

    local ok, adapter = pcall(function()
        return require("phone_app_adapter")
    end)

    if not ok or adapter == nil or type(adapter.register) ~= "function" then
        log("Adapter telefonu niedostępny — pomijam rejestrację.")
        return false
    end

    local registered, result = pcall(adapter.register)
    if not registered then
        log("Adapter telefonu zgłosił błąd — " .. tostring(result))
        return false
    end

    return result == true
end

function AutoLust.start()
    if not AutoLust.config.enabled then
        log("Adapter wyłączony.")
        return false
    end

    log("Adapter VISE uruchomiony w trybie bezpiecznym.")
    log("Katalog i UI mogą działać, ale płatności, markery i spawn są wyłączone.")

    local phone_registered = register_phone_app()
    if phone_registered then
        log("Aplikacja telefonu przygotowana do użycia.")
    else
        log("Aplikacja pozostaje dostępna przez manifest testowy.")
    end

    -- TODO: zarejestrować map POI AutoLust.
    -- TODO: podłączyć interakcję z pracownikiem salonu.
    -- TODO: podłączyć BuckMe dopiero po odczycie salda i potwierdzeniu transakcji.
    -- TODO: podłączyć spawn oraz zapis własności pojazdu.

    return true
end

function AutoLust.canPurchase()
    return AutoLust.config.purchasesEnabled == true
end

function AutoLust.canUseShowroomInteraction()
    return AutoLust.config.showroomInteractionEnabled == true
end

function AutoLust.canUseMapMarkers()
    return AutoLust.config.mapMarkersEnabled == true
end

return AutoLust
