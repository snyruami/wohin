-- Wohin, Teil 2: das Questfenster. Drei Fächer: Quests (eigenes oder gewähltes Gebiet,
-- Klassenquests, ganzes Log), Wohin (die nächsten Gebiete) und Abgeben. Dazu eine kurze
-- Meldung, wenn ein Gebiet fast leer ist.
local _, ns = ...
local L, quests = ns.L, ns.quests

local PREFIX = "|cffffd100" .. L.name .. "|r: "
local REST = 3           -- ab so wenigen Quests gilt ein Gebiet als fast leer
local VORSCHLAEGE = 8
local ANDERE = 25        -- so viele Gebiete stehen höchstens in der Auswahl
local LEISTE = 24        -- Höhe der Kopfleiste
local KOPF = 32          -- hier beginnt die Liste
local MIN_B, MAX_B, MIN_H, MAX_H = 240, 600, 120, 1000
local GOLD, WEISS, GRAU = { 1, 0.82, 0 }, { 0.92, 0.92, 0.92 }, { 0.62, 0.62, 0.62 }
local BILD = {
  offen = "Interface\\GossipFrame\\IncompleteQuestIcon",
  fertig = "Interface\\GossipFrame\\ActiveQuestIcon",
  neu = "Interface\\GossipFrame\\AvailableQuestIcon",
}
local PFEIL = "Interface\\ChatFrame\\ChatFrameExpandArrow"

local db
local win, titel, logZahl, scroll, inhalt, balken, griff, klappe
local faecher, zeilen = {}, {}
local waehlt = false     -- die Gebietsauswahl ist offen
local offen = {}         -- aufgeklappte Serien: offen[Schlüssel der Zeile] = true
local zeigen, zeigeZone, gegenstaende

------------------------------------------------------------------------
-- Bausteine
------------------------------------------------------------------------
local function stufen(g)
  if not g.von then return "" end
  if g.von == g.bis then return L.stufe:format(g.von) end
  return L.stufen:format(g.von, g.bis)
end

local function ort(g)
  local l = g.lager
  if not l then return "" end
  return l.bei and L.ortBei:format(l.wo, l.bei) or l.wo
end

local function farbeFuer(stufe)
  return stufe and stufe > 0 and ns.farbe(stufe) or GOLD
end

local function kasten(f, deckung)
  f:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 })
  f:SetBackdropColor(0.06, 0.06, 0.08, deckung)
  f:SetBackdropBorderColor(0.6, 0.48, 0.2, 0.8)
end

local function mitStufe(stufe, name, gruppe)
  return (stufe and stufe > 0 and "[" .. stufe .. (gruppe and "+" or "") .. "] " or "") .. name
end

------------------------------------------------------------------------
-- Karte
------------------------------------------------------------------------
local kartenWaechter

local function anPlatz()
  local p = db.feld
  win:ClearAllPoints()
  if p then
    win:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", p[1], p[2])
  else
    -- Neben Forever Quester, falls das auch läuft
    local daneben = C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("ZoneFocus")
    win:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", daneben and -420 or -70, -260)
  end
end

-- Solange die Karte offen ist, liegt das Fenster darüber. Verdeckt es deren Mitte, rückt es an den
-- freieren Bildschirmrand; mit der Karte geht es zurück an seinen Platz.
local function nebenKarte()
  if not ns.karteOffen() then return end
  local hoch = WorldMapFrame:GetFrameStrata() or ""
  win:SetFrameStrata(hoch:find("^FULLSCREEN") and "FULLSCREEN_DIALOG" or "DIALOG")
  if not kartenWaechter then
    kartenWaechter = C_Timer.NewTicker(0.5, function()
      if ns.karteOffen() then return end
      kartenWaechter:Cancel()
      kartenWaechter = nil
      win:SetFrameStrata("LOW")
      win.grund:Hide()
      if win.verrueckt then win.verrueckt = nil anPlatz() end
    end)
  end
  local s, w = WorldMapFrame:GetEffectiveScale(), win:GetEffectiveScale()
  local ml, mr, mo, mu = WorldMapFrame:GetLeft(), WorldMapFrame:GetRight(), WorldMapFrame:GetTop(), WorldMapFrame:GetBottom()
  local l, r, o, u = win:GetLeft(), win:GetRight(), win:GetTop(), win:GetBottom()
  if not (ml and mr and mo and mu and l and r and o and u) then return end
  -- Auf der Karte wäre die Schrift ohne Hintergrund nicht zu lesen
  win.grund:SetShown(l * w < mr * s and r * w > ml * s and u * w < mo * s and o * w > mu * s)
  local x, y, luft = (ml + mr) / 2 * s, (mo + mu) / 2 * s, 90 * w
  if x < l * w - luft or x > r * w + luft or y < u * w - luft or y > o * w + luft then return end
  local rechts = UIParent:GetWidth() * UIParent:GetEffectiveScale() - mr * s > ml * s
  win.verrueckt = true
  win:ClearAllPoints()
  if rechts then win:SetPoint("RIGHT", UIParent, "RIGHT", -20, 0) else win:SetPoint("LEFT", UIParent, "LEFT", 20, 0) end
end

local function aufKarte(ziel)
  GameTooltip:Hide()
  if ns.karteOffen() and ns.markiert() == ziel.key then ns.markeWeg() return end
  local ok, warum = ns.zeigeKarte(ziel, nebenKarte)
  if not ok then print(PREFIX .. warum) end
end

local function lagerZiel(g)
  local l = g.lager
  return { key = "lager" .. g.id, karte = l and l.karte or ns.karteVon(g.id),
    punkte = l and { { x = l.karte and l.x, y = l.y, text = l.bei or ns.gebietName(g.id), unter = L.naehe:format(quests(l.n)) } } or {} }
end

