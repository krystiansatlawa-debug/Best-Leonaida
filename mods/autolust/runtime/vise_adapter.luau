-- AutoLust VISE adapter
-- Etap 1: punkt wejścia i bezpieczne guardy.
-- Zakupy oraz spawn pozostają wyłączone do czasu potwierdzenia API runtime.

local AutoLust = {}

AutoLust.config = {
    enabled = true,
    purchasesEnabled = false,
    mapMarkersEnabled = false,
    showroomInteractionEnabled = false,
}

local function log(message)
    print("[AutoLust] " .. message)
end

function AutoLust.start()
    if not AutoLust.config.enabled then
        log("Adapter wyłączony.")
        return false
    end

    log("Adapter VISE uruchomiony w trybie bezpiecznym.")
    log("Katalog i UI mogą działać, ale płatności, markery i spawn są wyłączone.")

    -- TODO: zarejestrować aplikację phone-kit po potwierdzeniu API VISE.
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
