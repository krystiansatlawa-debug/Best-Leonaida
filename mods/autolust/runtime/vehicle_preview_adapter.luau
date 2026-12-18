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
    print("[AutoLust][Preview] " .. message)
end

function Preview.can_preview()
    return Preview.config.enabled == true
        and Preview.config.allow_spawn == true
        and Preview.config.temporary_only == true
end

function Preview.open(vehicle_id, customization)
    if not Preview.can_preview() then
        log("Podgląd pojazdu jest jeszcze wyłączony.")
        return false
    end

    if vehicle_id == nil then
        log("Brak identyfikatora pojazdu.")
        return false
    end

    -- TODO: użyć tymczasowego spawnu VISE.
    -- TODO: zastosować wyłącznie kosmetyczne ustawienia podglądu.
    -- TODO: usunąć pojazd przy zamknięciu ekranu.
    return false
end

function Preview.close()
    if Preview.config.delete_on_close then
        -- TODO: usunąć wyłącznie tymczasowy pojazd AutoLust.
        log("Zamykanie podglądu bez zapisu pojazdu.")
    end
end

return Preview