local function abZiel(g)
  local punkte = {}
  for i, o in ipairs(g.orte) do
    local mehr = #o.leute - 1
    punkte[i] = { x = o.x, y = o.y, text = o.leute[1] .. (mehr > 0 and " +" .. mehr or ""),
      unter = #o.quests == 1 and o.quests[1].name or quests(#o.quests) }
  end
  return { key = g.key, karte = g.karte, punkte = punkte, klein = true }
end

-- Eine einzelne Stelle; ohne Punkt wird nur das Gebiet gezeigt
local function punktZiel(key, karte, x, y, text, unter)
  return { key = key, karte = karte, klein = true, punkte = x and { { x = x, y = y, text = text or "?", unter = unter } } or {} }
end

------------------------------------------------------------------------
-- Zeilen: jede Ansicht liefert eine Liste, gezeichnet wird an einer Stelle.
-- { text, farbe, unter, zahl, bild, einzug, serie = Schlüssel zum Aufklappen, auf = offen?,
--   klick, rechts, tip = Funktion, teil = Überschrift mit Strich, luft = Abstand davor, log = Nummer im Questlog,
--   quest = Nummer der Quest für den Link im Chat }
------------------------------------------------------------------------
-- Shift-Klick bei offener Chat-Eingabe: Link zur Quest einfügen, wie überall im Spiel. Rückgabe: eingefügt?
local function verlinken(id)
  if not (id and IsModifiedClick("CHATLINK")) then return false end
  local aktiv = ChatFrameUtil and ChatFrameUtil.GetActiveWindow or ChatEdit_GetActiveWindow
  local rein = ChatFrameUtil and ChatFrameUtil.InsertLink or ChatEdit_InsertLink
  if not (aktiv and rein and aktiv()) then return false end
  local link = ns.link(id)
  if link then rein(link) end
  return link ~= nil
end

local function neueZeile()
  local r = CreateFrame("Button", nil, inhalt)
  r:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  r.strich = r:CreateTexture(nil, "ARTWORK")
  r.strich:SetHeight(1)
  r.strich:SetColorTexture(1, 0.82, 0, 0.5)
  r.hl = r:CreateTexture(nil, "HIGHLIGHT")
  r.hl:SetAllPoints()
  r.hl:SetColorTexture(1, 0.82, 0, 0.10)
  r.bild = r:CreateTexture(nil, "ARTWORK")
  r.bild:SetSize(14, 14)
  r.text = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  r.text:SetJustifyH("LEFT")
  r.zahl = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.zahl:SetPoint("TOPRIGHT", -6, -4)
  r.unter = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  r.unter:SetJustifyH("LEFT")
  r.unter:SetSpacing(1)
  r.pfeil = CreateFrame("Button", nil, r)
  r.pfeil:SetSize(18, 18)
  r.pfeil.bild = r.pfeil:CreateTexture(nil, "ARTWORK")
  r.pfeil.bild:SetSize(12, 12)
  r.pfeil.bild:SetPoint("CENTER")
  r.pfeil.bild:SetTexture(PFEIL)
  r.pfeil:SetScript("OnClick", function()
    local s = r.d and r.d.serie
    if not s then return end
    offen[s] = not offen[s] or nil
    zeigen()
  end)
  r.pfeil:SetScript("OnEnter", function(self)
    self.bild:SetVertexColor(1, 1, 1)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L.klickSerie, 1, 1, 1)
    GameTooltip:Show()
  end)
  r.pfeil:SetScript("OnLeave", function(self) self.bild:SetVertexColor(1, 0.82, 0) GameTooltip:Hide() end)
  r:SetScript("OnClick", function(_, taste)
    local d = r.d
    if d and taste ~= "RightButton" and verlinken(d.quest) then return end
    local f = d and (taste == "RightButton" and d.rechts or taste ~= "RightButton" and d.klick)
    if f then f() end
  end)
  r:SetScript("OnEnter", function(self)
    if not (self.d and self.d.tip) then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    self.d.tip()
    GameTooltip:Show()
  end)
  r:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return r
end

local function zeichne(liste)
  local breit = win:GetWidth() - 18
  inhalt:SetWidth(breit)
  local y = 0
  for i, d in ipairs(liste) do
    local r = zeilen[i] or neueZeile()
    zeilen[i] = r
    r.d = d
    r:Show()
    local x = 4 + (d.einzug or 0) * 16
    r.pfeil:SetShown(d.serie ~= nil)
    if d.pfeilplatz or d.serie then
      r.pfeil:ClearAllPoints()
      r.pfeil:SetPoint("TOPLEFT", x - 4, -1)
      r.pfeil.bild:SetRotation(d.serie and offen[d.serie] and -math.pi / 2 or 0)
      r.pfeil.bild:SetVertexColor(1, 0.82, 0)
      x = x + 14
    end
    r.bild:SetShown(d.bild ~= nil)
    if d.bild then
      r.bild:SetTexture(d.bild)
      r.bild:ClearAllPoints()
      r.bild:SetPoint("TOPLEFT", x, -3)
      x = x + 18
    end
    r.zahl:SetText(d.zahl or "")
    r.text:SetFontObject(d.teil and "GameFontNormalSmall" or "GameFontNormal")
    local f = d.farbe or WEISS
    r.text:ClearAllPoints()
    r.text:SetPoint("TOPLEFT", x, -4)
    r.text:SetWidth(d.teil and 0 or math.max(40, breit - x - 8 - (d.zahl and r.zahl:GetStringWidth() + 8 or 0)))
    r.text:SetText(d.text)
    r.text:SetTextColor(f[1], f[2], f[3])
    local hoch = r.text:GetStringHeight() + 6
    r.unter:SetText(d.unter or "")
    if d.unter then
      r.unter:ClearAllPoints()
      r.unter:SetPoint("TOPLEFT", x + (d.bild and 6 or 0), -hoch)
      r.unter:SetWidth(breit - x - (d.bild and 14 or 8))
      local c = d.unterFarbe or GRAU
      r.unter:SetTextColor(c[1], c[2], c[3])
      hoch = hoch + r.unter:GetStringHeight() + 4
    end
    r.strich:SetShown(d.teil or false)
    if d.teil then
      r.strich:ClearAllPoints()
      r.strich:SetPoint("LEFT", r.text, "RIGHT", 6, 0)
      r.strich:SetPoint("RIGHT", r, "RIGHT", d.zahl and -(r.zahl:GetStringWidth() + 12) or -6, 0)
    end
    r.hl:SetAlpha((d.klick or d.rechts) and 1 or 0)
    if (d.teil or d.luft) and i > 1 then y = y + 7 end
    r:ClearAllPoints()
    r:SetPoint("TOPLEFT", 0, -y)
    r:SetSize(breit, hoch)
    r.oben = y
    y = y + hoch + 2
  end
  for i = #liste + 1, #zeilen do zeilen[i].d = nil zeilen[i]:Hide() end
  inhalt:SetHeight(math.max(1, y))
  inhalt.hoch = y
  if not win.zieht then win:SetHeight(db.klapp and LEISTE or math.max(KOPF + 30, math.min(db.hoch or 460, y + KOPF + 12))) end
  ns.rolle(0)
