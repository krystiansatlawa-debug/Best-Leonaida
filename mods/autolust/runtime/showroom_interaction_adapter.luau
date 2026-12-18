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

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Showroom] " .. message)
    end
end

function Interaction.enable_for_test()
    log("Test interakcji pozostaje wyłączony do potwierdzenia API VISE.")
    return false
end

function Interaction.on_player_near_showroom(player_id)
    if not Interaction.config.enabled then
        return false
    end

    if player_id == nil then
        log("Brak identyfikatora gracza — pomijam prompt.")
        return false
    end

    log("Prompt salonu oczekuje na potwierdzone API VISE.")
    return false
end

function Interaction.close()
    log("Interakcja AutoLust zamknięta.")
end

return Interaction
