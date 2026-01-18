local ADDON_NAME, ADDON = ...

local arrow

local function BuildArrow()
    local tex = PlayerSpellsFrame.TalentsFrame:CreateTexture()
    tex:SetAtlas("LevelUp-Icon-Arrow", true)
    tex:SetSize(21, 24)
    tex:SetPoint("RIGHT", PlayerSpellsFrame.TalentsFrame.LoadSystem, "LEFT", -7, 0)
    return tex
end
local function HasImportForLoadout()
    if C_ClassTalents.GetStarterBuildActive() and C_ClassTalents.HasUnspentTalentPoints() then
        return true
    end

    local loadoutID = PlayerSpellsFrame.TalentsFrame.LoadSystem:GetSelectionID()
    if loadoutID and ADDON.Settings.imports[loadoutID] then
        return true
    end

    return false
end

local function checkArrowVisibility()
    if arrow then
        arrow:SetShown(ADDON:IsActive() and PlayerSpellsFrame.TalentsFrame:IsShown() and HasImportForLoadout())
    end
end

EventRegistry:RegisterCallback("PlayerSpellsFrame.TalentTab.Show", function()
    if ADDON:IsActive() then
        if not arrow then
            arrow = BuildArrow()
            ADDON.Events:RegisterFrameEventAndCallback("TRAIT_CONFIG_UPDATED", checkArrowVisibility, "toggle-arrow")
            hooksecurefunc(C_ClassTalents, "ImportLoadout", checkArrowVisibility)
            hooksecurefunc(C_ClassTalents, "DeleteConfig", checkArrowVisibility)
        end
    end
    checkArrowVisibility()
end, ADDON_NAME.."-arrow")