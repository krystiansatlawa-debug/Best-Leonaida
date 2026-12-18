-- Better Vice Dealerships runtime data and controller helpers.
-- This module is intentionally independent from the legacy ViceDealerships.asi.

local M = {}

M.dealers = {
    { id = "southside", label = "Southside Motors", x = -583.59, y = 1459.79, z = 3.07506, filter = "sport" },
    { id = "ocean_beach", label = "Ocean Beach Auto", x = -1644.22, y = -1742.17, z = 5.39029, filter = "luxury" },
    { id = "little_haiti", label = "Little Haiti Garage", x = -1637.02, y = -1797.41, z = 5.35720, filter = "classic" },
    { id = "vice_point", label = "Vice Point Performance", x = -1620.76, y = -1883.64, z = 5.30650, filter = "performance" },
    { id = "key_largo", label = "Key Largo Offroad", x = -1579.26, y = -2195.73, z = 5.06635, filter = "offroad" },
    { id = "port_boat", label = "Port Vice Marine", x = -1598.09, y = -2325.93, z = 4.85738, filter = "marine" },
    { id = "island_motors", label = "Island Motors", x = -1970.32, y = -2334.66, z = 5.04010, filter = "all" },
}

M.pad = {
    confirm = { "A", "CROSS" },
    cancel = { "B", "CIRCLE" },
    up = "DPAD_UP",
    down = "DPAD_DOWN",
    left = "DPAD_LEFT",
    right = "DPAD_RIGHT",
}

local function distance_sq(a, b)
    local dx = a.x - b.x
    local dy = a.y - b.y
    local dz = (a.z or 0) - (b.z or 0)
    return dx * dx + dy * dy + dz * dz
end

function M.nearest(position, max_distance)
    local best = nil
    local best_distance = (max_distance or math.huge) ^ 2
    for _, dealer in ipairs(M.dealers) do
        local d = distance_sq(position, dealer)
        if d <= best_distance then
            best = dealer
            best_distance = d
        end
    end
    return best, math.sqrt(best_distance)
end

function M.accepts(dealer, vehicle_class)
    return dealer ~= nil and (dealer.filter == "all" or dealer.filter == vehicle_class)
end

function M.is_pressed(input, names)
    if input == nil or type(input.pad_just_pressed) ~= "function" then return false end
    for _, name in ipairs(names) do
        if input.pad_just_pressed(name) then return true end
    end
    return false
end

return M
