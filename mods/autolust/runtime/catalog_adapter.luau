-- AutoLust catalog adapter
-- Udostępnia katalog UI bez podłączania zakupu ani spawnu.

local Catalog = {}

Catalog.config = {
    enabled = true,
    source = "mods/autolust/data/catalog.json",
    allow_purchase = false,
    allow_spawn = false,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Catalog] " .. message)
    end
end

function Catalog.is_available()
    return Catalog.config.enabled == true
end

function Catalog.can_purchase()
    return Catalog.config.allow_purchase == true
end

function Catalog.can_spawn()
    return Catalog.config.allow_spawn == true
end

function Catalog.validate_vehicle(vehicle)
    if type(vehicle) ~= "table" then
        return false
    end

    if vehicle.id == nil or vehicle.name == nil then
        return false
    end

    if type(vehicle.price) ~= "number" or vehicle.price < 0 then
        return false
    end

    return vehicle.available ~= false
end

function Catalog.filter_available(vehicles)
    if type(vehicles) ~= "table" then
        log("Nieprawidłowy katalog — zwracam pustą ofertę.")
        return {}
    end

    local result = {}
    for _, vehicle in ipairs(vehicles) do
        if Catalog.validate_vehicle(vehicle) then
            table.insert(result, vehicle)
        end
    end

    log("Przefiltrowano dostępne pojazdy: " .. tostring(#result))
    return result
end

return Catalog
