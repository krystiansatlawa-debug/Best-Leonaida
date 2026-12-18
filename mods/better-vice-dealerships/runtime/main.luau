-- Better Vice Dealerships phone catalog and purchase coordinator.
local Dealers = require("dealerships")
local BuckMe = require("buckme_adapter")
local Spawn = require("spawn_adapter")
local Garage = require("garage_handoff")

local cars = {
  {id="zorrusso", name="Pegassi Zorrusso", class="sport", price=950000},
  {id="italirsx", name="Grotti Itali RSX", class="sport", price=850000},
  {id="paragon", name="Enus Paragon", class="luxury", price=650000},
  {id="jubilee", name="Enus Jubilee", class="luxury", price=520000},
  {id="dominator", name="Vapid Dominator", class="classic", price=180000},
  {id="cypher", name="Übermacht Cypher", class="performance", price=310000},
  {id="allander", name="Imponte Allander", class="offroad", price=240000},
  {id="baller2", name="Gallivanter Baller", class="offroad", price=190000},
  {id="aleutian", name="Mammoth Aleutian", class="marine", price=780000},
}

local function reply(id, ok, value)
  if vise and vise.events then
    vise.events.emit("phone_kit.reply", {id=id, ok=ok, v=value})
  end
end

local function log(message)
  if vise and vise.log then vise.log("[BetterDealerships] "..message) end
end

local function status()
  local balance, reason = BuckMe.balance()
  local list = {}
  for _, car in ipairs(cars) do list[#list+1] = car end
  return {balance=balance or 0, balance_error=reason, cars=list}
end

local function dealer_for(id)
  for _, dealer in ipairs(Dealers.dealers) do
    if dealer.id == id then return dealer end
  end
end

local function handle(c)
  if type(c) ~= "table" or c.app ~= "better_dealerships" then return end
  if c.fn == "bvc.status" then
    reply(c.id, true, status())
    return
  end
  if c.fn == "bvc.register" then\n    local ok, why = Garage.request_registration(c.id)\n    reply(c.id, ok, if ok then "Podejdź autem do wolnego miejsca w garażu Sunshine i potwierdź rejestrację." else tostring(why))\n    return\n  end\n  if c.fn == "bvc.buy" then
    local wanted
    for _, car in ipairs(cars) do if car.id == tostring(c.args and c.args[1]) then wanted=car end end
    local dealer = dealer_for(tostring(c.args and c.args[2])) or Dealers.dealers[1]
    if not wanted then reply(c.id, false, "Nie znaleziono auta."); return end
    if not Dealers.accepts(dealer, wanted.class) then reply(c.id, false, "To auto nie jest dostępne w tym salonie."); return end
    local after, why = BuckMe.charge(wanted.price)
    if not after then reply(c.id, false, "Płatność odrzucona: "..tostring(why)); return end
    local handle, spawnWhy = Spawn.spawn(wanted.id, Spawn.delivery_spot(dealer))
    if not handle then\n      local refunded, refundWhy = BuckMe.refund(wanted.price)\n      local suffix = if refunded then " Pieniądze zwrócono." else " Zwrot niepotwierdzony: "..tostring(refundWhy)\n      reply(c.id, false, "Spawn odrzucony: "..tostring(spawnWhy)..suffix)\n      return\n    end
    Garage.queue(wanted.id, wanted.price, dealer.id)
    log("bought "..wanted.id.." at "..dealer.id)
    reply(c.id, true, {message="Kupiono "..wanted.name, balance=after, model=wanted.id, dealer=dealer.id})
    return
  end
  reply(c.id, false, "Nieznana akcja.")
end

if vise and vise.events then
  vise.events.on("phone_kit.call", handle)
end
log("phone catalog and BuckMe purchase handler loaded")
