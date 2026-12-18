-- Better Vice City / AutoLust
-- Direct Phone Kit registration, following the working Leonida Exchange pattern.

local tile = nil
local elapsed = 0
local last_try = -1

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust] " .. message)
    end
end

local function try_register()
    if tile ~= nil then return end
    local phone = vise and vise.gameui and vise.gameui.phone
    if phone == nil or type(phone.app_add) ~= "function" then return end

    local ok, result, reason = pcall(function()
        return phone.app_add("autolust", "AutoLust", nil)
    end)

    if ok and type(result) == "number" then
        tile = result
        log("Kafelek AutoLust dodany do telefonu: " .. tostring(tile))
    elseif not ok then
        log("Rejestracja AutoLust odrzucona: " .. tostring(result))
    elseif reason ~= nil then
        log("Telefon nie jest jeszcze gotowy: " .. tostring(reason))
    end
end

if vise and type(vise.on_tick) == "function" then
    vise.on_tick(function(dt)
        elapsed += math.max(0, math.min(0.25, dt or 0.016))
        if tile == nil and elapsed >= 3 and elapsed - last_try >= 2 then
            last_try = elapsed
            try_register()
        end
    end)
else
    try_register()
end

if vise and type(vise.on_unload) == "function" then
    vise.on_unload(function()
        if tile ~= nil and vise.gameui and vise.gameui.phone
            and type(vise.gameui.phone.app_remove) == "function" then
            pcall(vise.gameui.phone.app_remove, tile)
        end
        tile = nil
    end)
end

log("AutoLust entrypoint załadowany; oczekuje na gotową siatkę telefonu.")
