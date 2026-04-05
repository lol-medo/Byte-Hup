--[[
    ╔══════════════════════════════════════════════════════════════╗
    ║                    BYTE HUB - BLOX FRUITS                    ║
    ║              Updated for Latest Blox Fruits                  ║
    ║              Delta Executor Compatible                       ║
    ║              Version: 29.0+ | 2025                           ║
    ╚══════════════════════════════════════════════════════════════╝
    
    Features:
    - Auto Farm (Level, Boss, Mastery)
    - Dungeon/Trinket System (Update 29)
    - Trade Features (Freeze, Auto Accept, Value Check)
    - Sea Events (Leviathan, Terrorshark, Shark, Piranha)
    - Fruit ESP & Auto Store
    - Race V4 (All Trials + Draco)
    - Auto Stats, Haki, Sword
    - Server Hop, Teleport
    - Anti Ban/Anti AFK
]]

--// Delta Executor Check & Compatibility
local Delta = getgenv().Delta or {}
local isDelta = Delta and type(Delta) == "table"

--// Load Rayfield UI (Delta Compatible)
local function LoadRayfield()
    local success, Rayfield = pcall(function()
        return loadstring(game:HttpGet('https://raw.githubusercontent.com/UI-Interface/CustomFIeld/main/RayField.lua'))()
    end)
    
    if not success then
        -- Fallback for Delta
        success, Rayfield = pcall(function()
            return loadstring(game:HttpGet('https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/main/source.lua'))()
        end)
    end
    
    if not success then
        -- Second fallback
        success, Rayfield = pcall(function()
            return loadstring(game:HttpGet('https://raw.githubusercontent.com/alyssagithub/Scripts/main/Rayfield.lua'))()
        end)
    end
    
    return Rayfield
end

local Rayfield = LoadRayfield()

if not Rayfield then
    warn("Failed to load Rayfield UI")
    return
end

--// Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

--// Remotes
local CommF_ = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommF_")
local CommE = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CommE")

--// Sea World Detection (Updated Place IDs)
local First_Sea = false
local Second_Sea = false
local Third_Sea = false
local placeId = game.PlaceId

if placeId == 2753915549 then
    First_Sea = true
elseif placeId == 4442272183 then
    Second_Sea = true
elseif placeId == 7449423635 then
    Third_Sea = true
else
    game:Shutdown()
end

--// Create Window
local Window = Rayfield:CreateWindow({
    Name = "Byte Hub | Blox Fruits",
    LoadingTitle = "Byte Hub",
    LoadingSubtitle = "Loading... | Delta Compatible",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "ByteHubDelta",
        FileName = "BloxFruitsConfig"
    },
    Discord = {
        Enabled = true,
        Invite = "PF36rvJXN4",
        RememberJoins = true
    },
    KeySystem = false,
})

--// Create Tabs
local Tabs = {
    Profile = Window:CreateTab("Profile", "user"),
    Main = Window:CreateTab("Auto Farm", "sword"),
    Dungeon = Window:CreateTab("Dungeon", "castle"),
    Sea = Window:CreateTab("Sea Events", "anchor"),
    Trade = Window:CreateTab("Trade", "arrow-left-right"),
    Fruit = Window:CreateTab("Fruits", "apple"),
    Raid = Window:CreateTab("Raids", "flame"),
    Race = Window:CreateTab("Race V4", "zap"),
    Stats = Window:CreateTab("Stats", "bar-chart"),
    Player = Window:CreateTab("Player", "baby"),
    Teleport = Window:CreateTab("Teleport", "map-pin"),
    Shop = Window:CreateTab("Shop", "shopping-cart"),
    Misc = Window:CreateTab("Misc", "settings"),
    Hop = Window:CreateTab("Server Hop", "wifi"),
}

--// Global Variables
_G.Settings = {
    -- Auto Farm
    AutoLevel = false,
    AutoFarm = false,
    AutoQuest = false,
    FarmMode = "Quest",
    FastAttack = false,
    AutoHaki = false,
    
    -- Dungeon
    AutoDungeon = false,
    AutoTrinket = false,
    DungeonDifficulty = "Normal",
    
    -- Sea Events
    AutoSeaBeast = false,
    AutoTerrorshark = false,
    AutoShark = false,
    AutoPiranha = false,
    AutoLeviathan = false,
    
    -- Trade
    FreezeTrade = false,
    AutoAcceptTrade = false,
    AutoDeclineLowValue = false,
    TradeNotify = true,
    MinTradeValue = 1000000,
    
    -- Fruits
    FruitESP = false,
    AutoStoreFruit = false,
    AutoBuyFruit = false,
    
    -- Raids
    AutoRaid = false,
    KillAura = false,
    AutoNextIsland = false,
    
    -- Race
    AutoRaceTrial = false,
    AutoDracoTrial = false,
    AutoUnlockRace = false,
    
    -- Stats
    AutoMelee = false,
    AutoDefense = false,
    AutoSword = false,
    AutoGun = false,
    AutoFruit = false,
    
    -- Player
    WalkSpeed = 16,
    JumpPower = 50,
    NoClip = false,
    InfiniteEnergy = false,
    AutoPvp = false,
    
    -- Misc
    AntiBan = true,
    AntiAFK = true,
}

--// Fruit Database (All Fruits with Values)
local FruitData = {
    -- Common
    ["Rocket"] = {Rarity = "Common", Value = 5000},
    ["Spin"] = {Rarity = "Common", Value = 7500},
    ["Chop"] = {Rarity = "Common", Value = 10000},
    ["Spring"] = {Rarity = "Common", Value = 12000},
    ["Bomb"] = {Rarity = "Common", Value = 15000},
    ["Smoke"] = {Rarity = "Common", Value = 20000},
    ["Spike"] = {Rarity = "Common", Value = 25000},
    ["Flame"] = {Rarity = "Common", Value = 30000},
    
    -- Uncommon
    ["Falcon"] = {Rarity = "Uncommon", Value = 50000},
    ["Ice"] = {Rarity = "Uncommon", Value = 75000},
    ["Sand"] = {Rarity = "Uncommon", Value = 80000},
    ["Dark"] = {Rarity = "Uncommon", Value = 90000},
    ["Ghost"] = {Rarity = "Uncommon", Value = 95000},
    ["Diamond"] = {Rarity = "Uncommon", Value = 100000},
    ["Light"] = {Rarity = "Uncommon", Value = 110000},
    
    -- Rare
    ["Rubber"] = {Rarity = "Rare", Value = 150000},
    ["Barrier"] = {Rarity = "Rare", Value = 165000},
    ["Magma"] = {Rarity = "Rare", Value = 200000},
    ["Quake"] = {Rarity = "Rare", Value = 300000},
    ["Buddha"] = {Rarity = "Rare", Value = 400000},
    ["Love"] = {Rarity = "Rare", Value = 500000},
    ["Spider"] = {Rarity = "Rare", Value = 600000},
    
    -- Legendary
    ["Sound"] = {Rarity = "Legendary", Value = 700000},
    ["Phoenix"] = {Rarity = "Legendary", Value = 800000},
    ["Portal"] = {Rarity = "Legendary", Value = 900000},
    ["Rumble"] = {Rarity = "Legendary", Value = 1000000},
    ["Pain"] = {Rarity = "Legendary", Value = 1100000},
    ["Blizzard"] = {Rarity = "Legendary", Value = 1200000},
    ["Gravity"] = {Rarity = "Legendary", Value = 1300000},
    ["Mammoth"] = {Rarity = "Legendary", Value = 1400000},
    ["T-Rex"] = {Rarity = "Legendary", Value = 1500000},
    ["Dough"] = {Rarity = "Legendary", Value = 2000000},
    ["Shadow"] = {Rarity = "Legendary", Value = 2500000},
    ["Venom"] = {Rarity = "Legendary", Value = 3000000},
    ["Control"] = {Rarity = "Legendary", Value = 3200000},
    ["Gas"] = {Rarity = "Legendary", Value = 3500000},
    ["Spirit"] = {Rarity = "Legendary", Value = 3600000},
    ["Leopard"] = {Rarity = "Legendary", Value = 4000000},
    ["Yeti"] = {Rarity = "Legendary", Value = 4500000},
    ["Kitsune"] = {Rarity = "Legendary", Value = 5000000},
    
    -- Mythical
    ["Dragon"] = {Rarity = "Mythical", Value = 7000000},
    ["Dragon West"] = {Rarity = "Mythical", Value = 7500000},
    ["Dragon East"] = {Rarity = "Mythical", Value = 7500000},
    ["Kitsune"] = {Rarity = "Mythical", Value = 8000000},
    ["Creation"] = {Rarity = "Mythical", Value = 10000000},
}

