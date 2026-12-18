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

function Delivery.create_order(vehicle_id, total, player_id)
    if not Delivery.config.enabled then
        log("Dostawa jest wyłączona.")
        return nil
    end

    if vehicle_id == nil or player_id == nil or type(total) ~= "number" then
        log("Nieprawidłowe dane zamówienia.")
        return nil
    end

    return {
        id = "pending",
        vehicle_id = vehicle_id,
        total = total,
        player_id = player_id,
        status = "paid_pending_delivery",
        delivered = false,
    }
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
        log("Dostawa jest wyłączona.")
        return false
    end

    if type(order) ~= "table" or order.delivered == true then
        return false
    end

    if not Delivery.is_valid_point(point_id) then
        log("Nieznany punkt dostawy.")
        return false
    end

    if not Delivery.config.allow_spawn or not Delivery.config.allow_save then
        log("Spawn i zapis własności pozostają wyłączone.")
        return false
    end

    return false
end

return Delivery