end

-- Um so viele Punkte rollen; hält die Liste in ihren Grenzen und den Balken aktuell
function ns.rolle(um)
  local sicht = win:GetHeight() - KOPF - 12
  local mehr = math.max(0, (inhalt.hoch or 0) - sicht)
  local jetzt = math.max(0, math.min(mehr, (scroll.stand or 0) + um))
  scroll.stand = jetzt
  scroll:SetVerticalScroll(jetzt)
  balken:SetShown(mehr > 1)
  if mehr > 1 then
    local lang = math.max(20, sicht * sicht / inhalt.hoch)
    balken:SetHeight(lang)
    balken:ClearAllPoints()
    balken:SetPoint("TOPRIGHT", win, "TOPRIGHT", -3, -KOPF - 2 - (sicht - lang) * jetzt / mehr)
  end
  gegenstaende()
end

------------------------------------------------------------------------
-- Quests und ihre Serien
------------------------------------------------------------------------
-- Die Schritte einer Serie, eingerückt unter ihrer Quest
local function schritte(liste, key, serie, einzug)
  local function nur(text) liste[#liste + 1] = { text = text, farbe = GRAU, einzug = einzug } end
  for i, k in ipairs(serie.kette) do
    if i > 20 then nur(L.nochMehr:format(#serie.kette - 20)) break end
    local t = {}
    local platz = k.ort and ns.gebietName(k.ort)
    if platz then t[1] = platz end
    if k.von and k.von.name then
      local anders = k.von.gebiet ~= k.ort and ns.gebietName(k.von.gebiet)
      t[#t + 1] = anders and L.beiOrt:format(k.von.name, anders) or L.bei:format(k.von.name)
    end
    if k.ab then t[#t + 1] = L.abStufe:format(k.ab) end
    if k.fehlt then t[#t + 1] = L.fehlt end
    local von = k.von
    local ziel = von and punktZiel(key .. "/" .. k.id, ns.karteVon(von.zone), von.x, von.y, von.name, k.name)
      or k.ort and punktZiel(key .. "/" .. k.id, ns.karteVon(k.ort))
    liste[#liste + 1] = { text = mitStufe(k.stufe, k.name), farbe = farbeFuer(k.stufe), einzug = einzug, quest = k.id,
      unter = #t > 0 and table.concat(t, " · ") or nil, klick = ziel and ziel.karte and function() aufKarte(ziel) end or nil }
  end
end

-- Hängt eine Quest an die Liste, samt Dreieck und, wenn aufgeklappt, ihrer Serie
local function questZeile(liste, wo, id, d)
  local key = wo .. id
  local serie = ns.serie(id)
  d.pfeilplatz = true
  d.quest = id
  d.serie = serie and #serie.kette > 0 and key or nil
  local tip = d.tip
  d.tip = function()
    GameTooltip:SetText(d.text, 1, 0.82, 0)
    if tip then tip() end
    if serie then
      local s = serie.art == "einzel" and L.einzel or serie.art == "ende" and L.ende or L.geht:format(quests(#serie.kette))
      GameTooltip:AddLine(s, serie.art == "weiter" and 0.45 or 0.6, serie.art == "weiter" and 0.85 or 0.6, serie.art == "weiter" and 0.45 or 0.6)
    end
    if d.klick then GameTooltip:AddLine(L.klickKarte, 0.5, 0.7, 1) end
  end
  liste[#liste + 1] = d
  if d.serie and offen[key] then schritte(liste, key, serie, (d.einzug or 0) + 3) end
end

-- Überschrift mit Strich; mit Schlüssel lässt sich der Teil darunter zuklappen. Rückgabe: offen?
local function abschnitt(liste, text, n, key)
  local zu = key and db.zuTeil[key]
  liste[#liste + 1] = { text = (key and (zu and "+ " or "- ") or "") .. text:format(n), farbe = GRAU, teil = true,
    klick = key and function() db.zuTeil[key] = not zu or nil zeigen() end or nil }
  return not zu
end

-- Eine Quest aus dem Log
local function logZeile(liste, q, zone)
  local d = { text = mitStufe(q.stufe, q.name, q.gruppe), farbe = farbeFuer(q.stufe), bild = q.fertig and BILD.fertig or BILD.offen, log = q.nr }
  if q.fertig then
    local a = q.ab
    if a then
      local anders = a.gebiet ~= zone and ns.gebietName(a.gebiet)
      d.unter = "- " .. (anders and L.abBeiOrt:format(a.name or "?", anders) or L.abBei:format(a.name or "?"))
      if a.karte then d.klick = function() aufKarte(punktZiel("ab" .. q.id, a.karte, a.x, a.y, a.name, q.name)) end end
    else
      d.unter = "- " .. L.fertigWort .. ", " .. L.ortUnbekannt
    end
  else
    local t = {}
    for _, o in ipairs(C_QuestLog.GetQuestObjectives(q.id) or {}) do
      if o.text and o.text ~= "" then t[#t + 1] = (o.finished and "|cff999999- " or "|cffffffff- ") .. o.text .. "|r" end
    end
    if #t > 0 then d.unter = table.concat(t, "\n") end
    local karte = q.ort and ns.karteVon(q.ort)
    if karte then d.klick = function() aufKarte(punktZiel("log" .. q.id, karte)) end end
  end
  questZeile(liste, "log", q.id, d)
end

-- Eine Quest, die man annehmen kann
local function neuZeile(liste, q, zone)
  local d = { text = mitStufe(q.stufe, q.name, q.gruppe), farbe = farbeFuer(q.stufe), bild = BILD.neu }
  -- Wie beim Abgeben: gleich darunter, bei wem oder wodurch man sie bekommt und wo das ist
  local anders = q.gebiet ~= zone and ns.gebietName(q.gebiet)
  local t = {}
  if q.geber then
    t[1] = (q.beute and L.beute or q.npc and L.anBei or L.anObjekt):format(q.geber)
    if anders then t[1] = t[1] .. ", " .. anders end
    if q.wo then t[1] = t[1] .. ", " .. q.wo end
    if q.ding then t[1] = t[1] .. ": " .. q.ding end
  elseif anders then t[1] = anders end
  if q.ort and q.ort ~= q.gebiet and q.ort ~= zone then t[#t + 1] = L.dortErledigen:format(ns.gebietName(q.ort)) end
  if q.gruppe then t[#t + 1] = L.gruppe end
  if #t > 0 then d.unter = "- " .. table.concat(t, "\n- ") end
  local karte = ns.karteVon(q.zone)
  if karte then d.klick = function() aufKarte(punktZiel("neu" .. q.id, karte, q.x, q.y, q.geber, q.name)) end end
  d.tip = function()
    local auftrag = ns.auftrag(q.id)
    if auftrag then GameTooltip:AddLine(auftrag, 1, 1, 1, true) end
    if q.beute then GameTooltip:AddLine(L.beuteStart, 0.6, 0.6, 0.6, true) end
  end
  questZeile(liste, "neu", q.id, d)
end

-- Annehmbare Quests ohne die, die inzwischen im Log oder erledigt sind
local function nochOffen(quelle, imLog)
  local out = {}
  for _, q in ipairs(quelle or {}) do
    if not imLog[q.id] and not C_QuestLog.IsQuestFlaggedCompleted(q.id) then out[#out + 1] = q end
  end
  return out
end

local function gruppe(liste, text, quelle, zeile, zone, key)
  if #quelle == 0 or not abschnitt(liste, text, #quelle, key) then return end
  for _, q in ipairs(quelle) do zeile(liste, q, zone) end
end

local function logMenge(log)
  local m = {}
  for _, q in ipairs(log) do m[q.id] = true end
  return m
end

local function zurueck(liste)
  liste[#liste + 1] = { text = "« " .. L.zurueck, farbe = GOLD, klick = function() zeigeZone(nil) end }
end

local function ansichtGebiet(liste, zone, fremd)
  local log, stand = ns.imLog(), ns.stand
  local da = logMenge(log)
  if fremd then zurueck(liste) end
  if not zone then liste[#liste + 1] = { text = L.keinLevelgebiet, farbe = GRAU } return end
  local g = stand and stand.gebiete[zone]
  if fremd and g and g.lager and g.von then
    liste[#liste + 1] = { text = L.lager:format(ort(g)), unter = stufen(g), farbe = WEISS, klick = function() aufKarte(lagerZiel(g)) end,
      tip = function() GameTooltip:SetText(L.klickKarte, 1, 1, 1) end }
  end
  local meine, ab, fertig = {}, {}, {}
  for _, q in ipairs(log) do
    if q.fertig and q.ab and q.ab.gebiet == zone then ab[#ab + 1] = q
    elseif q.ort == zone then
      local ziel = q.fertig and fertig or meine
      ziel[#ziel + 1] = q
    end
  end
  -- Erst die offenen, dann die fertigen, die man hier abgibt, dann die für woanders
  for _, teil in ipairs({ meine, ab, fertig }) do
    for i, q in ipairs(teil) do
      local n = #liste + 1
      logZeile(liste, q, zone)
      if i == 1 then liste[n].luft = true end
    end
  end
  if not stand then liste[#liste + 1] = { text = L.rechnet, farbe = GRAU } return end
  -- Dieser Abschnitt steht immer da, auch wenn es nichts mehr zu holen gibt
  local neu = nochOffen(g and g.verfuegbar, da)
  if #neu > 0 then gruppe(liste, L.annehmen, neu, neuZeile, zone, "annehmen")
  elseif abschnitt(liste, L.annehmen, 0) then liste[#liste + 1] = { text = #meine + #ab + #fertig > 0 and L.allesAn or L.nichts, farbe = GRAU } end
  if g then
    gruppe(liste, L.anderswo, nochOffen(g.anderswo, da), neuZeile, zone, "anderswo")
  end
end

local function ansichtKlasse(liste)
  local log = ns.imLog()
  local meine = {}
  zurueck(liste)
  for _, q in ipairs(log) do if q.klasse then meine[#meine + 1] = q end end
  gruppe(liste, L.deine, meine, logZeile)
  if not ns.stand then liste[#liste + 1] = { text = L.rechnet, farbe = GRAU } return end
  gruppe(liste, L.klasseOffen, nochOffen(ns.stand.klasse, logMenge(log)), neuZeile)
  if #liste == 1 then liste[#liste + 1] = { text = L.nichts, farbe = GRAU } end
end

local function ansichtLog(liste)
  zurueck(liste)
  local namen, nach = {}, {}
  for _, q in ipairs(ns.imLog()) do
    local z = q.ort or q.dungeon
    local name = z and ns.gebietName(z) or L.sonstige
    if not nach[name] then nach[name] = { zone = z } namen[#namen + 1] = name end
    table.insert(nach[name], q)
  end
  table.sort(namen)
  for _, name in ipairs(namen) do gruppe(liste, name:gsub("%%", "%%%%") .. " (%d)", nach[name], logZeile, nach[name].zone) end
  if #namen == 0 then liste[#liste + 1] = { text = L.nichts, farbe = GRAU } end
end

local function schalter(liste, text, an, klick)
  liste[#liste + 1] = { text = text, zahl = an and "|cff73d973" .. L.an .. "|r" or L.aus, klick = klick }
end

local function ansichtAuswahl(liste)
  local stand, imLog, dabei = ns.stand, {}, {}
  local function eintrag(text, sicht, zahl, farbe, unter)
    liste[#liste + 1] = { text = text, farbe = farbe or WEISS, zahl = zahl, unter = unter,
      klick = function() zeigeZone(sicht) end }
  end
  local log = ns.imLog()
  for _, q in ipairs(log) do if q.ort then imLog[q.ort] = (imLog[q.ort] or 0) + 1 end end
  eintrag(L.eigenes, nil, nil, GOLD)
  eintrag(L.klasse, "klasse", stand and tostring(#nochOffen(stand.klasse, logMenge(log))) or nil)
  eintrag(L.ganzesLog, "log", tostring(#log))
  liste[#liste + 1] = { text = L.andere, farbe = GRAU, teil = true }
  local hier, n = ns.hier(), 0
  for _, g in ipairs(stand and stand.liste or {}) do
    if g.id ~= hier and g.n > 0 and n < ANDERE then
      n = n + 1
      dabei[g.id] = true
      eintrag(g.name, g.id, quests(g.n), farbeFuer(g.von and math.floor((g.von + g.bis) / 2)))
    end
  end
  local rest = {}
  for z, k in pairs(imLog) do if not dabei[z] and z ~= hier then rest[#rest + 1] = { z = z, k = k, name = ns.gebietName(z) } end end
  table.sort(rest, function(a, b) return a.name < b.name end)
  for _, v in ipairs(rest) do eintrag(v.name, v.z, L.imLog:format(v.k)) end
  liste[#liste + 1] = { text = L.einstellungen, farbe = GRAU, teil = true }
  schalter(liste, L.spielAus, not db.spielListe, function() db.spielListe = not db.spielListe or nil ns.spielListe() zeigen() end)
  schalter(liste, L.meldungen, not db.still, function() db.still = not db.still or nil zeigen() end)
end

------------------------------------------------------------------------
-- Wohin und Abgeben
------------------------------------------------------------------------
local function ausblenden(g)
  db.aus[g.id] = true
  print(PREFIX .. L.ausgeblendet:format(g.name))
  GameTooltip:Hide()
  zeigen()
end

local function ansichtWohin(liste)
  local stand = ns.stand
  if not stand then liste[1] = { text = L.rechnet, farbe = GRAU } return end
  for _, g in ipairs(ns.vorschlaege(stand, VORSCHLAEGE, db.aus)) do
    local t = { L.meiste:format(ort(g), stufen(g)) }
    local zusatz = {}
    if g.folge > 0 then zusatz[#zusatz + 1] = "+ " .. (g.folge == 1 and L.weiteres1 or L.weitereN:format(g.folge)) end
    if #g.log > 0 then zusatz[#zusatz + 1] = L.imLog:format(#g.log) end
    local von, vonN
    for z, n in pairs(g.holen) do if not vonN or n > vonN then von, vonN = z, n end end
    if von then zusatz[#zusatz + 1] = L.vorher:format(ns.gebietName(von), vonN) end
    if g.fern then zusatz[#zusatz + 1] = L.fern end
    if #zusatz > 0 then t[2] = table.concat(zusatz, " · ") end
    liste[#liste + 1] = { text = g.name, farbe = farbeFuer(g.von and math.floor((g.von + g.bis) / 2)), zahl = quests(g.n),
      unter = table.concat(t, "\n"), unterFarbe = WEISS, luft = true,
      klick = function() zeigeZone(g.id) end, rechts = function() ausblenden(g) end,
      tip = function()
        GameTooltip:SetText(g.name, 1, 0.82, 0)
        GameTooltip:AddLine(L.klickQuests, 0.5, 0.7, 1)
        GameTooltip:AddLine(L.rechtsAus, 0.5, 0.7, 1)
      end }
  end
  if #liste == 0 then liste[1] = { text = L.keinGebiet, farbe = GRAU } end
end

local function ansichtAb(liste, ab)
  if not ab then liste[1] = { text = L.questieLaedt, farbe = GRAU } return end
  liste[1] = { text = ab.platz and L.logStandVon:format(ab.imLog, ab.platz, ab.n) or L.logStand:format(ab.imLog, ab.n), farbe = WEISS }
  if ab.n == 0 then liste[2] = { text = L.nichtsAb, farbe = GRAU } end
  for _, g in ipairs(ab.liste) do
    liste[#liste + 1] = { text = g.name .. (g.hier and "  |cff73d973" .. L.duHier .. "|r" or g.fern and "  |cff999999" .. L.fern .. "|r" or ""),
      farbe = GOLD, teil = true, zahl = quests(g.n), klick = g.karte and function() aufKarte(abZiel(g)) end or nil,
      tip = function() GameTooltip:SetText(g.name, 1, 0.82, 0) if g.karte then GameTooltip:AddLine(L.klickKarte, 0.5, 0.7, 1) end end }
    for _, o in ipairs(g.orte) do
      for _, q in ipairs(o.quests) do
        questZeile(liste, "ab", q.id, { text = mitStufe(q.stufe, q.name), farbe = farbeFuer(q.stufe), bild = BILD.fertig, unter = "- " .. q.bei,
          klick = g.karte and o.x and function() aufKarte(punktZiel("abq" .. q.id, g.karte, o.x, o.y, q.bei, q.name)) end or nil })
      end
    end
  end
  if #ab.ohne > 0 then
    abschnitt(liste, L.ohneOrt, #ab.ohne)
    for _, name in ipairs(ab.ohne) do liste[#liste + 1] = { text = name, farbe = GRAU } end
  end
end

------------------------------------------------------------------------
-- Das Fenster
------------------------------------------------------------------------
-- Immer an der linken oberen Ecke festmachen, damit es nur nach unten wächst
local function merkePlatz()
  local l, o = win:GetLeft(), win:GetTop()
  if not (l and o) then return end
  win.verrueckt = nil
  db.feld = { l, o }
  anPlatz()
end

-- Die Questliste des Spiels ausblenden, solange unsere offen ist: sofort durchsichtig, ganz weg nur außerhalb des Kampfes
local spielGehookt, spielWeg
function ns.spielListe()
  local t = ObjectiveTrackerFrame
  if not t then return end
  local weg = win and win:IsShown() and not db.spielListe or false
  if weg then
    spielWeg = true
    t:SetAlpha(0)
    if not InCombatLockdown() then t:Hide() end
    if not spielGehookt then
      spielGehookt = true
      t:HookScript("OnShow", function() if spielWeg then ns.spielListe() end end)
    end
  elseif spielWeg then
    spielWeg = false
    t:SetAlpha(1)
    if not InCombatLockdown() then t:Show() end
  end
end

-- Fächer als Icons in der Kopfleiste: Buch = Quests, Landkarte = Wohin, gelbes Fragezeichen = Abgeben
local function neuesFach(kopf, fach, name, bild, rand, x)
  local b = CreateFrame("Button", nil, kopf)
  b:SetSize(20, 20)
  b:SetPoint("RIGHT", x, 0)
  b.bild = b:CreateTexture(nil, "ARTWORK")
  b.bild:SetSize(17, 17)
  b.bild:SetPoint("CENTER")
  b.bild:SetTexture(bild)
  b.bild:SetTexCoord(rand, 1 - rand, rand, 1 - rand)
  b.strich = b:CreateTexture(nil, "OVERLAY")
  b.strich:SetPoint("BOTTOMLEFT", 1, -2)
  b.strich:SetPoint("BOTTOMRIGHT", -1, -2)
  b.strich:SetHeight(2)
  b.strich:SetColorTexture(1, 0.82, 0, 1)
  b.zahl = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
  b.zahl:SetPoint("BOTTOMRIGHT", 3, 0)
  b.name = name
  b:SetScript("OnClick", function()
    waehlt = false
    db.klapp = nil
    db.fach = fach
    scroll.stand = 0
    zeigen()
  end)
  b:SetScript("OnEnter", function(self)
    self.bild:SetAlpha(1)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText(self.name, 1, 0.82, 0)
    if self.hinweis then GameTooltip:AddLine(self.hinweis, 1, 1, 1) end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function(self) self.bild:SetAlpha(self.an and 1 or 0.55) GameTooltip:Hide() end)
  faecher[fach] = b
end

local function neuesFenster()
  win = CreateFrame("Frame", "WohinFrame", UIParent)
  win:SetSize(db.breit or 330, 200)
  win:SetFrameStrata("LOW")
  win:SetClampedToScreen(true)
  win:SetMovable(true)
  win:SetResizable(true)
  if win.SetResizeBounds then win:SetResizeBounds(MIN_B, MIN_H, MAX_B, MAX_H) end
  win.grund = win:CreateTexture(nil, "BACKGROUND")
  win.grund:SetPoint("TOPLEFT", -6, 4)
  win.grund:SetPoint("BOTTOMRIGHT", 6, -4)
  win.grund:SetColorTexture(0.05, 0.05, 0.07, 0.88)
  win.grund:Hide()

  local kopf = CreateFrame("Button", nil, win)
  kopf:SetPoint("TOPLEFT")
  kopf:SetPoint("TOPRIGHT")
  kopf:SetHeight(LEISTE)
  local dunkel = kopf:CreateTexture(nil, "BACKGROUND")
  dunkel:SetAllPoints()
  dunkel:SetColorTexture(0, 0, 0, 0.45)
  local strich = kopf:CreateTexture(nil, "ARTWORK")
  strich:SetPoint("BOTTOMLEFT")
  strich:SetPoint("BOTTOMRIGHT")
  strich:SetHeight(1)
  strich:SetColorTexture(1, 0.82, 0, 0.6)
  kopf:RegisterForDrag("LeftButton")
  kopf:SetScript("OnDragStart", function() win:StartMoving() end)
  kopf:SetScript("OnDragStop", function() win:StopMovingOrSizing() merkePlatz() gegenstaende() end)
  local function auswahl()
    waehlt = not waehlt
    db.klapp = nil
    scroll.stand = 0
    zeigen()
  end
  kopf:SetScript("OnClick", auswahl)
  local function auswahlTip(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L.auswahl, 1, 1, 1)
    GameTooltip:Show()
  end
  kopf:SetScript("OnEnter", auswahlTip)
  kopf:SetScript("OnLeave", function() GameTooltip:Hide() end)
  titel = kopf:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  titel:SetPoint("LEFT", 8, 0)
  -- Rechts neben dem Gebiet: wie voll das Questlog ist
  logZahl = kopf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  logZahl:SetPoint("RIGHT", -126, 0)
  logZahl:SetJustifyH("RIGHT")
  titel:SetPoint("RIGHT", logZahl, "LEFT", -6, 0)
  titel:SetJustifyH("LEFT")
  titel:SetWordWrap(false)
  local rad = CreateFrame("Button", nil, kopf)
  rad:SetSize(18, 18)
  rad:SetPoint("RIGHT", -24, 0)
  rad.bild = rad:CreateTexture(nil, "ARTWORK")
  rad.bild:SetSize(14, 14)
  rad.bild:SetPoint("CENTER")
  rad.bild:SetTexture("Interface\\Buttons\\UI-OptionsButton")
  rad.bild:SetVertexColor(1, 0.82, 0)
  rad:SetScript("OnClick", auswahl)
  rad:SetScript("OnEnter", function(self) self.bild:SetVertexColor(1, 1, 1) auswahlTip(self) end)
  rad:SetScript("OnLeave", function(self) self.bild:SetVertexColor(1, 0.82, 0) GameTooltip:Hide() end)
  klappe = CreateFrame("Button", nil, kopf)
  klappe:SetSize(18, 18)
  klappe:SetPoint("RIGHT", -4, 0)
  klappe.text = klappe:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  klappe.text:SetPoint("CENTER")
  klappe:SetScript("OnClick", function()
    db.klapp = not db.klapp or nil
    GameTooltip:Hide()
    zeigen()
  end)
  klappe:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L.einklappen, 1, 1, 1)
    GameTooltip:Show()
  end)
  klappe:SetScript("OnLeave", function() GameTooltip:Hide() end)

  neuesFach(kopf, "quests", L.fachQuests, "Interface\\Icons\\INV_Misc_Book_09", 0.08, -98)
  neuesFach(kopf, "wohin", L.fachWohin, "Interface\\Icons\\INV_Misc_Map_01", 0.08, -73)
  neuesFach(kopf, "ab", L.fachAb, BILD.fertig, 0, -48)

  scroll = CreateFrame("ScrollFrame", nil, win)
  scroll:SetPoint("TOPLEFT", 6, -KOPF)
  scroll:SetPoint("BOTTOMRIGHT", -10, 10)
  scroll:EnableMouseWheel(true)
  scroll:SetScript("OnMouseWheel", function(_, richtung) GameTooltip:Hide() ns.rolle(-richtung * 50) end)
  inhalt = CreateFrame("Frame", nil, scroll)
  inhalt:SetSize(300, 1)
  scroll:SetScrollChild(inhalt)
  balken = win:CreateTexture(nil, "ARTWORK")
  balken:SetWidth(3)
  balken:SetColorTexture(0.75, 0.75, 0.75, 0.5)

  griff = CreateFrame("Button", nil, win)
  griff:SetSize(14, 14)
  griff:SetPoint("BOTTOMRIGHT", -1, 1)
  griff:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
  griff:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
  griff:SetAlpha(0.4)
  griff:SetScript("OnEnter", function(self)
    self:SetAlpha(1)
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetText(L.griff, 1, 1, 1)
    GameTooltip:Show()
  end)
  griff:SetScript("OnLeave", function(self) self:SetAlpha(0.4) GameTooltip:Hide() end)
  local vorher
  local function loslassen()
    if not win.zieht then return end
    win.zieht = nil
    win:StopMovingOrSizing()
    db.breit = math.floor(win:GetWidth())
    -- Nur angeklickt, ohne in der Höhe zu ziehen: die Höhe ist die der Liste, nicht die gewünschte
    if math.abs(win:GetHeight() - vorher) > 3 then db.hoch = math.floor(win:GetHeight()) end
    merkePlatz()
    zeigen()
  end
  griff:SetScript("OnMouseDown", function(_, taste)
    if taste ~= "LeftButton" then return end
    merkePlatz()
    vorher = win:GetHeight()
    win.zieht = true
    win:StartSizing("BOTTOMRIGHT")
  end)
  griff:SetScript("OnMouseUp", loslassen)
  griff:SetScript("OnHide", loslassen)

  win:SetScript("OnShow", function() ns.spielListe() end)
  win:SetScript("OnHide", function() ns.spielListe() gegenstaende() end)
  win:Hide()   -- neue Fenster gelten sofort als sichtbar; oeffnen() setzt den Platz nur bei verstecktem
end

------------------------------------------------------------------------
-- Knöpfe für Questgegenstände, links neben der Quest. Benutzen darf sie nur das Spiel selbst (sichere
-- Knöpfe): sie hängen deshalb am Bildschirm statt am Fenster und ändern sich nur außerhalb des Kampfes.
------------------------------------------------------------------------
local knoepfe = {}

local function neuerKnopf(i)
  local b = CreateFrame("Button", "WohinGegenstand" .. i, UIParent, "SecureActionButtonTemplate")
  b:SetSize(24, 24)
  b:RegisterForClicks("AnyUp", "AnyDown")
  b:SetAttribute("type", "item")
  b.bild = b:CreateTexture(nil, "ARTWORK")
  b.bild:SetAllPoints()
  b.zahl = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
  b.zahl:SetPoint("BOTTOMRIGHT", -1, 1)
  b.zeit = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
  b.zeit:SetAllPoints()
  b.zeit:EnableMouse(false)
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b:SetScript("OnEnter", function(self)
    if not self.link then return end
    GameTooltip:SetOwner(self, "ANCHOR_LEFT")
    GameTooltip:SetHyperlink(self.link)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  return b
end

gegenstaende = function()
  if InCombatLockdown() or not GetQuestLogSpecialItemInfo then return end
  local n = 0
  if win:IsShown() and not db.klapp and not win.zieht then
    local sicht, s = win:GetHeight() - KOPF - 12, win:GetEffectiveScale() / UIParent:GetEffectiveScale()
    local links, oben = win:GetLeft(), win:GetTop()
    for _, r in ipairs(zeilen) do
      local nr = r.d and r.d.log
      local y = nr and r.oben - (scroll.stand or 0)
      if y and y >= -4 and y <= sicht - 16 and links then
        local link, bild, zahl = GetQuestLogSpecialItemInfo(nr)
        local id = link and link:match("item:(%d+)")
        if id then
          n = n + 1
          local b = knoepfe[n] or neuerKnopf(n)
          knoepfe[n] = b
          b.link, b.nr = link, nr
          b:SetAttribute("item", "item:" .. id)
          b.bild:SetTexture(bild)
          b.zahl:SetText(zahl and zahl > 1 and zahl or "")
          b:SetFrameStrata(win:GetFrameStrata())
          b:SetScale(s)
          b:ClearAllPoints()
          b:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", links - 2, oben - KOPF - y)
          b:Show()
        end
      end
    end
  end
  for i = n + 1, #knoepfe do knoepfe[i]:Hide() knoepfe[i].nr = nil end
  ns.abklingen()
end

function ns.abklingen()
  if not GetQuestLogSpecialItemCooldown then return end
  for _, b in ipairs(knoepfe) do
    if b.nr then
      local von, dauer = GetQuestLogSpecialItemCooldown(b.nr)
      if von and dauer then b.zeit:SetCooldown(von, dauer) end
    end
  end
end

-- Quests eines Gebiets zeigen: nil = eigenes, "klasse", "log" oder die Nummer des Gebiets
zeigeZone = function(sicht)
  db.sicht = sicht
  db.fach = "quests"
  waehlt = false
  scroll.stand = 0
  GameTooltip:Hide()
  zeigen()
end

zeigen = function()
  if not (win and win:IsShown()) or win.zieht then return end
  local ab = ns.abgeben()
  local fach, sicht, hier = db.fach, db.sicht, ns.hier()
  if sicht == hier then sicht = nil end
  faecher.ab.zahl:SetText(ab and ab.n > 0 and ab.n or "")
  faecher.ab.hinweis = ab and (ab.platz and L.logStandVon:format(ab.imLog, ab.platz, ab.n) or L.logStand:format(ab.imLog, ab.n))
  for k, b in pairs(faecher) do
    b.an = k == fach and not waehlt
    b.bild:SetAlpha(b.an and 1 or 0.55)
    b.strich:SetShown(b.an)
  end
  -- Weiß, ab drei freien Plätzen orange, voll rot
  local n, platz = ns.logZahl()
  logZahl:SetText(platz and n .. "/" .. platz or n)
  if platz and n >= platz then logZahl:SetTextColor(1, 0.2, 0.2)
  elseif platz and n >= platz - 3 then logZahl:SetTextColor(1, 0.6, 0.2)
  else logZahl:SetTextColor(0.92, 0.92, 0.92) end
  klappe.text:SetText(db.klapp and "+" or "-")
  scroll:SetShown(not db.klapp)
  griff:SetShown(not db.klapp)
  local gezeigt = sicht or hier
  if fach ~= "quests" then sicht, gezeigt = nil, hier end   -- dort gilt immer das eigene Gebiet
  titel:SetText(waehlt and L.auswahl or sicht == "klasse" and L.klasse or sicht == "log" and L.ganzesLog
    or gezeigt and ns.gebietName(gezeigt) or GetRealZoneText() or L.name)
  local liste = {}
  if db.klapp then -- nur der Kopf
  elseif not ns.bereit() then liste[1] = { text = L.questieLaedt, farbe = GRAU }
  elseif waehlt then ansichtAuswahl(liste)
  elseif fach == "wohin" then ansichtWohin(liste)
  elseif fach == "ab" then ansichtAb(liste, ab)
  elseif sicht == "klasse" then ansichtKlasse(liste)
  elseif sicht == "log" then ansichtLog(liste)
  else ansichtGebiet(liste, gezeigt, sicht ~= nil) end
  zeichne(liste)
end

------------------------------------------------------------------------
-- Kurze Meldung
------------------------------------------------------------------------
local meld, m1, m2, m3
local meldNr = 0

local function oeffnen(fach)
  if meld then meld:Hide() end
  if not win then neuesFenster() end
  -- Ohne Angabe immer mit den Quests beginnen
  db.fach, waehlt, scroll.stand = fach or "quests", false, 0
  db.zu = nil
  if not win:IsShown() then
    anPlatz()
  end
  win:Show()
  zeigen()
  ns.rechnen(function() zeigen() end)
end

local function melden(stand, n)
  local v = ns.vorschlaege(stand, 1, db.aus)[1]
  if not v then return end
  if not meld then
    meld = CreateFrame("Button", nil, UIParent, "BackdropTemplate")
    meld:SetSize(420, 74)
    meld:SetPoint("TOP", 0, -150)
    meld:SetFrameStrata("HIGH")
    kasten(meld, 0.96)
    meld:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    m1 = meld:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    m1:SetPoint("TOP", 0, -10)
    m2 = meld:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    m2:SetPoint("TOP", 0, -28)
    m3 = meld:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    m3:SetPoint("TOP", 0, -52)
    meld:SetScript("OnClick", function(self, taste)
      if taste == "RightButton" then self:Hide() else oeffnen("wohin") end
    end)
  end
  local a = (n == 0 and L.durch or L.nochHier:format(quests(n))) .. " " .. L.naechstes
  local c = ort(v) .. ", " .. quests(v.n) .. ", " .. stufen(v)
  m1:SetText(a)
  m2:SetText(v.name)
  m3:SetText(c)
  meld:Show()
  print(PREFIX .. a .. " |cffffd100" .. v.name .. "|r, " .. c .. ". " .. L.mehrMit)
  meldNr = meldNr + 1
  local nr = meldNr
  C_Timer.After(15, function() if nr == meldNr then meld:Hide() end end)
end

-- Nur nach einer abgegebenen Quest; je Gebiet und Stufe einmal bei "fast leer", einmal bei "leer"
local function pruefen(stand)
  zeigen()
  local h = stand.hier
  if db.still or not h or ns.stadt(h) then return end
  local g = stand.gebiete[h]
  local n = g and g.n or 0
  if n > REST or (g and g.folge > REST and n > 0) then return end
  local wert = stand.stufe * 10 + (n == 0 and 1 or 0)
  if (db.gemeldet[h] or 0) >= wert then return end
  db.gemeldet[h] = wert
  melden(stand, n)
end

------------------------------------------------------------------------
-- Ereignisse
------------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("QUEST_TURNED_IN")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("QUEST_ACCEPTED")
ev:RegisterEvent("QUEST_REMOVED")
ev:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ev:RegisterEvent("QUEST_LOG_UPDATE")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("BAG_UPDATE_COOLDOWN")

-- Nach dem Einloggen braucht Questie einen Moment
local function start()
  if db.zu then return end
  if ns.bereit() then oeffnen() else C_Timer.After(2, start) end
end

local wartet, abgegeben, logWartet = false, false, false
ev:SetScript("OnEvent", function(_, event)
  if event == "PLAYER_LOGIN" then
    WohinDB = WohinDB or {}
    db = WohinDB
    db.aus = db.aus or {}
    db.gemeldet = db.gemeldet or {}
    db.zuTeil = db.zuTeil or {}
    db.fach, db.sicht = "quests", nil     -- jede Sitzung beginnt mit den Quests des eigenen Gebiets
    C_Timer.After(2, start)
    return
  end
  if not db then return end
  if event == "BAG_UPDATE_COOLDOWN" then ns.abklingen() return end
  if event == "PLAYER_REGEN_ENABLED" then
    if win then
      ns.spielListe()
      gegenstaende()
    end
    return
  end
  local sichtbar = win and win:IsShown()
  if event == "QUEST_LOG_UPDATE" or event == "ZONE_CHANGED_NEW_AREA" then
    -- kommt oft mehrmals hintereinander: gebündelt, und nur bei offenem Fenster
    if sichtbar and not logWartet then
      logWartet = true
      C_Timer.After(0.5, function()
        logWartet = false
        zeigen()
      end)
    end
    if event == "QUEST_LOG_UPDATE" then return end
  end
  if event == "QUEST_TURNED_IN" then abgegeben = true
  elseif not abgegeben and not sichtbar then return end
  if wartet then return end
  wartet = true
  -- Questgeber bieten oft gleich die nächste Quest an: erst das abwarten
  C_Timer.After(6, function()
    wartet = false
    local melde = abgegeben
    abgegeben = false
    ns.rechnen(function(stand)
      if melde then pruefen(stand) else zeigen() end
    end)
  end)
end)

SLASH_WOHIN1 = "/wohin"
SLASH_WOHIN2 = "/whereto"
SlashCmdList.WOHIN = function(msg)
  msg = strtrim((msg or ""):lower())
  if msg == "alle" or msg == "all" then
    wipe(db.aus)
    print(PREFIX .. L.alleWieder)
    oeffnen("wohin")
  elseif msg == "ab" or msg == "abgeben" or msg == "turnin" then oeffnen("ab")
  elseif msg == "still" or msg == "quiet" then
    db.still = not db.still or nil
    print(PREFIX .. L.meldungen .. ": " .. (db.still and L.aus or L.an))
    zeigen()
  elseif win and win:IsShown() then
    db.zu = true
    win:Hide()
  else oeffnen() end
end
