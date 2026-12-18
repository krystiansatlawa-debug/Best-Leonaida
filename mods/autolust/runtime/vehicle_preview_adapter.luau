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

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Preview] " .. message)
    end
end

function Preview.can_preview()
    return Preview.config.enabled == true
        and Preview.config.allow_spawn == true
        and Preview.config.temporary_only == true
end

function Preview.open(vehicle_id, customization)
    if not Preview.can_preview() then
        log("Podgląd pojazdu jest jeszcze wyłączony.")
        return {
            ok = false,
            code = "FEATURE_DISABLED",
            message = "Podgląd pojazdu jest wyłączony.",
        }
    end

    if vehicle_id == nil then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Brak identyfikatora pojazdu.",
        }
    end

    return {
        ok = false,
        code = "API_UNAVAILABLE",
        message = "Brak potwierdzonego tymczasowego spawnu VISE.",
    }
end

function Preview.close()
    if Preview.config.delete_on_close then
        log("Zamykanie podglądu bez zapisu pojazdu.")
    end
end

return Preview
