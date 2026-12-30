-- Wohin, Teil 1: Texte, und die Auswertung der Questie-Datenbank: wie viele passende Quests in
-- jedem Gebiet auf diesen Charakter warten und wo dort die meisten Questgeber stehen.
-- Hier wird nur gelesen, nichts an Questie verändert.
local _, ns = ...

------------------------------------------------------------------------
-- Texte: Englisch ist die Grundlage, Deutsch überschreibt
------------------------------------------------------------------------
ns.L = {
  name = "Where To?",
  -- Fächer und Überschriften
  fachQuests = "Quests", fachWohin = "Where next?", fachAb = "Turn in",
  eigenes = "Your zone (follows you)", klasse = "Class quests", ganzesLog = "Whole quest log",
  auswahl = "Show quests of ...", andere = "Other zones with quests for you", einstellungen = "Settings",
  zurueck = "Back to your zone",
  deine = "Your quests (%d)", fertige = "Done (%d)", hierAb = "Turn in here (%d)", annehmen = "Available (%d)",
  allesAn = "You have picked up everything here.", anBei = "Pick up from %s", anObjekt = "Pick up at: %s (object)", beute = "Loot from %s", beuteStart = "Quest starts from the looted item", anderswo = "Picked up elsewhere for this zone (%d)",
  klasseOffen = "Available (%d)", sonstige = "Other",
  -- Zählen
  quest1 = "1 quest", questN = "%d quests", weiteres1 = "1 follow-up", weitereN = "%d follow-ups",
  stufe = "level %d", stufen = "level %d to %d",
  -- Lage
  mitte = "in the middle", nord = "in the north", sued = "in the south", west = "in the west", ost = "in the east",
  nordwest = "in the northwest", nordost = "in the northeast", suedwest = "in the southwest", suedost = "in the southeast",
  ortBei = "%s near %s",
  -- Quests
  bei = "from %s", beiOrt = "from %s, %s", abBei = "Turn in to %s", abBeiOrt = "Turn in to %s, %s", dortErledigen = "done in %s",
  gruppe = "group", fertigWort = "Done", ortUnbekannt = "Location unknown",
  -- Serien
  einzel = "Single quest", ende = "Last of its series", geht = "Series goes on: %s more", abStufe = "from level %d",
  fehlt = "needs other quests first", nochMehr = "and %d more", klickSerie = "Click the arrow: where the series leads",
  klickKarte = "Click: show on the map", klickQuests = "Click: show its quests", rechtsAus = "Right-click: stop suggesting this zone",
  -- Wohin
  meiste = "Most of them %s, %s", lager = "Most %s", fern = "other continent", vorher = "take along first: %s (%d)", imLog = "%d already in your log",
  rechnet = "Counting ...", nichts = "No quest here for you right now.", keinGebiet = "No suitable zone found.",
  keinLevelgebiet = "You are not in a questing zone.",
  -- Dungeons
  gebiete = "Zones (%d)", dungeons = "Dungeons for your level (%d)", eingang = "Entrance: %s", dungeonOffen = "Quests for this dungeon (%d)", imDungeon = "inside the dungeon", erstDrin = "No need to look for it: you only get this quest inside the dungeon.",
  aktivieren = "Activate dungeon", aktiviert = "Dungeon activated", aktivTip = "Quests for this dungeon are then accepted automatically, without asking you first.",
  aktivAus = "Click: switch it off again", aktivAuto = "Only works with \"Accept quests automatically\", behind the gear icon.", aktivKurz = "activated",
  keineDungeonQuest = "No quest to pick up for this dungeon right now.", rechtsAusDungeon = "Right-click: stop suggesting this dungeon",
  -- Abgeben
  logStand = "Quest log %d, %d ready to turn in", logStandVon = "Quest log %d of %d, %d ready to turn in",
  nichtsAb = "No quest is ready to turn in.", ohneOrt = "Location unknown (%d)", duHier = "you are here",
  -- Einstellungen
  spielAus = "Hide the game's own quest list", meldungen = "Notice when a zone is almost done", an = "on", aus = "off",
  griff = "Drag: size of the window", einklappen = "Fold or unfold the list",
  -- Automatisch annehmen und abgeben
  autoAn = "Accept quests automatically", autoAb = "Turn in quests automatically",
  autoAnTip = "Only quests for your level in your zone. For all others you are asked first. Hold Shift when you talk to someone: nothing happens automatically.",
  autoAbTip = "If you can choose a reward, you choose it yourself. Hold Shift when you talk to someone: nothing happens automatically.",
  fRaid = "This is a raid quest: %s.", fDungeon = "This is a dungeon quest: %s.", fRaidOhne = "This is a raid quest.", fDungeonOhne = "This is a dungeon quest.",
  fSchlacht = "This is a battleground quest.", fGebiet = "This quest takes you to another zone: %s.", fOrt = "It is not known where this quest takes you.",
  fHoch = "It is level %d, %d levels above you.", fGrau = "It is level %d and already grey for you.",
  fFolgen = "It is an escort or has consequences. Better read it first.", fTrotzdem = "Accept anyway?", ja = "Yes", nein = "No",
  logVoll = "Your quest log is full, nothing is accepted automatically.", abSperrt = "Not turned in automatically: afterwards you could no longer accept %s.",
  -- Meldung
  durch = "You are done here for now.", nochHier = "%s left here.", naechstes = "Next:", mehrMit = "More with /whereto",
  ausgeblendet = "%s will not be suggested any more. /whereto all brings it back.", alleWieder = "All zones are suggested again.",
  questieLaedt = "Questie is still loading, try again in a moment.", naehe = "%s nearby",
  -- Karte
  kampf = "The map can't be opened in combat.", keineKarte = "There is no map for this place.", karteZu = "The map could not be opened.",
}
if GetLocale() == "deDE" then
  for k, v in pairs({
    name = "Wohin",
    fachQuests = "Quests", fachWohin = "Wohin?", fachAb = "Abgeben",
    eigenes = "Dein Gebiet (folgt dir)", klasse = "Klassenquests", ganzesLog = "Ganzes Questlog",
    auswahl = "Zeige Quests von ...", andere = "Andere Gebiete mit Quests für dich", einstellungen = "Einstellungen",
    zurueck = "Zurück zu deinem Gebiet",
    deine = "Deine Quests (%d)", fertige = "Fertig (%d)", hierAb = "Hier abgeben (%d)", annehmen = "Verfügbar (%d)",
    allesAn = "Hier hast du schon alles angenommen.", anBei = "Annehmen bei %s", anObjekt = "Annehmen an: %s (Objekt)", beute = "Beute von %s", beuteStart = "Das Beutestück startet die Quest", anderswo = "Woanders annehmen, hier erledigen (%d)",
    klasseOffen = "Annehmbar (%d)", sonstige = "Sonstige",
    quest1 = "1 Quest", questN = "%d Quests", weiteres1 = "1 Folgequest", weitereN = "%d Folgequests",
    stufe = "Stufe %d", stufen = "Stufe %d bis %d",
    mitte = "in der Mitte", nord = "im Norden", sued = "im Süden", west = "im Westen", ost = "im Osten",
    nordwest = "im Nordwesten", nordost = "im Nordosten", suedwest = "im Südwesten", suedost = "im Südosten",
    ortBei = "%s bei %s",
    bei = "von %s", beiOrt = "von %s, %s", abBei = "Abgeben bei %s", abBeiOrt = "Abgeben bei %s, %s", dortErledigen = "zu erledigen in %s",
    gruppe = "Gruppe", fertigWort = "Fertig", ortUnbekannt = "Ort unbekannt",
    einzel = "Einzelquest", ende = "Letzte der Serie", geht = "Serie geht weiter: noch %s", abStufe = "ab Stufe %d",
    fehlt = "braucht noch andere Quests", nochMehr = "und %d weitere", klickSerie = "Klick auf das Dreieck: wohin die Serie führt",
    klickKarte = "Klick: auf der Karte zeigen", klickQuests = "Klick: Quests dort zeigen", rechtsAus = "Rechtsklick: Gebiet nicht mehr vorschlagen",
    meiste = "Die meisten %s, %s", lager = "Die meisten %s", fern = "anderer Kontinent", vorher = "vorher mitnehmen: %s (%d)", imLog = "%d schon im Log",
    rechnet = "Rechnet ...", nichts = "Hier gibt es gerade keine Quest für dich.", keinGebiet = "Kein passendes Gebiet gefunden.",
    keinLevelgebiet = "Du bist gerade in keinem Levelgebiet.",
    gebiete = "Gebiete (%d)", dungeons = "Dungeons für deine Stufe (%d)", eingang = "Eingang: %s", dungeonOffen = "Verfügbar für diesen Dungeon (%d)", imDungeon = "im Dungeon", erstDrin = "Brauchst du nicht zu suchen: Diese Quest bekommst du erst im Dungeon.",
    aktivieren = "Dungeon aktivieren", aktiviert = "Dungeon ist aktiviert", aktivTip = "Quests für diesen Dungeon werden dann ohne Rückfrage automatisch angenommen.",
    aktivAus = "Klick: wieder ausschalten", aktivAuto = "Wirkt nur mit „Quests automatisch annehmen“ unter dem Zahnrad.", aktivKurz = "aktiviert",
    keineDungeonQuest = "Für diesen Dungeon gibt es gerade nichts anzunehmen.", rechtsAusDungeon = "Rechtsklick: Dungeon nicht mehr vorschlagen",
    logStand = "Questlog %d, davon %d zum Abgeben", logStandVon = "Questlog %d von %d, davon %d zum Abgeben",
    nichtsAb = "Gerade ist keine Quest zum Abgeben fertig.", ohneOrt = "Ort unbekannt (%d)", duHier = "du bist hier",
    spielAus = "Questliste des Spiels ausblenden", meldungen = "Meldung, wenn ein Gebiet fast leer ist", an = "an", aus = "aus",
    griff = "Ziehen: Größe des Fensters", einklappen = "Liste ein- oder ausklappen",
    autoAn = "Quests automatisch annehmen", autoAb = "Quests automatisch abgeben",
    autoAnTip = "Nur Quests in deiner Stufe und deinem Gebiet. Bei allen anderen wirst du vorher gefragt. Mit Shift beim Ansprechen passiert nichts automatisch.",
    autoAbTip = "Gibt es mehrere Belohnungen, wählst du selbst. Mit Shift beim Ansprechen passiert nichts automatisch.",
    fRaid = "Das ist eine Raidquest: %s.", fDungeon = "Das ist eine Dungeonquest: %s.", fRaidOhne = "Das ist eine Raidquest.", fDungeonOhne = "Das ist eine Dungeonquest.",
    fSchlacht = "Das ist eine Schlachtfeldquest.", fGebiet = "Diese Quest führt dich in ein anderes Gebiet: %s.", fOrt = "Es ist nicht bekannt, wohin dich diese Quest führt.",
    fHoch = "Sie hat Stufe %d, das sind %d Stufen über dir.", fGrau = "Sie hat Stufe %d und ist für dich schon grau.",
    fFolgen = "Sie ist eine Begleitquest oder hat Folgen. Lies sie lieber vorher.", fTrotzdem = "Trotzdem annehmen?", ja = "Ja", nein = "Nein",
    logVoll = "Dein Questlog ist voll, es wird nichts automatisch angenommen.", abSperrt = "Nicht automatisch abgegeben: Danach könntest du %s nicht mehr annehmen.",
    durch = "Hier bist du vorerst durch.", nochHier = "Hier noch %s.", naechstes = "Als Nächstes:", mehrMit = "Mehr mit /wohin",
    ausgeblendet = "%s wird nicht mehr vorgeschlagen. /wohin alle macht das rückgängig.", alleWieder = "Alle Gebiete werden wieder vorgeschlagen.",
    questieLaedt = "Questie lädt noch, gleich nochmal versuchen.", naehe = "%s in der Nähe",
    kampf = "Im Kampf lässt sich die Karte nicht öffnen.", keineKarte = "Dafür gibt es keine Karte.", karteZu = "Die Karte ließ sich nicht öffnen.",
  }) do ns.L[k] = v end
