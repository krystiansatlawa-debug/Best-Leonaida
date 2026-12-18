-- AutoLust customization adapter
-- Waliduje i wycenia opcje personalizacji bez zapisu w grze.

local Customization = {}

Customization.config = {
    enabled = false,
    apply_to_vehicle = false,
    save_to_ownership = false,
}

Customization.options = {
    paint_premium = 2500,
    custom_plate = 1200,
    sport_wheels = 8500,
    performance_package = 18000,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Customization] " .. message)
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

function Customization.calculate_total(base_price, selected)
    if type(base_price) ~= "number" or base_price < 0 then
        return result("INVALID_INPUT", "Nieprawidłowa cena bazowa.")
    end

    local total = base_price
    local chosen = {}

    if type(selected) == "table" then
        for option, enabled in pairs(selected) do
            if enabled == true and Customization.options[option] ~= nil then
                total = total + Customization.options[option]
                table.insert(chosen, option)
            end
        end
    end

    return result("OK", "Cena personalizacji wyliczona.", {
        base_price = base_price,
        customization_price = total - base_price,
        total = total,
        selected = chosen,
    })
end

function Customization.validate(selected)
    if type(selected) ~= "table" then
        return result("INVALID_INPUT", "Brak opcji personalizacji.")
    end

    for option, enabled in pairs(selected) do
        if Customization.options[option] == nil or type(enabled) ~= "boolean" then
            return result("INVALID_INPUT", "Nieznana opcja personalizacji.")
        end
    end

    return result("OK", "Opcje personalizacji są poprawne.", selected)
end

function Customization.apply(vehicle_id, selected)
    if not Customization.config.enabled
        or not Customization.config.apply_to_vehicle
        or not Customization.config.save_to_ownership then
        return result("FEATURE_DISABLED", "Personalizacja pozostaje wyłączona.")
    end

    if vehicle_id == nil then
        return result("INVALID_INPUT", "Brak identyfikatora pojazdu.")
    end

    local validation = Customization.validate(selected)
    if not validation.ok then
        return validation
    end

    return result("API_UNAVAILABLE", "Brak potwierdzonego API personalizacji VISE.")
end

return Customization
