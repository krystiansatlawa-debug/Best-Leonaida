-- AutoLust runtime coordinator
-- Jeden punkt startowy dla adapterów telefonu, interakcji i mapy.
-- Wszystkie funkcje świata gry pozostają bezpiecznie wyłączone domyślnie.

local Runtime = {}

Runtime.features = {
    phone_app_runtime_registration = false,
    map_poi = false,
    showroom_prompt = false,
    controller_input = false,
    keyboard_input = false,
    static_catalogue = true,
    vehicle_preview = false,
    customization = false,
    buckme_balance = false,
    purchase = false,
    delivery = false,
    vehicle_spawn = false,
    ownership_save = false,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Runtime] " .. message)
    end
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

    local vise_adapter = load_module("vise_adapter")
    local phone = load_module("phone_app_adapter")
    local interaction = load_module("showroom_interaction_adapter")
    local input = load_module("input_adapter")
    local map = load_module("map_poi_adapter")
    local catalog = load_module("catalog_adapter")
    local models = load_module("model_registry_adapter")
    local preview = load_module("vehicle_preview_adapter")
    local customization = load_module("customization_adapter")
    local buckme = load_module("buckme_adapter")
    local purchase = load_module("purchase_adapter")
    local delivery = load_module("delivery_adapter")
    local ownership = load_module("ownership_adapter")

    local started = false

    if vise_adapter and type(vise_adapter.start) == "function" then
        started = vise_adapter.start() == true or started
    end

    if models and models.config and models.config.require_verified then
        log("Rejestr modeli aktywny — niezweryfikowane modele są blokowane.")
    end

    if catalog and Runtime.features.static_catalogue and catalog.is_available() then
        log("Katalog statyczny AutoLust jest dostępny dla UI.")
    else
        log("Katalog AutoLust pozostaje niedostępny.")
    end

    if preview and Runtime.features.vehicle_preview and preview.can_preview() then
        log("Podgląd pojazdów jest aktywny.")
    else
        log("Podgląd pojazdów pozostaje wyłączony.")
    end

    if customization and Runtime.features.customization then
        log("Personalizacja jest aktywna.")
    else
        log("Personalizacja pozostaje wyłączona.")
    end

    if purchase and Runtime.features.purchase and buckme then
        log("Przepływ zakupu jest aktywny.")
    else
        log("Przepływ zakupu pozostaje wyłączony.")
    end

    if buckme and Runtime.features.buckme_balance and buckme.is_available() then
        log("Most BuckMe jest aktywny.")
    else
        log("Most BuckMe pozostaje wyłączony.")
    end

    if delivery and Runtime.features.delivery then
        log("Adapter dostawy jest aktywny.")
    else
        log("Adapter dostawy pozostaje wyłączony.")
    end

    if ownership and Runtime.features.ownership_save then
        log("Adapter własności jest aktywny.")
    else
        log("Zapis własności pozostaje wyłączony.")
    end

    if Runtime.features.controller_input or Runtime.features.keyboard_input then
        if input and type(input.enable) == "function" then
            input.enable()
        end
    else
        log("Obsługa Q/RB pozostaje wyłączona.")
    end

    if Runtime.features.phone_app_runtime_registration
        and phone
        and type(phone.register) == "function" then
        phone.register()
    else
        log("Rejestracja runtime telefonu pozostaje wyłączona.")
    end

    if Runtime.features.showroom_prompt
        and interaction
        and type(interaction.enable_for_test) == "function" then
        interaction.enable_for_test()
    else
        log("Prompt salonu pozostaje wyłączony.")
    end

    if Runtime.features.map_poi
        and map
        and type(map.register_test_marker) == "function" then
        map.register_test_marker()
    else
        log("Marker mapy pozostaje wyłączony.")
    end

    log("Koordynator zakończył inicjalizację w trybie bezpiecznym.")
    return started
end

return Runtime