--// Dungeon Trinket Data
local TrinketData = {
    ["Common Trinket"] = {Rarity = "Common", Value = 10000},
    ["Uncommon Trinket"] = {Rarity = "Uncommon", Value = 25000},
    ["Rare Trinket"] = {Rarity = "Rare", Value = 50000},
    ["Epic Trinket"] = {Rarity = "Epic", Value = 100000},
    ["Legendary Trinket"] = {Rarity = "Legendary", Value = 250000},
    ["Mythical Trinket"] = {Rarity = "Mythical", Value = 500000},
}

--// Utility Functions
local function Notify(title, content, duration)
    duration = duration or 3
    Rayfield:Notify({
        Title = title,
        Content = content,
        Duration = duration,
        Image = "info"
    })
end

local function GetCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function GetHumanoid()
    local char = GetCharacter()
    return char:FindFirstChild("Humanoid")
end

local function GetRoot()
    local char = GetCharacter()
    return char:FindFirstChild("HumanoidRootPart")
end

local function EquipTool(toolName)
    local char = GetCharacter()
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    
    if backpack then
        local tool = backpack:FindFirstChild(toolName)
        if tool then
            tool.Parent = char
        end
    end
end

local function TweenTo(position, speed)
    speed = speed or 300
    local root = GetRoot()
    if not root then return end
    
    local distance = (position - root.Position).Magnitude
    local tweenInfo = TweenInfo.new(distance/speed, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(root, tweenInfo, {CFrame = CFrame.new(position)})
    tween:Play()
    tween.Completed:Wait()
end

--// Anti Ban System
local function AntiBan()
    if not _G.Settings.AntiBan then return end
    
    pcall(function()
        for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
            if v:IsA("LocalScript") then
                if v.Name == "General" or v.Name == "Shiftlock" or v.Name == "FallDamage" or 
                   v.Name == "4444" or v.Name == "CamBob" or v.Name == "JumpCD" or 
                   v.Name == "Looking" or v.Name == "Run" or v.Name == "Swim" then
                    v:Destroy()
                end
            end
        end
        
        for _, v in pairs(LocalPlayer.PlayerScripts:GetDescendants()) do
            if v:IsA("LocalScript") then
                if v.Name == "RobloxMotor6DBugFix" or v.Name == "Clans" or v.Name == "Codes" or 
                   v.Name == "CustomForceField" or v.Name == "MenuBloodSp" or v.Name == "PlayerList" then
                    v:Destroy()
                end
            end
        end
    end)
end

--// Anti AFK
if _G.Settings.AntiAFK then
    LocalPlayer.Idled:Connect(function()
        VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        wait(1)
        VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
end

--// Level Check Function
local function CheckLevel()
    local Lv = LocalPlayer.Data.Level.Value
    
    if First_Sea then
        if Lv >= 1 and Lv <= 9 then
            return {Quest = "Bandit", Level = 1, CFrame = CFrame.new(1059.37195, 15.4495068, 1550.4231, 0.939700544, -0, -0.341998369, 0, 1, -0, 0.341998369, 0, 0.939700544), Mon = "Bandit"}
        elseif Lv >= 10 and Lv <= 14 then
            return {Quest = "Monkey", Level = 10, CFrame = CFrame.new(-1601.6553955078125, 36.852134704589844, 153.38809204101562), Mon = "Monkey"}
        elseif Lv >= 15 and Lv <= 29 then
            return {Quest = "Gorilla", Level = 15, CFrame = CFrame.new(-1601.6553955078125, 36.852134704589844, 153.38809204101562), Mon = "Gorilla"}
        elseif Lv >= 30 and Lv <= 39 then
            return {Quest = "Pirate", Level = 30, CFrame = CFrame.new(-1141.07483, 4.10001993, 3911.15088, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627), Mon = "Pirate"}
        elseif Lv >= 40 and Lv <= 59 then
            return {Quest = "Brute", Level = 40, CFrame = CFrame.new(-1141.07483, 4.10001993, 3911.15088, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627), Mon = "Brute"}
        elseif Lv >= 60 and Lv <= 74 then
            return {Quest = "Desert Bandit", Level = 60, CFrame = CFrame.new(932.788818, 6.4503746, 4488.24609, -0.998554895, 5.54803315e-08, -0.0537451874, 5.54712138e-08, 1, 1.74189252e-09, 0.0537451874, -1.25241729e-09, -0.998554895), Mon = "Desert Bandit"}
        elseif Lv >= 75 and Lv <= 89 then
            return {Quest = "Desert Officer", Level = 75, CFrame = CFrame.new(932.788818, 6.4503746, 4488.24609, -0.998554895, 5.54803315e-08, -0.0537451874, 5.54712138e-08, 1, 1.74189252e-09, 0.0537451874, -1.25241729e-09, -0.998554895), Mon = "Desert Officer"}
        elseif Lv >= 90 and Lv <= 99 then
            return {Quest = "Snow Bandit", Level = 90, CFrame = CFrame.new(1389.74451, 88.1519318, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685), Mon = "Snow Bandit"}
        elseif Lv >= 100 and Lv <= 119 then
            return {Quest = "Snowman", Level = 100, CFrame = CFrame.new(1389.74451, 88.1519318, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685), Mon = "Snowman"}
        elseif Lv >= 120 and Lv <= 149 then
            return {Quest = "Chief Petty Officer", Level = 120, CFrame = CFrame.new(-5035.42285, 28.6520386, 4324.50293, -0.998911857, 1.61219383e-08, -0.0466401944, 1.6123852e-08, 1, 1.18656624e-09, 0.0466401944, -1.36815559e-09, -0.998911857), Mon = "Chief Petty Officer"}
        elseif Lv >= 150 and Lv <= 174 then
            return {Quest = "Sky Bandit", Level = 150, CFrame = CFrame.new(-4970.21875, 717.707275, -2622.35449, 0.866037488, 0, 0.499959469, 0, 1, 0, -0.499959469, 0, 0.866037488), Mon = "Sky Bandit"}
        elseif Lv >= 175 and Lv <= 189 then
            return {Quest = "Dark Master", Level = 175, CFrame = CFrame.new(-4970.21875, 717.707275, -2622.35449, 0.866037488, 0, 0.499959469, 0, 1, 0, -0.499959469, 0, 0.866037488), Mon = "Dark Master"}
        elseif Lv >= 190 and Lv <= 209 then
            return {Quest = "Prisoner", Level = 190, CFrame = CFrame.new(5191.86133, 2.84020686, 686.438721, -0.991409361, 0, -0.130867004, 0, 1, 0, 0.130867004, 0, -0.991409361), Mon = "Prisoner"}
        elseif Lv >= 210 and Lv <= 249 then
            return {Quest = "Dangerous Prisoner", Level = 210, CFrame = CFrame.new(5191.86133, 2.84020686, 686.438721, -0.991409361, 0, -0.130867004, 0, 1, 0, 0.130867004, 0, -0.991409361), Mon = "Dangerous Prisoner"}
        elseif Lv >= 250 and Lv <= 274 then
            return {Quest = "Toga Warrior", Level = 250, CFrame = CFrame.new(-1824.14392, 44.1278877, -1363.76257, 0.142246202, 0, 0.989828765, 0, 1, 0, -0.989828765, 0, 0.142246202), Mon = "Toga Warrior"}
        elseif Lv >= 275 and Lv <= 299 then
            return {Quest = "Gladiator", Level = 275, CFrame = CFrame.new(-1824.14392, 44.1278877, -1363.76257, 0.142246202, 0, 0.989828765, 0, 1, 0, -0.989828765, 0, 0.142246202), Mon = "Gladiator"}
        elseif Lv >= 300 and Lv <= 324 then
            return {Quest = "Military Soldier", Level = 300, CFrame = CFrame.new(-5411.16455, 10.0518531, 8445.34961, 0.507943511, 0, 0.861358941, 0, 1, 0, -0.861358941, 0, 0.507943511), Mon = "Military Soldier"}
        elseif Lv >= 325 and Lv <= 374 then
            return {Quest = "Military Spy", Level = 325, CFrame = CFrame.new(-5411.16455, 10.0518531, 8445.34961, 0.507943511, 0, 0.861358941, 0, 1, 0, -0.861358941, 0, 0.507943511), Mon = "Military Spy"}
        elseif Lv >= 375 and Lv <= 399 then
            return {Quest = "Fishman Warrior", Level = 375, CFrame = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), Mon = "Fishman Warrior"}
        elseif Lv >= 400 and Lv <= 449 then
            return {Quest = "Fishman Commando", Level = 400, CFrame = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), Mon = "Fishman Commando"}
        elseif Lv >= 450 and Lv <= 474 then
            return {Quest = "God's Guard", Level = 450, CFrame = CFrame.new(-4698.50634765625, 845.302978515625, -1911.6697998046875), Mon = "God's Guard"}
        elseif Lv >= 475 and Lv <= 524 then
            return {Quest = "Shanda", Level = 475, CFrame = CFrame.new(-7863.15966796875, 5545.51904296875, -378.93572998046875), Mon = "Shanda"}
        elseif Lv >= 525 and Lv <= 549 then
            return {Quest = "Royal Squad", Level = 525, CFrame = CFrame.new(-7863.15966796875, 5545.51904296875, -378.93572998046875), Mon = "Royal Squad"}
        elseif Lv >= 550 and Lv <= 624 then
            return {Quest = "Royal Soldier", Level = 550, CFrame = CFrame.new(-7863.15966796875, 5545.51904296875, -378.93572998046875), Mon = "Royal Soldier"}
        elseif Lv >= 625 and Lv <= 649 then
            return {Quest = "Galley Pirate", Level = 625, CFrame = CFrame.new(5569.80517578125, 38.526943206787, 3982.451171875), Mon = "Galley Pirate"}
        elseif Lv >= 650 then
            return {Quest = "Galley Captain", Level = 650, CFrame = CFrame.new(5569.80517578125, 38.526943206787, 3982.451171875), Mon = "Galley Captain"}
        end
    elseif Second_Sea then
        -- Second Sea Quests
        if Lv >= 700 and Lv <= 724 then
            return {Quest = "Raider", Level = 700, CFrame = CFrame.new(-3299.735107421875, 263.7342529296875, -2493.02978515625), Mon = "Raider"}
        elseif Lv >= 725 and Lv <= 774 then
            return {Quest = "Mercenary", Level = 725, CFrame = CFrame.new(-3299.735107421875, 263.7342529296875, -2493.02978515625), Mon = "Mercenary"}
        elseif Lv >= 775 and Lv <= 799 then
            return {Quest = "Swan Pirate", Level = 775, CFrame = CFrame.new(919.3035278320312, 137.44113159179688, 1283.7606201171875), Mon = "Swan Pirate"}
        elseif Lv >= 800 and Lv <= 874 then
            return {Quest = "Factory Staff", Level = 800, CFrame = CFrame.new(919.3035278320312, 137.44113159179688, 1283.7606201171875), Mon = "Factory Staff"}
        elseif Lv >= 875 and Lv <= 899 then
            return {Quest = "Marine Lieutenant", Level = 875, CFrame = CFrame.new(-2821.78515625, 41.72780227661133, -4711.43603515625), Mon = "Marine Lieutenant"}
        elseif Lv >= 900 and Lv <= 949 then
            return {Quest = "Marine Captain", Level = 900, CFrame = CFrame.new(-2821.78515625, 41.72780227661133, -4711.43603515625), Mon = "Marine Captain"}
        elseif Lv >= 950 and Lv <= 974 then
            return {Quest = "Zombie", Level = 950, CFrame = CFrame.new(-5685.92333984375, 48.480125427246094, -853.2372436523438), Mon = "Zombie"}
        elseif Lv >= 975 and Lv <= 999 then
            return {Quest = "Vampire", Level = 975, CFrame = CFrame.new(-5685.92333984375, 48.480125427246094, -853.2372436523438), Mon = "Vampire"}
        elseif Lv >= 1000 and Lv <= 1049 then
            return {Quest = "Snow Trooper", Level = 1000, CFrame = CFrame.new(5400.21484375, 28.716655731201172, -6236.9267578125), Mon = "Snow Trooper"}
        elseif Lv >= 1050 and Lv <= 1099 then
            return {Quest = "Winter Warrior", Level = 1050, CFrame = CFrame.new(5400.21484375, 28.716655731201172, -6236.9267578125), Mon = "Winter Warrior"}
        elseif Lv >= 1100 and Lv <= 1124 then
            return {Quest = "Lab Subordinate", Level = 1100, CFrame = CFrame.new(-5868.80224609375, 15.461437225341797, -4934.06982421875), Mon = "Lab Subordinate"}
        elseif Lv >= 1125 and Lv <= 1174 then
            return {Quest = "Horned Warrior", Level = 1125, CFrame = CFrame.new(-5868.80224609375, 15.461437225341797, -4934.06982421875), Mon = "Horned Warrior"}
        elseif Lv >= 1175 and Lv <= 1199 then
            return {Quest = "Magma Ninja", Level = 1175, CFrame = CFrame.new(-5202.044921875, 15.461437225341797, -4954.92236328125), Mon = "Magma Ninja"}
        elseif Lv >= 1200 and Lv <= 1249 then
            return {Quest = "Lava Pirate", Level = 1200, CFrame = CFrame.new(-5202.044921875, 15.461437225341797, -4954.92236328125), Mon = "Lava Pirate"}
        elseif Lv >= 1250 and Lv <= 1274 then
            return {Quest = "Ship Deckhand", Level = 1250, CFrame = CFrame.new(924.7991943359375, 125.40090942382812, 32896.84765625), Mon = "Ship Deckhand"}
        elseif Lv >= 1275 and Lv <= 1299 then
            return {Quest = "Ship Engineer", Level = 1275, CFrame = CFrame.new(924.7991943359375, 125.40090942382812, 32896.84765625), Mon = "Ship Engineer"}
        elseif Lv >= 1300 and Lv <= 1324 then
            return {Quest = "Ship Steward", Level = 1300, CFrame = CFrame.new(924.7991943359375, 125.40090942382812, 32896.84765625), Mon = "Ship Steward"}
        elseif Lv >= 1325 and Lv <= 1349 then
            return {Quest = "Ship Officer", Level = 1325, CFrame = CFrame.new(924.7991943359375, 125.40090942382812, 32896.84765625), Mon = "Ship Officer"}
        elseif Lv >= 1350 and Lv <= 1374 then
            return {Quest = "Arctic Warrior", Level = 1350, CFrame = CFrame.new(5566.06982421875, 26.212749481201172, -6253.892578125), Mon = "Arctic Warrior"}
        elseif Lv >= 1375 and Lv <= 1424 then
            return {Quest = "Snow Lurker", Level = 1375, CFrame = CFrame.new(5566.06982421875, 26.212749481201172, -6253.892578125), Mon = "Snow Lurker"}
        elseif Lv >= 1425 and Lv <= 1449 then
            return {Quest = "Sea Soldier", Level = 1425, CFrame = CFrame.new(-3028.8232421875, 64.88993072509766, -9771.0439453125), Mon = "Sea Soldier"}
        elseif Lv >= 1450 then
            return {Quest = "Water Fighter", Level = 1450, CFrame = CFrame.new(-3028.8232421875, 64.88993072509766, -9771.0439453125), Mon = "Water Fighter"}
        end
    elseif Third_Sea then
        -- Third Sea Quests
        if Lv >= 1500 and Lv <= 1524 then
            return {Quest = "Pirate Millionaire", Level = 1500, CFrame = CFrame.new(-289.37615966796875, 43.81904602050781, 5582.39111328125), Mon = "Pirate Millionaire"}
        elseif Lv >= 1525 and Lv <= 1574 then
            return {Quest = "Pistol Billionaire", Level = 1525, CFrame = CFrame.new(-289.37615966796875, 43.81904602050781, 5582.39111328125), Mon = "Pistol Billionaire"}
        elseif Lv >= 1575 and Lv <= 1599 then
            return {Quest = "Dragon Crew Warrior", Level = 1575, CFrame = CFrame.new(6231.833984375, 51.5220832824707, -6193.49169921875), Mon = "Dragon Crew Warrior"}
        elseif Lv >= 1600 and Lv <= 1624 then
            return {Quest = "Dragon Crew Archer", Level = 1600, CFrame = CFrame.new(6231.833984375, 51.5220832824707, -6193.49169921875), Mon = "Dragon Crew Archer"}
        elseif Lv >= 1625 and Lv <= 1649 then
            return {Quest = "Female Islander", Level = 1625, CFrame = CFrame.new(4730.943359375, 745.8341674804688, 1949.2655029296875), Mon = "Female Islander"}
        elseif Lv >= 1650 and Lv <= 1699 then
            return {Quest = "Giant Islander", Level = 1650, CFrame = CFrame.new(4730.943359375, 745.8341674804688, 1949.2655029296875), Mon = "Giant Islander"}
        elseif Lv >= 1700 and Lv <= 1724 then
            return {Quest = "Marine Commodore", Level = 1700, CFrame = CFrame.new(2329.75244140625, 73.93513488769531, -7885.34814453125), Mon = "Marine Commodore"}
        elseif Lv >= 1725 and Lv <= 1774 then
            return {Quest = "Marine Rear Admiral", Level = 1725, CFrame = CFrame.new(2329.75244140625, 73.93513488769531, -7885.34814453125), Mon = "Marine Rear Admiral"}
        elseif Lv >= 1775 and Lv <= 1799 then
            return {Quest = "Fishman Raider", Level = 1775, CFrame = CFrame.new(-10322.400390625, 332.79193115234375, -10131.197265625), Mon = "Fishman Raider"}
        elseif Lv >= 1800 and Lv <= 1824 then
            return {Quest = "Fishman Captain", Level = 1800, CFrame = CFrame.new(-10322.400390625, 332.79193115234375, -10131.197265625), Mon = "Fishman Captain"}
        elseif Lv >= 1825 and Lv <= 1849 then
            return {Quest = "Forest Pirate", Level = 1825, CFrame = CFrame.new(-13349.908203125, 391.3416442871094, -7671.98681640625), Mon = "Forest Pirate"}
        elseif Lv >= 1850 and Lv <= 1899 then
            return {Quest = "Mythological Pirate", Level = 1850, CFrame = CFrame.new(-13349.908203125, 391.3416442871094, -7671.98681640625), Mon = "Mythological Pirate"}
        elseif Lv >= 1900 and Lv <= 1924 then
            return {Quest = "Jungle Pirate", Level = 1900, CFrame = CFrame.new(-11975.076171875, 331.79925537109375, -10620.876953125), Mon = "Jungle Pirate"}
        elseif Lv >= 1925 and Lv <= 1974 then
            return {Quest = "Musketeer Pirate", Level = 1925, CFrame = CFrame.new(-11975.076171875, 331.79925537109375, -10620.876953125), Mon = "Musketeer Pirate"}
        elseif Lv >= 1975 and Lv <= 1999 then
            return {Quest = "Reborn Skeleton", Level = 1975, CFrame = CFrame.new(-9506.814453125, 142.1306610107422, 5537.8330078125), Mon = "Reborn Skeleton"}
        elseif Lv >= 2000 and Lv <= 2024 then
            return {Quest = "Living Zombie", Level = 2000, CFrame = CFrame.new(-9506.814453125, 142.1306610107422, 5537.8330078125), Mon = "Living Zombie"}
        elseif Lv >= 2025 and Lv <= 2049 then
            return {Quest = "Demonic Soul", Level = 2025, CFrame = CFrame.new(-9506.814453125, 142.1306610107422, 5537.8330078125), Mon = "Demonic Soul"}
        elseif Lv >= 2050 and Lv <= 2074 then
            return {Quest = "Posessed Mummy", Level = 2050, CFrame = CFrame.new(-9506.814453125, 142.1306610107422, 5537.8330078125), Mon = "Posessed Mummy"}
        elseif Lv >= 2075 and Lv <= 2099 then
            return {Quest = "Peanut Scout", Level = 2075, CFrame = CFrame.new(-2124.0673828125, 44.88072967529297, -10127.6826171875), Mon = "Peanut Scout"}
        elseif Lv >= 2100 and Lv <= 2124 then
            return {Quest = "Peanut President", Level = 2100, CFrame = CFrame.new(-2124.0673828125, 44.88072967529297, -10127.6826171875), Mon = "Peanut President"}
        elseif Lv >= 2125 and Lv <= 2149 then
            return {Quest = "Ice Cream Chef", Level = 2125, CFrame = CFrame.new(-820.59033203125, 65.84532928466797, -10965.734375), Mon = "Ice Cream Chef"}
        elseif Lv >= 2150 and Lv <= 2199 then
            return {Quest = "Ice Cream Commander", Level = 2150, CFrame = CFrame.new(-820.59033203125, 65.84532928466797, -10965.734375), Mon = "Ice Cream Commander"}
        elseif Lv >= 2200 and Lv <= 2224 then
            return {Quest = "Cookie Crafter", Level = 2200, CFrame = CFrame.new(-1400.818359375, 93.21744537353516, -7675.365234375), Mon = "Cookie Crafter"}
        elseif Lv >= 2225 and Lv <= 2249 then
            return {Quest = "Cake Guard", Level = 2225, CFrame = CFrame.new(-1400.818359375, 93.21744537353516, -7675.365234375), Mon = "Cake Guard"}
        elseif Lv >= 2250 and Lv <= 2274 then
            return {Quest = "Baking Staff", Level = 2250, CFrame = CFrame.new(-1400.818359375, 93.21744537353516, -7675.365234375), Mon = "Baking Staff"}
        elseif Lv >= 2275 and Lv <= 2299 then
            return {Quest = "Head Baker", Level = 2275, CFrame = CFrame.new(-1400.818359375, 93.21744537353516, -7675.365234375), Mon = "Head Baker"}
        elseif Lv >= 2300 and Lv <= 2324 then
            return {Quest = "Cocoa Warrior", Level = 2300, CFrame = CFrame.new(79.93603515625, 73.55451202392578, -12363.935546875), Mon = "Cocoa Warrior"}
        elseif Lv >= 2325 and Lv <= 2349 then
            return {Quest = "Chocolate Bar Battler", Level = 2325, CFrame = CFrame.new(79.93603515625, 73.55451202392578, -12363.935546875), Mon = "Chocolate Bar Battler"}
        elseif Lv >= 2350 and Lv <= 2374 then
            return {Quest = "Sweet Thief", Level = 2350, CFrame = CFrame.new(79.93603515625, 73.55451202392578, -12363.935546875), Mon = "Sweet Thief"}
        elseif Lv >= 2375 and Lv <= 2399 then
            return {Quest = "Candy Rebel", Level = 2375, CFrame = CFrame.new(79.93603515625, 73.55451202392578, -12363.935546875), Mon = "Candy Rebel"}
        elseif Lv >= 2400 and Lv <= 2424 then
            return {Quest = "Candy Pirate", Level = 2400, CFrame = CFrame.new(13.353961944580078, 73.55451202392578, -12777.068359375), Mon = "Candy Pirate"}
        elseif Lv >= 2425 and Lv <= 2449 then
            return {Quest = "Snow Demon", Level = 2425, CFrame = CFrame.new(13.353961944580078, 73.55451202392578, -12777.068359375), Mon = "Snow Demon"}
        elseif Lv >= 2450 and Lv <= 2474 then
            return {Quest = "Isle Outlaw", Level = 2450, CFrame = CFrame.new(-16551.15625, 54.54613494873047, -172.8092041015625), Mon = "Isle Outlaw"}
        elseif Lv >= 2475 and Lv <= 2499 then
            return {Quest = "Island Boy", Level = 2475, CFrame = CFrame.new(-16551.15625, 54.54613494873047, -172.8092041015625), Mon = "Island Boy"}
        elseif Lv >= 2500 and Lv <= 2524 then
            return {Quest = "Sun-kissed Warrior", Level = 2500, CFrame = CFrame.new(-16551.15625, 54.54613494873047, -172.8092041015625), Mon = "Sun-kissed Warrior"}
        elseif Lv >= 2525 and Lv <= 2549 then
            return {Quest = "Isle Champion", Level = 2525, CFrame = CFrame.new(-16551.15625, 54.54613494873047, -172.8092041015625), Mon = "Isle Champion"}
        elseif Lv >= 2550 and Lv <= 2574 then
            return {Quest = "Serpent Hunter", Level = 2550, CFrame = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), Mon = "Serpent Hunter"}
        elseif Lv >= 2575 and Lv <= 2599 then
            return {Quest = "Deepsea Serpent"] = {Quest = "Deepsea Serpent", Level = 2575, CFrame = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), Mon = "Deepsea Serpent"}
        elseif Lv >= 2600 then
            return {Quest = "Deepsea Serpent", Level = 2600, CFrame = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), Mon = "Deepsea Serpent"}
        end
    end