end
local L = ns.L

function ns.quests(n) return n == 1 and L.quest1 or L.questN:format(n) end

local LAGER = 7          -- Questgeber näher als das (Prozent der Karte) gelten als ein Lager
local ZU_VIELE = 40      -- Gegenstand mit mehr Quellen: fällt überall, sagt nichts über das Gebiet
local HOCH = 3           -- Quests bis so viele Stufen über dir zählen mit
local KETTE = 4          -- so viele Folgequests weit wird geschaut
local BUDGET = 4         -- Millisekunden Rechenzeit je Bild

local HAUPTSTADT = { [1519] = true, [1537] = true, [1657] = true, [1637] = true, [1638] = true, [1497] = true,
  [3487] = true, [3557] = true }
local SCHLACHTFELD = { [2597] = true, [3277] = true, [3358] = true, [3820] = true }

local RAID = { [1977] = true, [2159] = true, [2677] = true, [2717] = true, [3428] = true, [3429] = true, [3456] = true }

local TIEFENBAHN = 2257  -- gilt bei Questie als Dungeon

local QDB, ZDB, QP, KORR, SPERR, LINK, AUTO, AKTIV

function ns.bereit()
  if not (Questie and Questie.started and QuestieLoader) then return false end
  if QDB then return true end
  local function modul(n)
    local ok, m = pcall(QuestieLoader.ImportModule, QuestieLoader, n)
    return ok and m or nil
  end
  local q, z, p = modul("QuestieDB"), modul("ZoneDB"), modul("QuestiePlayer")
  if not (q and q.QuestPointers and q.QueryQuestSingle and q.IsDoable and z and p and Questie.db and Questie.db.char) then
    return false
  end
  QDB, ZDB, QP, KORR, SPERR = q, z, p, modul("QuestieCorrections"), modul("QuestieQuestBlacklist")
  LINK = modul("QuestieLink")
  AUTO = modul("AutoQuesting")
  AKTIV = modul("ActiveQuests")
  return true
end

local function lies(art, id, feld)
  local ok, v = pcall(QDB["Query" .. art .. "Single"], id, feld)
  if ok then return v end
end
local function quest(id, feld) return lies("Quest", id, feld) end

-- Link zu einer Quest für den Chat, auch wenn sie nicht im Log ist
function ns.link(id)
  if LINK and LINK.GetQuestLinkStringById then
    local ok, l = pcall(LINK.GetQuestLinkStringById, id)
    if ok and l then return l end
  end
  return GetQuestLink and GetQuestLink(id) or nil
end

local function wahr(f, id)
  if not f then return false end
  local ok, v = pcall(f, id)
  return ok and v or false
end
local function istDungeon(z)
  local ok, v = pcall(ZDB.IsDungeonZone, z)
  return ok and v or false
end
local function oben(z)
  local ok, p = pcall(ZDB.GetParentZoneId, ZDB, z)
  return ok and p or z
end

function ns.gebietName(z)
  return (z and C_Map.GetAreaInfo(z)) or "?"
end

function ns.stadt(z) return HAUPTSTADT[z] or false end

function ns.hier()
  local karte = C_Map.GetBestMapForUnit("player")
  local id
  if karte then
    local ok, v = pcall(ZDB.GetAreaIdByUiMapId, ZDB, karte)
    id = ok and v or nil
  end
  if not id then
    local ok, v = pcall(ZDB.GetAreaIdByName, ZDB, GetRealZoneText())
    id = ok and v or nil
  end
  if not id or id == 0 then return nil end
  id = oben(id)
  if istDungeon(id) or SCHLACHTFELD[id] then return nil end
  return id
end

-- Kartennummer eines Gebiets
function ns.karteVon(z)
  local ok, karte = pcall(ZDB.GetUiMapIdByAreaId, ZDB, z)
  return ok and karte or nil
end

-- Kontinent eines Gebiets (Kartennummer), nil wenn unbekannt
local kontinente = {}
function ns.kontinent(z)
  if not z then return nil end
  if kontinente[z] ~= nil then return kontinente[z] or nil end
  local karte = ns.karteVon(z)
  local ziel = false
  for _ = 1, 6 do
    local info = karte and C_Map.GetMapInfo(karte)
    if not info then break end
    if info.mapType == 2 then ziel = karte break end
    karte = info.parentMapID
  end
  kontinente[z] = ziel
  return ziel or nil
end

------------------------------------------------------------------------
-- Unveränderliches zu einer Quest (wird gemerkt)
------------------------------------------------------------------------
-- Alle Standorte von NPCs/Objekten: summe[Gebiet] = Anzahl
local function standorte(art, ids, summe)
  local n = 0
  for _, id in ipairs(ids or {}) do
    local sp = lies(art, id, "spawns")
    if type(sp) == "table" then
      for z, liste in pairs(sp) do
        if type(liste) == "table" then
          local g = oben(z)
          summe[g] = (summe[g] or 0) + #liste
          n = n + #liste
        end
      end
    end
  end
  return n
end

local function groesstes(summe)
  local best, gesamt
  gesamt = 0
  for z, n in pairs(summe) do
    gesamt = gesamt + n
    if not best or n > summe[best] or (n == summe[best] and z < best) then best = z end
  end
  return best, best and summe[best] / math.max(1, gesamt) or 0
end

