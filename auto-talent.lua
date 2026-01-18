local _, ADDON = ...

function learn()

    local specID = PlayerUtil.GetCurrentSpecID()
    local treeID = C_ClassTalents.GetTraitTreeForSpec(specID)

    local classConfigID = C_ClassTalents.GetActiveConfigID()
    local buildConfigID = C_ClassTalents.GetLastSelectedSavedConfigID(specID)
    local hasPurchases = false

    if C_ClassTalents.GetStarterBuildActive() then
        local nodeID, entryID
        repeat
            nodeID, entryID = C_ClassTalents.GetNextStarterBuildPurchase()
            if nodeID then
                C_Traits.PurchaseRank(classConfigID, nodeID)
                if entryID > 0 then
                    C_Traits.SetSelection(classConfigID, nodeID, entryID)
                end
                hasPurchases = true
            end
        until not nodeID
        if hasPurchases then
            C_ClassTalents.CommitConfig(Constants.TraitConsts.STARTER_BUILD_TRAIT_CONFIG_ID)
        end

    elseif buildConfigID and ADDON.Settings.imports[buildConfigID] then
        local importText = ADDON.Settings.imports[buildConfigID]
	    local importStream = ExportUtil.MakeImportDataStream(importText)
        ClassTalentImportExportMixin:ReadLoadoutHeader(importStream)
        local loadoutContent = ClassTalentImportExportMixin:ReadLoadoutContent(importStream, treeID)

        local heroNodeID = nil
        if not C_ClassTalents.GetActiveHeroTalentSpec() then
            local subTreeIDs, requiredPlayerLevel = C_ClassTalents.GetHeroTalentSpecsForClassSpec(classConfigID, speccID)
            if requiredPlayerLevel >= UnitLevel("player") then

                local info =  C_Traits.GetSubTreeInfo(classConfigID, subTreeIDs[1])
                for _, nodeID in ipairs(info.subTreeSelectionNodeIDs) do
                    local nodeInfo = C_Traits.GetNodeInfo(classConfigID, nodeID)
                    if nodeInfo.entryIDs then
                        heroNodeID = nodeID
                    end
                end
            end
        end

        local treeNodes = C_Traits.GetTreeNodes(treeID)
        for i, nodeID in ipairs(treeNodes) do
            local loadoutNode = loadoutContent[i]
            if loadoutNode.isNodeSelected then
                local treeNode = C_Traits.GetNodeInfo(classConfigID, nodeID)

                if (heroNodeID and nodeID == heroNodeID) or (treeNode.ID and treeNode.canPurchaseRank and treeNode.isAvailable) then
                    local entryID = nil
                    if loadoutNode.isChoiceNode and loadoutNode.choiceNodeSelection then
                        entryID = treeNode.entryIDs[loadoutNode.choiceNodeSelection]
                    elseif (treeNode.activeEntry) then
                        entryID = treeNode.activeEntry.entryID
                    end
                    if not entryID then
                        entryID = treeNode.entryIDs[1]
                    end

                    C_Traits.PurchaseRank(classConfigID, nodeID)
                    if loadoutNode.isChoiceNode then
                        C_Traits.SetSelection(classConfigID, nodeID, entryID)
                    end
                    hasPurchases = true
                end
            end
        end
        if hasPurchases then
            C_ClassTalents.CommitConfig(buildConfigID)
            C_ClassTalents.SaveConfig(buildConfigID)
        end
    end
end

ADDON.Events:RegisterFrameEventAndCallback("PLAYER_LEVEL_UP", function()
    C_Timer.After(0.5, function()
        ADDON:RunWhenOutOfCombat(learn)
    end)
end, "levelup")