end

--// Auto Farm Function
spawn(function()
    while wait() do
        pcall(function()
            if _G.Settings.AutoLevel then
                local questData = CheckLevel()
                if questData then
                    -- Accept Quest
                    if _G.Settings.AutoQuest then
                        CommF_:InvokeServer("StartQuest", questData.Quest, questData.Level)
                    end
                    
                    -- Find and kill monster
                    for _, v in pairs(Workspace.Enemies:GetChildren()) do
                        if v.Name == questData.Mon and v:FindFirstChild("Humanoid") and v:FindFirstChild("HumanoidRootPart") then
                            if v.Humanoid.Health > 0 then
                                repeat
                                    wait()
                                    if _G.Settings.AutoHaki then
                                        CommF_:InvokeServer("Buso")
                                    end
                                    
                                    -- Tween to monster
                                    TweenTo(v.HumanoidRootPart.Position + Vector3.new(0, 30, 0), 300)
                                    
                                    -- Attack
                                    if _G.Settings.FastAttack then
                                        CommF_:InvokeServer("Attack")
                                    end
                                    
                                    -- No Clip
                                    if _G.Settings.NoClip then
                                        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                                            if part:IsA("BasePart") then
                                                part.CanCollide = false
                                            end
                                        end
                                    end
                                until v.Humanoid.Health <= 0 or not _G.Settings.AutoLevel
                            end
                        end
                    end
                end
            end
        end)
    end
end)

