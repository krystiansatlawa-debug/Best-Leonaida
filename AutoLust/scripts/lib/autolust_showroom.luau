-- Physical showroom interaction. All native calls run from tick().
local C = require("autolust_catalog")
local Specs = require("autolust_specs")
local Gallery = require("autolust_preview_data")
for _,g in ipairs(Gallery) do
  if g.model~="" then
    if not Specs[g.model] then
      Specs[g.model]={id=g.model,name=g.name,category=g.category,price=g.price,hp=g.hp,
        description="Dane orientacyjne katalogu AutoLust."}
    end
    Specs[g.model].image=g.image
    Specs[g.model].credit=g.credit
  end
end
local UI = require("game_ui")
local Prompt = require("prompt_helpers")
local M = {}
local prompt, prompt_car, active, order = nil, nil, nil, nil
local menu_owned = false
local scan = 0
local prompt_retry = 0
local pad_target = nil
local BANK = 0x545AA73A
local hashes = {}
local function n(name, sig, ...)
  local ok, a, b, c = pcall(vise.native.call, name, sig, ...)
  if ok then return a,b,c end
  return nil,nil,nil
end
local function exists(h)
  return type(h)=="string" and vise.native.handle_valid(h) and n("ENTITY::DOES_ENTITY_EXIST","h->b",h)==true
end
local function pos(h) return n("ENTITY::GET_ENTITY_COORDS","h,b->v3",h,true) end
local function dist(x,y,z,a,b,c)
  if type(x)~="number" or type(y)~="number" or type(z)~="number" or type(a)~="number" or type(b)~="number" or type(c)~="number" then return math.huge end
  return math.sqrt((x-a)^2+(y-b)^2+(z-c)^2)
end
local function model(id)
  if not hashes[id] then
    local ok,h=pcall(vise.mm3_64,id)
    if ok then hashes[id]=h end
  end
  return hashes[id]
end
local function hash32(h)
  if type(h)=="number" then return h%4294967296 end
  if type(h)=="string" then
    local hex=h:match("^0[xX]([%da-fA-F]+)$")
    if hex then return tonumber(hex:sub(-8),16) end
    local decimal=tonumber(h)
    if decimal and math.abs(decimal)<=9007199254740991 then return decimal%4294967296 end
    if h:match("^[%da-fA-F]+$") then return tonumber(h:sub(-8),16) end
  end
  return nil
end
local function nearest(x,y,z,r,h,flags)
  local v=n("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u32,i32->h",x,y,z,r,hash32(h) or 0,flags)
  return if exists(v) then v else nil
end
local function me()
  local p=n("PLAYER::PLAYER_PED_ID","->h")
  if not exists(p) then return nil end
  local x,y,z=pos(p)
  return {x=x,y=y,z=z}
end
local function hint(msg) UI.hint("AutoLust",msg,5) end
local function clear_prompt()
  if prompt then pcall(Prompt.remove,prompt) end
  prompt,prompt_car=nil,nil
end
local function close()
  menu_owned=false
  active=nil
end
local function open_confirm(s,car)
  local ok=UI.menu({
    {text=car.name,enabled=false},
    {text="Cena $ "..tostring(car.price),enabled=false},
    "Potwierdz zakup",
    "Anuluj"
  },{highlight=4,on_cancel=close,on_select=function(i)
    close()
    if i~=3 or order then return end
    local p=me()
    if not p or dist(p.x,p.y,p.z,s.x,s.y,s.z)>8 then hint("Podejdz ponownie do auta.");return end
    local balance=n("VISE::_ADD_CASH","u32,i64->i64",BANK,0)
    if type(balance)~="number" or balance<car.price then hint("Brak srodkow lub bank niedostepny.");return end
    local h=model(s.model)
    if not h or n("STREAMING::IS_MODEL_VALID","u64->b",h)~=true then hint("Model niedostepny.");return end
    if not s.spawnX or not s.spawnY or not s.spawnZ then hint("Brak punktu dostawy.");return end
    n("STREAMING::REQUEST_MODEL","u64->",h)
    order={stand=s,car=car,hash=h,phase="load",elapsed=0}
    hint("Przygotowywanie dostawy.")
  end})
  if ok then menu_owned=true;active=s else close();hint("Menu niedostepne.") end
