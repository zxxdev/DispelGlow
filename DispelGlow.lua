--[[
DispelGlow, for the 3.3.5a client (Wrath of the Lich King).

On an enemy target or focus, the Magic buffs glow with the same border
Blizzard draws for a mage's Spellsteal, but only when your character has a
spell that can remove them:

  Shaman   Purge
  Priest   Dispel Magic, Mass Dispel
  Hunter   Tranquilizing Shot
  Warrior  Shield Slam (with /dglow shield on, only while a shield is
           equipped)
  Warlock  Devour Magic, while the Felhunter is out

A mage's Spellsteal already has this glow in the game, on exactly the buffs
that can be stolen, so DispelGlow leaves it to the game. Other classes (and
characters too low to have the spell) see no glow. Only enemies: a friendly
target or focus never glows.

Built to cost as little as possible in the game:
  - A class that cannot remove Magic hooks nothing and listens to nothing.
  - The spell is looked for until it is found, then the addon stops looking
    until the talents change; a warlock only follows its pet.
  - Glow textures are looked up once and kept, so redrawing the buffs makes
    no new strings or tables.
  - Nothing global except the slash command and, once the shield setting is
    used, that one setting, saved per character.

/dispelglow (or /dglow) says whether it is on, and with which spell.
/dglow shield on|off   for a warrior: glow only while a shield is equipped,
                       or always (the default)
]]

local _, ns = ...

-- Spells that remove a Magic effect from an enemy, by the ID of their first
-- rank. Their names are read from the game, so it works in any language, and
-- every rank has the same name.
local PLAYER_SPELLS = {
    SHAMAN = { 370 }, -- Purge
    PRIEST = { 527, 32375 }, -- Dispel Magic, Mass Dispel
    HUNTER = { 19801 }, -- Tranquilizing Shot
    WARRIOR = { 23922 }, -- Shield Slam
}
local PET_SPELLS = {
    WARLOCK = { 19505 }, -- Devour Magic (Felhunter)
}
-- The game already draws this class's glow itself.
local NATIVE = { MAGE = "Spellsteal" }
-- Shield Slam cannot be cast without a shield in the off hand. Some warriors
-- want the glow anyway, to know what to purge once the shield is back on, so
-- checking the shield is a setting, off by default.
local SHIELD_SPELL = { WARRIOR = true }
local OFF_HAND = INVSLOT_OFFHAND or 17

local BOOK_PLAYER = BOOKTYPE_SPELL or "spell"
local BOOK_PET = BOOKTYPE_PET or "pet"
local MAX_BUFFS = MAX_TARGET_BUFFS or 32
local MAGIC = "Magic"
-- 3.3.5a calls it GetSpellName; later clients renamed it.
local spellBookName = GetSpellBookItemName or GetSpellName
local UnitBuff, UnitCanAttack, _G = UnitBuff, UnitCanAttack, _G

local wanted -- localized names of the spells this class uses
local fromPet -- true when they are in the pet's book (warlock)
local shieldSpell -- true for a warrior
local glows = {} -- glows[frame][index]: the frame's glow textures, found once

--- The first wanted name found in a spell book range, or nil.
local function findIn(book, first, last)
    for index = first, last do
        local name = spellBookName(index, book)
        for i = 1, #wanted do
            if name == wanted[i] then
                return name
            end
        end
    end
    return nil
end

--- The spell this character can use right now, or nil.
local function findSpell()
    if fromPet then
        return findIn(BOOK_PET, 1, HasPetSpells() or 0)
    end
    for tab = 1, GetNumSpellTabs() do
        local _, _, offset, count = GetSpellTabInfo(tab)
        local name = findIn(BOOK_PLAYER, offset + 1, offset + count)
        if name then
            return name
        end
    end
    return nil
end

--- Whether the off hand holds a shield. The item's slot type does not depend
--- on the client language. If the game has not loaded the item's data yet,
--- it counts as a shield, so the glow is not lost by mistake.
local function hasShield()
    local link = GetInventoryItemLink("player", OFF_HAND)
    if not link then
        return false
    end
    local equipLoc = select(9, GetItemInfo(link))
    return equipLoc == nil or equipLoc == "INVTYPE_SHIELD"
end

--- The glow texture of one buff button, looked up only the first time.
local function glowOf(frame, index)
    local list = glows[frame]
    if not list then
        list = {}
        glows[frame] = list
    end
    local glow = list[index]
    if glow == nil then
        glow = _G[frame:GetName() .. "Buff" .. index .. "Stealable"] or false
        list[index] = glow
    end
    return glow
end

--- Called after Blizzard has drawn the buffs of the target or focus frame:
--- shows the glow on every Magic buff of an enemy. Blizzard hides the glows
--- again on its next redraw.
function ns.UpdateFrame(frame)
    local unit = ns.active and frame.unit
    if not unit or not UnitCanAttack("player", unit) then
        return
    end
    for index = 1, MAX_BUFFS do
        local name, _, _, _, debuffType = UnitBuff(unit, index)
        if not name then
            return
        end
        if debuffType == MAGIC then
            local glow = glowOf(frame, index)
            if glow then
                glow:Show()
            end
        end
    end
