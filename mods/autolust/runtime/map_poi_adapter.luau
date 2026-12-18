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
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Map] " .. message)
    end
end

local function get_map_api()
    if vise and vise.gameui and vise.gameui.map then
        return vise.gameui.map
    end
    return nil
end

function MapPOI.register_test_marker(position)
    if not MapPOI.config.enabled or not MapPOI.config.test_only then
        log("Marker testowy pozostaje wyłączony.")
        return {
            ok = false,
            code = "FEATURE_DISABLED",
            message = "Marker mapy jest wyłączony.",
        }
    end

    if type(position) ~= "table"
        or type(position.x) ~= "number"
        or type(position.y) ~= "number"
        or type(position.z) ~= "number" then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Brak poprawnej pozycji markera.",
        }
    end

    local map = get_map_api()
    if map == nil then
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "GameUI.map nie jest dostępne.",
        }
    end

    local add = map.poi_add or map.marker_add or map.add
    if type(add) ~= "function" then
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "Brak funkcji dodawania POI w tej wersji VISE.",
        }
    end

    local ok, marker = pcall(function()
        return add({
            id = MapPOI.config.marker_id,
            label = MapPOI.config.label,
            category = MapPOI.config.category,
            position = position,
        })
    end)

    if not ok or marker == false then
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "VISE odrzuciło rejestrację markera.",
        }
    end

    log("Marker AutoLust został zarejestrowany.")
    return {
        ok = true,
        code = "OK",
        data = marker,
    }
end

function MapPOI.remove_own_markers()
    if not MapPOI.config.remove_only_own_markers then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Brak ochrony własności markerów.",
        }
    end

    local map = get_map_api()
    local remove = map and (map.poi_remove or map.marker_remove or map.remove)
    if type(remove) ~= "function" then
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "Brak funkcji usuwania POI w tej wersji VISE.",
        }
    end

    local ok = pcall(function()
        return remove(MapPOI.config.marker_id)
    end)

    return {
        ok = ok,
        code = ok and "OK" or "API_UNAVAILABLE",
        message = ok and "Usunięto marker AutoLust." or "Nie udało się usunąć markera.",
    }
end

return MapPOI
