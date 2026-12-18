-- Marlin Motors showroom catalogue. Position is saved via AutoLust > Salony.
local Gallery=require("autolust_preview_data")
local GameUI=require("game_ui")
local M={}
-- AutoLust's configured assortment. Edit IDs to change the showroom offer.
local STOCK={"comets2","carbonizzare","cypher","banshee","ballerst","kamacho","growler"}
local stock={}
for _,id in ipairs(STOCK) do
  for _,car in ipairs(Gallery) do
    if car.id==id then table.insert(stock,car);break end
  end
end
local opened,index,previous,was_near=false,1,false,false
local release=0
local function call(name,sig,...)
  local ok,a,b,c=pcall(vise.native.call,name,sig,...)
  if ok then return a,b,c end
  return nil,nil,nil
end
-- Controller aliases and keyboard fallback; unsupported names must not abort tick.
local function input(method,...)
  local fn=vise.input[method]
  if type(fn)~="function" then return nil end
  local ok,value=pcall(fn,...)
  if ok then return value end
  return nil
end
local function pressed(...)
  for _,key in ipairs({...}) do
    if input("pad_just_pressed",key)==true then return true end
  end
  return false
end
local function trigger()
  for _,key in ipairs({"LT","L2"}) do
    if input("pad_is_down",key)==true or (tonumber(input("pad_axis",key)) or 0)>0.25 then return true end
  end
  return false
end
local function near(p)
  if not p or not vise.native.available() then return false end
  local ped=call("PLAYER::PLAYER_PED_ID","->h")
  if not ped or not vise.native.handle_valid(ped) then return false end
  if call("PED::IS_PED_IN_ANY_VEHICLE","h,b,b,b->b",ped,false,false,false)==true then return false end
  local x,y,z=call("ENTITY::GET_ENTITY_COORDS","h,b->v3",ped,true)
  if type(x)~="number" or type(y)~="number" or type(z)~="number" then return false end
  return (x-p.x)^2+(y-p.y)^2+(z-p.z)^2 < 22^2
end
-- Block the main gameplay actions only while this catalogue is open.
-- The hashes and native signature are from VISE's UI kit.
local BLOCK={0x4CF871D0,0x0F39B3D4,0x972F8D1E,0xE8342FF2,0x580C4473,
  0xD9D0E1C0,0x8FFC75D6,0xCEFD9220,0x07CE1E61,0xF84FA74F,
  0xB2F377E8,0xE30CD707,0xDE794E3E,0xDB096B85,0x06052D11,
  0x7DCA9C75,0xB73BCA77,0xF19BE385,0x9469BE68,0xCEE12B50,
  0xD0842EDF,0xF78D7337,0x7F8D09B8,0x9959A6F0,0xF8982F00,
  0xF6BB7378,0x424BD2D2,0x4D8FB4C1,0xFDA83190}
local dialogue,consumed,keyboard_focus=false,false,false
local selected_car=nil
local seller_action=false
local view=stock
local view_title="MARLIN MOTORS"
-- Native context prompt; keep the existing HUD as fallback when unavailable.
local prompt=0
local prompt_failed=false
local function clear_prompt()
  if prompt~=0 then call("HUD::_UI_PROMPT_DELETE","i32->",prompt);prompt=0 end
  prompt_failed=false
end
local function native_prompt()
  if prompt_failed then return false end
  if prompt==0 then
    local id=call("HUD::_UI_PROMPT_REGISTER_BEGIN","->i32")
    if type(id)~="number" or id==0 then prompt_failed=true;return false end
    prompt=id
    call("HUD::_UI_PROMPT_SET_CONTROL_ACTION","i32,u32->",id,0xB73BCA77)
    -- Use the game's existing localized Inspect label until custom text is verified.
    call("0x62CFE87AB90C8339","i32,u32->",id,0x237B9D9D)
    call("HUD::_UI_PROMPT_SET_STANDARD_MODE","i32,i32->",id,0)
    call("HUD::_UI_PROMPT_REGISTER_END","i32->",id)
    if call("HUD::_UI_PROMPT_IS_VALID","i32->b",id)~=true then
      clear_prompt();prompt_failed=true;return false
    end
    call("HUD::_UI_PROMPT_SET_ENABLED","i32,b->",id,true)
    call("HUD::_UI_PROMPT_SET_VISIBLE","i32,b->",id,true)
  end
  return call("HUD::_UI_PROMPT_IS_JUST_PRESSED","i32->b",prompt)==true
