-- Palmshift @VERSION@ | GPL-3.0-or-later with NOTICE
-- Based on vise-trailer by bagelshootingvertigo (https://github.com/bagelshootingvertigo/vise-trailer)
-- Adapted display lifecycle and input for Palmshift, 2026-12-13.
local D=require("ui_kit_draw")
local N=vise.native
local function call(name,sig,...) return N.call(name,sig,...) end
local function log(s) vise.log("[PalmshiftRT] "..s) end
local function valid(e) return type(e)=="string" and N.handle_valid(e) end
local function handset()
    local ped=call("PLAYER::PLAYER_PED_ID","->h")
    if not valid(ped) then return end
    local model=call("MOBILE::_GET_MOBILE_PHONE_MODEL_FOR_PED","h->u32",ped)
    if type(model)~="number" or model==0 then return end
    for _,side in {"RIGHT","LEFT"} do
        local e=call("ENTITY::_GET_ENTITY_ATTACHED_TO_PED_"..side.."_HAND","h->h",ped)
        if valid(e) and call("ENTITY::GET_ENTITY_MODEL","h->u32",e)==model then return e end
    end
end
local function get(e) return call("HUD::_GET_ENTITY_RENDER_TARGET_ID","h,i32->i32",e,0) end
local function put(e,id) return call("GRAPHICS::_UPDATE_RENDER_TARGET_ON_ENTITY","h,i32,i32->i32",e,0,id) end
local function selectRT(id) call("HUD::SET_TEXT_RENDER_ID","i32->",id) end
local tile,active,rt,entity,original,reset,attached
local age,warm,retry,closing,release=0,0,0,false,0
local confirmed,restoring,probes=false,false,0
local function clean()
    if reset~=nil then selectRT(reset) reset=nil end
    if rt then
        if attached and valid(entity) then
            local current=get(entity)
            -- The getter may still report the old slot after a queued swap.
            -- Always undo our request unless another owner has taken over.
            if not restoring and (current==rt or current==original or type(current)~="number" or current<=0) then
                put(entity,original)
                restoring=true
                current=get(entity)
            end
            if restoring then
                if current~=original then return end
                log("original display restored")
            else
                log("other display preserved: "..tostring(current))
            end
        end
        call("GRAPHICS::_DEALLOCATE_RENDER_TARGET","i32->",rt)
    end
    confirmed,restoring,probes=false,false,0
    rt,entity,original,attached,closing=nil,nil,nil,false,false
end
local function stop(reason)
    active=false
    closing=true
    release=0.16
    log(reason)
    if N.available() then
        local ok,err=pcall(clean)
        if not ok then log("cleanup pending: "..tostring(err)) end
    end
end
-- MARKET
-- VIEWS
local BLOCK = {
    0x911CB09E, 0x0DC15ADD, 0x6319DB71, 0x4403F97F, 0xB1DA5574, 0x05CA7C52,
    0xAD7FCC5B, 0x1AF81D9E, 0xA65EBAB4, 0x65F9EC5B, 0x82A9B758, 0xDEB34313,
    0x43DBF61F, 0x37933367, 0xC7B5340A, 0x308588E6, 0x22A3B800, 0x156F7119,
    0xD596CFB0, 0x771D6E13, 0x7C0162C0, 0x4CF871D0,
}
local function render(dt)
    local e=handset()
    if not e and not entity and age<1 then return end
    assert(e and (not entity or entity==e),"phone missing or changed")
    if not rt then
        local id=call("GRAPHICS::_ALLOCATE_RENDER_TARGET","i32,i32,i32,b->i32",690,1206,28,false)
        assert(type(id)=="number" and id>0,"allocation failed")
        rt,entity=id,e
    end
    if warm>=3 then
        if not attached then
            original=get(e)
            assert(type(original)=="number" and original>0 and original~=rt,"invalid original display")
            attached=true
            local result=put(e,rt)
            log("requested rt="..rt.." original="..original.." result="..tostring(result))
        else
            probes+=1
            local current=get(e)
            if current==rt then
                if not confirmed then log("display verified after "..probes.." tick") end
                confirmed=true
            elseif confirmed then
                stop("game changed the display")
                return
            elseif probes==1 or probes==5 or probes==30 then
                log("deferred read "..probes.." id="..tostring(current).." requested="..rt)
            end
        end
    end
    local default=call("HUD::GET_DEFAULT_SCRIPT_RENDERTARGET_RENDER_ID","->i32")
    assert(type(default)=="number" and default>=0 and default~=rt,"invalid HUD target")
    D.begin_frame(dt)
    if D.backend()~="game" then D.end_frame() error("game backend unavailable") end
    local oldW,oldH=D.width(),D.height()
    D.set_screen(690,1206)
    reset=default
    local ok,err=pcall(function() selectRT(rt) page() end)
    D.set_screen(oldW,oldH)
    selectRT(default)
    reset=nil
    D.end_frame()
    if not ok then error(err) end
    warm+=1
end
local function tick(dt)
    if not N.available() then
        if job then releaseModel() end
        if active then stop("game unavailable") end
        return
    end
    if job then
        local ok,err=pcall(deliver,dt)
        if not ok then releaseModel() msg=T("refused") log(tostring(err)) end
    end
    if closing then clean() return end
    local ph=vise.gameui.phone
    if not tile then
        retry-=dt
        if retry>0 then return end
        retry=5
        local ok,k=pcall(vise.gameui.picture_load,"palmshift_rt.png","palmshift_rt_icon")
        local id,err=ph.app_add("palmshift_rt","Palmshift RT",if ok and type(k)=="string" then k else nil)
        assert(type(id)=="number",tostring(err))
        tile=id
        log("@VERSION@ icon registered")
    end
    local count=ph.app_poll(tile)
    if not ph.is_open() then
        if active then stop("phone closed") end
        release=0
        return
    end
    if not active and release<=0 and type(count)=="number" and count>0 then
        active,age,warm=true,0,0
        loadPreferences() sync()
        pos=1 grid()
        log("opening")
    end
    if active or release>0 then
        for _,id in BLOCK do call("PAD::DISABLE_CONTROL_ACTION","i32,u32,b->",0,id,false) end
        release=math.max(0,release-dt)
    end
    if not active then return end
    age+=dt
    if not refreshAccount(dt) and attached and age>0.25 then input() end
    if active then render(dt) end
end
local lastError
vise.on_tick(function(dt)
    local ok,err=pcall(tick,dt or 0.016)
    if not ok then
        if active then stop("error: "..tostring(err))
        elseif err~=lastError then log(tostring(err)) lastError=err end
    end
end)
vise.on_unload(function(reason)
    if reason~="shutdown" then
        if job then releaseModel() end
        if active or closing then stop("unloading") end
        if tile then pcall(vise.gameui.phone.app_remove,tile) end
    end
end)
