local haveVeh,vehicle=pcall(require,"vehicle_helpers")
local haveNav,nav=pcall(require,"world_nav")
local job
local function releaseModel()
    if job then pcall(N.call,"STREAMING::SET_MODEL_AS_NO_LONGER_NEEDED","u64->",job.hash) end
    job=nil
end
local function requestDelivery()
    if identity()~=owner or issue then msg=T(issue or "changed") return end
    if job then msg=T("busy") return end
    if not owned() or not haveVeh or not haveNav then msg=T("invalid") return end
    local ped=N.call("PLAYER::PLAYER_PED_ID","->h")
    if not valid(ped) or vehicle.current_vehicle(ped) then msg=T("onfoot") return end
    local h=vise.mm3_64(cars[car][5])
    if not N.call("STREAMING::IS_MODEL_VALID","u64->b",h) then msg=T("invalid") return end
    N.call("STREAMING::REQUEST_MODEL","u64->",h)
    job={hash=h,ped=ped,model=car,t=0}
    msg=T("loading")
end
local function deliver(dt)
    local j=job
    if not j then return end
    j.t+=dt
    if j.sent then if j.t>12 then releaseModel() end return end
    if not active or identity()~=owner or not vise.gameui.phone.is_open() or not table.find(garage,j.model)
        or j.t>10 or N.call("PLAYER::PLAYER_PED_ID","->h")~=j.ped or not valid(j.ped) then
        releaseModel() msg=T("timeout") return
    end
    if not N.call("STREAMING::HAS_MODEL_LOADED","u64->b",j.hash) then return end
    if vehicle.current_vehicle(j.ped) then releaseModel() msg=T("onfoot") return end
    local x,y,z=N.call("ENTITY::GET_ENTITY_COORDS","h,b->v3",j.ped,true)
    local fx,fy=N.call("ENTITY::GET_ENTITY_FORWARD_VECTOR","h->v3",j.ped)
    local px,py=x+6*fx,y+6*fy
    local ground,hit=nav.resolve_ground_z(px,py,z,z,{probe_offsets={2,6},fallback_heights={}})
    if not hit or math.abs(ground-z)>2.5 then releaseModel() msg=T("ground") return end
    local result=N.call("VISE::_CREATE_VEHICLE","u64,v3,f32->i32",j.hash,px,py,ground+0.5,math.atan2(-fx,fy))
    if result==0 then return end
    if result~=1 then releaseModel() msg=T("refused") return end
    j.sent,j.t=true,0
    msg=T("queued")
    log(msg.." "..cars[j.model][5])
end
