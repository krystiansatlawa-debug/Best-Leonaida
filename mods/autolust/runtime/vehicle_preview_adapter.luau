-- AutoLust vehicle preview adapter
-- Przygotowuje podgląd pojazdu w salonie.
-- Nie tworzy trwałego pojazdu i nie zapisuje stanu gry.

local Preview = {}

Preview.config = {
    enabled = false,
    allow_spawn = false,
    temporary_only = true,
    delete_on_close = true,
}

Preview.active_vehicle = nil

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Preview] " .. message)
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

function Preview.can_preview()
    return Preview.config.enabled == true
        and Preview.config.allow_spawn == true
        and Preview.config.temporary_only == true
end

function Preview.open(model_entry, position, customization)
    if not Preview.can_preview() then
        return result("FEATURE_DISABLED", "Podgląd pojazdu jest wyłączony.")
    end

    if type(model_entry) ~= "table"
        or model_entry.verified ~= true
        or model_entry.model_hash == nil then
        return result("MODEL_UNVERIFIED", "Model pojazdu nie został zweryfikowany.")
    end

    if type(position) ~= "table"
        or type(position.x) ~= "number"
        or type(position.y) ~= "number"
        or type(position.z) ~= "number" then
        return result("INVALID_INPUT", "Brak poprawnej pozycji podglądu.")
    end

    local spawner = nil
    if vise and vise.gameui and type(vise.gameui.spawnVehicle) == "function" then
        spawner = vise.gameui.spawnVehicle
    elseif vise and vise.spawn and type(vise.spawn.vehicle) == "function" then
        spawner = vise.spawn.vehicle
    end

    if spawner == nil then
        return result("API_UNAVAILABLE", "Brak bezpiecznego spawnu pojazdu w VISE.")
    end

    local ok, vehicle = pcall(function()
        return spawner(model_entry.model_hash, position.x, position.y, position.z, 0.0, {
            temporary = true,
            mission_entity = false,
            customization = customization,
        })
    end)

    if not ok or vehicle == nil or vehicle == false then
        return result("API_UNAVAILABLE", "VISE odrzuciło tymczasowy podgląd.")
    end

    Preview.active_vehicle = vehicle
    log("Utworzono tymczasowy podgląd pojazdu.")
    return result("OK", "Podgląd pojazdu utworzony.", vehicle)
end

function Preview.close()
    if Preview.active_vehicle ~= nil then
        if vise and vise.gameui and type(vise.gameui.deleteVehicle) == "function" then
            pcall(vise.gameui.deleteVehicle, Preview.active_vehicle)
        elseif vise and vise.spawn and type(vise.spawn.delete_vehicle) == "function" then
            pcall(vise.spawn.delete_vehicle, Preview.active_vehicle)
        end
        Preview.active_vehicle = nil
    end

    log("Zamknięto podgląd bez zapisu pojazdu.")
end

return Preview
