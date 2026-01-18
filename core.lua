local _, ADDON = ...

ADDON.Events = CreateFromMixins(EventRegistry)
ADDON.Events:OnLoad()
ADDON.Events:SetUndefinedEventsAllowed(true)

function ADDON:IsActive()
    return UnitLevel("player") < GetMaxPlayerLevel()
end

function ADDON:RunWhenOutOfCombat(func)
    if InCombatLockdown() then
        ADDON.Events:RegisterFrameEventAndCallback("PLAYER_REGEN_ENABLED", function()
            func()
            ADDON.Events:UnregisterFrameEventAndCallback("PLAYER_REGEN_ENABLED", func)
        end, func)
    else
        func()
    end
end

local function initSettings()
    local defaultSettings = {
        ["imports"] = {}
    }

    if TalentUPSavedVariables and not ADDON:IsActive() then
        TalentUPSavedVariables = nil -- cleanup all profiles after reaching max level
    else
        TalentUPSavedVariables = TalentUPSavedVariables or defaultSettings
        ADDON.Settings = TalentUPSavedVariables
    end
end

ADDON.Events:RegisterFrameEventAndCallback("PLAYER_ENTERING_WORLD", function(_, isLogin, isReload)
    if isLogin or isReload then
        initSettings()
        if ADDON:IsActive() then
            hooksecurefunc(C_ClassTalents, "ImportLoadout", function(configID, entries, name, importString)
                if importString and ADDON:IsActive() then
                    local eventHandle
                    eventHandle = ADDON.Events:RegisterFrameEventAndCallbackWithHandle("TRAIT_CONFIG_UPDATED", function()
                        local loadoutID = C_ClassTalents.GetLastSelectedSavedConfigID(PlayerUtil.GetCurrentSpecID())
                        if loadoutID then
                            ADDON.Settings.imports[loadoutID] = importString
                        end

                        eventHandle:Unregister()
                    end, "import-hook")
                end
            end)
            hooksecurefunc(C_ClassTalents, "DeleteConfig", function(configID)
                if ADDON:IsActive() then
                    ADDON.Settings.imports[configID] = nil
                end
            end)
        end
    end
end, "init")