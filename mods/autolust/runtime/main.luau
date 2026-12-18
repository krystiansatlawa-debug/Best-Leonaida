-- AutoLust runtime entry point
-- Bezpieczny start moda przez jeden plik.

local function log(message)
    print("[AutoLust][Main] " .. message)
end

local ok, runtime = pcall(function()
    return require("autolust_runtime")
end)

if not ok or runtime == nil or type(runtime.start) ~= "function" then
    log("Koordynator AutoLust jest niedostępny — mod pozostaje nieaktywny.")
    return false
end

local started, result = pcall(runtime.start)

if not started then
    log("Błąd inicjalizacji AutoLust — " .. tostring(result))
    return false
end

log("AutoLust załadowany w trybie bezpiecznym.")
return result
