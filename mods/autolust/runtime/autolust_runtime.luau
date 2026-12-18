-- AutoLust runtime coordinator
-- Jeden punkt startowy dla adapterów telefonu, interakcji i mapy.
-- Wszystkie funkcje świata gry pozostają bezpiecznie wyłączone domyślnie.

local Runtime = {}

local function log(message)
    print("[AutoLust][Runtime] " .. message)
end

local function load_module(name)
    local ok, module = pcall(function()
        return require(name)
    end)

    if not ok then
        log("Nie udało się załadować modułu " .. name .. ": " .. tostring(module))
        return nil
    end

    return module
end

function Runtime.start()
    log("Uruchamianie koordynatora AutoLust.")

    local vise = load_module("vise_adapter")
    local phone = load_module("phone_app_adapter")
    local interaction = load_module("showroom_interaction_adapter")
    local map = load_module("map_poi_adapter")

    local started = false

    if vise and type(vise.start) == "function" then
        started = vise.start() == true or started
    end

    if phone and type(phone.register) == "function" then
        phone.register()
    end

    if interaction and type(interaction.enable_for_test) == "function" then
        interaction.enable_for_test()
    end

    if map and type(map.register_test_marker) == "function" then
        map.register_test_marker()
    end

    log("Koordynator zakończył inicjalizację w trybie bezpiecznym.")
    return started
end

return Runtime
