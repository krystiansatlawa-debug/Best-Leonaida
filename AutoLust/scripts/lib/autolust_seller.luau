-- Bind the Marlin interaction to a nearby NPC model and its recorded position.
local M={}
local saved=vise.storage.get("autolust_marlin_seller")
local function call(name,sig,...)
  local ok,a,b,c=pcall(vise.native.call,name,sig,...)
  if ok then return a,b,c end
  return nil,nil,nil
end
local function player()
  local p=call("PLAYER::PLAYER_PED_ID","->h")
  if not p or not vise.native.handle_valid(p) then return nil end
  return p
end
local function pos(p) return call("ENTITY::GET_ENTITY_COORDS","h,b->v3",p,true) end
local function valid(p)
  return p and vise.native.handle_valid(p) and call("ENTITY::DOES_ENTITY_EXIST","h->b",p)==true
end
local function closest(x,y,z,r)
  local out=buffer.create(16)
  local found=call("PED::GET_CLOSEST_PED","v3,f32,b,b,buf,b,b,b,b->b",
    x,y,z,r,true,true,out,false,false,false,false)
  if found~=true then return nil end
  local p=buffer.readstring(out,0,16)
  if not valid(p) or p==player() or call("PED::IS_PED_A_PLAYER","h->b",p)==true then return nil end
  return p
end
local function distance(x,y,z,a,b,c)
  if type(x)~="number" or type(y)~="number" or type(z)~="number" or
     type(a)~="number" or type(b)~="number" or type(c)~="number" then return math.huge end
  return math.sqrt((x-a)^2+(y-b)^2+(z-c)^2)
end
function M.capture()
  local p=player()
  if not p then return false,"Brak postaci gracza." end
  local x,y,z=pos(p)
  if type(x)~="number" then return false,"Brak pozycji gracza." end
  local npc=closest(x,y,z,3.5)
  if not npc then return false,"Podejdź do sprzedawczyni na 1–2 m i spróbuj ponownie." end
  if call("PED::IS_PED_MALE","h->b",npc)~=false then
    return false,"Najbliższa postać nie została rozpoznana jako sprzedawczyni."
  end
  local nx,ny,nz=pos(npc)
  local hash=call("ENTITY::GET_ENTITY_MODEL","h->u64",npc)
  if type(nx)~="number" or type(ny)~="number" or type(nz)~="number" or not hash then
    return false,"Nie udało się odczytać danych postaci."
  end
  local record={x=nx,y=ny,z=nz,model=hash}
  if not vise.storage.set("autolust_marlin_seller",record) then return false,"Nie zapisano sprzedawczyni." end
  saved=record
  return true,"Zapisano sprzedawczynię Marlin Motors."
end
function M.near()
  if type(saved)~="table" or type(saved.x)~="number" or type(saved.y)~="number" or
     type(saved.z)~="number" or type(saved.model)~="string" or not vise.native.available() then return false end
  local p=player()
  if not p then return false end
  local x,y,z=pos(p)
  if distance(x,y,z,saved.x,saved.y,saved.z)>6 then return false end
  local npc=closest(saved.x,saved.y,saved.z,4)
  if not npc or call("ENTITY::GET_ENTITY_MODEL","h->u64",npc)~=saved.model then return false end
  local a,b,c=pos(npc)
  return distance(x,y,z,a,b,c)<=3
end
return M
