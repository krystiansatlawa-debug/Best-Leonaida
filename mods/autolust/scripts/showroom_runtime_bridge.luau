-- AutoLust showroom interaction.
-- Opens the phone app from a world prompt or Q / RB input.

local Prompt = require("prompt_helpers")

local M = {
  prompt_id = nil,
  active = false
}

local function pressed()
  local keyboard = vise.input and vise.input.just_pressed
  local pad = vise.input and vise.input.pad_just_pressed

  if type(keyboard) == "function" then
    local ok, value = pcall(keyboard, "Q")
    if ok and value == true then
      return true
    end
  end

  if type(pad) == "function" then
    local ok, value = pcall(pad, "RB")
    if ok and value == true then
      return true
    end
  end

  return false
end

function M.register(position)
  if position == nil then
    return { ok = false, code = "SHOWROOM_POSITION_REQUIRED" }
  end

  M.prompt_id = Prompt.at(position, "Otwórz AutoLust", "Q / RB")
  if M.prompt_id == nil then
    return { ok = false, code = "PROMPT_API_UNAVAILABLE" }
  end

  M.active = true
  return { ok = true, code = "SHOWROOM_INTERACTION_REGISTERED" }
end

function M.tick(open_phone)
  if not M.active or type(open_phone) ~= "function" then
    return { ok = false, code = "SHOWROOM_INTERACTION_NOT_READY" }
  end

  if M.prompt_id ~= nil and Prompt.pressed(M.prompt_id) or pressed() then
    local ok = pcall(open_phone, "autolust")
    return {
      ok = ok,
      code = ok and "AUTOLUST_OPEN_REQUESTED" or "AUTOLUST_OPEN_FAILED"
    }
  end

  return { ok = true, code = "WAITING_FOR_INPUT" }
end

function M.remove()
  if M.prompt_id ~= nil then
    Prompt.remove(M.prompt_id)
  end

  M.prompt_id = nil
  M.active = false
  return { ok = true, code = "SHOWROOM_INTERACTION_REMOVED" }
end

return M
