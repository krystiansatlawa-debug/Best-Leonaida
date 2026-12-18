-- AutoLust showroom interaction adapter
-- Przygotowuje prompt przy salonie. Nie wykonuje zakupów ani spawnu.

local Interaction = {}

Interaction.config = {
    enabled = false,
    dealership_id = "autolust_main",
    prompt = "Przeglądaj ofertę AutoLust",
    keyboard_key = "Q",
    controller_button = "RB",
}

local prompt_api = nil
local prompt_id = nil

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Showroom] " .. message)
    end
end

local function load_prompt_api()
    local ok, api = pcall(function()
        return require("prompt_helpers")
    end)

    if ok and api ~= nil then
        prompt_api = api
        return true
    end

    log("prompt_helpers niedostępne.")
    return false
end

function Interaction.enable_for_test(position)
    if not Interaction.config.enabled then
        return {
            ok = false,
            code = "FEATURE_DISABLED",
            message = "Prompt salonu jest wyłączony.",
        }
    end

    if type(position) ~= "table"
        or type(position.x) ~= "number"
        or type(position.y) ~= "number"
        or type(position.z) ~= "number" then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Brak poprawnej pozycji salonu.",
        }
    end

    if not prompt_api and not load_prompt_api() then
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "Brak prompt_helpers w VISE.",
        }
    end

    local ok, id = pcall(function()
        return prompt_api.at(
            position.x,
            position.y,
            position.z,
            Interaction.config.prompt
        )
    end)

    if not ok or id == nil then
        return {
            ok = false,
            code = "API_UNAVAILABLE",
            message = "Nie udało się utworzyć promptu salonu.",
        }
    end

    prompt_id = id
    log("Prompt AutoLust został utworzony.")
    return {
        ok = true,
        code = "OK",
        data = {
            id = prompt_id,
            keyboard = Interaction.config.keyboard_key,
            controller = Interaction.config.controller_button,
        },
    }
end

function Interaction.pressed()
    if prompt_api == nil or prompt_id == nil then
        return false
    end

    local ok, pressed = pcall(function()
        return prompt_api.pressed(prompt_id)
    end)

    return ok and pressed == true
end

function Interaction.close()
    if prompt_api and prompt_id and type(prompt_api.remove) == "function" then
        pcall(function()
            prompt_api.remove(prompt_id)
        end)
    end

    prompt_id = nil
    log("Interakcja AutoLust zamknięta.")
end

return Interaction
