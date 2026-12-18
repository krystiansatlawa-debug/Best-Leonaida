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
local function nearest(x,y,z,r,h,flags)
  local v=n("VEHICLE::GET_CLOSEST_VEHICLE","v3,f32,u64,i32->h",x,y,z,r,h,flags)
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
  if h then by_hash[string.upper(tostring(h))]=id end
end
local diagnostic=0
local startup=8
local preview=nil
local nearby=nil
local status="Oczekiwanie na pozycje"
local hud_ready=false
local function find(p)
  local v=nearest(p.x,p.y,p.z,5.5,0,70) or nearest(p.x,p.y,p.z,5.5,0,0)
  if not v then
    local candidate=n("VEHICLE::GET_RANDOM_VEHICLE_IN_SPHERE","v3,f32,u64,i32->h",p.x,p.y,p.z,5.5,0,0)
    if exists(candidate) then v=candidate end
  end
  if not v then return nil end
  local hash=n("ENTITY::GET_ENTITY_MODEL","h->u64",v)
  local id=hash and by_hash[string.upper(tostring(hash))]
  if not id then return {model=false,purchasable=false},v end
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
    local s,v=nil,nil
    if p and not inside and type(p.x)=="number" and type(p.y)=="number" and type(p.z)=="number" then
      s,v=find(p)
    end
    nearby=if v then s else nil
    status=if not p or type(p.x)~="number" then "Brak pozycji postaci"
      elseif inside then "Wysiadz z auta"
      elseif v then "Auto wykryte" else "Brak auta w poblizu"
    if diagnostic<=0 then
      diagnostic=30
      vise.log("[AutoLust 05] "..status)
    end
  end
  local pad=vise.input.pad_connected()
  local trigger=if pad then vise.input.pad_just_pressed("LS") else vise.input.just_pressed("F6")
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
  elseif trigger then
    show_preview()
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
-- Responsive offer card in the lower centre of the viewport.
local function wrap(text,limit)
  local lines,line={},""
  for word in string.gmatch(text or "","%S+") do
    if #line+#word+1>limit and #line>0 then
      table.insert(lines,line);line=word
    else line=if #line>0 then line.." "..word else word end
  end
  if #line>0 then table.insert(lines,line) end
  return lines
end
local ok_hud,hud_err=pcall(function()
  vise.ui.on_hud(function()
    if menu_owned or order then return end
    local vw,vh=vise.ui.viewport_size()
    if not vw or not vh or vw<=0 or vh<=0 then return end
    if not preview then
      if nearby then
        local x=vw/2-130
        local y=vh*0.83
        vise.ui.draw_rect(x,y,260,36,0.07,0.05,0.13,0.90,8)
        vise.ui.draw_text(x+14,y+9,if vise.input.pad_connected() then "L3 / LS - Pokaz oferte" else "F6 - Pokaz oferte",0.98,0.86,0.95,1)
      end
      return
    end
    local w=math.min(vw*0.72,900)
    local h=math.min(vh*0.36,360)
    local x=(vw-w)/2
    local y=vh-h-vh*0.045
    local pad=math.max(12,w*0.022)
    local g=if preview.catalog then Gallery[preview.index] else Specs[preview.model]
    if not g then return end
    vise.ui.draw_rect(x,y,w,h,0.045,0.035,0.09,0.97,16)
    vise.ui.draw_rect(x+pad,y+pad,w-2*pad,3,0.94,0.22,0.61,1,1)
    vise.ui.draw_text(x+pad,y+pad+9,if preview.catalog then "AUTOLUST  /  KATALOG" else "AUTOLUST  /  OFERTA POJAZDU",0.98,0.56,0.84,1)
    local ix,iy=x+pad,y+pad+37
    local iw,ih=w*0.43,h-2*pad-57
    vise.ui.draw_rect(ix,iy,iw,ih,0.12,0.09,0.19,1,8)
    local image=g.image
    local drawn=false
    if image then drawn=vise.ui.draw_image(image,ix,iy,iw,ih,1,1,1,1) end
    if not drawn then vise.ui.draw_text(ix+10,iy+12,"Brak zdjecia",0.7,0.75,0.85,1) end
    local tx=ix+iw+pad
    local ty=iy
    vise.ui.draw_text(tx,ty,g.name,1,1,1,1)
    vise.ui.draw_text(tx,ty+24,g.category.."  |  "..tostring(g.hp).." KM",0.55,0.88,0.98,1)
    vise.ui.draw_text(tx,ty+48,"$ "..tostring(g.price).."  /  cena szacunkowa",0.98,0.72,0.87,1)
    local desc=g.description or "Samochod z katalogu AutoLust. Parametry orientacyjne."
    local lines=wrap(desc,math.max(18,math.floor((w-iw-3*pad)/8)))
    for i=1,math.min(#lines,3) do
      vise.ui.draw_text(tx,ty+78+(i-1)*18,lines[i],0.84,0.84,0.91,1)
    end
    local foot=if preview.catalog then "Lewo / prawo - kolejne auta  |  B / Esc - zamknij"
      elseif preview.purchasable then "A / Enter - zakup  |  B / Esc - zamknij" else "Podglad  |  B / Esc - zamknij"
    vise.ui.draw_text(x+pad,y+h-pad-15,foot,0.98,0.86,0.95,1)
  end)
end)
hud_ready=ok_hud
if not ok_hud then vise.log("[AutoLust] HUD niedostepny: "..tostring(hud_err)) end
return M
