-- AutoLust phone application adapter
-- Rejestracja jest celowo osłonięta, dopóki wybrana wersja VISE nie zostanie
-- potwierdzona w środowisku testowym.

local PhoneAdapter = {}

PhoneAdapter.config = {
    enabled = true,
    app_id = "best_leonaida.autolust",
    title = "AutoLust",
    entry = "mods/autolust/scripts/phone_kit/apps/autolust/index.html",
}

local function log(message)
    print("[AutoLust][Phone] " .. message)
end

local function try_load_phone_shell()
    local ok, shell = pcall(function()
        return require("phone_app")
    end)

    if not ok or shell == nil then
        log("phone_app niedostępne — aplikacja pozostaje w trybie manifestu.")
        return nil
    end

    return shell
end

function PhoneAdapter.register()
    if not PhoneAdapter.config.enabled then
        log("Rejestracja aplikacji wyłączona.")
        return false
    end

    local shell = try_load_phone_shell()
    if shell == nil then
        return false
    end

    -- Różne wersje VISE mogą udostępniać różne sygnatury.
    -- Nie wywołujemy niepotwierdzonej funkcji automatycznie.
    if type(shell.register) ~= "function" then
        log("Brak potwierdzonej funkcji register — pomijam rejestrację.")
        return false
    end

    local ok, result = pcall(function()
        return shell.register({
            id = PhoneAdapter.config.app_id,
            title = PhoneAdapter.config.title,
            entry = PhoneAdapter.config.entry,
        })
    end)

    if not ok then
        log("Rejestracja odrzucona przez runtime — " .. tostring(result))
        return false
    end

    log("AutoLust zarejestrowany w telefonie.")
    return result ~= false
end

return PhoneAdapter
