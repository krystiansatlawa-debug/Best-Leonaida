-- AutoLust map POI adapter
-- Rejestruje wyłącznie własne markery AutoLust.
-- Domyślnie wyłączony do czasu potwierdzenia API VISE.

local MapPOI = {}

MapPOI.config = {
    enabled = false,
    test_only = true,
    marker_id = "best_leonaida.autolust.main",
    label = "AutoLust",
    category = "vehicle_dealership",
    remove_only_own_markers = true,
}

local function log(message)
    print("[AutoLust][Map] " .. message)
end

function MapPOI.register_test_marker()
    if not MapPOI.config.enabled then
        log("Markery mapy są wyłączone.")
        return false
    end

    if not MapPOI.config.test_only then
        log("Tryb testowy nie jest aktywny — odrzucono marker.")
        return false
    end

    -- TODO: podłączyć vise.gameui GameUI.map.
    -- TODO: podać prawdziwe współrzędne istniejącego salonu.
    -- TODO: użyć własnego identyfikatora, aby nie nadpisać mapy gry.

    log("Marker testowy przygotowany, ale oczekuje na API VISE.")
    return false
end

function MapPOI.remove_own_markers()
    if not MapPOI.config.remove_only_own_markers then
        log("Odmowa usunięcia markerów — brak ochrony własności.")
        return false
    end

    -- TODO: usuwać wyłącznie markery z prefiksem best_leonaida.autolust.
    log("Sprzątanie markerów AutoLust oczekuje na API VISE.")
    return false
end

return MapPOI