end
local native_catalogue=false
local pending_menu=nil
local function catalogue_menu(items, detail)
  local rows={}
  if detail then
    rows={{text=detail.name,enabled=false},{text=detail.category or "Samochod",enabled=false},
      {text="Cena $ "..tostring(detail.price or "?"),enabled=false},
      {text="Moc "..tostring(detail.hp or "?").." KM",enabled=false},"Wroc do katalogu","Zamknij"}
  else
    rows={{text="MARLIN MOTORS | KATALOG",enabled=false}}
    for _,car in ipairs(items) do table.insert(rows,car.name.." | $ "..tostring(car.price or "?")) end
    table.insert(rows,"Zamknij")
  end
  local ok,err=GameUI.menu(rows,{highlight=if detail then 5 else 2,on_cancel=function()
    native_catalogue=false;pending_menu=nil
  end,on_select=function(i)
    if detail and i==5 then pending_menu={items=items}
    elseif not detail and items[i-1] then pending_menu={items=items,detail=items[i-1]}
    else native_catalogue=false;pending_menu=nil end
  end})
  if ok then native_catalogue=true;return true end
  vise.log("[AutoLust Native Catalogue] "..tostring(err))
  native_catalogue=false
  return false
end
local function stock_index(model)
  if not model then return nil end
  for i,car in ipairs(stock) do if car.model~="" and car.model==model then return i end end
  return nil
end
function M.tick(dt,position,busy,car_model,seller_near,at_stand)
  if input("just_pressed","F9")==true then
    opened=not opened and #stock>0;view=stock;index=1;dialogue=false;clear_prompt()
    vise.log("[AutoLust Catalogue 12] F9 open="..tostring(opened).." stock="..tostring(#stock))
    return opened
  end
  if pending_menu then
    local next_menu=pending_menu;pending_menu=nil
    if not catalogue_menu(next_menu.items,next_menu.detail) then opened=true;view=next_menu.items;index=1 end
  end
  if native_catalogue then
    if GameUI.is_menu_open() then return true end
    native_catalogue=false
  end
  local pad=(input("pad_connected")==true)
  local lt=if pad then trigger() else keyboard_focus
  local target=stock_index(car_model)
  local car=nil
  if car_model then
    for _,g in ipairs(Gallery) do
      if g.model==car_model then car=g;break end
    end
    if not car then car=require("autolust_specs")[car_model] end
  end
  if not car and at_stand then
    car={name="Pojazd",category="Model nierozpoznany"}
  end
  local in_area=near(position)
  local eligible=(car~=nil and (at_stand==true or in_area)) or seller_near==true
  seller_action=seller_near==true
  was_near=eligible
  if opened then
    clear_prompt()
    for _,hash in ipairs(BLOCK) do call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,hash,false) end
    local back=pressed("B","CIRCLE") or input("just_pressed","ESCAPE")==true
    if back then opened=false;release=0.25;return false end
    local left=if pad then pressed("DPAD_LEFT") else vise.input.just_pressed("LEFT")
    local right=if pad then pressed("DPAD_RIGHT") else vise.input.just_pressed("RIGHT")
    local up=if pad then pressed("DPAD_UP") else vise.input.just_pressed("UP")
    local down=if pad then pressed("DPAD_DOWN") else vise.input.just_pressed("DOWN")
    if #view>0 and (left or up) then index=(index-2)%#view+1 end
    if #view>0 and (right or down) then index=index%#view+1 end
    return true
  end
  release=math.max(0,release-(dt or 1/30))
  if not pad and vise.input.just_pressed("F7") and eligible and not busy then keyboard_focus=not keyboard_focus end
  if pad then keyboard_focus=false end
  lt=if pad then lt else keyboard_focus
  if not lt then consumed=false end
  dialogue=eligible and not busy and not consumed and lt and release<=0
  local native_accept=false
  clear_prompt() -- unverified native prompt disabled
  if dialogue then
    selected_car=car
    for _,hash in ipairs(BLOCK) do call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,hash,false) end
    local accept=if pad then pressed("A","CROSS") else vise.input.just_pressed("ENTER")
    if accept or native_accept then
      clear_prompt()
      consumed=true
      dialogue=false
      keyboard_focus=false
      opened=true
      view=if seller_action then stock elseif car then {car} else stock
      view_title=if in_area or seller_action then "MARLIN MOTORS" else "AUTOLUST"
      index=1
      if #view==0 then opened=false end
      return true
    end
  end
  return false
