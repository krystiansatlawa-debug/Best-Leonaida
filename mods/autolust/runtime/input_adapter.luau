-- AutoLust input adapter
-- Obsługuje Q na klawiaturze i RB na kontrolerze przez VISE.

local Input = {}

Input.config = {
    enabled = false,
    keyboard = "Q",
    controller = "RB",
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Input] " .. message)
    end
end

function Input.is_available()
    return vise ~= nil and vise.input ~= nil
end

function Input.just_pressed()
    if not Input.config.enabled or not Input.is_available() then
        return false
    end

    local keyboard = type(vise.input.just_pressed) == "function"
        and vise.input.just_pressed(Input.config.keyboard) == true

    local controller = type(vise.input.pad_just_pressed) == "function"
        and vise.input.pad_just_pressed(Input.config.controller) == true

    return keyboard or controller
end

function Input.enable()
    if not Input.is_available() then
        log("API wejścia VISE jest niedostępne.")
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "Brak vise.input.",
        }
    end

    Input.config.enabled = true
    log("Obsługa Q/RB została aktywowana.")
    return {
        ok = true,
        code = "OK",
        data = {
            keyboard = Input.config.keyboard,
            controller = Input.config.controller,
        },
    }
end

function Input.disable()
    Input.config.enabled = false
end

return Input
