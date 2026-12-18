-- AutoLust phone application adapter
-- Rejestracja aplikacji przez VISE z bezpiecznym fallbackiem.

local PhoneAdapter = {}

PhoneAdapter.config = {
    enabled = true,
    app_id = "best_leonaida.autolust",
    title = "AutoLust",
    icon = nil,
    screen = nil,
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Phone] " .. message)
    end
end

function PhoneAdapter.register()
    if not PhoneAdapter.config.enabled then
        log("Rejestracja aplikacji wyłączona.")
        return false
    end

    local phone = nil
    if vise and vise.gameui and vise.gameui.phone then
        phone = vise.gameui.phone
    end

    if phone and type(phone.app_add) == "function" then
        local ok, result = pcall(function()
            return phone.app_add(
                PhoneAdapter.config.app_id,
                PhoneAdapter.config.title,
                PhoneAdapter.config.icon,
                PhoneAdapter.config.screen
            )
        end)

        if ok and result ~= false then
            log("AutoLust dodany do siatki telefonu przez VISE.")
            return true
        end

        log("VISE odrzuciło rejestrację aplikacji telefonu.")
    else
        log("phone.app_add niedostępne — pozostaje manifest phone-kit.")
    end

    return false
end

return PhoneAdapter