end

--- Whether the glow waits for a shield: only for a warrior who asked for it.
--- The setting is saved per character, and nothing is saved until it is used.
function ns.ChecksShield()
    return shieldSpell and type(DispelGlowCharDB) == "table" and DispelGlowCharDB.shieldCheck == true
end

--- Listens to equipment changes only while the shield is checked.
local function watchShield()
    if ns.ChecksShield() then
        ns.events:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
    else
        ns.events:UnregisterEvent("PLAYER_EQUIPMENT_CHANGED")
    end
end

--- Looks for the spell (and, if asked, the shield) again and, only if
--- the glow turns on or off, redraws the frames that are on screen (a
--- warlock's pet bar updates often).
function ns.Refresh()
    local before = ns.active
    ns.spell = findSpell()
    ns.active = ns.spell ~= nil and (not ns.ChecksShield() or hasShield())
    if ns.active == before then
        return
    end
    if TargetFrame:IsShown() then
        TargetFrame_UpdateAuras(TargetFrame)
    end
    if FocusFrame and FocusFrame:IsShown() then
        TargetFrame_UpdateAuras(FocusFrame)
    end
end

local events = CreateFrame("Frame")
ns.events = events

events:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_LOGIN" then
        self:UnregisterEvent(event)
        ns.Start(select(2, UnitClass("player")))
    elseif event == "UNIT_PET" and arg1 ~= "player" then
        return
    elseif event == "PLAYER_EQUIPMENT_CHANGED" then
        if arg1 == OFF_HAND then
            ns.Refresh()
        end
    elseif event == "PLAYER_TALENT_UPDATE" or event == "ACTIVE_TALENT_GROUP_CHANGED" then
        -- A respec or a dual spec swap can take a spell away or give it back:
        -- look now, and again once the game has rebuilt the spell book.
        ns.Refresh()
        self:RegisterEvent("SPELLS_CHANGED")
    else
        ns.Refresh()
        -- Found: stop looking until the talents change.
        if ns.spell and not fromPet then
            self:UnregisterEvent("SPELLS_CHANGED")
        end
    end
end)
events:RegisterEvent("PLAYER_LOGIN")

--- Sets the addon up for a class, once, at login.
function ns.Start(class)
    ns.class = class
    local ids = PLAYER_SPELLS[class] or PET_SPELLS[class]
    if not ids then
        return -- nothing to do for this class: no hook, no events
    end
    fromPet = PET_SPELLS[class] ~= nil
    shieldSpell = SHIELD_SPELL[class] == true
    ns.active = false
    wanted = {}
    for i = 1, #ids do
        wanted[#wanted + 1] = GetSpellInfo(ids[i])
    end

    -- After Blizzard's own function, without replacing it, so no other addon
    -- or protected part of the interface is affected.
    hooksecurefunc("TargetFrame_UpdateAuras", ns.UpdateFrame)
    if fromPet then
        events:RegisterEvent("UNIT_PET") -- the pet summoned or dismissed
        events:RegisterEvent("PET_BAR_UPDATE") -- its spells are ready
    else
        events:RegisterEvent("SPELLS_CHANGED") -- a spell learned
        events:RegisterEvent("PLAYER_TALENT_UPDATE") -- talents changed
        events:RegisterEvent("ACTIVE_TALENT_GROUP_CHANGED") -- dual spec swap
    end
    watchShield() -- a shield put on or off
    ns.Refresh()
    if ns.spell and not fromPet then
        events:UnregisterEvent("SPELLS_CHANGED")
    end
end

SLASH_DISPELGLOW1 = "/dispelglow"
SLASH_DISPELGLOW2 = "/dglow"
SlashCmdList.DISPELGLOW = function(input)
    local label = "|cff7aa5ffDispelGlow|r: "
    local command, value = (input or ""):lower():match("^%s*(%S*)%s*(.-)%s*$")
    if command == "shield" then
        if value == "on" or value == "off" then
            if type(DispelGlowCharDB) ~= "table" then DispelGlowCharDB = {} end
            DispelGlowCharDB.shieldCheck = value == "on"
            if shieldSpell then
                watchShield()
                ns.Refresh()
            end
        end
        local checked = type(DispelGlowCharDB) == "table" and DispelGlowCharDB.shieldCheck == true
        print(label .. (checked and "Shield Slam glows only while a shield is equipped."
            or "Shield Slam glows with or without a shield.")
            .. " /dglow shield on|off changes it, for this character.")
        return
    end
    if NATIVE[ns.class] then
        print(label .. "nothing to add, " .. NATIVE[ns.class] .. " already has the game's own glow.")
    elseif ns.active then
        print(label .. "on, with " .. ns.spell .. ".")
    elseif ns.spell then
        print(label .. "off until a shield is equipped: " .. ns.spell .. " needs one.")
    elseif wanted then
        print(label .. "off until the spell is learned (or, for a warlock, the Felhunter is out).")
    else
        print(label .. "off. This class has no spell that removes Magic from an enemy.")
    end
end