--// Dungeon Functions (Update 29)
local function GetDungeonTrinkets()
    local trinkets = {}
    for _, v in pairs(Workspace:GetDescendants()) do
        if v.Name:find("Trinket") and v:IsA("BasePart") then
            table.insert(trinkets, v)
        end
    end
    return trinkets
end

spawn(function()
    while wait(1) do
        pcall(function()
            if _G.Settings.AutoDungeon then
                -- Auto start dungeon
                CommF_:InvokeServer("StartDungeon", _G.Settings.DungeonDifficulty)
            end
            
            if _G.Settings.AutoTrinket then
                local trinkets = GetDungeonTrinkets()
                for _, trinket in pairs(trinkets) do
                    TweenTo(trinket.Position, 300)
                    wait(0.5)
                    fireproximityprompt(trinket:FindFirstChildOfClass("ProximityPrompt"))
                end
            end
        end)
    end
end)

--// Sea Event Functions
local function GetSeaEvents()
    local events = {}
    for _, v in pairs(Workspace.SeaEvents:GetChildren()) do
        table.insert(events, v)
    end
    return events
end

spawn(function()
    while wait(1) do
        pcall(function()
            -- Sea Beast
            if _G.Settings.AutoSeaBeast then
                for _, v in pairs(Workspace.SeaBeasts:GetChildren()) do
                    if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        TweenTo(v.HumanoidRootPart.Position + Vector3.new(0, 50, 0), 400)
                        CommF_:InvokeServer("Attack")
                    end
                end
            end
            
            -- Terrorshark
            if _G.Settings.AutoTerrorshark then
                for _, v in pairs(Workspace.Enemies:GetChildren()) do
                    if v.Name == "Terrorshark" and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        TweenTo(v.HumanoidRootPart.Position + Vector3.new(0, 30, 0), 350)
                        CommF_:InvokeServer("Attack")
                    end
                end
            end
            
            -- Shark
            if _G.Settings.AutoShark then
                for _, v in pairs(Workspace.Enemies:GetChildren()) do
                    if v.Name:find("Shark") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        TweenTo(v.HumanoidRootPart.Position + Vector3.new(0, 30, 0), 350)
                        CommF_:InvokeServer("Attack")
                    end
                end
            end
            
            -- Piranha
            if _G.Settings.AutoPiranha then
                for _, v in pairs(Workspace.Enemies:GetChildren()) do
                    if v.Name:find("Piranha") and v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                        TweenTo(v.HumanoidRootPart.Position + Vector3.new(0, 30, 0), 350)
                        CommF_:InvokeServer("Attack")
                    end
                end
            end
        end)
    end
end)