end
local function open_details(s)
  local car=Specs[s.model]
  if not car then
    local ok,err=UI.menu({{text="AutoLust | Pojazd",enabled=false},
      {text="Brak danych katalogowych tego modelu.",enabled=false},"Zamknij"},
      {highlight=3,on_cancel=close,on_select=close})
    if ok then menu_owned=true;active=s
    else close();vise.log("[AutoLust] menu: "..tostring(err)) end
    return
  end
  local rows={
    {text=car.name,enabled=false},
    {text=car.category.." | "..tostring(car.hp).." KM",enabled=false},
    {text="Cena $ "..tostring(car.price),enabled=false},
    "Opis pojazdu"
  }
  if s.purchasable then table.insert(rows,"Kup samochod") end
  table.insert(rows,"Zamknij")
  local ok,err=UI.menu(rows,{highlight=4,on_cancel=close,on_select=function(i)
    close()
    if i==4 then
      hint(car.description)
      open_details(s)
    elseif i==5 and s.purchasable then open_confirm(s,car) end
  end})
  if ok then menu_owned=true;active=s
  else close();vise.log("[AutoLust] menu: "..tostring(err));hint("Menu niedostepne.") end
end
local function occupied(s)
  for _,flags in ipairs({70,0}) do
    if nearest(s.spawnX,s.spawnY,s.spawnZ,3,0,flags) then return true end
  end
  return false
end
local function finish(message)
  if order then n("STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",order.hash) end
  order=nil
  if message then hint(message) end
end
local function advance(dt)
  local o=order
  if not o then return end
  o.elapsed+=dt
  if o.elapsed>12 then
    finish("Nie potwierdzono dostawy. Sprawdz miejsce dostawy i saldo.")
    return
  end
  local s=o.stand
  if o.phase=="load" then
    if n("STREAMING::HAS_MODEL_LOADED","u64->b",o.hash)~=true then return end
    local balance=n("VISE::_ADD_CASH","u32,i64->i64",BANK,0)
    if type(balance)~="number" or balance<o.car.price then finish("Brak srodkow.");return end
    if occupied(s) then finish("Miejsce dostawy zajete.");return end
    local result=n("VISE::_CREATE_VEHICLE","u64,v3,f32->i32",
      o.hash,s.spawnX,s.spawnY,s.spawnZ+0.5,s.heading or 0)
    if result==1 then o.phase="verify"
    elseif result~=0 then finish("Gra odrzucila dostawe.");return end
  elseif o.phase=="verify" then
    local v=nearest(s.spawnX,s.spawnY,s.spawnZ,2.5,o.hash,70)
    if not v then return end
    local before=n("VISE::_ADD_CASH","u32,i64->i64",BANK,0)
    if type(before)~="number" or before<o.car.price then
      finish("Auto dostarczone. Platnosc niepotwierdzona, sprawdz saldo.");return
    end
    local after=n("VISE::_ADD_CASH","u32,i64->i64",BANK,-o.car.price)
    if after~=before-o.car.price then
      finish("Auto dostarczone. Sprawdz saldo przed dalszym zakupem.");return
    end
    finish("Zakup potwierdzony. Rejestracje wykonaj w Sunshine, jesli masz aktywny parking.")
  end
end
-- Match the vehicle the player is actually beside. The reference stands only
-- define showroom areas and, when matched closely, delivery settings.
local by_hash = {}
for id in pairs(Specs) do
  local h=model(id)
  local key=hash32(h)
  if key then by_hash[key]=id end
