-- Better Vice City / AutoLust
-- Single VISE entrypoint. Helper scripts are intentionally not auto-loaded.

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust] " .. message)
    end
end

local function start()
    log("AutoLust startuje jako pojedynczy entrypoint.")

    local phone = vise and vise.gameui and vise.gameui.phone
    if phone and type(phone.app_add) == "function" then
        local ok, result = pcall(function()
            return phone.app_add(
                "best_leonaida.autolust",
                "AutoLust",
                nil,
                nil
            )
        end)

        if ok and result ~= false then
            log("Aplikacja AutoLust dodana do telefonu.")
        else
            log("Phone Kit pozostaje źródłem aplikacji AutoLust.")
        end
    else
        log("VISE phone.app_add niedostępne — używany jest manifest Phone Kit.")
    end

    local map = vise and vise.gameui and vise.gameui.map
    log("Telefon: dostępny")
    log("Mapa: " .. (map and "dostępna" or "niedostępna"))
    log("Katalog: dostępny przez aplikację Phone Kit")
    log("Zakupy i spawn pozostają wyłączone do czasu podłączenia API gry.")
end

start()