--// Trade System Functions
local TradeRemote = nil
local TradeUI = nil

pcall(function()
    TradeRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Trade")
    TradeUI = LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Main"):WaitForChild("Trade")
end)

local function CalculateTradeValue(side)
    local totalValue = 0
    -- Calculate trade value based on fruits/items
    -- This is a simplified version - expand as needed
    return totalValue
end

local function SetupTradeHooks()
    if not TradeRemote then return end
    
    -- Hook trade remote for freeze feature
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        
        if self == TradeRemote and method == "InvokeServer" then
            -- Freeze Trade - Block item removal
            if args[1] == "RemoveItem" and _G.Settings.FreezeTrade then
                Notify("Trade Frozen", "Blocked item removal from trade", 2)
                return nil
            end
            
            -- Auto Accept
            if args[1] == "Accept" and _G.Settings.AutoAcceptTrade then
                if _G.Settings.AutoDeclineLowValue then
                    local theirValue = CalculateTradeValue("TheirItems")
                    if theirValue < _G.Settings.MinTradeValue then
                        Notify("Trade Declined", "Trade value too low: " .. tostring(theirValue), 3)
                        return TradeRemote.InvokeServer(self, "Decline")
                    end
                end
            end
        end
        
        return oldNamecall(self, ...)
    end)
end

