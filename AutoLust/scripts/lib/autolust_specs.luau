-- Configurable AutoLust tuning values. These are mod estimates, not Rockstar specifications.
local groups = {
  {"Super", 850000, 780, {"zorrusso","furia","italirsx"}},
  {"Sport", 325000, 480, {"comet7","cypher","banshee","carbonizzare","neon","vectre","vstr"}},
  {"Klasyczne", 190000, 340, {"sentinelclassic2","windsor2","lowline"}},
  {"Muscle", 230000, 450, {"dominator","dominator9","gauntlet"}},
  {"Luksus", 510000, 390, {"paragon","jubilee","schafter3","reblagts"}},
  {"SUV", 280000, 350, {"baller2","baller8","cavalcade3","xls","vivanite","aleutian","montagne"}},
  {"Off-road", 210000, 320, {"allander","bison3800"}},
  {"Codzienne", 95000, 180, {"animus","asterope2","greta","meritlx"}},
}
local descriptions = {
  Super="Niskie nadwozie i sportowe proporcje. Auto stworzone do dynamicznej jazdy po mieście i autostradzie.",
  Sport="Zwinne coupe o sportowym charakterze. Dobrze sprawdza się na krętych ulicach.",
  ["Klasyczne"]="Klasyczna linia nadwozia i wyrazisty styl z dawnych lat.",
  Muscle="Mocna sylwetka w stylu amerykańskich muscle carów.",
  Luksus="Komfortowe wnętrze i reprezentacyjna stylistyka.",
  SUV="Przestronne nadwozie i podwyższona pozycja za kierownicą.",
  ["Off-road"]="Wysoki prześwit i terenowa stylistyka do jazdy poza asfaltem.",
  Codzienne="Praktyczny samochód do codziennych przejazdów po Leonidzie.",
}
local names = {
  zorrusso="Pegassi Zorrusso", furia="Grotti Furia", italirsx="Grotti Itali RSX",
  comet7="Pfister Comet S2", cypher="Übermacht Cypher", allander="Imponte Allander",
  baller2="Gallivanter Baller", baller8="Gallivanter Baller ST-D", jubilee="Enus Jubilee",
  paragon="Enus Paragon", dominator="Vapid Dominator", aleutian="Mammoth Aleutian",
  carbonizzare="Grotti Carbonizzare", sentinelclassic2="Übermacht Sentinel Classic",
  bison3800="Bravado Bison", schafter3="Benefactor Schafter", cavalcade3="Albany Cavalcade",
}
local M = {}
for _, g in ipairs(groups) do
  for _, id in ipairs(g[4]) do
    M[id] = {id=id, name=names[id] or (id:sub(1,1):upper()..id:sub(2)),
      category=g[1], price=g[2], hp=g[3], description=descriptions[g[1]] or ""}
  end
end
-- Models referenced by the physical showroom configuration.
local extra = {
  reblagts={"Luksus",510000,390,"reblagts"},
  banshee={"Sport",325000,480,"Bravado Banshee"},
  neon={"Sport",325000,480,"Pfister Neon"},
  vectre={"Sport",325000,480,"vectre"},
  greta={"Codzienne",95000,180,"greta"},
  xls={"SUV",280000,350,"Benefactor XLS"},
  montagne={"SUV",280000,350,"montagne"},
}
for id, g in pairs(extra) do
  if not M[id] then
    M[id] = {id=id, name=g[4], category=g[1], price=g[2], hp=g[3],
      description=descriptions[g[1]] or ""}
  end
end
return M
