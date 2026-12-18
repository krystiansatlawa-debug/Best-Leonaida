-- AutoLust model registry adapter
-- Nie pozwala użyć modelu bez potwierdzonego hashy i sprawdzenia runtime.

local Models = {}

Models.config = {
    enabled = true,
    require_verified = true,
    runtime_build = "1.0.2.1",
}

local function log(message)
    if vise and type(vise.log) == "function" then
        vise.log("[AutoLust][Models] " .. message)
    end
end

function Models.validate(entry)
    if type(entry) ~= "table" then
        return {
            ok = false,
            code = "INVALID_INPUT",
            message = "Nieprawidłowy wpis modelu.",
        }
    end

    if entry.verified ~= true or entry.game_model == nil or entry.model_hash == nil then
        return {
            ok = false,
            code = "MODEL_UNVERIFIED",
            message = "Model nie został jeszcze zweryfikowany w runtime.",
        }
    end

    return {
        ok = true,
        code = "OK",
        data = entry,
    }
end

function Models.can_spawn(entry)
    if not Models.config.enabled or not Models.config.require_verified then
        return false
    end

    return Models.validate(entry).ok
end

function Models.runtime_matches(build)
    if build ~= Models.config.runtime_build then
        log("Niezgodny build GTA VI/VISE.")
        return false
    end

    return true
end

return Models
