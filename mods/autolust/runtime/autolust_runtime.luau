-- Better Vice City / AutoLust
-- Direct Phone Kit registration with a real tile icon.

local tile = nil
local icon = nil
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
    local ui = vise and vise.gameui
    if phone == nil or type(phone.app_add) ~= "function"
        or ui == nil or type(ui.picture_load) ~= "function" then
        return
    end

    if icon == nil then
        local ok, key = pcall(ui.picture_load, "autolust/icon.png", "autolust_tile")
        if ok and type(key) == "string" then
            icon = key
        else
            log("Nie udało się załadować ikony AutoLust.")
            return
        end
    end

    local ok, result, reason = pcall(function()
        return phone.app_add("autolust", "AutoLust", icon)
    end)

    if ok and type(result) == "number" then
        tile = result
        log("Kafelek AutoLust dodany do telefonu: " .. tostring(tile))
    elseif ok and reason ~= nil then
        log("Rejestracja AutoLust odrzucona: " .. tostring(reason))
    elseif not ok then
        log("Rejestracja AutoLust odrzucona: " .. tostring(result))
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
        if icon ~= nil and vise.gameui and type(vise.gameui.picture_release) == "function" then
            pcall(vise.gameui.picture_release, icon)
        end
    end)
end

log("AutoLust entrypoint załadowany; oczekuje na gotową siatkę telefonu.")