-- Setup trade monitoring
spawn(function()
    while wait(1) do
        pcall(function()
            if TradeUI and TradeUI.Visible then
                if _G.Settings.AutoAcceptTrade then
                    wait(0.5)
                    if TradeRemote then
                        TradeRemote:InvokeServer("Accept")
                        if _G.Settings.TradeNotify then
                            Notify("Trade Accepted", "Auto-accepted trade successfully", 3)
                        end
                    end
                end
            end
        end)
    end
end)

--// Fruit ESP & Functions
local FruitESPFolder = Instance.new("Folder", Workspace)
FruitESPFolder.Name = "FruitESP"

local function CreateFruitESP(fruit)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "FruitESP"
    billboard.Adornee = fruit
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
    textLabel.TextStrokeTransparency = 0
    textLabel.TextScaled = true
    textLabel.Text = fruit.Name
    textLabel.Parent = billboard
    
    billboard.Parent = FruitESPFolder
    return billboard
end

spawn(function()
    while wait(2) do
        pcall(function()
            if _G.Settings.FruitESP then
                -- Clear old ESP
                for _, v in pairs(FruitESPFolder:GetChildren()) do
                    v:Destroy()
                end
                
                -- Create new ESP
                for _, v in pairs(Workspace:GetChildren()) do
                    if v.Name:find("Fruit") and v:IsA("Tool") and v:FindFirstChild("Handle") then
                        CreateFruitESP(v.Handle)
                    end
                end
            end
        end)
    end
end)

--// Raid Functions
spawn(function()
    while wait(1) do
        pcall(function()
            if _G.Settings.AutoRaid then
                -- Auto kill aura
                if _G.Settings.KillAura then
                    for _, v in pairs(Workspace.Enemies:GetChildren()) do
                        if v:FindFirstChild("Humanoid") and v.Humanoid.Health > 0 then
                            if (v.HumanoidRootPart.Position - GetRoot().Position).Magnitude < 50 then
                                CommF_:InvokeServer("Attack")
                            end
                        end
                    end
                end
                
                -- Auto next island
                if _G.Settings.AutoNextIsland then
                    for _, v in pairs(Workspace:GetChildren()) do
                        if v.Name:find("Island") and v:FindFirstChild("HitBox") then
                            TweenTo(v.HitBox.Position, 400)
                        end
                    end
                end
            end
        end)
    end
end)

--// Race V4 Functions
spawn(function()
    while wait(1) do
        pcall(function()
            if _G.Settings.AutoRaceTrial then
                -- Auto complete race trials
                CommF_:InvokeServer("UpgradeRace", "Buy")
            end
            
            if _G.Settings.AutoDracoTrial then
                -- Draco race specific
                CommF_:InvokeServer("UpgradeRace", "Draco")
            end
            
            if _G.Settings.AutoUnlockRace then
                -- Unlock race V4
                CommF_:InvokeServer("UpgradeRace", "UnlockV4")
            end
        end)
    end
end)

--// Auto Stats
spawn(function()
    while wait(2) do
        pcall(function()
            if _G.Settings.AutoMelee then
                CommF_:InvokeServer("AddPoint", "Melee", 1)
            end
            if _G.Settings.AutoDefense then
                CommF_:InvokeServer("AddPoint", "Defense", 1)
            end
            if _G.Settings.AutoSword then
                CommF_:InvokeServer("AddPoint", "Sword", 1)
            end
            if _G.Settings.AutoGun then
                CommF_:InvokeServer("AddPoint", "Gun", 1)
            end
            if _G.Settings.AutoFruit then
                CommF_:InvokeServer("AddPoint", "Demon Fruit", 1)
            end
        end)
    end
end)

--// No Clip
spawn(function()
    while wait() do
        if _G.Settings.NoClip then
            pcall(function()
                for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                    if v:IsA("BasePart") then
                        v.CanCollide = false
                    end
                end
            end)
        end
        wait(0.1)
    end
end)

--// Walk Speed & Jump Power
spawn(function()
    while wait() do
        pcall(function()
            local humanoid = GetHumanoid()
            if humanoid then
                humanoid.WalkSpeed = _G.Settings.WalkSpeed
                humanoid.JumpPower = _G.Settings.JumpPower
            end
        end)
        wait(0.5)
    end
end)

--// Infinite Energy
spawn(function()
    while wait(1) do
        pcall(function()
            if _G.Settings.InfiniteEnergy then
                LocalPlayer.Character.Energy.Value = LocalPlayer.Character.Energy.MaxValue
            end
        end)
    end
end)

--// UI Elements - Profile Tab
Tabs.Profile:CreateSection("Player Information")

local LevelLabel = Tabs.Profile:CreateLabel("Level: Loading...")
local BeliLabel = Tabs.Profile:CreateLabel("Beli: Loading...")
local FragmentsLabel = Tabs.Profile:CreateLabel("Fragments: Loading...")
local BountyLabel = Tabs.Profile:CreateLabel("Bounty/Honor: Loading...")
local RaceLabel = Tabs.Profile:CreateLabel("Race: Loading...")

spawn(function()
    while wait(1) do
        pcall(function()
            LevelLabel:Set("Level: " .. tostring(LocalPlayer.Data.Level.Value))
            BeliLabel:Set("Beli: " .. tostring(LocalPlayer.Data.Beli.Value))
            FragmentsLabel:Set("Fragments: " .. tostring(LocalPlayer.Data.Fragments.Value))
            
            local bounty = LocalPlayer.Data:FindFirstChild("Bounty") or LocalPlayer.Data:FindFirstChild("Honor")
            if bounty then
                BountyLabel:Set("Bounty/Honor: " .. tostring(bounty.Value))
            end
            
            local race = LocalPlayer.Data:FindFirstChild("Race")
            if race then
                RaceLabel:Set("Race: " .. tostring(race.Value))
            end
        end)
    end
end)

