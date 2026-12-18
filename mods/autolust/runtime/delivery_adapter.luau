-- AutoLust delivery adapter
-- Przygotowuje zamówienie do późniejszej dostawy.
-- Nie tworzy pojazdu i nie zmienia zapisu gry.

local Delivery = {}

Delivery.config = {
    enabled = false,
    allow_spawn = false,
    allow_save = false,
    pickup_points = {
        "autolust_showroom",
        "player_garage",
    },
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Delivery] " .. message)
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

function Delivery.create_order(vehicle_id, total, player_id)
    if not Delivery.config.enabled then
        return result("FEATURE_DISABLED", "Dostawa jest wyłączona.")
    end

    if vehicle_id == nil or player_id == nil or type(total) ~= "number" or total <= 0 then
        return result("INVALID_INPUT", "Nieprawidłowe dane zamówienia.")
    end

    return result("OK", "Zamówienie utworzone.", {
        id = "pending",
        vehicle_id = vehicle_id,
        total = total,
        player_id = player_id,
        status = "paid_pending_delivery",
        delivered = false,
    })
end

function Delivery.is_valid_point(point_id)
    for _, point in ipairs(Delivery.config.pickup_points) do
        if point == point_id then
            return true
        end
    end

    return false
end

function Delivery.deliver(order, point_id)
    if not Delivery.config.enabled then
        return result("FEATURE_DISABLED", "Dostawa jest wyłączona.")
    end

    if type(order) ~= "table" then
        return result("UNKNOWN_ORDER", "Nie znaleziono zamówienia.")
    end

    if order.delivered == true then
        return result("ALREADY_DELIVERED", "To zamówienie zostało już dostarczone.")
    end

    if not Delivery.is_valid_point(point_id) then
        return result("INVALID_DELIVERY_POINT", "Nieprawidłowy punkt dostawy.")
    end

    if not Delivery.config.allow_spawn or not Delivery.config.allow_save then
        return result("API_UNAVAILABLE", "Spawn lub zapis własności nie jest dostępny.")
    end

    return result("TRANSACTION_UNCERTAIN", "Dostawa nie została wykonana.")
end

return Delivery
