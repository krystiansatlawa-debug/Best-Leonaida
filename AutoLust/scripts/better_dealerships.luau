-- AutoLust catalogue, navigation and per-showroom map markers.
local C = require("autolust_catalog")
local Specs = require("autolust_specs")
local Showroom = require("autolust_showroom")
local Marlin = require("autolust_marlin")
local Seller = require("autolust_seller")
local UI = require("game_ui")
local map = UI.map
local positions = vise.storage.get("autolust_positions") or {}
local markers, styles, sprites = {}, {}, {}
local by_id = {}
for _, s in ipairs(C.shops) do by_id[s.id] = s end
for _, s in ipairs(C.points) do by_id[s.id] = s end
local function reply(id, ok, v)
  vise.events.emit("phone_kit.reply", {id=id, ok=ok, v=v})
end
local queue = {}
vise.events.on("phone_kit.call", function(c)
  if type(c) == "table" and c.app == "bvdealers" and type(c.id) == "number" then
    table.insert(queue, c)
  end
end)
local function coords(s)
  if s.x then return {x=s.x,y=s.y,z=s.z} end
  local p = positions[s.id]
  if type(p) == "table" and type(p.x) == "number" and type(p.y) == "number" and type(p.z) == "number" then return p end
  return nil
end
local function native(name, sig, ...)
  return pcall(vise.native.call, name, sig, ...)
end
local function remove(id)
  if markers[id] then pcall(map.remove_blip, markers[id]); markers[id] = nil end
end
local function mark(s)
  local p = coords(s)
  if not p or markers[s.id] then return end
  local sprite = sprites[s.id]
  if not sprite then
    sprite = map.sprite("autolust_"..s.id, {image="autolust/icons/"..s.id..".png", frame="none"})
    if sprite then sprites[s.id] = sprite end
  end
  local style = styles[s.id]
  if sprite and not style then
    style = map.style("autolust_"..s.id, {sprite=sprite, size=1.15, frame_color=0x202039, sprite_color=0xFFFFFF})
    if style then styles[s.id] = style end
  end
  -- Always request the label, including when custom sprite support is unavailable.
  local label = "AutoLust | "..s.name
  local id = map.blip(p, {style=style, text=label})
  if id then markers[s.id] = id end
end
local function handle(c)
  local id = type(c.args) == "table" and c.args[1] or nil
  local s = by_id[id]
  if c.fn == "autolust.catalog" then
    local shops = {}
    for _, v in ipairs(C.shops) do
      table.insert(shops, {id=v.id,name=v.name,category=v.category,mapped=coords(v) ~= nil})
    end
    reply(c.id, true, {cars=C.cars, shops=shops, points=C.points, specs=Specs})
  elseif c.fn == "autolust.route" then
    local p = s and coords(s)
    if not p then reply(c.id, false, "Najpierw zapisz pozycję salonu."); return end
    local ok = native("HUD::_SET_NEW_WAYPOINT_AT_COORD", "f32,f32,f32,i32->", p.x,p.y,p.z,0)
    reply(c.id, ok, if ok then "Ustawiono punkt GPS." else "Nie udało się ustawić GPS.")
  elseif c.fn == "autolust.calibrate_seller" then
    if id~="marlin" then reply(c.id,false,"Nieprawidłowy salon.");return end
    local ok,msg=Seller.capture()
    reply(c.id,ok,msg)
  elseif c.fn == "autolust.calibrate" then
    if not s or s.x then reply(c.id, false, "Nieprawidłowy salon."); return end
    local ok, ped = native("PLAYER::PLAYER_PED_ID", "->h")
    if not ok or not vise.native.handle_valid(ped) then reply(c.id, false, "Brak postaci."); return end
    local good, x,y,z = native("ENTITY::GET_ENTITY_COORDS", "h,b->v3", ped, true)
    if not good or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" or
      x ~= x or y ~= y or z ~= z or (x == 0 and y == 0) then
      reply(c.id, false, "Brak prawidłowej pozycji."); return
    end
    local next_positions = table.clone(positions)
    next_positions[id] = {x=x,y=y,z=z}
    if not vise.storage.set("autolust_positions", next_positions) then reply(c.id, false, "Nie zapisano pozycji."); return end
    positions = next_positions
    remove(id)
    reply(c.id, true, "Zapisano pozycję salonu.")
  else reply(c.id, false, "Funkcja niedostępna.") end
end
local timer = 0
local seller_timer=0
local seller_near=false
vise.on_tick(function(dt)
  local batch = queue
  queue = {}
  for _, c in ipairs(batch) do
    local ok, err = pcall(handle, c)
    if not ok then reply(c.id, false, tostring(err)) end
  end
  timer -= dt or 1/30
  if timer <= 0 then
    timer = 5
    for _, group in ipairs({C.shops, C.points}) do
      for _, s in ipairs(group) do pcall(mark, s) end
    end
  end
  local areas = {}
  for _,group in ipairs({C.shops,C.points}) do
    for _,shop in ipairs(group) do
      local p=coords(shop)
      if p then table.insert(areas,p) end
    end
  end
  local marlin_position=coords(by_id.marlin)
  Showroom.tick(dt,areas)
  seller_timer-=dt or 1/30
  if seller_timer<=0 then
    seller_timer=0.25
    local ok,result=pcall(Seller.near,marlin_position,C.stands)
    seller_near=ok and result==true
  end
  Marlin.tick(dt,marlin_position,Showroom.is_busy(),Showroom.near_model(),seller_near,Showroom.near_offer())
  UI.update()
end)
vise.on_unload(function(reason)
  Marlin.close()
  Showroom.close()
  if reason == "shutdown" then return end
  for id in pairs(markers) do remove(id) end
  for id in pairs(styles) do pcall(map.remove_style, "autolust_"..id) end
  for id in pairs(sprites) do pcall(map.remove_sprite, "autolust_"..id) end
end)
vise.log("[AutoLust] gallery, GPS and map icons ready")
