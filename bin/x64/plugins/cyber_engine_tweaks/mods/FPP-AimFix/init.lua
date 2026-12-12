--CoreVariables
local Player = nil
local DefaultConfig = {
    Debounce = 0.5,
    EQUIPMENT_EX_SLOTS  = {
    ["OutfitSlots.Head"] = true,
    ["OutfitSlots.Balaclava"] = true,
    ["OutfitSlots.Mask"] = true,
    ["OutfitSlots.Glasses"] = true,
    ["OutfitSlots.Eyes"] = true,
    ["OutfitSlots.EyeLeft"] = true,
    ["OutfitSlots.EyeRight"] = true,
    ["OutfitSlots.Wreath"] = true,
    ["OutfitSlots.EarLeft"] = true,
    ["OutfitSlots.EarRight"] = true,
    ["OutfitSlots.Neckwear"] = true,
    ["OutfitSlots.NecklaceTight"] = true,
    ["OutfitSlots.NecklaceShort"] = true,
    ["OutfitSlots.NecklaceLong"] = true,
    ["OutfitSlots.TorsoUnder"] = true,
    ["OutfitSlots.TorsoInner"] = false,
    ["OutfitSlots.TorsoMiddle"] = false,
    ["OutfitSlots.TorsoOuter"] = false,
    ["OutfitSlots.TorsoAux"] = false,
    ["OutfitSlots.Back"] = false,
    ["OutfitSlots.Waist"] = false,
    ["OutfitSlots.ShoulderLeft"] = false,
    ["OutfitSlots.ShoulderRight"] = false,
    ["OutfitSlots.ElbowLeft"] = false,
    ["OutfitSlots.ElbowRight"] = false,
    ["OutfitSlots.WristLeft"] = false,
    ["OutfitSlots.WristRight"] = false,
    ["OutfitSlots.Hands"] = false,
    ["OutfitSlots.HandLeft"] = false,
    ["OutfitSlots.HandRight"] = false,
    ["OutfitSlots.HandPropLeft"] = false,
    ["OutfitSlots.HandPropRight"] = false,
    ["OutfitSlots.FingersLeft"] = false,
    ["OutfitSlots.FingersRight"] = false,
    ["OutfitSlots.FingernailsLeft"] = false,
    ["OutfitSlots.FingernailsRight"] = false,
    ["OutfitSlots.LegsInner"] = false,
    ["OutfitSlots.LegsMiddle"] = false,
    ["OutfitSlots.LegsOuter"] = false,
    ["OutfitSlots.ThighLeft"] = false,
    ["OutfitSlots.ThighRight"] = false,
    ["OutfitSlots.KneeLeft"] = false,
    ["OutfitSlots.KneeRight"] = false,
    ["OutfitSlots.AnkleLeft"] = false,
    ["OutfitSlots.AnkleRight"] = false,
    ["OutfitSlots.Feet"] = false,
    ["OutfitSlots.ToesLeft"] = false,
    ["OutfitSlots.ToesRight"] = false,
    ["OutfitSlots.ToenailsLeft"] = false,
    ["OutfitSlots.ToenailsRight"] = false,
    ["OutfitSlots.BodyUnder"] = false,
    ["OutfitSlots.BodyInner"] = false,
    ["OutfitSlots.BodyMiddle"] = false,
    ["OutfitSlots.BodyOuter"] = false
    }
}
local Config = {EQUIPMENT_EX_SLOTS = {}}
local ACTIVE_CLOTHING = {} --StoredClothing

local OverlayOpen = false
local WeaponDrawn = false
local AccessoriesActive = true
local ManualOverride = false

local Timer = 0
local Curr = false

--SavesConfiguration
local function SaveConfig() --Simple function to save the config table
    local ConfigFile = io.open("Config.json", "w")
    
    if ConfigFile ~= nil then
        ConfigFile:write(json.encode(Config))
        ConfigFile:close()
    end

end

--LoadConfiguration
local function LoadConfig() --Another simple function to load the config table
    local ConfigFile = io.open("Config.json", "r")
    if ConfigFile == nil then return end
    local fileContent = ConfigFile:read("*a")
    ConfigFile:close()

    local Fine, LoadedData = pcall(json.decode, fileContent)
    if Fine and type(LoadedData) == "table" then
        
        if type(LoadedData.Debounce) == "number" then Config.Debounce = LoadedData.Debounce end
        if type(LoadedData.EQUIPMENT_EX_SLOTS) == "table" then
            for SlotName,Active in pairs(LoadedData.EQUIPMENT_EX_SLOTS) do
                Config.EQUIPMENT_EX_SLOTS[SlotName] = Active
            end
        end

    end

end

--ResetsConfig
local function ResetConfig(resetType) --Populates the config table and can be used to reset values to default.

    if resetType == "Debounce" or resetType == "Startup" then
       Config.Debounce = DefaultConfig.Debounce

    end

    if resetType == "Slots" or resetType == "Startup" then
        for SlotName, Active in pairs(DefaultConfig.EQUIPMENT_EX_SLOTS) do
            Config.EQUIPMENT_EX_SLOTS[SlotName] = DefaultConfig.EQUIPMENT_EX_SLOTS[SlotName]
        end
    end

    if resetType ~= "Startup" then
        SaveConfig()
    end

end

--OnInit Event
registerForEvent('onInit', function() --Runs once the mod is loaded
    ResetConfig("Startup")
    LoadConfig()

    --Prints that the game is loaded
    print("[FPP AimFix] Mod loaded Successfully!")

end)