end
local diagnostic=0
local startup=8
local preview=nil
local nearby=nil
local showroom_area=false
local status="Oczekiwanie na pozycje"
local hud_ready=false
local function find(p)
  local v=nearest(p.x,p.y,p.z,3.5,0,70) or nearest(p.x,p.y,p.z,3.5,0,0)
  if not v then
    local candidate=n("VEHICLE::GET_RANDOM_VEHICLE_IN_SPHERE","v3,f32,u64,i32->h",p.x,p.y,p.z,3.5,0,0)
    if exists(candidate) then v=candidate end
  end
  if not v then return nil end
  local hash=n("ENTITY::GET_ENTITY_MODEL","h->u32",v)
  local id=by_hash[hash32(hash) or -1]
  if not id then return {model=false,purchasable=false,detected_hash=hash},v end
  local best,limit=nil,8
  local vx,vy,vz=pos(v)
  for _,s in ipairs(C.stands) do
    local d=dist(vx,vy,vz,s.x,s.y,s.z)
    if s.model==id and d<limit then best,limit=s,d end
  end
  if best then
    local offer=table.clone(best)
    offer.purchasable=true
    return offer,v
  end
  return {model=id,purchasable=false},v
end
local function show_preview()
  if not hud_ready then
    if nearby then open_details(nearby) else hint("Nie wykryto auta. Sprawdz log VISE.") end
    return
  end
  if nearby and nearby.model and Specs[nearby.model] and Specs[nearby.model].image then
    preview=nearby
  else
    preview={catalog=true,index=1,purchasable=false}
  end
end
local function tick(dt,areas)
  startup=math.max(0,startup-dt)
  advance(dt)
  if menu_owned and not UI.is_menu_open() then close() end
  if order or menu_owned then nearby=nil;return end
  scan-=dt
  diagnostic-=dt
  if scan<=0 then
    scan=0.25
    local p=me()
    local ped=n("PLAYER::PLAYER_PED_ID","->h")
    local inside=exists(ped) and n("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,false,false,false)==true
    showroom_area=false
    if p then
      for _,stand in ipairs(C.stands) do
        if dist(p.x,p.y,p.z,stand.x,stand.y,stand.z)<=25 then showroom_area=true;break end
      end
    end
    local s,v=nil,nil
    if p and not inside and type(p.x)=="number" and type(p.y)=="number" and type(p.z)=="number" then
      s,v=find(p)
    end
    nearby=if v then s else nil
    status=if not p or type(p.x)~="number" then "Brak pozycji postaci"
      elseif inside then "Wysiadz z auta"
      elseif v then ("Auto wykryte: "..tostring(s.model or s.detected_hash or "nieznany")) else "Brak auta w poblizu"
    if diagnostic<=0 then
      diagnostic=30
      vise.log("[AutoLust Models 11] "..status)
    end
  end
  local pad=vise.input.pad_connected()
  if preview then
    local back=if pad then vise.input.pad_just_pressed("B") else vise.input.just_pressed("ESCAPE")
    local buy=if pad then vise.input.pad_just_pressed("A") else vise.input.just_pressed("ENTER")
    if back then preview=nil
    elseif preview.catalog then
      local left=if pad then vise.input.pad_just_pressed("DPAD_LEFT") else vise.input.just_pressed("LEFT")
      local right=if pad then vise.input.pad_just_pressed("DPAD_RIGHT") else vise.input.just_pressed("RIGHT")
      if left then preview.index=(preview.index-2)%#Gallery+1 end
      if right then preview.index=preview.index%#Gallery+1 end
    elseif buy and preview.purchasable then
      local s=preview
      preview=nil
      if Specs[s.model] then open_confirm(s,Specs[s.model]) end
    end
  end
end
function M.tick(dt,areas)
  local ok,err=pcall(tick,dt or 1/30,areas)
  if not ok then
    nearby=nil
    vise.log("[AutoLust showroom] "..tostring(err))
    if order then finish("Blad dostawy. Sprawdz miejsce i saldo.") end
  end
end
function M.close()
  preview=nil
  nearby=nil
  clear_prompt()
  if menu_owned then pcall(UI.close_menu) end
  if order then finish(nil) end
  close()
end
function M.is_busy() return menu_owned or order~=nil or preview~=nil end
function M.near_model() return if nearby and not M.is_busy() then nearby.model else nil end
function M.near_offer() return nearby~=nil and showroom_area and not M.is_busy() end
return M
