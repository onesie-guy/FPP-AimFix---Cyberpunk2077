--[[ 
    Hey!
    If you're reading this then you for some reason decided to look through my code. Enjoy reading it I guess.
    I'm really bad at adding comments but I tried to get into the habit of it for this project.
]]

--CoreVariables
local Player = nil --Player Value starts nil to be added later on.
local Shared = {EnableMod = true, GunOnly = false, InVehicle = false} --Core values used by my compatibility patches to enable/disable this on based on tpp control
local DefaultConfig = { --DefaultConfig holding all the default values
    Debounce = 0.5, --The default vaue for the Holster Delay
    VehicleConfig = {["HideInVehicle"] = true, ["HideInFPPOnly"] = true}, --Configs for vehicle use
    EQUIPMENT_EX_SLOTS  = { --All equipment-Ex slots (these took awhile to write especially since I am terrible at spelling.)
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
    ["OutfitSlots.TorsoUnder"] = false,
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
local Config = {VehicleConfig = {}, EQUIPMENT_EX_SLOTS = {}} --This is an empty config that gets populated with any saved config files when the mod loads.
local ACTIVE_CLOTHING = {} --This is a basic table that hold the actively equipped items and what slot they're in before being unequipped upon drawing a weapon.
local CurrBackpack = {} --A temporary table that gets populated with all of V's backpack items just before reequipping.
local CleanupQueue = {} --A list of any items in V's stash that would have been duplicated upon reequipping.

--Basic variables that get used later on.
local OverlayOpen = false
local WeaponDrawn = false
local AccessoriesActive = true
local ManualOverride = false --This determines whether or not to run the autmatic unequipping of clothing

local Timer = 0
local Timer2 = 0.05 --A short delay used to ensure the game spawns duplicate items before the script removes them after requipping.
local Curr = false




--SavesConfiguration
local function SaveConfig() --Simple function to save the config table so any settings carry over to a new session
    local ConfigFile = io.open("Config.json", "w")
    
    if ConfigFile ~= nil then
        ConfigFile:write(json.encode(Config))
        ConfigFile:close()
    end

end

--LoadConfiguration
local function LoadConfig() --Another simple function to load the config table to ensure the settings carry
    local ConfigFile = io.open("Config.json", "r")
    if ConfigFile == nil then return end
    local fileContent = ConfigFile:read("*a")
    ConfigFile:close()

    local Fine, LoadedData = pcall(json.decode, fileContent) --Why make sure your code actually works when you can just wrap it in a pcall, am I right?
    if Fine and type(LoadedData) == "table" then
        
        if type(LoadedData.Debounce) == "number" then Config.Debounce = LoadedData.Debounce end
        if type(LoadedData.VehicleConfig) == "table" then
            for Setting,Active in pairs(LoadedData.VehicleConfig) do
                Config.VehicleConfig[Setting] = Active
            end
        end
        if type(LoadedData.EQUIPMENT_EX_SLOTS) == "table" then
            for SlotName,Active in pairs(LoadedData.EQUIPMENT_EX_SLOTS) do
                Config.EQUIPMENT_EX_SLOTS[SlotName] = Active
            end
        end

    end

end

--ResetsConfig
local function ResetConfig(resetType) --If one of the reset to default buttons get clicked this function runs

    if resetType == "Debounce" or resetType == "Startup" then --This determines which button was clicked
       Config.Debounce = DefaultConfig.Debounce --Replaces the saved debounce value with the default value from DefaultConfig
    end

    if resetType == "VehicleConfig" or resetType == "Startup" then --Determines which button was clicked
        for Setting,_ in pairs(DefaultConfig.VehicleConfig) do --This loops through any VehicleConfig settings and changes the values to the default ones
            Config.VehicleConfig[Setting] = DefaultConfig.VehicleConfig[Setting]
        end
    end

    if resetType == "Slots" or resetType == "Startup" then --Determines which button was clicked
        for SlotName,_ in pairs(DefaultConfig.EQUIPMENT_EX_SLOTS) do --This loops through all the equipment-Ex slots and changes their value to the default one
            Config.EQUIPMENT_EX_SLOTS[SlotName] = DefaultConfig.EQUIPMENT_EX_SLOTS[SlotName]
        end
    end

    if resetType ~= "Startup" then --If this isn't running upon startup then it saves the config
        SaveConfig()
    end

end

--HideAccessories Function
local function HideAccessories() --Upon firing this function it will...

    for SlotName,Active in pairs(Config.EQUIPMENT_EX_SLOTS) do --Loops through all the Equipment-Ex slots grabbing the name of the slot and whether it is active or not
        local ItemInSlot = Game.GetTransactionSystem():GetItemInSlot(Player, TweakDBID.new(SlotName)) --Gets the name of the item in the slot
        
        if ItemInSlot ~= nil and Active == true then --checks if the item actually exists and, if it does, checks if it is destined to be hidden or not based on config
            local ConvertedItemID = ItemInSlot:GetItemID() --Gets the ID of the item
            local ReadableItemID = TDBID.ToStringDEBUG(ItemID.GetTDBID(ConvertedItemID)) --Convert the item ID to something actually readable
            local StoredValue = {Slot = SlotName, Clothing = ReadableItemID} --Short table to store item's ID and active slot to make it easier to pass later on

            table.insert(ACTIVE_CLOTHING, StoredValue) --Adds the stored Value table created above to the ActiveClothing table near the top of the script.
            EquipmentEx.UnequipSlot(SlotName) --Finally unequips the slot

        end

    end

    AccessoriesActive = false --Changes the value to false so the rest of the script knows the accessories are hidden

end

--ShowAccessories Function
local function ShowAccessories() --Upon firing this function will...
    local Retrieved, ItemList = Game.GetTransactionSystem():GetItemList(Player) --Retrieves V's backback items
    CurrBackpack = {} --Resets CurrBackpack to be empty.

    if Retrieved == true then --If it's able to retrieve the item list then...
        for _,Item in ipairs(ItemList) do --Loop through all items inside V's backpack..
            local ReadableItemID = TDBID.ToStringDEBUG(ItemID.GetTDBID(Item:GetID())) --Converts each item into a readable ID
            CurrBackpack[ReadableItemID] = true --Adds the item to the CurrBackpack table.
        end
    end

    for _,v in ipairs(ACTIVE_CLOTHING) do --Loops through all the slots under the ActiveClothing table near the top of the script
        EquipmentEx.EquipItem(v.Clothing, v.Slot) --Reequips the item using its name and the slot it was in before being unequipped

        if not CurrBackpack[v.Clothing] then --If the clothing item doesn't exists in the CurrBackup table then add it.
            CleanupQueue[v.Clothing] = true
            Timer2 = 0 --Resets short delay timer to ensure duplicate items have time to load.
        end

    end

    ACTIVE_CLOTHING = {} --Resets the ActiveClothing table to be empty.
    AccessoriesActive = true --Updates the value so the rest of the script knows clohting is being shown

end




--OnInit Event
registerForEvent('onInit', function() --Runs once the mod is loaded
    ResetConfig("Startup") --This resets the config to the default value, populating the blank config
    LoadConfig() --This loads any saved config is there is some

    --Prints that the game is loaded
    print("[FPP AimFix] Mod loaded Successfully!")

end)

--OnDraw Event
registerForEvent('onDraw', function()
    if not OverlayOpen then return end --If CET window isn't open then ignore this whole section

    ImGui.SetNextWindowSize(500, 200, ImGuiCond.FirstUseEver) --Set starting size
    ImGui.SetNextWindowSizeConstraints(500, 200, 9999, 9999) --Set size contraints
    if ImGui.Begin("FPP Aim Fix") then --Creates window

        --I'm too lazy to go line by line but most of this is just layout design of the CET window.
        ImGui.Text("Holster Delay")
        ImGui.Separator()
        ImGui.TextDisabled("Recommend keeping this at 0.5")
        ImGui.SetNextItemWidth(-1)
        Value, Used = ImGui.SliderFloat("##HolsterDelay", Config.Debounce, 0.0, 2.0, "%.2f") --Slider to determine the holster delay. (Me personally I'd keep it at about 0.5 but idk maybe some of you will want this feature?)
        if Used == true then --Runs when the slider is being moved
            Config.Debounce = Value --Changes the config's debounce value
            SaveConfig() --Saves the new value
        end

        if ImGui.Button("Reset to Default##Debounce", -1, 50) then
            ResetConfig("Debounce")
        end

        ImGui.Dummy(0, 15)

        ImGui.Text("Vehicle Preferences")
        ImGui.Separator()

        Value, Used = ImGui.Checkbox("Hide In Vehicles", Config.VehicleConfig.HideInVehicle)
        if Used == true then --Runs when the state changed. (when the checkbox gets clicked)
            Config.VehicleConfig.HideInVehicle = Value --Updates the config to the new value
            SaveConfig() --Saves the config
        end

        if Config.VehicleConfig.HideInVehicle == true then --Hides the option for 'Only in FPP' if the main vehicle option is disabled. No point keeping it around if it's useless
            Value, Used = ImGui.Checkbox("Hide only in FPP", Config.VehicleConfig.HideInFPPOnly)
            if Used == true then --Runs when the state changed. (when the checkbox gets clicked)
                Config.VehicleConfig.HideInFPPOnly = Value --Updates the config to the new value
                SaveConfig() --Saves the config
            end
        end
        
        ImGui.Dummy(0, 15)

        ImGui.Text("Customise Slots")
        ImGui.Separator()
        ImGui.TextDisabled("By default it only hides head accessories.")
        ImGui.TextDisabled("WARNING: if you select to have more than the default slots get unequipped then please be aware that it can take some time for the game to update and re-equip them after holstering.")

        if ImGui.Button("All On/Off", ImGui.GetContentRegionAvail() * 0.15, 50) then --I added this button to make it easier to turn them all on or off easier
            Curr = not Curr --This just changes the curr value to either true or false depending on how many time the button was clicked

            for SlotName, Active in pairs(Config.EQUIPMENT_EX_SLOTS) do --Loops through the whole equipment-Ex slots and either sets them to true or false based on the curr value
                Config.EQUIPMENT_EX_SLOTS[SlotName] = Curr
            end

            SaveConfig() --Svaes the new values to the config

        end
        ImGui.SameLine()
        if ImGui.Button("Reset to Default##Slots", -1, 50) then
            ResetConfig("Slots")
        end

        ImGui.BeginChild("SlotList", 0, 0, true)
        local SortedSlots = {}

        for SlotName,_ in pairs(Config.EQUIPMENT_EX_SLOTS) do --This goes and adds all the equipment-Ex slots to the sortedslots tabe above
            table.insert(SortedSlots, SlotName)
        end

        local function CompareFunction(a,b) --A small function to order the slot checkboxes based on if they're enabled or not
            if Config.EQUIPMENT_EX_SLOTS[a] ~= Config.EQUIPMENT_EX_SLOTS[b] then
                return Config.EQUIPMENT_EX_SLOTS[a]
            else
                return a<b
            end
        end
        
        table.sort(SortedSlots, CompareFunction) --Sorts the table with the new order

        for _,SlotName in ipairs(SortedSlots) do --Loops through all Equipment-Ex slots and creates them a checkbox
            local Active = Config.EQUIPMENT_EX_SLOTS[SlotName]
            Value, Used = ImGui.Checkbox(SlotName, Active)

            if Used == true then --Runs when the state changed. (when the checkbox gets clicked)
                Config.EQUIPMENT_EX_SLOTS[SlotName] = Value --Updates the config to the new value
                SaveConfig() --Saves the config
            end

        end        

        ImGui.EndChild()

    end

    ImGui.End()

end)

--These two function just check when the CET overlay is opened and changes the variable at the top of the script.
registerForEvent('onOverlayOpen', function()
    OverlayOpen = true
end)

registerForEvent('onOverlayClose', function()
    OverlayOpen = false
end)

--RegisterInput Event
registerInput("ManualOverride_Accessories", "Manually Hide Accessories", function(keypress) --Adds the manual override button
    
    if keypress then
        ManualOverride = not ManualOverride --Sets to manualOverride to force hide the chosen accessories
    end

end)

--OnUpdate Event
registerForEvent('onUpdate', function(delta) --Runs evry frame
    Player = Game.GetPlayer() --Updates the Player variable to the actual player now that they've loaded
    if Player == nil then return end --Ends the function early if the player does not yet exist

    WeaponDrawn = Game.GetActiveWeapon(Player) --This determines if a weapon is drawn or not
    Shared.InVehicle = VehicleComponent.IsMountedToVehicle(Player) --This determines if V is in a vehicle or not

    --CleanupLogic to prevent duplicated stah items
    if next(CleanupQueue) ~= nil then Timer2 = Timer2 + delta end --If the cleanupQueue table isn't empty then continue the timer.
    if Timer2 >= 0.05 and next(CleanupQueue) ~= nil then --Once the timer hits 0.05 and the cleanupQueue table isn't empty...
        local Retrieved, List = Game.GetTransactionSystem():GetItemList(Player) --Retrvieves V's current backpack
        Timer2 = 0 --Resets the timer

        if Retrieved == true then --If the backpack was able to retrieved then...
            for _,Item in ipairs(List) do --Loop through every item in the backpack.
                local ReadableItemID = TDBID.ToStringDEBUG(ItemID.GetTDBID(Item:GetID())) --Convert the item into a readable ID
                if CleanupQueue[ReadableItemID] then --Check if the item is inside the cleanupQueue. If it is then it was a duplicated item that came from the stash.
                    Game.GetTransactionSystem():RemoveItem(Player, Item:GetID(), 1) --Remove the duplicate item from the backpack.
                    CleanupQueue[ReadableItemID] = nil --Remove the item from the cleanupQueue table.
                end
            end
        end

    end

    --Hide/ShowAccessories Logic
    if Shared.InVehicle == false then --If V isn't in a vehicle then just run the code as usual

        if not WeaponDrawn and not ManualOverride and not AccessoriesActive then --Makes sure all triggers aren't true
            Timer = Timer + delta --Slight delay to prevent clothting filckering when switching weapon

            if Timer >= Config.Debounce then --Checks the current delay time against the sliderDelay value in the config
                AccessoriesActive = true --Sets to true so the rest of the script knows clothing is being shown
                Timer = 0 --Resets the timer to 0
                ShowAccessories() --Fires the function to re-equip accesories
            end

        elseif (WeaponDrawn or ManualOverride) then

            if Shared.EnableMod == true then
                Timer = 0 --Sets timer to 0

                if AccessoriesActive then --Makes sure it only runs is accessories are active
                    HideAccessories() --Fires the function to hide the accessories
                end
            
            elseif Shared.EnableMod == false then

                if Shared.GunOnly == true and not WeaponDrawn:IsMelee() then
                    Timer = 0 --Sets timer to 0

                    if AccessoriesActive then --Makes sure it only runs is accessories are active
                        HideAccessories() --Fires the function to hide the accessories
                    end
                    
                elseif Shared.GunOnly == true and WeaponDrawn:IsMelee() and not ManualOverride then
                    Timer = Timer + delta --Slight delay to prevent clothting filckering when switching weapon
                    if Timer >= Config.Debounce then --Checks the current delay time against the sliderDelay value in the config
                        AccessoriesActive = true --Sets to true so the rest of the script knows clothing is being shown
                        Timer = 0 --Resets the timer to 0

                        ShowAccessories() --Fires the function to re-equip accesories
                    end

                end

            end

        end

    elseif Shared.InVehicle == true then --If V is in a vehicle then...
        local Vehicle = Game.GetMountedVehicle(Player) --Grabs the current vehicle V is in
        if Vehicle == nil then return end --If there is not vehicle then assume V isn't inside a vehicle and don't do anything

        local CurrPerspective =  Vehicle:GetCameraManager():GetActivePerspective() --Grabs the current camera perspective in the vehicle
        local Perspective = tostring(CurrPerspective):match(":%s*(%a+)%s*%((%d+)%)") --Imma be honest. I don't know what half these symbols do I had to look this up. Essentially it cuts down the string returned by CurrPerspective to be just the 'FPP, TPPClose, TPPFar, etc' and the folwing number

        if Perspective == "FPP" and (Config.VehicleConfig.HideInVehicle == true or ManualOverride) then --If they're in first person and they want to hide accessories in vehicles then...
            Timer = 0 --Reset the delay timer to 0. Not really needed but to be safe I added it.

            if AccessoriesActive then --Aslong as accessories aren't already hidden then hide them.
                HideAccessories()
            end

        elseif Perspective ~= nil then --If they aren't in first person we can assume they're in third person. So...
            
            if Config.VehicleConfig.HideInVehicle == true then --Check if they want to hide accessories in a vehicle.
                
                if Config.VehicleConfig.HideInFPPOnly == true and not AccessoriesActive and not ManualOverride then --If they only want to hide them in FPP and they aren't already hidden and also aren't hidden manually then...
                    AccessoriesActive = true
                    ShowAccessories() --Show accessories

                elseif Config.VehicleConfig.HideInFPPOnly == false or ManualOverride then --If they want to hide accessories both in FPP and TPP then...
                    
                    if AccessoriesActive then --Hide accessories
                        HideAccessories()
                    end

                end
            
            elseif Config.VehicleConfig.HideInVehicle == false and not AccessoriesActive and not ManualOverride then --If they don't want to hide accessories in vehicles and accessories are currently hidden and they aren't manually hidden then...
                AccessoriesActive = true
                ShowAccessories() --Show accessories

            elseif Config.VehicleConfig.HideInVehicle == false and ManualOverride then

                if AccessoriesActive then --Hide accessories
                    HideAccessories()
                end

            end

        end

    end

end)

return Shared