end
function M.close() if native_catalogue then pcall(GameUI.close_menu) end;native_catalogue=false;pending_menu=nil;clear_prompt();view=stock;opened=false;dialogue=false;consumed=false;keyboard_focus=false;was_near=false end
local function rect(x,y,w,h,r,g,b,a,round)
  vise.ui.draw_rect(x,y,w,h,r,g,b,a,round or 0)
end
local hud_font=nil
local function text(x,y,t,r,g,b,font)
  vise.ui.draw_text(x,y,t,r or 1,g or 1,b or 1,1,font or hud_font)
end
local function money(n)
  local s=tostring(n)
  return "$ "..(s:reverse():gsub("(%d%d%d)","%1 "):reverse():gsub("^ ",""))
end
vise.ui.on_hud(function()
  local vw,vh=vise.ui.viewport_size()
  if not vw or not vh or vw<=0 or vh<=0 then return end
  local ui_scale=math.min(vw/1920,vh/1080)
  hud_font=vise.ui.load_font("autolust/fonts/CondensedBold.ttf",math.clamp(math.floor(22*ui_scale+0.5),12,48))
  if not opened then
    -- In-world action hints use the game's compact, outlined lower-right style.
    local function outlined(px,py,label,font)
      for _,o in ipairs({{-2,0},{2,0},{0,-2},{0,2},{-1,-1},{1,-1},{-1,1},{1,1}}) do
        vise.ui.draw_text(px+o[1],py+o[2],label,0.02,0.025,0.04,0.95,font)
      end
      vise.ui.draw_text(px,py,label,1,1,1,1,font)
    end
    if dialogue and (selected_car or seller_action) then
      local pad=(input("pad_connected")==true)
      local t=if pad then input("pad_type") else "none"
      local key=if not pad then "ENTER" elseif t=="dualsense" or t=="dualshock" then "X" else "A"
      local label="PRZEGLĄDAJ KATALOG"
      local tw=vise.ui.measure_text(label,hud_font)
      local kw=math.max(34,vw*0.022)
      local right=vw-math.max(28,vw*0.025)
      local y=vh*0.89
      outlined(right-kw-14-tw,y,label,hud_font)
      rect(right-kw,y-3,kw,30,0.96,0.96,0.97,1,5)
      local kt=vise.ui.measure_text(key,hud_font)
      vise.ui.draw_text(right-kw+(kw-kt)/2,y,key,0.06,0.07,0.10,1,hud_font)
    elseif was_near then
      local label=if (input("pad_connected")==true) then "LT / L2  INTERAKCJA" else "F7  INTERAKCJA"
      local tw=vise.ui.measure_text(label,hud_font)
      outlined(vw-math.max(28,vw*0.025)-tw,vh*0.89,label,hud_font)
    end
    return
  end
  local car=view[index]
  if not car then return end
  local scale=math.min(vw/1920,vh/1080)
  local w,h=math.min(vw,1920*scale),math.min(vh,1080*scale)
  local x,y=(vw-w)/2,(vh-h)/2
  local function R(a,b,c,d,r,g,bl,alpha,round)
    rect(x+a*scale,y+b*scale,c*scale,d*scale,r,g,bl,alpha,(round or 0)*scale)
  end
  local font=vise.ui.load_font("autolust/fonts/CondensedBold.ttf",math.clamp(math.floor(22*scale+0.5),12,48))
  local title=vise.ui.load_font("autolust/fonts/CondensedBold.ttf",math.clamp(math.floor(42*scale+0.5),18,80))
  local function T(a,b,t,r,g,bl) text(x+a*scale,y+b*scale,t,r,g,bl,font) end
  local function H(a,b,t,r,g,bl) text(x+a*scale,y+b*scale,t,r,g,bl,title) end
  rect(0,0,vw,vh,0.08,0.10,0.15,0.99)
  R(0,0,1920,8,1,0.47,0.66,1)
  R(65,118,1790,2,0.16,0.34,0.42,1)
  H(70,23,view_title,0.96,0.95,0.97)
  T(70,72,if view_title=="MARLIN MOTORS" then "SALON SAMOCHODOWY  /  SOUTHSIDE" else "OFERTA SAMOCHODU",0.68,0.74,0.82)
  T(1510,50,"OFERTA  /  "..string.format("%02d / %02d",index,#view),0.96,0.95,0.97)
  -- Main photograph fitted into a wide frame.
  R(65,155,1130,600,0.13,0.15,0.20,1,0)
  local iw,ih=1090*scale,500*scale
  local ix,iy=x+85*scale,y+175*scale
  local ratio=16/9
  if iw/ih>ratio then iw=ih*ratio else ih=iw/ratio end
  ix=x+(65+1130/2)*scale-iw/2
  local ok=car.image and vise.ui.draw_image(car.image,ix,iy,iw,ih,1,1,1,1)
  if not ok then T(100,400,"Zdjecie niedostepne",0.7,0.76,0.82) end
  T(90,692,car.category.."  /  "..car.name,0.92,0.96,1)
  R(65,775,1130,190,0.13,0.15,0.20,1,0)
  T(90,795,car.name,1,1,1)
  T(90,832,"CENA  /  "..(if car.price then money(car.price) else "BRAK DANYCH"),0.98,0.55,0.71)
  T(600,832,"MOC  /  "..(if car.hp then tostring(car.hp).." KM" else "BRAK DANYCH"),0.98,0.55,0.71)
  T(90,882,"Dane i ceny orientacyjne oferty AutoLust.",0.72,0.78,0.86)
  T(1235,155,"SAMOCHODY W SALONIE",0.96,0.95,0.97)
  for i,v in ipairs(view) do
    local yy=195+(i-1)*108
    if i==index then R(1235,yy,620,96,0.20,0.17,0.24,1,4)
      R(1235,yy,5,96,1,0.47,0.66,1,2)
    else R(1235,yy,620,96,0.12,0.14,0.19,1,4) end
    T(1260,yy+17,string.format("%02d",i),0.98,0.55,0.71)
    T(1320,yy+15,v.name,1,1,1)
    T(1320,yy+49,v.category.."  /  "..(if v.price then money(v.price) else "BRAK CENY"),0.72,0.78,0.86)
  end
  R(65,993,1790,2,0.16,0.34,0.42,1)
  T(70,1018,"D-PAD  /  wybor samochodu",0.72,0.78,0.86)
  T(1510,1018,"B / Esc  /  zamknij",0.72,0.78,0.86)
end)
vise.log("[AutoLust Catalogue 12] loaded; F9 test; stock="..tostring(#stock))
return M
