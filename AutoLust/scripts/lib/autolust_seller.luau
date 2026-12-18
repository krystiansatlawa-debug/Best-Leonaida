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
  -- Explicit calibration records the interaction spot, independent of NPC native support.
  local record={x=x,y=y,z=z,mode="interaction_spot"}
  local ok,npc=pcall(closest,x,y,z,3.5)
  if ok and npc then
    local nx,ny,nz=pos(npc)
    if type(nx)=="number" and type(ny)=="number" and type(nz)=="number" then
      record.x,record.y,record.z=nx,ny,nz
    end
  end
  if not vise.storage.set("autolust_marlin_seller",record) then return false,"Nie zapisano sprzedawczyni." end
  saved=record
  vise.log("[AutoLust Seller 10] interaction spot saved")
  return true,"Zapisano punkt interakcji sprzedawczyni Marlin Motors."
end
-- Only offer an attendant near a saved showroom or a configured showroom stand.
function M.near(position,stands)
  if not vise.native.available() then return false end
  local p=player()
  if not p then return false end
  local x,y,z=pos(p)
  if type(x)~="number" then return false end
  if type(saved)=="table" and distance(x,y,z,saved.x,saved.y,saved.z)<=3.5 then return true end
  if type(saved)=="table" and type(saved.model)=="string" and
     distance(x,y,z,saved.x,saved.y,saved.z)<=6 then
    local npc=closest(saved.x,saved.y,saved.z,4)
    if npc and call("ENTITY::GET_ENTITY_MODEL","h->u64",npc)==saved.model then
      local a,b,c=pos(npc)
      if distance(x,y,z,a,b,c)<=3 then return true end
    end
  end
  local in_shop=type(position)=="table" and distance(x,y,z,position.x,position.y,position.z)<=25
  if not in_shop then
    for _,s in ipairs(stands or {}) do
      if distance(x,y,z,s.x,s.y,s.z)<=20 then in_shop=true;break end
    end
  end
  if not in_shop then return false end
  local npc=closest(x,y,z,3)
  if not npc or call("PED::IS_PED_MALE","h->b",npc)~=false then return false end
  local a,b,c=pos(npc)
  return distance(x,y,z,a,b,c)<=2.8
end
vise.log("[AutoLust Seller 10] loaded")
return M