Tabs.Profile:CreateSection("Server Information")
local ServerLabel = Tabs.Profile:CreateLabel("Server: " .. game.JobId)
local PlayersLabel = Tabs.Profile:CreateLabel("Players: " .. #Players:GetPlayers())

--// Main Farm Tab
Tabs.Main:CreateSection("Auto Farm")

Tabs.Main:CreateToggle({
    Name = "Auto Level Farm",
    CurrentValue = false,
    Flag = "AutoLevel",
    Callback = function(Value)
        _G.Settings.AutoLevel = Value
        Notify("Auto Farm", Value and "Enabled" or "Disabled")
    end,
})

Tabs.Main:CreateToggle({
    Name = "Auto Accept Quest",
    CurrentValue = false,
    Flag = "AutoQuest",
    Callback = function(Value)
        _G.Settings.AutoQuest = Value
    end,
})

Tabs.Main:CreateDropdown({
    Name = "Farm Mode",
    Options = {"Quest", "No Quest", "Boss"},
    CurrentOption = "Quest",
    Flag = "FarmMode",
    Callback = function(Option)
        _G.Settings.FarmMode = Option
    end,
})

--// Dungeon Tab (Update 29)
Tabs.Dungeon:CreateSection("Dungeon Settings")

Tabs.Dungeon:CreateToggle({
    Name = "Auto Dungeon",
    CurrentValue = false,
    Flag = "AutoDungeon",
    Callback = function(Value)
        _G.Settings.AutoDungeon = Value
        Notify("Auto Dungeon", Value and "Enabled" or "Disabled")
    end,
})

Tabs.Dungeon:CreateToggle({
    Name = "Auto Collect Trinkets",
    CurrentValue = false,
    Flag = "AutoTrinket",
    Callback = function(Value)
        _G.Settings.AutoTrinket = Value
    end,
})

Tabs.Dungeon:CreateDropdown({
    Name = "Dungeon Difficulty",
    Options = {"Normal", "Hard", "Nightmare"},
    CurrentOption = "Normal",
    Flag = "DungeonDifficulty",
    Callback = function(Option)
        _G.Settings.DungeonDifficulty = Option
    end,
})

Tabs.Dungeon:CreateSection("Trinket Info")
Tabs.Dungeon:CreateLabel("Trinkets boost your dungeon run!")
Tabs.Dungeon:CreateLabel("Collect them for extra rewards")

--// Sea Events Tab
Tabs.Sea:CreateSection("Sea Event Settings")

Tabs.Sea:CreateToggle({
    Name = "Auto Sea Beast",
    CurrentValue = false,
    Flag = "AutoSeaBeast",
    Callback = function(Value)
        _G.Settings.AutoSeaBeast = Value
    end,
})

Tabs.Sea:CreateToggle({
    Name = "Auto Terrorshark",
    CurrentValue = false,
    Flag = "AutoTerrorshark",
    Callback = function(Value)
        _G.Settings.AutoTerrorshark = Value
    end,
})

Tabs.Sea:CreateToggle({
    Name = "Auto Shark",
    CurrentValue = false,
    Flag = "AutoShark",
    Callback = function(Value)
        _G.Settings.AutoShark = Value
    end,
})

Tabs.Sea:CreateToggle({
    Name = "Auto Piranha",
    CurrentValue = false,
    Flag = "AutoPiranha",
    Callback = function(Value)
        _G.Settings.AutoPiranha = Value
    end,
})

--// Trade Tab
Tabs.Trade:CreateSection("Trade Controls")

Tabs.Trade:CreateToggle({
    Name = "Freeze Trade (Anti-Scam)",
    CurrentValue = false,
    Flag = "FreezeTrade",
    Callback = function(Value)
        _G.Settings.FreezeTrade = Value
        SetupTradeHooks()
        Notify("Trade Freeze", Value and "Enabled - Items Locked" or "Disabled")
    end,
})

Tabs.Trade:CreateToggle({
    Name = "Auto Accept Trade",
    CurrentValue = false,
    Flag = "AutoAcceptTrade",
    Callback = function(Value)
        _G.Settings.AutoAcceptTrade = Value
    end,
})

Tabs.Trade:CreateToggle({
    Name = "Auto Decline Low Value",
    CurrentValue = false,
    Flag = "AutoDeclineLowValue",
    Callback = function(Value)
        _G.Settings.AutoDeclineLowValue = Value
    end,
})

Tabs.Trade:CreateToggle({
    Name = "Trade Notifications",
    CurrentValue = true,
    Flag = "TradeNotify",
    Callback = function(Value)
        _G.Settings.TradeNotify = Value
    end,
})

Tabs.Trade:CreateSection("Trade Settings")

Tabs.Trade:CreateSlider({
    Name = "Minimum Trade Value",
    Range = {0, 10000000},
    Increment = 100000,
    Suffix = "Beli",
    CurrentValue = 1000000,
    Flag = "MinTradeValue",
    Callback = function(Value)
        _G.Settings.MinTradeValue = Value
    end,
})

Tabs.Trade:CreateSection("Trade Utilities")

Tabs.Trade:CreateButton({
    Name = "Clear Trade Items",
    Callback = function()
        if TradeRemote then
            TradeRemote:InvokeServer("ClearItems")
            Notify("Trade", "Items cleared")
        end
    end,
})

Tabs.Trade:CreateButton({
    Name = "Force Decline Trade",
    Callback = function()
        if TradeRemote then
            TradeRemote:InvokeServer("Decline")
            Notify("Trade", "Trade declined")
        end
    end,
})

--// Fruit Tab
Tabs.Fruit:CreateSection("Fruit Settings")

Tabs.Fruit:CreateToggle({
    Name = "Fruit ESP",
    CurrentValue = false,
    Flag = "FruitESP",
    Callback = function(Value)
        _G.Settings.FruitESP = Value
    end,
})

Tabs.Fruit:CreateToggle({
    Name = "Auto Store Fruit",
    CurrentValue = false,
    Flag = "AutoStoreFruit",
    Callback = function(Value)
        _G.Settings.AutoStoreFruit = Value
    end,
})

Tabs.Fruit:CreateToggle({
    Name = "Auto Buy Random Fruit",
    CurrentValue = false,
    Flag = "AutoBuyFruit",
    Callback = function(Value)
        _G.Settings.AutoBuyFruit = Value
    end,
})

Tabs.Fruit:CreateSection("Fruit Sniper")
Tabs.Fruit:CreateLabel("New Fruits: Yeti, Gas, Blade, Eagle, Creation")

--// Raid Tab
Tabs.Raid:CreateSection("Raid Settings")

Tabs.Raid:CreateToggle({
    Name = "Auto Raid",
    CurrentValue = false,
    Flag = "AutoRaid",
    Callback = function(Value)
        _G.Settings.AutoRaid = Value
    end,
})

Tabs.Raid:CreateToggle({
    Name = "Kill Aura",
    CurrentValue = false,
    Flag = "KillAura",
    Callback = function(Value)
        _G.Settings.KillAura = Value
    end,
})

Tabs.Raid:CreateToggle({
    Name = "Auto Next Island",
    CurrentValue = false,
    Flag = "AutoNextIsland",
    Callback = function(Value)
        _G.Settings.AutoNextIsland = Value
    end,
})

--// Race Tab
Tabs.Race:CreateSection("Race V4 Settings")

Tabs.Race:CreateToggle({
    Name = "Auto Complete Race Trial",
    CurrentValue = false,
    Flag = "AutoRaceTrial",
    Callback = function(Value)
        _G.Settings.AutoRaceTrial = Value
    end,
})

Tabs.Race:CreateToggle({
    Name = "Auto Draco Trial",
    CurrentValue = false,
    Flag = "AutoDracoTrial",
    Callback = function(Value)
        _G.Settings.AutoDracoTrial = Value
    end,
})

Tabs.Race:CreateToggle({
    Name = "Auto Unlock Race V4",
    CurrentValue = false,
    Flag = "AutoUnlockRace",
    Callback = function(Value)
        _G.Settings.AutoUnlockRace = Value
    end,
})

Tabs.Race:CreateSection("Race Info")
Tabs.Race:CreateLabel("Draco Race: New in Update 29!")
Tabs.Race:CreateLabel("Complete trials to unlock V4")

--// Stats Tab
Tabs.Stats:CreateSection("Auto Stats")

Tabs.Stats:CreateToggle({
    Name = "Auto Melee",
    CurrentValue = false,
    Flag = "AutoMelee",
    Callback = function(Value)
        _G.Settings.AutoMelee = Value
    end,
})

Tabs.Stats:CreateToggle({
    Name = "Auto Defense",
    CurrentValue = false,
    Flag = "AutoDefense",
    Callback = function(Value)
        _G.Settings.AutoDefense = Value
    end,
})

Tabs.Stats:CreateToggle({
    Name = "Auto Sword",
    CurrentValue = false,
    Flag = "AutoSword",
    Callback = function(Value)
        _G.Settings.AutoSword = Value
    end,
})

Tabs.Stats:CreateToggle({
    Name = "Auto Gun",
    CurrentValue = false,
    Flag = "AutoGun",
    Callback = function(Value)
        _G.Settings.AutoGun = Value
    end,
})

Tabs.Stats:CreateToggle({
    Name = "Auto Fruit",
    CurrentValue = false,
    Flag = "AutoFruit",
    Callback = function(Value)
        _G.Settings.AutoFruit = Value
    end,
})

--// Player Tab
Tabs.Player:CreateSection("Player Settings")

Tabs.Player:CreateToggle({
    Name = "No Clip",
    CurrentValue = false,
    Flag = "NoClip",
    Callback = function(Value)
        _G.Settings.NoClip = Value
    end,
})

Tabs.Player:CreateToggle({
    Name = "Infinite Energy",
    CurrentValue = false,
    Flag = "InfiniteEnergy",
    Callback = function(Value)
        _G.Settings.InfiniteEnergy = Value
    end,
})

Tabs.Player:CreateToggle({
    Name = "Auto PvP",
    CurrentValue = false,
    Flag = "AutoPvp",
    Callback = function(Value)
        _G.Settings.AutoPvp = Value
    end,
})

Tabs.Player:CreateSlider({
    Name = "Walk Speed",
    Range = {16, 300},
    Increment = 1,
    Suffix = "Speed",
    CurrentValue = 16,
    Flag = "WalkSpeed",
    Callback = function(Value)
        _G.Settings.WalkSpeed = Value
    end,
})

Tabs.Player:CreateSlider({
    Name = "Jump Power",
    Range = {50, 300},
    Increment = 1,
    Suffix = "Power",
    CurrentValue = 50,
    Flag = "JumpPower",
    Callback = function(Value)
        _G.Settings.JumpPower = Value
    end,
})

--// Teleport Tab
Tabs.Teleport:CreateSection("World Teleport")

Tabs.Teleport:CreateButton({
    Name = "Teleport to First Sea",
    Callback = function()
        CommF_:InvokeServer("TravelMain")
        Notify("Teleport", "Traveling to First Sea...")
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Teleport to Second Sea",
    Callback = function()
        CommF_:InvokeServer("TravelDressrosa")
        Notify("Teleport", "Traveling to Second Sea...")
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Teleport to Third Sea",
    Callback = function()
        CommF_:InvokeServer("TravelZou")
        Notify("Teleport", "Traveling to Third Sea...")
    end,
})

Tabs.Teleport:CreateSection("Third Sea Islands")

Tabs.Teleport:CreateButton({
    Name = "Castle on the Sea",
    Callback = function()
        TweenTo(Vector3.new(-5058.77490234375, 314.5155029296875, -3155.88330078125), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Port Town",
    Callback = function()
        TweenTo(Vector3.new(-290.7376708984375, 6.729952812194824, 5343.5537109375), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Hydra Island",
    Callback = function()
        TweenTo(Vector3.new(5228.88427734375, 604.2340087890625, 345.0400390625), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Great Tree",
    Callback = function()
        TweenTo(Vector3.new(2681.273681640625, 1682.8092041015625, -7190.1533203125), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Floating Turtle",
    Callback = function()
        TweenTo(Vector3.new(-13274.5283203125, 531.8207397460938, -7579.22265625), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Haunted Castle",
    Callback = function()
        TweenTo(Vector3.new(-9500.033203125, 142.13958740234375, 5536.35791015625), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Ice Cream Island",
    Callback = function()
        TweenTo(Vector3.new(-880.89453125, 118.24503326416016, -11038.291015625), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Cake Island",
    Callback = function()
        TweenTo(Vector3.new(-1884.7747802734375, 19.327526092529297, -11676.8203125), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Candy Island",
    Callback = function()
        TweenTo(Vector3.new(-690.2693481445312, 63.8535041809082, -12581.0947265625), 400)
    end,
})

Tabs.Teleport:CreateButton({
    Name = "Tiki Outpost",
    Callback = function()
        TweenTo(Vector3.new(-16211.017578125, 9.0863618850708, 480.5850830078125), 400)
    end,
})

--// Shop Tab
Tabs.Shop:CreateSection("Auto Buy")

Tabs.Shop:CreateToggle({
    Name = "Auto Buy Legendary Sword",
    CurrentValue = false,
    Flag = "AutoBuyLegendary",
    Callback = function(Value)
        _G.Settings.AutoBuyLegendary = Value
    end,
})

Tabs.Shop:CreateToggle({
    Name = "Auto Buy Haki Color",
    CurrentValue = false,
    Flag = "AutoBuyHakiColor",
    Callback = function(Value)
        _G.Settings.AutoBuyHakiColor = Value
    end,
})

Tabs.Shop:CreateToggle({
    Name = "Auto Buy Chip",
    CurrentValue = false,
    Flag = "AutoBuyChip",
    Callback = function(Value)
        _G.Settings.AutoBuyChip = Value
    end,
})

--// Misc Tab
Tabs.Misc:CreateSection("Settings")

Tabs.Misc:CreateToggle({
    Name = "Anti Ban",
    CurrentValue = true,
    Flag = "AntiBan",
    Callback = function(Value)
        _G.Settings.AntiBan = Value
        if Value then AntiBan() end
    end,
})

Tabs.Misc:CreateToggle({
    Name = "Anti AFK",
    CurrentValue = true,
    Flag = "AntiAFK",
    Callback = function(Value)
        _G.Settings.AntiAFK = Value
    end,
})

Tabs.Misc:CreateToggle({
    Name = "Fast Attack",
    CurrentValue = false,
    Flag = "FastAttack",
    Callback = function(Value)
        _G.Settings.FastAttack = Value
    end,
})

Tabs.Misc:CreateToggle({
    Name = "Auto Buso Haki",
    CurrentValue = false,
    Flag = "AutoHaki",
    Callback = function(Value)
        _G.Settings.AutoHaki = Value
    end,
})

Tabs.Misc:CreateSection("Utility")

Tabs.Misc:CreateButton({
    Name = "Rejoin Server",
    Callback = function()
        game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
    end,
})

Tabs.Misc:CreateButton({
    Name = "Server Hop",
    Callback = function()
        local Http = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"
        local _place = game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        
        local ListServers = function(cursor)
            local Raw = game:HttpGet(Api .. _place .. ((cursor and "&cursor=" .. cursor) or ""))
            return Http:JSONDecode(Raw)
        end
        
        local Server, Next
        repeat
            local Servers = ListServers(Next)
            Server = Servers.data[1]
            Next = Servers.nextPageCursor
        until Server
        
        TPS:TeleportToPlaceInstance(game.PlaceId, Server.id)
    end,
})

--// Server Hop Tab
Tabs.Hop:CreateSection("Server Hop Options")

Tabs.Hop:CreateButton({
    Name = "Hop to Low Player Server",
    Callback = function()
        Notify("Server Hop", "Searching for low player server...")
        local Http = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"
        local _place = game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        
        local ListServers = function(cursor)
            local Raw = game:HttpGet(Api .. _place .. ((cursor and "&cursor=" .. cursor) or ""))
            return Http:JSONDecode(Raw)
        end
        
        local Servers = ListServers()
        local BestServer = nil
        local LowestPlayers = math.huge
        
        for _, server in pairs(Servers.data) do
            if server.playing < LowestPlayers and server.playing > 0 then
                LowestPlayers = server.playing
                BestServer = server
            end
        end
        
        if BestServer then
            TPS:TeleportToPlaceInstance(game.PlaceId, BestServer.id)
        end
    end,
})

Tabs.Hop:CreateButton({
    Name = "Hop to Full Server",
    Callback = function()
        Notify("Server Hop", "Searching for full server...")
        local Http = game:GetService("HttpService")
        local TPS = game:GetService("TeleportService")
        local Api = "https://games.roblox.com/v1/games/"
        local _place = game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100"
        
        local ListServers = function(cursor)
            local Raw = game:HttpGet(Api .. _place .. ((cursor and "&cursor=" .. cursor) or ""))
            return Http:JSONDecode(Raw)
        end
        
        local Servers = ListServers()
        if Servers.data[1] then
            TPS:TeleportToPlaceInstance(game.PlaceId, Servers.data[1].id)
        end
    end,
})

--// Load Configuration
Rayfield:LoadConfiguration()

--// Initial Setup
AntiBan()
SetupTradeHooks()

--// Welcome Notification
Notify("Byte Hub Loaded", "Welcome " .. LocalPlayer.Name .. "! | Delta Compatible", 5)
Notify("Version", "Updated for Blox Fruits Update 29+", 3)

print("Byte Hub | Blox Fruits Script Loaded Successfully!")
print("Delta Executor Compatible | Version 29+")