--OnDraw Event
registerForEvent('onDraw', function()
    if not OverlayOpen then return end --If CET window isn't open then ignore

    ImGui.SetNextWindowSize(500, 200, ImGuiCond.FirstUseEver) --Set starting size
    ImGui.SetNextWindowSizeConstraints(500, 200, 9999, 9999) --Set size contraints
    if ImGui.Begin("FPP Aim Fix") then --Creates window

        ImGui.Text("Holster Delay")
        ImGui.Separator()
        ImGui.TextDisabled("Recommend keeping this at 0.5")
        ImGui.SetNextItemWidth(-1)
        Value, Used = ImGui.SliderFloat("##HolsterDelay", Config.Debounce, 0.0, 2.0, "%.2f") --Slider to determine the holster delay. (Me personally I'd keep it at about 0.5 but idk maybe some of you will want this feature?)
        if Used == true then
            Config.Debounce = Value
            SaveConfig()
        end

        if ImGui.Button("Reset to Default##Debounce", -1, 50) then
            ResetConfig("Debounce")
        end

        ImGui.Dummy(0, 15)

        ImGui.Text("Customise Slots")
        ImGui.Separator()
        ImGui.TextDisabled("By default it only hides head accessories.")
        ImGui.TextDisabled("WARNING: if you select to have more than the default slots get unequipped then please be aware that it can take some time for the game to update and re-equip them after holstering.")

        if ImGui.Button("All On/Off", ImGui.GetContentRegionAvail() * 0.15, 50) then
            Curr = not Curr

            for SlotName, Active in pairs(Config.EQUIPMENT_EX_SLOTS) do
                Config.EQUIPMENT_EX_SLOTS[SlotName] = Curr
            end

            SaveConfig()

        end
        ImGui.SameLine()
        if ImGui.Button("Reset to Default##Slots", -1, 50) then
            ResetConfig("Slots")
        end

        ImGui.BeginChild("SlotList", 0, 0, true)
        local SortedSlots = {}

        for SlotName,_ in pairs(Config.EQUIPMENT_EX_SLOTS) do
            table.insert(SortedSlots, SlotName)
        end

        local function CompareFunction(a,b)
            if Config.EQUIPMENT_EX_SLOTS[a] ~= Config.EQUIPMENT_EX_SLOTS[b] then
                return Config.EQUIPMENT_EX_SLOTS[a]
            else
                return a<b
            end
        end
        
        table.sort(SortedSlots, CompareFunction)

        for _,SlotName in ipairs(SortedSlots) do --Loops through all Equipment-Ex slots add creates them a checkbox
            local Active = Config.EQUIPMENT_EX_SLOTS[SlotName]
            Value, Used = ImGui.Checkbox(SlotName, Active)

            if Used == true then
                Config.EQUIPMENT_EX_SLOTS[SlotName] = Value --If checked or unchecked update the value in the array
                SaveConfig()
            end

        end        

        ImGui.EndChild()

    end

    ImGui.End()

end)

registerForEvent('onOverlayOpen', function()
    OverlayOpen = true
end)

registerForEvent('onOverlayClose', function()
    OverlayOpen = false
end)

--HideAccessories Function
local function HideAccessories() --When fired it wil hide accessories

    for SlotName,Active in pairs(Config.EQUIPMENT_EX_SLOTS) do --Loops through all the Equipment-Ex slots
        local ItemInSlot = Game.GetTransactionSystem():GetItemInSlot(Player, TweakDBID.new(SlotName)) --Grabs the item in the specified slot
        
        if ItemInSlot ~= nil and Active == true then --If there is an item then continue
            local ConvertedItemID = ItemInSlot:GetItemID() --The ID of the item in the slot
            local ReadableItemID = TDBID.ToStringDEBUG(ItemID.GetTDBID(ConvertedItemID)) --Convert the item ID to something actually readable
            local StoredValue = {Slot = SlotName, Clothing = ReadableItemID} --Short table to store item's ID and active slot

            table.insert(ACTIVE_CLOTHING, StoredValue) --Inserts the table to be used when re-equipping
            EquipmentEx.UnequipSlot(SlotName) --Unequips the slot

        end

    end

    AccessoriesActive = false

end

--ShowAccessories Function
local function ShowAccessories() --When fired it will show accessories

    for _,v in ipairs(ACTIVE_CLOTHING) do --Loops through and readds all the clothing to the correct slot
        EquipmentEx.EquipItem(v.Clothing, v.Slot)
    end

    ACTIVE_CLOTHING = {}
    AccessoriesActive = true

end

--RegisterInput Event
registerInput("ManualOverride_Accessories", "Manually Hide Accessories", function(keypress)
    
    if keypress then
        ManualOverride = not ManualOverride --Sets to manualOverride to force a specific accessory state
    end

end)

--OnUpdate Event
registerForEvent('onUpdate', function(delta)
    Player = Game.GetPlayer()
    if Player == nil then return end
    WeaponDrawn = Game.GetActiveWeapon(Player) --Wether or not a weapon is drawn

    if not WeaponDrawn and not ManualOverride and not AccessoriesActive then --If no weapon is drawn and there is no accessories currently active, re add them all.
        Timer = Timer + delta --Slight delay to prevent clothting filckering when switching weapon
        if Timer >= Config.Debounce then
            AccessoriesActive = true
            Timer = 0

            ShowAccessories()
        end

    elseif WeaponDrawn or ManualOverride then --If weapon is drawn and there are accessories active then, unequip them.
        Timer = 0

        if AccessoriesActive then
            HideAccessories()
        end

    end

end)