local function ausGegenstand(id, npcs, objekte)
  local a, b = lies("Item", id, "npcDrops"), lies("Item", id, "objectDrops")
  if (type(a) == "table" and #a or 0) + (type(b) == "table" and #b or 0) > ZU_VIELE then return end
  for _, v in ipairs(type(a) == "table" and a or {}) do npcs[#npcs + 1] = v end
  for _, v in ipairs(type(b) == "table" and b or {}) do objekte[#objekte + 1] = v end
end

-- Wo die Arbeit einer Quest liegt: Gebiet, "bote" wenn nur etwas zu überbringen ist, Dungeon falls es einer ist
local ortCache = {}
local function arbeitsort(id)
  local c = ortCache[id]
  if c then return c[1], c[2], c[3] end
  local npcs, objekte = {}, {}
  local arbeit = false
  local ob = quest(id, "objectives")
  if type(ob) == "table" then
    for teil = 1, 6 do
      local liste = ob[teil]
      if type(liste) == "table" and next(liste) then
        arbeit = true
        if teil == 1 or teil == 2 or teil == 3 or teil == 5 then
          for _, o in pairs(liste) do
            local ziel = type(o) == "table" and o[1] or nil
            if teil == 1 and type(ziel) == "number" then npcs[#npcs + 1] = ziel
            elseif teil == 2 and type(ziel) == "number" then objekte[#objekte + 1] = ziel
            elseif teil == 3 and type(ziel) == "number" then ausGegenstand(ziel, npcs, objekte)
            elseif teil == 5 and type(ziel) == "table" then
              for _, v in ipairs(ziel) do npcs[#npcs + 1] = v end
            end
          end
        end
      end
    end
  end
  local summe = {}
  standorte("NPC", npcs, summe)
  standorte("Object", objekte, summe)
  local ende = quest(id, "triggerEnd")
  if type(ende) == "table" and type(ende[2]) == "table" then
    arbeit = true
    for z, liste in pairs(ende[2]) do
      local g = oben(z)
      summe[g] = (summe[g] or 0) + math.max(1, type(liste) == "table" and #liste or 1)
    end
  end
  local extra = quest(id, "extraObjectives")
  if type(extra) == "table" and next(extra) then
    arbeit = true
    for _, o in pairs(extra) do
      if type(o) == "table" and type(o[1]) == "table" then
        for z, liste in pairs(o[1]) do
          if type(z) == "number" then
            local g = oben(z)
            summe[g] = (summe[g] or 0) + math.max(1, type(liste) == "table" and #liste or 1)
          end
        end
      end
    end
  end
  local best, anteil = groesstes(summe)
  local abgelegt = quest(id, "zoneOrSort")
  abgelegt = abgelegt and abgelegt > 0 and oben(abgelegt) or nil
  local ort
  if best and anteil >= 0.5 then
    ort = best
  elseif abgelegt and not HAUPTSTADT[abgelegt] then
    ort = abgelegt
  else
    local ziel = {}
    local fin = quest(id, "finishedBy")
    if type(fin) == "table" then standorte("NPC", fin[1], ziel) standorte("Object", fin[2], ziel) end
    ort = groesstes(ziel)
  end
  if not arbeit then
    -- Nur überbringen oder reden: zählt dort, wo man sie abgibt
    local ziel = {}
    local fin = quest(id, "finishedBy")
    if type(fin) == "table" then standorte("NPC", fin[1], ziel) standorte("Object", fin[2], ziel) end
    ort = groesstes(ziel) or ort
  end
  -- Dungeons brauchen eine Gruppe, die gehören nicht in einen Levelweg
  local dungeon = abgelegt and istDungeon(abgelegt) and abgelegt or ort and istDungeon(ort) and ort or nil
  if dungeon then ort = nil end
  if ort and SCHLACHTFELD[ort] then ort = nil end
  ortCache[id] = { ort, not arbeit, dungeon }
  return ort, not arbeit, dungeon
end

-- Liegen alle Stellen beieinander? Nur dann sagt eine Himmelsrichtung etwas aus
local function beisammen(liste)
  local a = liste[1]
  for _, p in ipairs(liste) do
    if math.abs(p[1] - a[1]) > 15 or math.abs(p[2] - a[2]) > 15 then return false end
  end
  return true
end

-- Wer die Quest vergibt: { gebiet, x, y, name, npc }; Vorrang hat das Gebiet, in dem gearbeitet wird
local geberCache = {}
local function geber(id, ort)
  local c = geberCache[id]
  if c ~= nil then return c or nil end
  local ich = UnitFactionGroup("player") == "Horde" and "H" or "A"
  local von = quest(id, "startedBy")
  local best, wert
  if type(von) == "table" then
    for k, art in ipairs({ "NPC", "Object" }) do
      for _, nid in ipairs(type(von[k]) == "table" and von[k] or {}) do
        local freund = art == "NPC" and lies("NPC", nid, "friendlyToFaction") or nil
        local sp = (not freund or freund:find(ich, 1, true)) and lies(art, nid, "spawns")
        if type(sp) == "table" then
          for z, liste in pairs(sp) do
            local g = oben(z)
            local p = type(liste) == "table" and liste[1]
            if p and p[1] and not istDungeon(g) then
              local w = #liste + (g == ort and 1000 or 0) + (art == "NPC" and 0.5 or 0)
              if not wert or w > wert or (w == wert and g < best.gebiet) then
                wert = w
                best = { gebiet = g, zone = z, x = p[1], y = p[2], id = nid, npc = art == "NPC", art = art, eng = beisammen(liste) }
              end
            end
          end
        end
      end
    end
  end
  if best then best.name = lies(best.art, best.id, "name") end
  geberCache[id] = best or false
  return best
end

-- Quests, die ein Beutestück startet: wer es fallen lässt, wie bei geber()
local beuteCache = {}
local function beute(id, ort)
  local c = beuteCache[id]
  if c ~= nil then return c or nil end
  local von = quest(id, "startedBy")
  local npcs, objekte = {}, {}
  for _, ding in ipairs(type(von) == "table" and type(von[3]) == "table" and von[3] or {}) do ausGegenstand(ding, npcs, objekte) end
  local best, wert
  for art, ids in pairs({ NPC = npcs, Object = objekte }) do
    for _, nid in ipairs(ids) do
      local sp = lies(art, nid, "spawns")
      for z, liste in pairs(type(sp) == "table" and sp or {}) do
        local g = oben(z)
        local p = type(liste) == "table" and liste[1]
        if p and p[1] and p[1] >= 0 and not istDungeon(g) then
          local w = #liste + (g == ort and 1000 or 0)
          if not wert or w > wert or (w == wert and nid < best.id) then
            wert = w
            best = { gebiet = g, zone = z, x = p[1], y = p[2], id = nid, art = art, beute = true, eng = beisammen(liste) }
          end
        end
      end
    end
  end
  if best then
    best.name = lies(best.art, best.id, "name")
    best.ding = lies("Item", von[3][1], "name")
  end
  beuteCache[id] = best or false
  return best
end

-- Eingang eines Dungeons: Gebiet, x, y
local function eingang(z)
  local ok, tor = pcall(ZDB.GetDungeonLocation, ZDB, z)
  tor = ok and type(tor) == "table" and tor[1]
  if type(tor) == "table" and tor[1] then return tor[1], tor[2], tor[3] end
end

function ns.eingang(z)
  local tor, x, y = eingang(z)
  if tor then return ns.karteVon(tor), x, y end
end

-- Dungeon für eine Gruppe, also weder Raid noch Schlachtfeld
function ns.dungeon(z)
  return type(z) == "number" and istDungeon(z) and not RAID[z] and not SCHLACHTFELD[z] and z ~= TIEFENBAHN
end

-- In welchen Dungeon eine Quest führt
function ns.dungeonVon(id)
  local _, _, d = arbeitsort(id)
  return ns.dungeon(d) and d or nil
end

-- Questgeber, der selbst im Dungeon steht, wie bei geber(); auf der Karte zeigt er auf den Eingang
local function geberDrin(id, dungeon)
  local von = quest(id, "startedBy")
  for k, art in ipairs({ "NPC", "Object" }) do
    for _, nid in ipairs(type(von) == "table" and type(von[k]) == "table" and von[k] or {}) do
      local sp = lies(art, nid, "spawns")
      for z in pairs(type(sp) == "table" and sp or {}) do
        if oben(z) == dungeon then
          local tor, x, y = eingang(dungeon)
          return { gebiet = dungeon, zone = tor, x = x, y = y, name = lies(art, nid, "name"), npc = art == "NPC", drin = true }
        end
      end
    end
  end
  -- Ein Beutestück, das viele fallen lassen: niemand Bestimmtes, aber es gehört zu diesem Dungeon
  local ding = type(von) == "table" and type(von[3]) == "table" and von[3][1]
  if ding then
    local tor, x, y = eingang(dungeon)
    local npcs, objekte = {}, {}
    ausGegenstand(ding, npcs, objekte)
    for art, ids in pairs({ NPC = npcs, Object = objekte }) do
      for _, nid in ipairs(ids) do
        local sp = lies(art, nid, "spawns")
        for z in pairs(type(sp) == "table" and sp or {}) do
          if oben(z) == dungeon then
            return { gebiet = dungeon, zone = tor, x = x, y = y, name = lies(art, nid, "name"), ding = lies("Item", ding, "name"), beute = true, drin = true }
          end
        end
      end
    end
    return { gebiet = dungeon, zone = tor, x = x, y = y, ding = lies("Item", ding, "name"), beute = true }
  end
end

------------------------------------------------------------------------
-- Zustand des Charakters
------------------------------------------------------------------------
local function fertig(id)
  local c = Questie.db.char.complete
  return (c and c[id]) or C_QuestLog.IsQuestFlaggedCompleted(id) or false
end

local function questlog()
  local log = {}
  for i = 1, C_QuestLog.GetNumQuestLogEntries() do
    local info = C_QuestLog.GetInfo(i)
    if info and not info.isHeader and not info.isHidden and info.questID and info.questID > 0 then
      log[info.questID] = {
        id = info.questID, nr = i, titel = info.title, stufe = info.level,
        fertig = C_QuestLog.IsComplete(info.questID) and true or false,
      }
    end
  end
  return log
end

-- Nur für eine oder zwei Klassen gedacht
local function istKlasse(id)
  local maske, n = quest(id, "requiredClasses") or 0, 0
  while maske > 0 do
    n = n + maske % 2
    maske = math.floor(maske / 2)
  end
  return n == 1 or n == 2
end

-- Höchste Stufe, die für dich schon grau ist
local function grauBis(stufe)
  local gruen = GetQuestGreenRange and GetQuestGreenRange("player")
  if gruen then return stufe - gruen - 1 end
  if stufe <= 5 then return 0 end
  if stufe <= 39 then return stufe - math.floor(stufe / 10) - 5 end
  return stufe - math.floor(stufe / 5) - 1
end

-- Farbe wie im Questlog des Spiels (GetQuestDifficultyColor zeigt hier zu lange Gelb statt Grün)
function ns.farbe(stufe)
  local ich = UnitLevel("player")
  local d = stufe - ich
  if d >= 5 then return { 1, 0.1, 0.1 } end
  if d >= 3 then return { 1, 0.5, 0.25 } end
  if d >= -2 then return { 1, 1, 0 } end
  if stufe > grauBis(ich) then return { 0.25, 0.75, 0.25 } end
  return { 0.6, 0.6, 0.6 }
end

local function gewicht(q, stufe)
  if q.gruppe then return 0.3 end
  local d = q.stufe - stufe
  if d >= 3 or d < -3 then return 0.6 end
  return 1
end

local serienCache = {}
-- Folgequests, einmal gebaut: kinder[id] = { Quests, die id voraussetzen }
local kinder
local vorgaenger = {}     -- vorgaenger[id] = true: eine andere Quest nennt id als ihre nächste

local function atmen(uhr)
  if debugprofilestop() - uhr[1] > BUDGET then
    coroutine.yield()
    uhr[1] = debugprofilestop()
  end
end

local function richtung(x, y)
  return L[(y < 38 and "nord" or y > 62 and "sued" or "") .. (x < 38 and "west" or x > 62 and "ost" or "")] or L.mitte
end

-- Das Lager mit den meisten Questgebern
local function lager(quests)
  local best, bestN
  for _, q in ipairs(quests) do
    local n, leute = 0, {}
    for _, p in ipairs(quests) do
      if (p.x - q.x) ^ 2 + (p.y - q.y) ^ 2 <= LAGER ^ 2 then
        n = n + 1
        if p.npc and p.geber then leute[p.geber] = (leute[p.geber] or 0) + 1 end
      end
    end
    if not bestN or n > bestN then
      local name
      for k, v in pairs(leute) do
        if not name or v > leute[name] or (v == leute[name] and k < name) then name = k end
      end
      best, bestN = { n = n, x = q.x, y = q.y, karte = ns.karteVon(q.zone), bei = name, wo = richtung(q.x, q.y) }, n
    end
  end
  return best
end

------------------------------------------------------------------------
-- Die Rechnung selbst (läuft als Koroutine, damit das Spiel nicht ruckelt)
------------------------------------------------------------------------
local function rechne()
  local uhr = { debugprofilestop() }
  local stufe = UnitLevel("player")
  local grau = grauBis(stufe)
  local hier = ns.hier()
  local log = questlog()
  local versteckt = KORR and KORR.hiddenQuests or {}
  local krieg = SPERR and SPERR.AQWarEffortQuests or {}
  local gebiete, klassenquests, dungeons = {}, {}, {}
  local function D(z)
    dungeons[z] = dungeons[z] or { id = z, dungeon = true, verfuegbar = {}, log = {}, folge = 0 }
    return dungeons[z]
  end
  wipe(serienCache)
  local function G(z)
    local g = gebiete[z]
    if not g then
      g = { id = z, jetzt = {}, weg = {}, anderswo = {}, mehr = {}, log = {}, abgeben = 0, holen = {}, holenN = 0, folge = 0, folgeStufe = 0, wert = 0 }
      gebiete[z] = g
    end
    return g
  end

  if not kinder then
    local k = {}
    for id in pairs(QDB.QuestPointers) do
      for _, feld in ipairs({ "preQuestSingle", "preQuestGroup" }) do
        local vor = quest(id, feld)
        if type(vor) == "table" then
          for _, v in ipairs(vor) do
            if v > 0 then k[v] = k[v] or {} table.insert(k[v], id) end
          end
        end
      end
      local nach = quest(id, "nextQuestInChain")
      if type(nach) == "number" and nach > 0 then vorgaenger[nach] = true end
      atmen(uhr)
    end
    kinder = k
  end

  -- Gilt die Quest für diesen Charakter überhaupt?
  local function passt(id, auchHohe)
    if versteckt[id] or krieg[id] or log[id] or fertig(id) then return false end
    local ok, wdh = pcall(QDB.IsRepeatable, id)
    if ok and wdh then return false end
    local ql = quest(id, "questLevel") or 0
    -- Klassenquests lohnen sich auch noch, wenn sie grau sind
    if ql <= 0 or (ql <= grau and not istKlasse(id)) or (ql > stufe + HOCH and not auchHohe) then return false end
    return QP.HasRequiredRace(quest(id, "requiredRaces")) and QP.HasRequiredClass(quest(id, "requiredClasses"))
  end

  local start = {}      -- Quests, von denen aus Folgequests gezählt werden: { id, Gebiet }
  for id in pairs(QDB.QuestPointers) do
    if passt(id, true) and (quest(id, "requiredLevel") or 0) <= stufe then
      local ok, geht = pcall(QDB.IsDoable, id)
      if ok and geht then
        local ort, bote, dungeon = arbeitsort(id)
        local klasse = istKlasse(id)
        local grauQ = quest(id, "questLevel") <= grau
        local fuer = ns.dungeonVon(id)
        local von = (ort or klasse or fuer) and (geber(id, ort) or beute(id, ort) or fuer and geberDrin(id, fuer))
        -- Zu schwer oder erst durch Beute zu bekommen: steht unter "Verfügbar", zählt aber nicht für die Vorschläge
        local nurZeigen = von and (von.beute or quest(id, "questLevel") > stufe + HOCH)
        if von then
          local ok2, gruppe = pcall(QDB.IsGroupQuest, id)
          local q = { id = id, stufe = quest(id, "questLevel"), name = quest(id, "name") or "?", gruppe = ok2 and gruppe or false,
            geber = von.name, npc = von.npc, x = von.x, y = von.y, zone = von.zone, gebiet = von.gebiet, ort = ort or dungeon, klasse = klasse,
            beute = von.beute, ding = von.ding, drin = von.drin, wo = von.eng and richtung(von.x, von.y) or nil }
          if klasse then klassenquests[#klassenquests + 1] = q end
          if fuer and not grauQ and not wahr(QDB.IsRaidQuest, id) then table.insert(D(fuer).verfuegbar, q) end
          if grauQ or not ort then -- nur im Fach Klassenquests und bei den Dungeons
          elseif nurZeigen then
            table.insert(G(von.gebiet).mehr, q)
            if von.gebiet ~= ort and not bote then table.insert(G(ort).anderswo, q) end
          elseif von.gebiet == ort then
            table.insert(G(ort).jetzt, q)
          elseif bote then table.insert(G(von.gebiet).weg, q)
          else
            table.insert(G(von.gebiet).weg, q)
            table.insert(G(ort).anderswo, q)
            -- Wird woanders angenommen, führt aber hierher
            local g = G(ort)
            g.holen[von.gebiet] = (g.holen[von.gebiet] or 0) + 1
            g.holenN = g.holenN + 1
          end
          if ort and not grauQ and not nurZeigen then start[#start + 1] = { id, ort } end
        end
      end
    end
    atmen(uhr)
  end

  for id, q in pairs(log) do
    local ort = arbeitsort(id)
    if ort then
      local g = G(ort)
      local ql = q.stufe and q.stufe > 0 and q.stufe or quest(id, "questLevel") or stufe
      if q.fertig then g.abgeben = g.abgeben + 1
      elseif ql > grau then table.insert(g.log, { id = id, name = q.titel or quest(id, "name") or "?", stufe = ql }) end
      start[#start + 1] = { id, ort }
    end
    local fuer = ns.dungeonVon(id)
    if fuer and not q.fertig then
      local ql = q.stufe and q.stufe > 0 and q.stufe or quest(id, "questLevel") or stufe
      if ql > grau then table.insert(D(fuer).log, { id = id, stufe = ql }) end
    end
    atmen(uhr)
  end

  -- Folgequests im selben Gebiet, jede nur einmal
  local gezaehlt = {}
  for _, s in ipairs(start) do
    local schicht = { s[1] }
    for _ = 1, KETTE do
      local naechste = {}
      for _, id in ipairs(schicht) do
        for _, k in ipairs(kinder[id] or {}) do
          if not gezaehlt[k] and passt(k) and (quest(k, "requiredLevel") or 0) <= stufe + 1 then
            local ok, geht = pcall(QDB.IsDoable, k)
            if not (ok and geht) then
              gezaehlt[k] = true
              naechste[#naechste + 1] = k
              local ort = arbeitsort(k)
              local fuer = ns.dungeonVon(k)
              if fuer then D(fuer).folge = D(fuer).folge + 1 end
              if ort then
                local g = G(ort)
                g.folge = g.folge + 1
                g.folgeStufe = math.max(g.folgeStufe, quest(k, "questLevel") or 0)
              end
            end
          end
        end
      end
      schicht = naechste
    end
    atmen(uhr)
  end

  local kontinentHier = ns.kontinent(hier)
  local liste = {}
  local function nachStufe(a, b)
    if a.stufe ~= b.stufe then return a.stufe < b.stufe end
    return a.id < b.id
  end
  table.sort(klassenquests, nachStufe)
  for z, g in pairs(gebiete) do
    -- Alles, was man in diesem Gebiet annehmen kann, egal wo es dann hinführt
    g.verfuegbar = {}
    for _, l in ipairs({ g.jetzt, g.weg, g.mehr }) do
      for _, q in ipairs(l) do table.insert(g.verfuegbar, q) end
    end
    table.sort(g.verfuegbar, nachStufe)
    table.sort(g.anderswo, nachStufe)
    if not HAUPTSTADT[z] then
      g.name = ns.gebietName(z)
      table.sort(g.jetzt, nachStufe)
      table.sort(g.log, function(a, b) return a.stufe < b.stufe end)
      g.n = #g.jetzt + #g.log
      local w, lo, hi, solo = 0, nil, nil, {}
      for _, q in ipairs(g.jetzt) do
        w = w + gewicht(q, stufe)
        if not q.gruppe then solo[#solo + 1] = q end
      end
      for _, q in ipairs(g.log) do w = w + 0.8 end
      for _, l in ipairs({ g.jetzt, g.log }) do
        for _, q in ipairs(l) do lo, hi = math.min(lo or q.stufe, q.stufe), math.max(hi or q.stufe, q.stufe) end
      end
      g.von, g.bis = lo, hi and math.max(hi, g.folgeStufe) or nil
      w = w + 0.5 * math.min(g.folge, 10) + 0.4 * math.min(g.holenN, 5)
      local k = ns.kontinent(z)
      g.kontinent = k
      g.fern = k and kontinentHier and k ~= kontinentHier or false
      if g.fern then w = w * 0.8 end
      g.wert = w
      g.lager = lager(#solo > 0 and solo or g.jetzt)
      liste[#liste + 1] = g
    end
    atmen(uhr)
  end
  table.sort(liste, function(a, b)
    if a.wert ~= b.wert then return a.wert > b.wert end
    return a.id < b.id
  end)
  -- Dungeons in deinem Stufenbereich: mindestens eine Quest, die nicht zu schwer ist
  local dliste = {}
  for z, g in pairs(dungeons) do
    table.sort(g.verfuegbar, nachStufe)
    g.name, g.n = ns.gebietName(z), #g.verfuegbar + #g.log
    local passend = false
    for _, l in ipairs({ g.verfuegbar, g.log }) do
      for _, q in ipairs(l) do
        g.von, g.bis = math.min(g.von or q.stufe, q.stufe), math.max(g.bis or q.stufe, q.stufe)
        if q.stufe <= stufe + HOCH then passend = true end
      end
    end
    local tor, x, y = eingang(z)
    if tor then
      local k = ns.kontinent(oben(tor))
      g.tor = { gebiet = oben(tor), karte = ns.karteVon(tor), x = x, y = y, wo = richtung(x, y) }
      g.fern = k and kontinentHier and k ~= kontinentHier or false
    end
    if passend then dliste[#dliste + 1] = g end
  end
  table.sort(dliste, function(a, b)
    if a.n ~= b.n then return a.n > b.n end
    return a.id < b.id
  end)
  return { stufe = stufe, hier = hier, liste = liste, gebiete = gebiete, klasse = klassenquests, dungeons = dungeons, dungeonListe = dliste }
end

-- Startet die Rechnung; danach wird fertigFn(Ergebnis) gerufen. Läuft schon eine, beginnt sie neu.
local laeufer = CreateFrame("Frame")
laeufer:Hide()
local ko, melden
laeufer:SetScript("OnUpdate", function(self)
  if InCombatLockdown() then return end
  local ok, erg = coroutine.resume(ko)
  if not ok then
    self:Hide()
    geterrorhandler()("Wohin: " .. tostring(erg))
  elseif coroutine.status(ko) == "dead" then
    self:Hide()
    ns.stand = erg
    if melden then melden(erg) end
  end
end)

function ns.rechnen(fertigFn)
  if not ns.bereit() then return false end
  melden = fertigFn
  ko = coroutine.create(rechne)
  laeufer:Show()
  return true
end

-- Die besten Gebiete ohne das aktuelle und ohne ausgeblendete
function ns.vorschlaege(stand, anzahl, aus)
  local out = {}
  for _, g in ipairs(stand.liste) do
    if g.id ~= stand.hier and not (aus and aus[g.id]) and g.n >= 2 and g.lager then
      out[#out + 1] = g
      if #out >= anzahl then break end
    end
  end
  return out
end

------------------------------------------------------------------------
-- Abgeben: fertige Quests aus dem Questlog, je Gebiet, mit den Leuten, die sie annehmen
------------------------------------------------------------------------
local NAH = 3            -- Abgabestellen näher als das (Prozent der Karte) werden ein Kreis

local function abgebbar(id, q)
  if q.fertig then return true end
  -- Reine Botengänge haben kein Ziel zum Abhaken; Questie prüft, ob der Gegenstand noch da ist
  local ok, v = pcall(QDB.IsComplete, id)
  return ok and v == 1
end

-- Wo man eine Quest abgibt; bei mehreren Stellen zählt das eigene Gebiet, dann der eigene Kontinent
local function annehmer(id, hier, kontinentHier)
  local ich = UnitFactionGroup("player") == "Horde" and "H" or "A"
  local fin = quest(id, "finishedBy")
  local best, wert
  if type(fin) ~= "table" then return nil end
  for k, art in ipairs({ "NPC", "Object" }) do
    for _, nid in ipairs(type(fin[k]) == "table" and fin[k] or {}) do
      local freund = art == "NPC" and lies("NPC", nid, "friendlyToFaction") or nil
      local sp = (not freund or freund:find(ich, 1, true)) and lies(art, nid, "spawns")
      for z, liste in pairs(type(sp) == "table" and sp or {}) do
        local p = type(liste) == "table" and liste[1]
        if p and p[1] then
          local g, x, y, drin = oben(z), p[1], p[2], nil
          if istDungeon(z) or istDungeon(g) or x < 0 then
            -- im Dungeon: den Eingang zeigen
            drin = ns.gebietName(g)
            local ok, tor = pcall(ZDB.GetDungeonLocation, ZDB, z)
            tor = ok and type(tor) == "table" and tor[1]
            if tor then z, x, y = tor[1], tor[2], tor[3] g = oben(z) else x, y = nil, nil end
          end
          local kont = ns.kontinent(g)
          local w = (g == hier and 1000 or 0) + (kont and kont == kontinentHier and 500 or 0) + math.min(#liste, 100)
          if not wert or w > wert or (w == wert and g < best.gebiet) then
            wert = w
            best = { gebiet = g, karte = x and ns.karteVon(z) or nil, x = x, y = y, drin = drin,
              name = lies(art, nid, "name"), fern = kont and kontinentHier and kont ~= kontinentHier or false }
          end
        end
      end
    end
  end
  return best
end

-- Alle Quests, die auf id folgen und für diesen Charakter noch offen sind
local function folgen(id, log)
  local out, da = {}, {}
  local function dazu(k)
    if da[k] or k == id then return end
    da[k] = true
    if not QDB.QuestPointers[k] or (KORR and KORR.hiddenQuests or {})[k] or log[k] or fertig(k) then return end
    if not (QP.HasRequiredRace(quest(k, "requiredRaces")) and QP.HasRequiredClass(quest(k, "requiredClasses"))) then return end
    -- Entweder-oder-Quests: die andere ist schon gemacht
    local statt = quest(k, "exclusiveTo")
    for _, s in ipairs(type(statt) == "table" and statt or {}) do if s ~= id and fertig(s) then return end end
    out[#out + 1] = k
  end
  -- Questie kennt auch die passende Fassung, wenn es die nächste Quest je Klasse einzeln gibt
  local ok, direkt = pcall(QDB.GetNextQuestInChain, id)
  if not ok then direkt = quest(id, "nextQuestInChain") end
  if type(direkt) == "number" and direkt > 0 then dazu(direkt) end
  for _, k in ipairs(kinder[id] or {}) do dazu(k) end
  return out
end

-- Wie es nach einer Quest weitergeht: { art = "weiter" | "ende" | "einzel", kette = { ... } }
-- kette: alle Folgequests in der Reihenfolge, in der sie frei werden. nil, solange noch nicht gerechnet wurde.
function ns.serie(id)
  if not kinder then return nil end
  if serienCache[id] then return serienCache[id] end
  local log = questlog()
  local erste = folgen(id, log)
  local r = { kette = {} }
  if #erste == 0 then
    local s, g = quest(id, "preQuestSingle"), quest(id, "preQuestGroup")
    r.art = (vorgaenger[id] or (type(s) == "table" and next(s)) or (type(g) == "table" and next(g))) and "ende" or "einzel"
    serienCache[id] = r
    return r
  end
  r.art = "weiter"
  local da, schicht = { [id] = true }, erste
  for tiefe = 1, 20 do
    local weiter = {}
    for _, k in ipairs(schicht) do
      if not da[k] then
        da[k] = true
        local ort, _, dungeon = arbeitsort(k)
        local von = geber(k, ort)
        local ab, fehlt = quest(k, "requiredLevel") or 0, false
        local vor = quest(k, "preQuestGroup")
        for _, v in ipairs(type(vor) == "table" and vor or {}) do
          if v > 0 and not da[v] and not fertig(v) then fehlt = true end
        end
        r.kette[#r.kette + 1] = { id = k, name = quest(k, "name") or "?", stufe = quest(k, "questLevel") or 0, tiefe = tiefe,
          ort = ort or dungeon, von = von, ab = ab > UnitLevel("player") and ab or nil, fehlt = fehlt }
        for _, n in ipairs(folgen(k, log)) do weiter[#weiter + 1] = n end
      end
    end
    if #weiter == 0 then break end
    schicht = weiter
  end
  serienCache[id] = r
  return r
end

-- Alle Quests im Log: mit Arbeitsgebiet und, wenn abgebbar, der Stelle zum Abgeben
function ns.imLog()
  if not ns.bereit() then return {} end
  local hier = ns.hier()
  local kontinentHier = ns.kontinent(hier)
  local liste = {}
  for id, q in pairs(questlog()) do
    local ort, _, dungeon = arbeitsort(id)
    local l = { id = id, nr = q.nr, name = q.titel or quest(id, "name") or "?", stufe = q.stufe or 0, ort = ort, dungeon = dungeon,
      fertig = abgebbar(id, q), klasse = istKlasse(id) }
    local ok, gruppe = pcall(QDB.IsGroupQuest, id)
    l.gruppe = ok and gruppe or false
    if l.fertig then l.ab = annehmer(id, hier, kontinentHier) end
    liste[#liste + 1] = l
  end
  table.sort(liste, function(a, b)
    if a.stufe ~= b.stufe then return a.stufe < b.stufe end
    return a.id < b.id
  end)
  return liste
end

-- Alle Stellen eines Ziels aus Questies Questlog: stellen[Karte] = { { x, y, bild = gezeichnetes Symbol } }
local function stellenVon(ziel)
  local stellen = {}
  local function dazu(karte, x, y, bild)
    if not (karte and x and y) or x < 0 or y < 0 then return end
    stellen[karte] = stellen[karte] or {}
    table.insert(stellen[karte], { x = x, y = y, bild = bild })
  end
  for _, s in pairs(type(ziel.spawnList) == "table" and ziel.spawnList or {}) do
    for z, liste in pairs(type(s.Spawns) == "table" and s.Spawns or {}) do
      for _, p in pairs(type(liste) == "table" and liste or {}) do
        if p[1] == -1 then
          -- im Dungeon: der Eingang, einmal reicht
          local ok, tor = pcall(ZDB.GetDungeonLocation, ZDB, z)
          tor = ok and type(tor) == "table" and tor[1]
          if tor then dazu(ns.karteVon(tor[1]), tor[2], tor[3]) end
          break
        end
        dazu(ns.karteVon(z), p[1], p[2])
      end
    end
  end
  for _, s in pairs(type(ziel.AlreadySpawned) == "table" and ziel.AlreadySpawned or {}) do
    for _, f in pairs(type(s.mapRefs) == "table" and s.mapRefs or {}) do dazu(f.UiMapID, f.x, f.y, true) end
  end
  return stellen
end

local DICHT = 10         -- Umkreis (Prozent der Karte), in dem Stellen als ein Haufen gelten

-- Mitten im dichtesten Haufen: dort, wenn möglich, das Symbol, das Questie wirklich zeichnet
local function dichteste(stellen)
  local mitte, wert
  for i = 1, #stellen, math.max(1, math.floor(#stellen / 80)) do
    local a, n, weit = stellen[i], 0, 0
    for _, b in ipairs(stellen) do
      local d = (a.x - b.x) ^ 2 + (a.y - b.y) ^ 2
      if d <= DICHT ^ 2 then n, weit = n + 1, weit + d end
    end
    local w = n - weit / (n * DICHT ^ 2 + 1)
    if not wert or w > wert then mitte, wert = a, w end
  end
  local best, nah
  for _, b in ipairs(stellen) do
    local d = (mitte.x - b.x) ^ 2 + (mitte.y - b.y) ^ 2
    if b.bild and d <= DICHT ^ 2 and (not nah or d < nah) then best, nah = b, d end
  end
  return best or mitte
end

-- Wo die offenen Ziele einer laufenden Quest liegen: Karte und je Ziel eine Stelle { x, y, text }.
-- nil, wenn Questie dazu nichts weiß. Liegen die Ziele auf mehreren Karten, zählt die eigene, sonst die mit den meisten Zielen.
function ns.questZiele(id, wunsch)
  local q = AKTIV and AKTIV.Get and AKTIV.Get(id)
  q = type(q) == "table" and q.quest
  if not q and QP and type(QP.currentQuestlog) == "table" then q = QP.currentQuestlog[id] end   -- ältere Questie-Versionen
  if type(q) ~= "table" then return nil end
  local offen = {}
  for _, liste in ipairs({ q.Objectives or {}, q.SpecialObjectives or {} }) do
    for _, ziel in pairs(liste) do
      if type(ziel) == "table" and not ziel.Completed then
        local stellen = stellenVon(ziel)
        if next(stellen) then offen[#offen + 1] = { nr = ziel.Index or 99, text = ziel.Description, stellen = stellen } end
      end
    end
    if #offen > 0 then break end      -- Nebenziele nur, wenn die echten keinen Ort haben
  end
  if #offen == 0 then return nil end
  table.sort(offen, function(a, b) return a.nr < b.nr end)
  local zahl, karte = {}, nil
  for _, o in ipairs(offen) do for k in pairs(o.stellen) do zahl[k] = (zahl[k] or 0) + 1 end end
  local hier = C_Map.GetBestMapForUnit("player")
  for k, n in pairs(zahl) do
    local w = n + (k == wunsch and 0.5 or 0) + (k == hier and 100 or 0)
    if not karte or w > karte.w or (w == karte.w and k < karte.id) then karte = { id = k, w = w } end
  end
  local punkte = {}
  for _, o in ipairs(offen) do
    if o.stellen[karte.id] then
      local p = dichteste(o.stellen[karte.id])
      local schon
      for _, v in ipairs(punkte) do if (v.x - p.x) ^ 2 + (v.y - p.y) ^ 2 <= NAH ^ 2 then schon = v end end
      if not schon then punkte[#punkte + 1] = { x = p.x, y = p.y, text = o.text or q.name or "?" }
      elseif o.text and not schon.text:find(o.text, 1, true) then schon.text = schon.text .. "\n" .. o.text end
    end
  end
  return karte.id, punkte
end

-- Quests im Log und wie viele hineinpassen, gezählt wie im Questlog des Spiels
function ns.logZahl()
  local _, n = C_QuestLog.GetNumQuestLogEntries()
  local k = Constants and Constants.QuestLogConsts
  local platz = k and k.MAXIMUM_NUM_QUESTS_LOG_CAN_ACCEPT
  if not platz and C_QuestLog.GetMaxNumQuestsCanAccept then platz = C_QuestLog.GetMaxNumQuestsCanAccept() end
  return n or 0, platz
end

-- { n = Anzahl, imLog = Quests im Log, platz = so viele passen hinein, liste = Gebiete mit ihren Stellen, ohne = Quests ohne bekannten Ort }
function ns.abgeben()
  if not ns.bereit() then return nil end
  local hier = ns.hier()
  local kontinentHier = ns.kontinent(hier)
  local erg, nach = { n = 0, liste = {}, ohne = {} }, {}
  local ids = {}
  erg.imLog, erg.platz = ns.logZahl()
  for id, q in pairs(questlog()) do
    if abgebbar(id, q) then ids[#ids + 1] = q end
  end
  table.sort(ids, function(a, b) return a.id < b.id end)
  for _, q in ipairs(ids) do
    erg.n = erg.n + 1
    local titel = q.titel or quest(q.id, "name") or "?"
    local wer = annehmer(q.id, hier, kontinentHier)
    if not wer then
      erg.ohne[#erg.ohne + 1] = titel
    else
      local schluessel = "ab" .. wer.gebiet .. "/" .. (wer.karte or 0)
      local g = nach[schluessel]
      if not g then
        g = { key = schluessel, id = wer.gebiet, name = ns.gebietName(wer.gebiet), karte = wer.karte,
          hier = wer.gebiet == hier, fern = wer.fern, n = 0, orte = {} }
        nach[schluessel] = g
        erg.liste[#erg.liste + 1] = g
      end
      g.n = g.n + 1
      local name = (wer.name or "?") .. (wer.drin and " (" .. wer.drin .. ")" or "")
      local o
      for _, v in ipairs(g.orte) do
        if v.name == name or (v.x and wer.x and (v.x - wer.x) ^ 2 + (v.y - wer.y) ^ 2 <= NAH ^ 2) then o = v break end
      end
      if not o then
        o = { x = wer.x, y = wer.y, name = name, leute = {}, quests = {} }
        g.orte[#g.orte + 1] = o
      end
      if not o.leute[name] then o.leute[name] = true o.leute[#o.leute + 1] = name end
      o.quests[#o.quests + 1] = { name = titel, stufe = q.stufe or 0, bei = name, id = q.id }
    end
  end
  for _, g in ipairs(erg.liste) do
    table.sort(g.orte, function(a, b)
      if #a.quests ~= #b.quests then return #a.quests > #b.quests end
      return a.name < b.name
    end)
  end
  table.sort(erg.liste, function(a, b)
    -- oben, wo man auf einmal am meisten loswird
    if a.n ~= b.n then return a.n > b.n end
    if a.hier ~= b.hier then return a.hier end
    if a.fern ~= b.fern then return b.fern end
    return a.key < b.key
  end)
  return erg
end

------------------------------------------------------------------------
-- Automatisch annehmen und abgeben: was darf ohne Rückfrage?
------------------------------------------------------------------------
-- Questies Ausnahmen: Leute und Quests, bei denen nichts von selbst gehen soll
local function ausnahme(art, id)
  local p = AUTO and AUTO.private
  if not p then return false end
  if art == "npc" then return p.disallowedNPCs and p.disallowedNPCs[id] or false end
  local t = p.disallowedQuests and p.disallowedQuests[art]
  return t and t[id] or false
end
function ns.npcAusnahme(id) return ausnahme("npc", id) end

-- Wiederholbare Quests (Stoffspenden und Ähnliches) bleiben immer Handarbeit
function ns.wiederholbar(id)
  return wahr(QDB.IsRepeatable, id) or wahr(C_QuestLog.IsRepeatableQuest, id)
end

function ns.istFertig(id)
  local ok, v = pcall(QDB.IsComplete, id)
  return ok and v == 1
end

-- Gründe, vor dem Annehmen zu fragen; leere Liste = passt, nil = nicht zuständig
function ns.bedenken(id)
  if not ns.bereit() or not id or id == 0 or ns.wiederholbar(id) then return nil end
  local t = {}
  local bekannt = quest(id, "name")
  local ort, dungeon, abgelegt
  if bekannt then
    ort, _, dungeon = arbeitsort(id)
    abgelegt = quest(id, "zoneOrSort")
  end
  local raid = wahr(QDB.IsRaidQuest, id) or dungeon and RAID[dungeon]
  local hier = ns.hier()
  -- Für einen aktivierten Dungeon wird nicht mehr nach Ort und Stufe gefragt
  local frei = not raid and ns.dungeon(dungeon) and ns.dungeonAn(dungeon)
  if frei then -- passt
  elseif raid then t[1] = dungeon and L.fRaid:format(ns.gebietName(dungeon)) or L.fRaidOhne
  elseif dungeon or wahr(QDB.IsDungeonQuest, id) or wahr(QDB.IsHeroicQuest, id) then
    t[1] = dungeon and L.fDungeon:format(ns.gebietName(dungeon)) or L.fDungeonOhne
  elseif wahr(QDB.IsPvPQuest, id) or abgelegt and SCHLACHTFELD[abgelegt] then t[1] = L.fSchlacht
  elseif not ort or ort ~= hier and ns.gebietName(ort) == "?" then t[1] = L.fOrt
  elseif ort ~= hier then t[1] = L.fGebiet:format(ns.gebietName(ort)) end
  local ich = UnitLevel("player")
  local stufe = bekannt and quest(id, "questLevel") or nil
  if not stufe and C_QuestLog.GetQuestDifficultyLevel then stufe = C_QuestLog.GetQuestDifficultyLevel(id) end
  if stufe and stufe > 0 and not frei then
    if stufe >= ich + HOCH then t[#t + 1] = L.fHoch:format(stufe, stufe - ich)
    elseif stufe <= grauBis(ich) and not (bekannt and istKlasse(id)) then t[#t + 1] = L.fGrau:format(stufe) end
  end
  local tags = QDB.questTagIds
  local ok, tag = pcall(QDB.GetQuestTagInfo, id)
  if ausnahme("accept", id) or ok and tag and tags and tag == tags.ESCORT then t[#t + 1] = L.fFolgen end
  return t
end

-- Darf man sie von selbst abgeben? Rückgabe: ja/nein, und die Quest, die man dadurch verlieren würde
local verdraengt
function ns.darfAbgeben(id)
  if not ns.bereit() or not id or id == 0 or ns.wiederholbar(id) or ausnahme("turnIn", id) then return false end
  if not verdraengt then
    verdraengt = {}
    for k in pairs(QDB.QuestPointers) do
      local bis = quest(k, "availableUntilCompleted")
      if type(bis) == "number" and bis > 0 and bis ~= k then
        verdraengt[bis] = verdraengt[bis] or {}
        table.insert(verdraengt[bis], k)
      end
    end
  end
  for _, k in ipairs(verdraengt[id] or {}) do
    if not fertig(k) and not questlog()[k] and not ns.wiederholbar(k) and (quest(k, "requiredLevel") or 0) <= UnitLevel("player")
      and wahr(QDB.IsDoable, k) then return false, quest(k, "name") or "?" end
  end
  return true
end

-- Der Auftrag einer Quest in einem Satz, für den Tooltip
function ns.auftrag(id)
  local t = quest(id, "objectivesText")
  return type(t) == "table" and t[1] and table.concat(t, "\n") or nil
end

------------------------------------------------------------------------
-- Karte: markiert Lager und Abgabestellen auf der Weltkarte
------------------------------------------------------------------------
-- Die Karte wird nur über C_Map.OpenWorldMap geöffnet und nie im Kampf; jeder andere Weg
-- aus einem Addon heraus kann sie bis zum nächsten /reload beschädigen.
local RAND = 0.8         -- so viel der Kartenansicht soll das Gebiet auf der OpenMap-Karte füllen
local marken, pins = {}, nil
local zeigt              -- Schlüssel der Zeile, die gerade markiert ist
local waechter           -- nimmt die Markierung weg, sobald die Karte zu ist

-- Questies Kartenmodul setzt die Markierung und hält sie beim Zoomen und Kartenwechsel an ihrem Platz
local function modul()
  if pins then return pins end
  local ok, m = pcall(QuestieLoader.ImportModule, QuestieLoader, "HBDPins")
  if ok and m and m.AddWorldMapIconMap and m.RemoveWorldMapIcon then pins = m end
  return pins
end

local function neueMarke(eltern)
  local f = CreateFrame("Frame", nil, eltern or UIParent)
  f:SetSize(16, 16)
  f:EnableMouse(false)
  f:Hide()
  local function scheibe(groesse, r, g, b, a, lage)
    local t = f:CreateTexture(nil, "ARTWORK", nil, lage)
    t:SetTexture("Interface\\Buttons\\WHITE8X8")
    t:SetVertexColor(r, g, b, a)
    t:SetSize(groesse, groesse)
    t:SetPoint("CENTER")
    local m = f:CreateMaskTexture()
    m:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    m:SetAllPoints(t)
    t:AddMaskTexture(m)
    return t
  end
  f.kreis = scheibe(70, 1, 0.82, 0, 0.30, 0)
  scheibe(18, 0, 0, 0, 0.9, 1)
  -- Questie schaut beim Zeichnen und in seinen Tooltips alle Kartensymbole durch und erwartet diese
  -- Felder; "hidden" heißt dort nur: im Tooltip überspringen.
  f.texture = scheibe(13, 1, 0.82, 0, 1, 2)
  f.texture.r, f.texture.g, f.texture.b, f.texture.a = 1, 0.82, 0, 1
  f.data = { Id = 0, Type = "wohin", GetIconScale = function() return 1 end }
  f.hidden = true
  f.GlowUpdate = function() end
  f.text = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  f.text:SetPoint("TOP", f, "CENTER", 0, -38)
  f.text:SetShadowOffset(1, -1)
  f.unter = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  f.unter:SetPoint("TOP", f.text, "BOTTOM", 0, -2)
  f.unter:SetShadowOffset(1, -1)
  return f
end

-- über das Kartenbild, auch über das von OpenMap
local function ebene()
  local oben = 0
  if OpenMapAPI and OpenMapAPI.ArtTopLevel then
    local ok, v = pcall(OpenMapAPI.ArtTopLevel)
    oben = ok and tonumber(v) or 0
  end
  for _, f in ipairs(marken) do
    f:SetFixedFrameLevel(false)
    f:SetFrameLevel(math.min(9000, math.max(2100, oben + 60)))
    f:SetFixedFrameLevel(true)
  end
end

------------------------------------------------------------------------
-- Waybound Map legt eine eigene Karte über die des Spiels und lässt unsere Marken dort weg (Feld "hidden").
-- Darum bekommt sie eigene: sie hängen in ihrem Kartenfenster und folgen in jedem Bild Ausschnitt und Zoom.
------------------------------------------------------------------------
local wbMarken, wbZahl, wbEbene = {}, 0, nil

-- Die Waybound-Karte, wenn sie da ist und gerade gezeigt wird
local function waybound()
  local X = WBMT_X
  if type(X) ~= "table" or not (X.vp and X.frame and type(X.V) == "table") then return end
  if not ((X.L and X.L.ToPx) or X.MapToPx) or not X.frame:IsShown() then return end
  return X
end

-- Dunkler Rand mit goldener Linie: auf Wüste allein wäre der Kreis kaum zu sehen
local function ring(f, radius)
  if not f.CreateLine or f.radius == radius then return end
  f.radius = radius
  f.linien = f.linien or {}
  local n, k = 40, 0
  for lage, art in ipairs({ { 5, 0, 0, 0, 0.6 }, { 2.5, 1, 0.82, 0, 1 } }) do
    for i = 1, n do
      k = k + 1
      local l = f.linien[k]
      if not l then
        l = f:CreateLine(nil, "ARTWORK", nil, lage)
        l:SetColorTexture(art[2], art[3], art[4], art[5])
        l:SetThickness(art[1])
        f.linien[k] = l
      end
      local a, b = (i - 1) / n * 2 * math.pi, i / n * 2 * math.pi
      l:SetStartPoint("CENTER", f, math.cos(a) * radius, math.sin(a) * radius)
      l:SetEndPoint("CENTER", f, math.cos(b) * radius, math.sin(b) * radius)
    end
  end
end

local function wbSetzen()
  local X = waybound()
  local V = X and X.V
  if not (V and V.s and V.cx and V.cy) then return end
  local w, h = X.vp:GetWidth(), X.vp:GetHeight()
  local stadt = X.STADT and X.STADT.state == "stadt" and X.STADT.Project
  for i = 1, wbZahl do
    local f = wbMarken[i]
    if not f.px then
      f.px, f.py = (X.L and X.L.ToPx or X.MapToPx)(f.karte, f.kx, f.ky)
    end
    local x, y
    if f.px and stadt then
      x, y = stadt(f.px, f.py)      -- Stadtansicht: eigenes Bild, außerhalb der Stadt nichts
    elseif f.px then
      x, y = (f.px - V.cx) * V.s + w / 2, (f.py - V.cy) * V.s + h / 2
    end
    if x and y then
      if f.sx ~= x or f.sy ~= y then
        f.sx, f.sy = x, y
        f:ClearAllPoints()
        f:SetPoint("CENTER", X.vp, "TOPLEFT", x, -y)
      end
      f:Show()
    else
      f:Hide()
    end
  end
end

local function wbWeg()
  wbZahl = 0
  for _, f in ipairs(wbMarken) do f:Hide() end
  if wbEbene then wbEbene:Hide() end
end

local function wbZeigen(X, ziel)
  if not wbEbene then
    wbEbene = CreateFrame("Frame", nil, X.vp)
    wbEbene:SetAllPoints(X.vp)
    wbEbene:EnableMouse(false)
    wbEbene:Hide()
    -- Ändert Waybound sein Innenleben, bleibt nur der Kreis weg
    wbEbene:SetScript("OnUpdate", function() if not pcall(wbSetzen) then wbWeg() end end)
  end
  -- über den Symbolen und der Stadtansicht, unter Menüs und Leisten der Karte
  wbEbene:SetFrameLevel(X.vp:GetFrameLevel() + 82)
  for _, p in ipairs(ziel.punkte) do
    if p.x and p.y then
      wbZahl = wbZahl + 1
      local f = wbMarken[wbZahl] or neueMarke(wbEbene)
      wbMarken[wbZahl] = f
      f.karte, f.kx, f.ky, f.px, f.py, f.sx, f.sy = ziel.karte, p.x / 100, p.y / 100, nil, nil, nil, nil
      f.kreis:SetSize(ziel.klein and 40 or 70, ziel.klein and 40 or 70)
      ring(f, ziel.klein and 20 or 35)
      f.text:SetPoint("TOP", f, "CENTER", 0, ziel.klein and -24 or -40)
      f.text:SetText(p.text)
      f.unter:SetText(p.unter or "")
    end
  end
  wbSetzen()
  wbEbene:Show()
end

-- Waybound folgt nur, wenn sich die Karte des Spiels ändert; steht sie schon auf dem Gebiet, hier nachhelfen
local function wbGleiten(X, karte)
  local offen = X.V.needOpen or (X.WIN and X.WIN.wantMap)
  if X.GoMap and not offen and not X.V.anim then X.GoMap(karte) end
end

function ns.karteOffen() return WorldMapFrame and WorldMapFrame:IsShown() or false end

-- Welche Zeile gerade auf der offenen Karte markiert ist
function ns.markiert() return zeigt end

function ns.markeWeg()
  for _, f in ipairs(marken) do
    if pins then pcall(pins.RemoveWorldMapIcon, pins, "Wohin", f) end
  end
  wbWeg()
  zeigt = nil
  if waechter then waechter:Cancel() waechter = nil end
end

-- OpenMap zeigt eine große zusammengesetzte Karte: dort zum Gebiet gleiten
local function gleiten(karte, x, y)
  local api = OpenMapAPI
  if not (api and api.IsStitched and api.WorldFromMap and api.ShowWorld and api.IsStitched()) then return end
  local u, v = api.WorldFromMap(karte, x, y)
  local u1, v1 = api.WorldFromMap(karte, 0, 0)
  local u2, v2 = api.WorldFromMap(karte, 1, 1)
  if not (u and u1 and u2) then return end
  local gross = math.max(math.abs(u2 - u1), math.abs(v2 - v1))
  if gross > 0 then api.ShowWorld(u, v, math.max(1, RAND / gross)) end
end

-- Öffnet eine Karte und markiert Stellen darauf. ziel = { key, karte, klein, punkte = { { x, y, text, unter } } }
-- Rückgabe: true, oder false und der Grund.
function ns.zeigeKarte(ziel, danach)
  if InCombatLockdown() then return false, L.kampf end
  local karte = ziel.karte
  if not (karte and C_Map.OpenWorldMap) then return false, L.keineKarte end
  ns.markeWeg()
  pcall(C_Map.OpenWorldMap, karte)
  if not ns.karteOffen() then return false, L.karteZu end
  zeigt = ziel.key
  waechter = C_Timer.NewTicker(1, function() if not ns.karteOffen() then ns.markeWeg() end end)
  local m = modul()
  local sx, sy, n = 0, 0, 0
  for _, p in ipairs(ziel.punkte) do
    if p.x and m then
      n = n + 1
      sx, sy = sx + p.x / 100, sy + p.y / 100
      local f = marken[n] or neueMarke()
      marken[n] = f
      f.kreis:SetSize(ziel.klein and 40 or 70, ziel.klein and 40 or 70)
      f.text:SetPoint("TOP", f, "CENTER", 0, ziel.klein and -20 or -38)
      f.text:SetText(p.text)
      f.unter:SetText(p.unter or "")
      pcall(m.AddWorldMapIconMap, m, "Wohin", f, karte, p.x / 100, p.y / 100, 0)
    end
  end
  ebene()
  local X = waybound()
  if X and not pcall(wbZeigen, X, ziel) then wbWeg() end
  -- OpenMap entscheidet erst beim Öffnen, welche Karte es zeigt
  C_Timer.After(0.05, function()
    if not ns.karteOffen() or InCombatLockdown() or zeigt ~= ziel.key then return end
    X = waybound()
    if X then
      if wbZahl == 0 and not pcall(wbZeigen, X, ziel) then wbWeg() end
      pcall(wbGleiten, X, karte)
    end
    pcall(gleiten, karte, n > 0 and sx / n or 0.5, n > 0 and sy / n or 0.5)
    ebene()
  end)
  if danach then C_Timer.After(0.05, danach) end
  return true
end
