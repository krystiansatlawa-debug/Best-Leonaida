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
    print("[AutoLust][Customization] " .. message)
end

function Customization.calculate_total(base_price, selected)
    if type(base_price) ~= "number" or base_price < 0 then
        return nil
    end

    local total = base_price
    if type(selected) ~= "table" then
        return total
    end

    for option, enabled in pairs(selected) do
        if enabled == true and Customization.options[option] ~= nil then
            total = total + Customization.options[option]
        end
    end

    return total
end

function Customization.validate(selected)
    if type(selected) ~= "table" then
        return false
    end

    for option, enabled in pairs(selected) do
        if Customization.options[option] == nil or type(enabled) ~= "boolean" then
            return false
        end
    end

    return true
end

function Customization.apply(vehicle_id, selected)
    if not Customization.config.enabled
        or not Customization.config.apply_to_vehicle
        or not Customization.config.save_to_ownership then
        log("Personalizacja pozostaje wyłączona.")
        return false
    end

    if vehicle_id == nil or not Customization.validate(selected) then
        return false
    end

    -- TODO: zastosować opcje przez API VISE.
    -- TODO: zapisać ustawienia dopiero po potwierdzonej płatności.
    return false
end

return Customization
