-- AutoLust runtime model lookup.
-- Resolves GTA VI vehicle model hashes without shipping invented values.

local M = {}

local function safe_call(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local ok, value = pcall(fn, ...)
  if ok then
    return value
  end
  return nil
end

function M.resolve(game_model)
  if type(game_model) ~= "string" or game_model == "" then
    return {
      ok = false,
      code = "MODEL_NAME_REQUIRED"
    }
  end

  local hash = safe_call(vise.mm3_64, game_model)
  if hash == nil then
    hash = safe_call(vise.joaat, game_model)
  end

  if hash == nil then
    return {
      ok = false,
      code = "MODEL_HASH_UNAVAILABLE",
      game_model = game_model
    }
  end

  return {
    ok = true,
    game_model = game_model,
    model_hash = hash,
    verified = false,
    requires_model_exists_check = true
  }
end

function M.can_spawn(game_model, model_exists_check)
  local resolved = M.resolve(game_model)
  if not resolved.ok then
    return resolved
  end

  if type(model_exists_check) ~= "function" then
    return {
      ok = false,
      code = "MODEL_EXISTS_CHECK_REQUIRED",
      game_model = game_model,
      model_hash = resolved.model_hash
    }
  end

  local exists = safe_call(model_exists_check, resolved.model_hash, game_model)
  if exists ~= true then
    return {
      ok = false,
      code = "MODEL_NOT_VERIFIED_IN_RUNTIME",
      game_model = game_model,
      model_hash = resolved.model_hash
    }
  end

  resolved.verified = true
  return resolved
end

return M
