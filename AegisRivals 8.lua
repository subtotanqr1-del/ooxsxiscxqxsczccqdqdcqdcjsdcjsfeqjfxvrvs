
print("[Elite] START")
local _http
if typeof(HttpGet) == "function" then
    local ok = pcall(function() return HttpGet("https://httpbin.org/get") end)
    if ok then _http = function(u) return HttpGet(u) end
    else _http = function(u) return HttpGet(game, u) end end
elseif typeof(httpget) == "function" then
    local ok = pcall(function() return httpget(game, "https://httpbin.org/get") end)
    if ok then _http = function(u) return httpget(game, u) end
    else _http = function(u) return httpget(u) end end
else _http = function(u) return game:HttpGet(u) end end
print("[Elite] HTTP ok")
local ok_lib, Library = pcall(function()
    return loadstring(_http("https://raw.githubusercontent.com/raphbk05-netizen/freechedftr/refs/heads/main/EliteConfigsLib%203.lua"))()
end)
print("[Elite] Library:", ok_lib, type(Library))
if not ok_lib then warn("[Elite] Library error:", Library); return end

print("[Elite] 2 - library loading...")


_G.Library = Library
print("[Elite] 3 - library loaded:", Library ~= nil)
getgenv().Library = Library

local Watermark = Library:Watermark({
    Name = "Elite config lua"
})
print("[Elite] 4 - watermark ok")

Watermark:SetDynamicTextProvider(function(Fps)
    return string.format("Elite config lua | %dfps | %s", Fps, os.date("%X"))
end)

local KeybindList = Library:KeybindList({
    Name = "Keybinds"
})

local Playerlist = Library:Playerlist({
    Name = "Players"
})

local Window = Library:Window({
    Title = "Elite config lua",
print("[Elite] 5 - window ok")
    ButtonName = ""
})

Library:RegisterSettingsWidget({
    Name = "Watermark",
    Default = true,
    Callback = function(Value)
        Watermark:SetVisibility(Value)
    end
})

Library:RegisterSettingsWidget({
    Name = "Keybind List",
    Default = true,
    Callback = function(Value)
        KeybindList:SetVisibility(Value)
    end
})

Library:RegisterSettingsWidget({
    Name = "Player List",
    Default = false,
    Callback = function(Value)
        Playerlist:SetVisibility(Value)
    end
})

local Page = Window:Page({ Name = "Main" })
local Combat = Page:SubPage({ Name = "Combat" })
print("[Elite] 6 - pages ok")
local Visuals = Window:Page({ Name = "Visuals" })
local Humans = Visuals:SubPage({ Name = "Humans" })


local Rage = Combat:Section({ Name = "Rage Bot", Side = 2 })

print("[Elite] 7 - rage section ok")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
print("[Elite] 8 - character check")
local RootPart = Character and (Character:FindFirstChild("HumanoidRootPart") or Character:WaitForChild("HumanoidRootPart", 5))

local Camera = workspace.CurrentCamera

-- ORBIT SETTINGS
local OrbitEnabled = false
local OrbitDistance = 6
local OrbitHeight = 4
local OrbitSpeed = 0.18
local angle = 0

local OrbitConnection

local function getClosest()
    local closest, dist = nil, math.huge

    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local d = (RootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
            if d < dist then
                dist = d
                closest = p
            end
        end
    end

    return closest
end


local Orbit = Rage:Toggle({
    Name = "Orbit",
    Flag = "OrbitToggle",
    Default = false,
    Callback = function(v)
        OrbitEnabled = v

        if OrbitConnection then
            OrbitConnection:Disconnect()
            OrbitConnection = nil
        end

        if v then
            OrbitConnection = RunService.RenderStepped:Connect(function()
                local target = getClosest()

                if target and target.Character and OrbitEnabled then
                    local hrp = target.Character:FindFirstChild("HumanoidRootPart")

                    if hrp then
                        angle = angle + OrbitSpeed

                        RootPart.CFrame = CFrame.new(
                            hrp.Position + Vector3.new(
                                math.cos(angle) * OrbitDistance,
                                OrbitHeight,
                                math.sin(angle) * OrbitDistance
                            ),
                            hrp.Position
                        )
                    end
                end
            end)
        end
    end,
})

-- DISTANCE SLIDER
local OrbitDistance = Rage:Slider({
    Name = "Orbit Distance",
    Flag = "OrbitDistance",
    Default = 6,
    Min = 2,
    Max = 20,
    Decimals = 1,
    Suffix = " %",
    Callback = function(v)
        OrbitDistance = v
    end,
})

local OrbitHeight = Rage:Slider({
    Name = "Orbit Height",
    Flag = "OrbitHeight",
    Default = 4,
    Min = 0,
    Max = 20,
    Decimals = 1,
    Suffix = " %",
    Callback = function(v)
        OrbitHeight = v
    end,
})


local OrbitSpeed = Rage:Slider({
    Name = "Orbit Speed",
    Flag = "OrbitSpeed",
    Default = 0.18,
    Min = 0.05,
    Max = 0.5,
    Decimals = 0.01,
    Suffix = "%",
    Callback = function(v)
        OrbitSpeed = v
    end,
})


LocalPlayer.CharacterAdded:Connect(function(c)
    Character = c
    RootPart = c:FindFirstChild("HumanoidRootPart") or c:WaitForChild("HumanoidRootPart", 5)
end)


local AimingShit = Combat:Section({ Name = "Aimbot", Side = 2 })

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer

local Config = {
    Enabled = false,
    Smoothness = 1,
    Radius = 170,
    Speed = 2200,
    HitPart = "Head",
    TeamCheck = false,
    VisibleCheck = false,
    Keybind = Enum.UserInputType.MouseButton2
}

local holding = false

local isMobile = UIS.TouchEnabled
local mobileAutoAimEnabled = false

if isMobile then
    mobileAutoAimEnabled = true
end

-- Input bindings
UIS.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Config.Keybind then
        holding = true
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Config.Keybind then
        holding = false
    end
end)


local Aimbot = AimingShit:Toggle({
    Name = "Aimbot",
    Flag = "AimbotEnabled",
    Default = false,
    Callback = function(v)
        Config.Enabled = v
    end
})

Aimbot:Keybind({
    Flag = "AimbotKey",
    Default = Enum.UserInputType.MouseButton2,
    Mode = "Hold",
    Name = "Aimbot Hold Key",
    Callback = function(state)
        if state then
            Config.Keybind = Enum.UserInputType.MouseButton2
        end
    end
})

local VisibleCheckT = AimingShit:Toggle({
    Name = "Visible Check",
    Flag = "VisibleCheck",
    Default = false,
    Callback = function(v)
        Config.VisibleCheck = v
    end
})

local HitPartDropdown = AimingShit:Dropdown({
    Name = "Hit Part",
    Flag = "HitPart",
    Items = {"Head", "HumanoidRootPart", "UpperTorso", "LowerTorso"},
    Default = "Head",
    Callback = function(v)
        Config.HitPart = v
    end
})

AimingShit:Slider({
    Name = 'Sensitivity',
    Flag = 'Sensitivity',
    Default = 0.1,
    Min = 0.05,
    Max = 5,
    Decimals = 0.1,
    Suffix = '%		',
    Callback = function(Value)
        Config.Smoothness = Value
    end,
})

local function predict(pos, vel)
    local dist = (pos - Camera.CFrame.Position).Magnitude
    if dist < 1 then
        return pos
    end
    local time = dist / Config.Speed
    return pos + vel * time + Vector3.new(0, 50 * time ^ 2, 0)
end

local function getTargetPart(character)
    if not character then return nil end
    local part = character:FindFirstChild(Config.HitPart)
    if part and part:IsA("BasePart") then
        return part
    end
    return nil
end

local function isVisible(part, character)
    if not Config.VisibleCheck then return true end
    local origin = Camera.CFrame.Position
    local direction = part.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {
        LP.Character,
        Camera
    }
    local result = Workspace:Raycast(origin, direction, params)
    if result then
        return result.Instance and result.Instance:IsDescendantOf(character)
    end
    return true
end

local function getSpeed()
    local char = LP.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            local bulletSpeedValue = tool:FindFirstChild("BulletSpeed") or tool:FindFirstChild("Speed")
            if bulletSpeedValue and bulletSpeedValue:IsA("NumberValue") then
                return bulletSpeedValue.Value
            end
        end
    end
    return 2200
end

local function getClosestPlayer()
    local viewportSize = Camera.ViewportSize
    local center = Vector2.new(viewportSize.X / 2, viewportSize.Y / 2)
    local closestDist = math.huge
    local closestPlayer = nil
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LP and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            if Config.TeamCheck and player.Team == LP.Team then continue end
            local targetPart = getTargetPart(player.Character)
            if targetPart and isVisible(targetPart, player.Character) then
                local screenPos, onScreen = Camera:WorldToViewportPoint(targetPart.Position)
                if onScreen and screenPos.Z > 0 then
                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                    if dist < Config.Radius and dist < closestDist then
                        closestDist = dist
                        closestPlayer = player
                    end
                end
            end
        end
    end
    return closestPlayer
end

RunService.RenderStepped:Connect(function()
    Config.Speed = getSpeed()
    if not Config.Enabled then return end
    
    if isMobile and mobileAutoAimEnabled then
        local targetPlayer = getClosestPlayer()
        if targetPlayer and targetPlayer.Character then
            local targetPart = getTargetPart(targetPlayer.Character)
            if targetPart then
                local futurePos = predict(targetPart.Position, targetPart.AssemblyLinearVelocity or Vector3.new())
                local direction = (futurePos - Camera.CFrame.Position).Unit
                local targetCFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + direction)
                Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, 0.2)
            end
        end
    elseif holding then
        local targetPlayer = getClosestPlayer()
        if targetPlayer and targetPlayer.Character then
            local targetPart = getTargetPart(targetPlayer.Character)
            if targetPart then
                local futurePos = predict(targetPart.Position, targetPart.AssemblyLinearVelocity or Vector3.new())
                local viewportSize = Camera.ViewportSize
                local screenPos, onScreen = Camera:WorldToViewportPoint(futurePos)
                if onScreen and screenPos.Z > 0 then
                    local dx = screenPos.X - (viewportSize.X / 2)
                    local dy = screenPos.Y - (viewportSize.Y / 2)
                    local mouseMoveX = dx * Config.Smoothness
                    local mouseMoveY = dy * Config.Smoothness
                    if mousemoverel then
                        mousemoverel(mouseMoveX, mouseMoveY)
                    end
                end
            end
        end
    end
end)

local SilentShit = Combat:Section({ Name = "Silent Aim", Side = 1 })


local replicated_storage = game:GetService("ReplicatedStorage")
local players = game:GetService("Players")
local workspace = game:GetService("Workspace")

local camera = workspace.CurrentCamera
local utility = require(replicated_storage.Modules.Utility)

local SilentAim = {
    Enabled = false,
    VisibleCheck = false,
    TeamCheck = false,
    selectedHitPart = "Head",
    HitChance = 100
}

local Aimbot = SilentShit:Toggle({
    Name = "Silent Aim",
    Flag = "SilentAimToggle",
    Default = false,
    Callback = function(v)
        SilentAim.Enabled = v
    end
})

local VisibleCheck = SilentShit:Toggle({
    Name = "Visible Check",
    Flag = "VisibleCheckToggle",
    Default = false,
    Callback = function(v)
        SilentAim.VisibleCheck = v
    end
})

SilentShit:Dropdown({
    Name = "Hit Part",
    Flag = "HitPartDropdown",
    Items = { 'Head', 'HumanoidRootPart', 'LowerTorso', 'UpperTorso', 'RightFoot', 'LeftFoot' },
    Default = 'Head',
    Callback = function(v)
        SilentAim.selectedHitPart = v
    end
})

SilentShit:Slider({
    Name = "Hit Chance",
    Flag = "HitChanceSlider",
    Default = 100,
    Min = 0,
    Max = 100,
    Decimals = 1,
    Suffix = "%",
    Callback = function(v)
        SilentAim.HitChance = v
    end
})

local function isVisible(part, character)
    local origin = camera.CFrame.Position
    local direction = (part.Position - origin)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Blacklist
    params.FilterDescendantsInstances = {
        players.LocalPlayer.Character,
        camera
    }
    local result = workspace:Raycast(origin, direction, params)
    if result then
        return result.Instance:IsDescendantOf(character)
    end
    return true
end

local get_players = function()
    local entities = {}
    for _, child in workspace:GetChildren() do
        if child:FindFirstChildOfClass("Humanoid") then
            table.insert(entities, child)
        elseif child.Name == "HurtEffect" then
            for _, hurt_player in child:GetChildren() do
                if hurt_player.ClassName ~= "Highlight" then
                    table.insert(entities, hurt_player)
                end
            end
        end
    end
    return entities
end

local get_closest_player = function()
    local closest = nil
    local closest_distance = math.huge
    local character = players.LocalPlayer.Character
    if not character then return nil end
    for _, player in get_players() do
        if player == character then continue end
        if SilentAim.TeamCheck then
            local targetPlayer = players:GetPlayerFromCharacter(player)
            if targetPlayer and targetPlayer.Team == players.LocalPlayer.Team then continue end
        end
        local humanoidRootPart = player:FindFirstChild("HumanoidRootPart")
        local hitPart = player:FindFirstChild(SilentAim.selectedHitPart)
        if not humanoidRootPart or not hitPart then continue end
        if SilentAim.VisibleCheck then
            if not isVisible(hitPart, player) then continue end
        end
        local position, on_screen = camera:WorldToViewportPoint(humanoidRootPart.Position)
        if not on_screen then continue end
        local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
        local distance = (center - Vector2.new(position.X, position.Y)).Magnitude
        if distance > closest_distance then continue end
        closest = player
        closest_distance = distance
    end
    return closest
end

local old
if utility and utility.Raycast then
old = hookfunction(utility.Raycast, function(...)
    local arguments = { ... }
    if not SilentAim.Enabled then
        return old(...)
    end
    if math.random(0, 100) > SilentAim.HitChance then
        return old(...)
    end
    if #arguments > 0 and arguments[4] == 999 then
        local closest = get_closest_player()
        if closest and closest:FindFirstChild(SilentAim.selectedHitPart) then
            arguments[3] = closest[SilentAim.selectedHitPart].Position
        end
    end
    return old(table.unpack(arguments))
end)
end -- utility check

local GunMods = Combat:Section({ Name = "GunMods", Side = 2 })

local ShootCooldownEnabled = false
local ShootSpreadEnabled = false
local ShootRecoilEnabled = false

local originalCooldowns = {}
local originalSpreads = {}
local originalRecoil = {}

local function saveAndSet(attribute, value, storage)
    for _, gcVal in pairs(getgc(true)) do
        if type(gcVal) == "table" and rawget(gcVal, attribute) ~= nil then
            if not storage[gcVal] then
                storage[gcVal] = gcVal[attribute]
            end
            gcVal[attribute] = value
        end
    end
end

local function restore(attribute, storage)
    for tbl, original in pairs(storage) do
        if type(tbl) == "table" and rawget(tbl, attribute) ~= nil then
            tbl[attribute] = original
        end
    end
    table.clear(storage)
end

local function toggleTableAttribute(attribute, value)
    for _, gcVal in pairs(getgc(true)) do
        if type(gcVal) == "table" and rawget(gcVal, attribute) ~= nil then
            if not originalRecoil[gcVal] then
                originalRecoil[gcVal] = gcVal[attribute]
            end
            gcVal[attribute] = value
        end
    end
end

GunMods:Toggle({
    Name = "Fire Rate",
    Flag = "ShootCooldownToggle",
    Default = false,

    Callback = function(Value)
        ShootCooldownEnabled = Value
        if Value then
            saveAndSet("ShootCooldown", 0, originalCooldowns)
        else
            restore("ShootCooldown", originalCooldowns)
        end
        task.spawn(function()
            task.wait()
        end)
    end
})

GunMods:Toggle({
    Name = "No Spread",
    Flag = "ShootSpreadToggle",
    Default = false,

    Callback = function(Value)
        ShootSpreadEnabled = Value
        if Value then
            saveAndSet("ShootSpread", 0, originalSpreads)
        else
            restore("ShootSpread", originalSpreads)
        end
        task.spawn(function()
            task.wait()
        end)
    end
})

GunMods:Toggle({
    Name = "No Recoil",
    Flag = "ShootRecoilToggle",
    Default = false,
    Tooltip = "Set ShootRecoil to 0",

    Callback = function(Value)
        ShootRecoilEnabled = Value
        if Value then
            toggleTableAttribute("ShootRecoil", 0)
        else
            for gcVal, original in pairs(originalRecoil) do
                if type(gcVal) == "table" then
                    gcVal["ShootRecoil"] = original
                end
            end
            table.clear(originalRecoil)
        end
        task.spawn(function()
            task.wait()
        end)
    end
})

local flashbang; pcall(function() flashbang = require(game:GetService("Players").LocalPlayer.PlayerScripts.Modules.Items.Flashbang) end)
local no_flash = false
if flashbang then
    local sumreplicationfunc = flashbang.ReplicateFromServer
    flashbang.ReplicateFromServer = function(self, holyshit, ...)
        if holyshit == "BlindEffect" and no_flash then return end
        return sumreplicationfunc(self, holyshit, ...)
    end
end

GunMods:Toggle({
    Name = "No Flash Effect",
    Flag = "NOfLASH",
    Default = false,
    Callback = function(state)
        no_flash = state
    end
})

local UnlockAllIn = Combat:Section({ Name = "Unlock All Skins/Wrap", Side = 2 })
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local playerScripts = player.PlayerScripts
local controllers = playerScripts.Controllers
local EnumLibrary = require(ReplicatedStorage.Modules:WaitForChild("EnumLibrary", 10))
if EnumLibrary then EnumLibrary:WaitForEnumBuilder() end
local CosmeticLibrary = require(ReplicatedStorage.Modules:WaitForChild("CosmeticLibrary", 10))
local ItemLibrary = require(ReplicatedStorage.Modules:WaitForChild("ItemLibrary", 10))
local DataController = require(controllers:WaitForChild("PlayerDataController", 10))
local equipped, favorites = {}, {}
local constructingWeapon, viewingProfile = nil, nil
local lastUsedWeapon = nil

-- Fix: Initialize UnlockAll as a table with Enabled property
local UnlockAll = { Enabled = false }
local UnlockAlls = UnlockAllIn:Toggle({
    Name = "Unlock All Cosmetics",
    Flag = "UnlockAllToggle",
    Default = false,
    Callback = function(v)
        UnlockAll.Enabled = v
    end
})

local function cloneCosmetic(name, cosmeticType, options)
    local base = CosmeticLibrary.Cosmetics[name]
    if not base then return nil end
    local data = {}
    for key, value in pairs(base) do data[key] = value end
    data.Name = name
    data.Type = data.Type or cosmeticType
    data.Seed = data.Seed or math.random(1, 1000000)
    if EnumLibrary then
        local success, enumId = pcall(EnumLibrary.ToEnum, EnumLibrary, name)
        if success and enumId then data.Enum, data.ObjectID = enumId, data.ObjectID or enumId end
    end
    if options then
        if options.inverted ~= nil then data.Inverted = options.inverted end
        if options.favoritesOnly ~= nil then data.OnlyUseFavorites = options.favoritesOnly end
    end
    return data
end

local saveFile = "unlockall/config.json"
local function saveConfig()
    if not writefile then return end
    pcall(function()
        local config = {equipped = {}, favorites = favorites}
        for weapon, cosmetics in pairs(equipped) do
            config.equipped[weapon] = {}
            for cosmeticType, cosmeticData in pairs(cosmetics) do
                if cosmeticData and cosmeticData.Name then
                    config.equipped[weapon][cosmeticType] = {
                        name = cosmeticData.Name, seed = cosmeticData.Seed, inverted = cosmeticData.Inverted
                    }
                end
            end
        end
        makefolder("unlockall")
        writefile(saveFile, HttpService:JSONEncode(config))
    end)
end

local function loadConfig()
    if not readfile or not isfile or not isfile(saveFile) then return end
    pcall(function()
        local config = HttpService:JSONDecode(readfile(saveFile))
        if config.equipped then
            for weapon, cosmetics in pairs(config.equipped) do
                equipped[weapon] = {}
                for cosmeticType, cosmeticData in pairs(cosmetics) do
                    local cloned = cloneCosmetic(cosmeticData.name, cosmeticType, {inverted = cosmeticData.inverted})
                    if cloned then cloned.Seed = cosmeticData.seed equipped[weapon][cosmeticType] = cloned end
                end
            end
        end
        favorites = config.favorites or {}
    end)
end

-- ==================== SKINS ====================
CosmeticLibrary.OwnsCosmeticNormally = function(self, inventory, name, weapon)
    if not UnlockAll.Enabled then return false end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and cosmetic.Type == "Skin" then return true end
    return false
end

CosmeticLibrary.OwnsCosmeticUniversally = function(self, inventory, name, weapon)
    if not UnlockAll.Enabled then return false end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and cosmetic.Type == "Skin" then return true end
    return false
end

CosmeticLibrary.OwnsCosmeticForWeapon = function(self, inventory, name, weapon)
    if not UnlockAll.Enabled then return false end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and cosmetic.Type == "Skin" then return true end
    return false
end

local originalOwnsCosmetic = CosmeticLibrary.OwnsCosmetic
CosmeticLibrary.OwnsCosmetic = function(self, inventory, name, weapon)
    if name:find("MISSING_") then return originalOwnsCosmetic(self, inventory, name, weapon) end
    if not UnlockAll.Enabled then return originalOwnsCosmetic(self, inventory, name, weapon) end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and cosmetic.Type == "Skin" then return true end
    return originalOwnsCosmetic(self, inventory, name, weapon)
end

local originalGet = DataController.Get
DataController.Get = function(self, key)
    local data = originalGet(self, key)
    if not UnlockAll.Enabled then return data end
    if key == "CosmeticInventory" then
        local proxy = {}
        if data then for k, v in pairs(data) do
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and cosmetic.Type == "Skin" then proxy[k] = v end
        end end
        return setmetatable(proxy, {__index = function(t, k)
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and cosmetic.Type == "Skin" then return true end
            return nil
        end})
    end
    if key == "FavoritedCosmetics" then
        local result = data and table.clone(data) or {}
        for weapon, favs in pairs(favorites) do
            result[weapon] = result[weapon] or {}
            for name, isFav in pairs(favs) do
                local cosmetic = CosmeticLibrary.Cosmetics[name]
                if cosmetic and cosmetic.Type == "Skin" then result[weapon][name] = isFav end
            end
        end
        return result
    end
    return data
end

local originalGetWeaponData = DataController.GetWeaponData
DataController.GetWeaponData = function(self, weaponName)
    local data = originalGetWeaponData(self, weaponName)
    if not data then return nil end
    local merged = {}
    for key, value in pairs(data) do merged[key] = value end
    merged.Name = weaponName
    if UnlockAll.Enabled and equipped[weaponName] then
        for cosmeticType, cosmeticData in pairs(equipped[weaponName]) do
            if cosmeticType == "Skin" then merged[cosmeticType] = cosmeticData end
        end
    end
    return merged
end

local FighterController
pcall(function() FighterController = require(controllers:WaitForChild("FighterController", 10)) end)

if hookmetamethod then
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local dataRemotes = remotes and remotes:FindFirstChild("Data")
    local equipRemote = dataRemotes and dataRemotes:FindFirstChild("EquipCosmetic")
    local favoriteRemote = dataRemotes and dataRemotes:FindFirstChild("FavoriteCosmetic")
    local replicationRemotes = remotes and remotes:FindFirstChild("Replication")
    local fighterRemotes = replicationRemotes and replicationRemotes:FindFirstChild("Fighter")
    local useItemRemote = fighterRemotes and fighterRemotes:FindFirstChild("UseItem")

    if equipRemote then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() ~= "FireServer" then return oldNamecall(self, ...) end
            local args = {...}
            if useItemRemote and self == useItemRemote then
                local objectID = args[1]
                if FighterController then
                    pcall(function()
                        local fighter = FighterController:GetFighter(player)
                        if fighter and fighter.Items then
                            for _, item in pairs(fighter.Items) do
                                if item:Get("ObjectID") == objectID then lastUsedWeapon = item.Name end
                            end
                        end
                    end)
                end
            end
            if self == equipRemote then
                local weaponName, cosmeticType, cosmeticName, options = args[1], args[2], args[3], args[4] or {}
                if cosmeticType ~= "Skin" then return oldNamecall(self, ...) end
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                if cosmeticName and cosmeticName ~= "None" and cosmeticName ~= "" then
                    local inventory = DataController:Get("CosmeticInventory")
                    if inventory and rawget(inventory, cosmeticName) then return oldNamecall(self, ...) end
                end
                equipped[weaponName] = equipped[weaponName] or {}
                if not cosmeticName or cosmeticName == "None" or cosmeticName == "" then
                    equipped[weaponName][cosmeticType] = nil
                    if not next(equipped[weaponName]) then equipped[weaponName] = nil end
                else
                    local cloned = cloneCosmetic(cosmeticName, cosmeticType, {inverted = options.IsInverted, favoritesOnly = options.OnlyUseFavorites})
                    if cloned then equipped[weaponName][cosmeticType] = cloned end
                end
                task.defer(function()
                    pcall(function() DataController.CurrentData:Replicate("WeaponInventory") end)
                    task.wait(0.2)
                    saveConfig()
                end)
                return
            end
            if self == favoriteRemote then
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                local cosmetic = CosmeticLibrary.Cosmetics[args[2]]
                if cosmetic and (cosmetic.Type == "Skin") then
                    favorites[args[1]] = favorites[args[1]] or {}
                    favorites[args[1]][args[2]] = args[3] or nil
                    saveConfig()
                    task.spawn(function() pcall(function() DataController.CurrentData:Replicate("FavoritedCosmetics") end) end)
                end
                return
            end
            return oldNamecall(self, ...)
        end)
    end
end

local ClientItem
pcall(function() ClientItem = require(player.PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter.ClientItem) end)

if ClientItem and ClientItem._CreateViewModel then
    local originalCreateViewModel = ClientItem._CreateViewModel
    ClientItem._CreateViewModel = function(self, viewmodelRef)
        local weaponName = self.Name
        local weaponPlayer = self.ClientFighter and self.ClientFighter.Player
        constructingWeapon = (weaponPlayer == player) and weaponName or nil
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] and equipped[weaponName].Skin and viewmodelRef then
            local dataKey, skinKey, nameKey = self:ToEnum("Data"), self:ToEnum("Skin"), self:ToEnum("Name")
            if viewmodelRef[dataKey] then
                viewmodelRef[dataKey][skinKey] = equipped[weaponName].Skin
                viewmodelRef[dataKey][nameKey] = equipped[weaponName].Skin.Name
            elseif viewmodelRef.Data then
                viewmodelRef.Data.Skin = equipped[weaponName].Skin
                viewmodelRef.Data.Name = equipped[weaponName].Skin.Name
            end
        end
        local result = originalCreateViewModel(self, viewmodelRef)
        constructingWeapon = nil
        return result
    end
end

local viewModelModule = player.PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter.ClientItem:FindFirstChild("ClientViewModel")
if viewModelModule then
    local ClientViewModel = require(viewModelModule)
    local originalNew = ClientViewModel.new
    ClientViewModel.new = function(replicatedData, clientItem)
        local weaponName = clientItem.Name
        local weaponPlayer = clientItem.ClientFighter and clientItem.ClientFighter.Player
        constructingWeapon = (weaponPlayer == player) and weaponName or nil
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] then
            local ReplicatedClass = require(ReplicatedStorage.Modules.ReplicatedClass)
            local dataKey = ReplicatedClass:ToEnum("Data")
            replicatedData[dataKey] = replicatedData[dataKey] or {}
            local cosmetics = equipped[weaponName]
            if cosmetics.Skin then replicatedData[dataKey][ReplicatedClass:ToEnum("Skin")] = cosmetics.Skin end
        end
        local result = originalNew(replicatedData, clientItem)
        return result
    end
end

local originalGetViewModelImage = ItemLibrary.GetViewModelImageFromWeaponData
ItemLibrary.GetViewModelImageFromWeaponData = function(self, weaponData, highRes)
    if not weaponData then return originalGetViewModelImage(self, weaponData, highRes) end
    if not UnlockAll.Enabled then return originalGetViewModelImage(self, weaponData, highRes) end
    local weaponName = weaponData.Name
    local shouldShowSkin = (weaponData.Skin and equipped[weaponName] and weaponData.Skin == equipped[weaponName].Skin) or (viewingProfile == player and equipped[weaponName] and equipped[weaponName].Skin)
    if shouldShowSkin and equipped[weaponName] and equipped[weaponName].Skin then
        local skinInfo = self.ViewModels[equipped[weaponName].Skin.Name]
        if skinInfo then return skinInfo[highRes and "ImageHighResolution" or "Image"] or skinInfo.Image end
    end
    return originalGetViewModelImage(self, weaponData, highRes)
end

-- ==================== CHARMS ====================
local originalOwnsCosmeticCharm = CosmeticLibrary.OwnsCosmetic
CosmeticLibrary.OwnsCosmetic = function(self, inventory, name, weapon)
    if name:find("MISSING_") then return originalOwnsCosmeticCharm(self, inventory, name, weapon) end
    if not UnlockAll.Enabled then return originalOwnsCosmeticCharm(self, inventory, name, weapon) end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and (cosmetic.Type == "Charm" or name:lower():find("charm")) then return true end
    return originalOwnsCosmeticCharm(self, inventory, name, weapon)
end

local originalGetCharm = DataController.Get
DataController.Get = function(self, key)
    local data = originalGetCharm(self, key)
    if not UnlockAll.Enabled then return data end
    if key == "CosmeticInventory" then
        local proxy = {}
        if data then for k, v in pairs(data) do
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and (cosmetic.Type == "Charm" or k:lower():find("charm")) then proxy[k] = v end
        end end
        return setmetatable(proxy, {__index = function(t, k)
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and (cosmetic.Type == "Charm" or k:lower():find("charm")) then return true end
            return nil
        end})
    end
    if key == "FavoritedCosmetics" then
        local result = data and table.clone(data) or {}
        for weapon, favs in pairs(favorites) do
            result[weapon] = result[weapon] or {}
            for name, isFav in pairs(favs) do
                local cosmetic = CosmeticLibrary.Cosmetics[name]
                if cosmetic and (cosmetic.Type == "Charm" or name:lower():find("charm")) then result[weapon][name] = isFav end
            end
        end
        return result
    end
    return data
end

local originalGetWeaponDataCharm = DataController.GetWeaponData
DataController.GetWeaponData = function(self, weaponName)
    local data = originalGetWeaponDataCharm(self, weaponName)
    if not data then return nil end
    local merged = {}
    for key, value in pairs(data) do merged[key] = value end
    merged.Name = weaponName
    if UnlockAll.Enabled and equipped[weaponName] then
        for cosmeticType, cosmeticData in pairs(equipped[weaponName]) do
            if cosmeticType == "Charm" then merged[cosmeticType] = cosmeticData end
        end
    end
    return merged
end

if hookmetamethod then
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local dataRemotes = remotes and remotes:FindFirstChild("Data")
    local equipRemote = dataRemotes and dataRemotes:FindFirstChild("EquipCosmetic")
    local favoriteRemote = dataRemotes and dataRemotes:FindFirstChild("FavoriteCosmetic")

    if equipRemote then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() ~= "FireServer" then return oldNamecall(self, ...) end
            local args = {...}
            if self == equipRemote then
                local weaponName, cosmeticType, cosmeticName, options = args[1], args[2], args[3], args[4] or {}
                if cosmeticType ~= "Charm" then return oldNamecall(self, ...) end
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                if cosmeticName and cosmeticName ~= "None" and cosmeticName ~= "" then
                    local inventory = DataController:Get("CosmeticInventory")
                    if inventory and rawget(inventory, cosmeticName) then return oldNamecall(self, ...) end
                end
                equipped[weaponName] = equipped[weaponName] or {}
                if not cosmeticName or cosmeticName == "None" or cosmeticName == "" then
                    equipped[weaponName][cosmeticType] = nil
                    if not next(equipped[weaponName]) then equipped[weaponName] = nil end
                else
                    local cloned = cloneCosmetic(cosmeticName, cosmeticType, {inverted = options.IsInverted, favoritesOnly = options.OnlyUseFavorites})
                    if cloned then equipped[weaponName][cosmeticType] = cloned end
                end
                task.defer(function()
                    pcall(function() DataController.CurrentData:Replicate("WeaponInventory") end)
                    task.wait(0.2)
                    saveConfig()
                end)
                return
            end
            if self == favoriteRemote then
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                local cosmetic = CosmeticLibrary.Cosmetics[args[2]]
                if cosmetic and (cosmetic.Type == "Charm" or args[2]:lower():find("charm")) then
                    favorites[args[1]] = favorites[args[1]] or {}
                    favorites[args[1]][args[2]] = args[3] or nil
                    saveConfig()
                    task.spawn(function() pcall(function() DataController.CurrentData:Replicate("FavoritedCosmetics") end) end)
                end
                return
            end
            return oldNamecall(self, ...)
        end)
    end
end

if ClientItem and ClientItem._CreateViewModel then
    local originalCreateViewModelCharm = ClientItem._CreateViewModel
    ClientItem._CreateViewModel = function(self, viewmodelRef)
        local weaponName = self.Name
        local weaponPlayer = self.ClientFighter and self.ClientFighter.Player
        constructingWeapon = (weaponPlayer == player) and weaponName or nil
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] and equipped[weaponName].Charm and viewmodelRef then
            local dataKey, charmKey, nameKey = self:ToEnum("Data"), self:ToEnum("Charm"), self:ToEnum("Name")
            if viewmodelRef[dataKey] then
                viewmodelRef[dataKey][charmKey] = equipped[weaponName].Charm
                viewmodelRef[dataKey][nameKey] = equipped[weaponName].Charm.Name
            elseif viewmodelRef.Data then
                viewmodelRef.Data.Charm = equipped[weaponName].Charm
                viewmodelRef.Data.Name = equipped[weaponName].Charm.Name
            end
        end
        local result = originalCreateViewModelCharm(self, viewmodelRef)
        constructingWeapon = nil
        return result
    end
end

if viewModelModule then
    local ClientViewModel = require(viewModelModule)
    if ClientViewModel.GetCharm then
        local originalGetCharmFunc = ClientViewModel.GetCharm
        ClientViewModel.GetCharm = function(self)
            if not UnlockAll.Enabled then return originalGetCharmFunc(self) end
            local weaponName = self.ClientItem and self.ClientItem.Name
            local weaponPlayer = self.ClientItem and self.ClientFighter and self.ClientFighter.Player
            if weaponName and weaponPlayer == player and equipped[weaponName] and equipped[weaponName].Charm then
                return equipped[weaponName].Charm
            end
            return originalGetCharmFunc(self)
        end
    end
    local originalNewCharm = ClientViewModel.new
    ClientViewModel.new = function(replicatedData, clientItem)
        local weaponPlayer = clientItem.ClientFighter and clientItem.ClientFighter.Player
        local weaponName = constructingWeapon or clientItem.Name
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] then
            local ReplicatedClass = require(ReplicatedStorage.Modules.ReplicatedClass)
            local dataKey = ReplicatedClass:ToEnum("Data")
            replicatedData[dataKey] = replicatedData[dataKey] or {}
            local cosmetics = equipped[weaponName]
            if cosmetics.Charm then replicatedData[dataKey][ReplicatedClass:ToEnum("Charm")] = cosmetics.Charm end
        end
        local result = originalNewCharm(replicatedData, clientItem)
        return result
    end
end

-- ==================== DANCES ====================
local originalOwnsCosmeticDance = CosmeticLibrary.OwnsCosmetic
CosmeticLibrary.OwnsCosmetic = function(self, inventory, name, weapon)
    if name:find("MISSING_") then return originalOwnsCosmeticDance(self, inventory, name, weapon) end
    if not UnlockAll.Enabled then return originalOwnsCosmeticDance(self, inventory, name, weapon) end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and (cosmetic.Type == "Dance" or cosmetic.Type == "Emote" or name:lower():find("dance") or name:lower():find("emote")) then return true end
    return originalOwnsCosmeticDance(self, inventory, name, weapon)
end

local originalGetDance = DataController.Get
DataController.Get = function(self, key)
    local data = originalGetDance(self, key)
    if not UnlockAll.Enabled then return data end
    if key == "CosmeticInventory" then
        local proxy = {}
        if data then for k, v in pairs(data) do
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and (cosmetic.Type == "Dance" or cosmetic.Type == "Emote" or k:lower():find("dance") or k:lower():find("emote")) then proxy[k] = v end
        end end
        return setmetatable(proxy, {__index = function(t, k)
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and (cosmetic.Type == "Dance" or cosmetic.Type == "Emote" or k:lower():find("dance") or k:lower():find("emote")) then return true end
            return nil
        end})
    end
    if key == "FavoritedCosmetics" then
        local result = data and table.clone(data) or {}
        for weapon, favs in pairs(favorites) do
            result[weapon] = result[weapon] or {}
            for name, isFav in pairs(favs) do
                local cosmetic = CosmeticLibrary.Cosmetics[name]
                if cosmetic and (cosmetic.Type == "Dance" or cosmetic.Type == "Emote" or name:lower():find("dance") or name:lower():find("emote")) then result[weapon][name] = isFav end
            end
        end
        return result
    end
    return data
end

local originalGetWeaponDataDance = DataController.GetWeaponData
DataController.GetWeaponData = function(self, weaponName)
    local data = originalGetWeaponDataDance(self, weaponName)
    if not data then return nil end
    local merged = {}
    for key, value in pairs(data) do merged[key] = value end
    merged.Name = weaponName
    return merged
end

if hookmetamethod then
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local dataRemotes = remotes and remotes:FindFirstChild("Data")
    local equipRemote = dataRemotes and dataRemotes:FindFirstChild("EquipCosmetic")
    local favoriteRemote = dataRemotes and dataRemotes:FindFirstChild("FavoriteCosmetic")

    if equipRemote then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() ~= "FireServer" then return oldNamecall(self, ...) end
            local args = {...}
            if self == equipRemote then
                local weaponName, cosmeticType, cosmeticName, options = args[1], args[2], args[3], args[4] or {}
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                if cosmeticType == "Dance" or cosmeticType == "Emote" or (cosmeticName and (cosmeticName:lower():find("dance") or cosmeticName:lower():find("emote"))) then
                    equipped.Dances = equipped.Dances or {}
                    if not cosmeticName or cosmeticName == "None" or cosmeticName == "" then
                        equipped.Dances[cosmeticType] = nil
                    else
                        local cloned = cloneCosmetic(cosmeticName, cosmeticType, {inverted = options.IsInverted, favoritesOnly = options.OnlyUseFavorites})
                        if cloned then equipped.Dances[cosmeticType] = cloned end
                    end
                    task.defer(function()
                        pcall(function() DataController.CurrentData:Replicate("CosmeticInventory") end)
                        task.wait(0.2)
                        saveConfig()
                    end)
                    return
                end
                return oldNamecall(self, ...)
            end
            if self == favoriteRemote then
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                local cosmetic = CosmeticLibrary.Cosmetics[args[2]]
                if cosmetic and (cosmetic.Type == "Dance" or cosmetic.Type == "Emote" or args[2]:lower():find("dance") or args[2]:lower():find("emote")) then
                    favorites[args[1]] = favorites[args[1]] or {}
                    favorites[args[1]][args[2]] = args[3] or nil
                    saveConfig()
                    task.spawn(function() pcall(function() DataController.CurrentData:Replicate("FavoritedCosmetics") end) end)
                end
                return
            end
            return oldNamecall(self, ...)
        end)
    end
end

local EmoteController
pcall(function()
    EmoteController = require(controllers:WaitForChild("EmoteController", 10))
    if EmoteController and EmoteController.GetEmotes then
        local originalGetEmotes = EmoteController.GetEmotes
        EmoteController.GetEmotes = function(self)
            local emotes = originalGetEmotes(self)
            if not UnlockAll.Enabled then return emotes end
            for name, cosmetic in pairs(CosmeticLibrary.Cosmetics) do
                if cosmetic and (cosmetic.Type == "Dance" or cosmetic.Type == "Emote" or name:lower():find("dance") or name:lower():find("emote")) then
                    if not emotes[name] then
                        emotes[name] = {
                            Name = name,
                            Type = cosmetic.Type,
                            ObjectID = cosmetic.ObjectID,
                            Enum = cosmetic.Enum
                        }
                    end
                end
            end
            return emotes
        end
    end
end)

-- ==================== WRAPS ====================
local originalOwnsCosmeticWrap = CosmeticLibrary.OwnsCosmetic
CosmeticLibrary.OwnsCosmetic = function(self, inventory, name, weapon)
    if name:find("MISSING_") then return originalOwnsCosmeticWrap(self, inventory, name, weapon) end
    if not UnlockAll.Enabled then return originalOwnsCosmeticWrap(self, inventory, name, weapon) end
    local cosmetic = CosmeticLibrary.Cosmetics[name]
    if cosmetic and (cosmetic.Type == "Wrap" or cosmetic.Type == "Wrapping" or name:lower():find("wrap")) then return true end
    return originalOwnsCosmeticWrap(self, inventory, name, weapon)
end

local originalGetWrapVer = DataController.Get
DataController.Get = function(self, key)
    local data = originalGetWrapVer(self, key)
    if not UnlockAll.Enabled then return data end
    if key == "CosmeticInventory" then
        local proxy = {}
        if data then for k, v in pairs(data) do
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and (cosmetic.Type == "Wrap" or cosmetic.Type == "Wrapping" or k:lower():find("wrap")) then proxy[k] = v end
        end end
        return setmetatable(proxy, {__index = function(t, k)
            local cosmetic = CosmeticLibrary.Cosmetics[k]
            if cosmetic and (cosmetic.Type == "Wrap" or cosmetic.Type == "Wrapping" or k:lower():find("wrap")) then return true end
            return nil
        end})
    end
    if key == "FavoritedCosmetics" then
        local result = data and table.clone(data) or {}
        for weapon, favs in pairs(favorites) do
            result[weapon] = result[weapon] or {}
            for name, isFav in pairs(favs) do
                local cosmetic = CosmeticLibrary.Cosmetics[name]
                if cosmetic and (cosmetic.Type == "Wrap" or cosmetic.Type == "Wrapping" or name:lower():find("wrap")) then result[weapon][name] = isFav end
            end
        end
        return result
    end
    return data
end

local originalGetWeaponDataWrap = DataController.GetWeaponData
DataController.GetWeaponData = function(self, weaponName)
    local data = originalGetWeaponDataWrap(self, weaponName)
    if not data then return nil end
    local merged = {}
    for key, value in pairs(data) do merged[key] = value end
    merged.Name = weaponName
    if UnlockAll.Enabled and equipped[weaponName] then
        for cosmeticType, cosmeticData in pairs(equipped[weaponName]) do
            if cosmeticType == "Wrap" or cosmeticType == "Wrapping" then merged[cosmeticType] = cosmeticData end
        end
    end
    return merged
end

if hookmetamethod then
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    local dataRemotes = remotes and remotes:FindFirstChild("Data")
    local equipRemote = dataRemotes and dataRemotes:FindFirstChild("EquipCosmetic")
    local favoriteRemote = dataRemotes and dataRemotes:FindFirstChild("FavoriteCosmetic")

    if equipRemote then
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
            if getnamecallmethod() ~= "FireServer" then return oldNamecall(self, ...) end
            local args = {...}
            if self == equipRemote then
                local weaponName, cosmeticType, cosmeticName, options = args[1], args[2], args[3], args[4] or {}
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                if cosmeticType ~= "Wrap" and cosmeticType ~= "Wrapping" then return oldNamecall(self, ...) end
                if cosmeticName and cosmeticName ~= "None" and cosmeticName ~= "" then
                    local inventory = DataController:Get("CosmeticInventory")
                    if inventory and rawget(inventory, cosmeticName) then return oldNamecall(self, ...) end
                end
                equipped[weaponName] = equipped[weaponName] or {}
                if not cosmeticName or cosmeticName == "None" or cosmeticName == "" then
                    equipped[weaponName][cosmeticType] = nil
                    if not next(equipped[weaponName]) then equipped[weaponName] = nil end
                else
                    local cloned = cloneCosmetic(cosmeticName, cosmeticType, {inverted = options.IsInverted, favoritesOnly = options.OnlyUseFavorites})
                    if cloned then equipped[weaponName][cosmeticType] = cloned end
                end
                task.defer(function()
                    pcall(function() DataController.CurrentData:Replicate("WeaponInventory") end)
                    task.wait(0.2)
                    saveConfig()
                end)
                return
            end
            if self == favoriteRemote then
                if not UnlockAll.Enabled then return oldNamecall(self, ...) end
                local cosmetic = CosmeticLibrary.Cosmetics[args[2]]
                if cosmetic and (cosmetic.Type == "Wrap" or cosmetic.Type == "Wrapping" or args[2]:lower():find("wrap")) then
                    favorites[args[1]] = favorites[args[1]] or {}
                    favorites[args[1]][args[2]] = args[3] or nil
                    saveConfig()
                    task.spawn(function() pcall(function() DataController.CurrentData:Replicate("FavoritedCosmetics") end) end)
                end
                return
            end
            return oldNamecall(self, ...)
        end)
    end
end

if ClientItem and ClientItem._CreateViewModel then
    local originalCreateViewModelWrap = ClientItem._CreateViewModel
    ClientItem._CreateViewModel = function(self, viewmodelRef)
        local weaponName = self.Name
        local weaponPlayer = self.ClientFighter and self.ClientFighter.Player
        constructingWeapon = (weaponPlayer == player) and weaponName or nil
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] and equipped[weaponName].Wrap and viewmodelRef then
            local dataKey, wrapKey, nameKey = self:ToEnum("Data"), self:ToEnum("Wrap"), self:ToEnum("Name")
            if viewmodelRef[dataKey] then
                viewmodelRef[dataKey][wrapKey] = equipped[weaponName].Wrap
                viewmodelRef[dataKey][nameKey] = equipped[weaponName].Wrap.Name
            elseif viewmodelRef.Data then
                viewmodelRef.Data.Wrap = equipped[weaponName].Wrap
                viewmodelRef.Data.Name = equipped[weaponName].Wrap.Name
            end
        end
        local result = originalCreateViewModelWrap(self, viewmodelRef)
        constructingWeapon = nil
        return result
    end
end

if viewModelModule then
    local ClientViewModel = require(viewModelModule)
    if ClientViewModel.GetWrap then
        local originalGetWrapFunc = ClientViewModel.GetWrap
        ClientViewModel.GetWrap = function(self)
            if not UnlockAll.Enabled then return originalGetWrapFunc(self) end
            local weaponName = self.ClientItem and self.ClientItem.Name
            local weaponPlayer = self.ClientItem and self.ClientFighter and self.ClientFighter.Player
            if weaponName and weaponPlayer == player and equipped[weaponName] and equipped[weaponName].Wrap then
                return equipped[weaponName].Wrap
            end
            return originalGetWrapFunc(self)
        end
    end
    local originalNewWrap = ClientViewModel.new
    ClientViewModel.new = function(replicatedData, clientItem)
        local weaponPlayer = clientItem.ClientFighter and clientItem.ClientFighter.Player
        local weaponName = constructingWeapon or clientItem.Name
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] then
            local ReplicatedClass = require(ReplicatedStorage.Modules.ReplicatedClass)
            local dataKey = ReplicatedClass:ToEnum("Data")
            replicatedData[dataKey] = replicatedData[dataKey] or {}
            local cosmetics = equipped[weaponName]
            if cosmetics.Wrap then replicatedData[dataKey][ReplicatedClass:ToEnum("Wrap")] = cosmetics.Wrap end
        end
        local result = originalNewWrap(replicatedData, clientItem)
        if UnlockAll.Enabled and weaponPlayer == player and equipped[weaponName] and equipped[weaponName].Wrap and result._UpdateWrap then
            result:_UpdateWrap()
            task.delay(0.1, function() if not result._destroyed then result:_UpdateWrap() end end)
        end
        return result
    end
end

-- ==================== FINAL ====================
pcall(function()
    local ViewProfile = require(player.PlayerScripts.Modules.Pages.ViewProfile)
    if ViewProfile and ViewProfile.Fetch then
        local originalFetch = ViewProfile.Fetch
        ViewProfile.Fetch = function(self, targetPlayer)
            viewingProfile = targetPlayer
            return originalFetch(self, targetPlayer)
        end
    end
end)

loadConfig()

local StrechedRes = Combat:Section({ Name = "Streched Resolution", Side = 2 })


getgenv().Resolution = {
    [".gg/scripters"] = 0.65
}

local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")

local ResolutionEnabled = false
local ResolutionScale = getgenv().Resolution[".gg/scripters"]
local ResolutionConnection

local ResolutionToggle = StrechedRes:Toggle({
    Name = 'Resolution',
    Flag = 'ResolutionToggle',
    Default = false,
    Callback = function(v)
        ResolutionEnabled = v
        if ResolutionConnection then
            ResolutionConnection:Disconnect()
            ResolutionConnection = nil
        end
        if v then
            ResolutionConnection = RunService.RenderStepped:Connect(function()
                Camera.CFrame = Camera.CFrame * CFrame.new(
                    0, 0, 0,
                    1, 0, 0,
                    0, ResolutionScale, 0,
                    0, 0, 1
                )
            end)
        end
    end,
})

local ResolutionSlider = StrechedRes:Slider({
    Name = 'Resolution Scale',
    Flag = 'ResolutionScale',
    Default = getgenv().Resolution[".gg/scripters"],
    Min = 0.1,
    Max = 1,
    Decimals = 0.1,
    Suffix = '%',
    Callback = function(v)
        ResolutionScale = v
        getgenv().Resolution[".gg/scripters"] = v
        if ResolutionEnabled then
            if ResolutionConnection then
                ResolutionConnection:Disconnect()
            end
            ResolutionConnection = RunService.RenderStepped:Connect(function()
                Camera.CFrame = Camera.CFrame * CFrame.new(
                    0, 0, 0,
                    1, 0, 0,
                    0, ResolutionScale, 0,
                    0, 0, 1
                )
            end)
        end
    end,
})

if getgenv().gg_scripters == nil then
    ResolutionConnection = RunService.RenderStepped:Connect(function()
        if ResolutionEnabled then
            Camera.CFrame = Camera.CFrame * CFrame.new(
                0, 0, 0,
                1, 0, 0,
                0, ResolutionScale, 0,
                0, 0, 1
            )
        end
    end)
end

task.spawn(function()
    task.wait(5)
    ResolutionEnabled = false
    if ResolutionConnection then
        ResolutionConnection:Disconnect()
        ResolutionConnection = nil
    end
end)


local Hitsound = Combat:Section({ Name = "HitSound", Side = 1 })

local Players = game:GetService("Players")

local soundtochange = "rbxassetid://2062016772"

local sounds = {
    ["Default"] = "rbxassetid://2062016772",
    ["Gamesense"] = "rbxassetid://4817809188",
    ["CS:GO"] = "rbxassetid://6937353691",
    ["Among Us"] = "rbxassetid://5700183626",
    ["Neverlose"] = "rbxassetid://8726881116",
    ["TF2 Critical"] = "rbxassetid://296102734",
    ["Mario"] = "rbxassetid://2815207981",
    ["Rust"] = "rbxassetid://1255040462",
    ["Call of Duty"] = "rbxassetid://5952120301",
    ["Steve"] = "rbxassetid://4965083997",
    ["Bamboo"] = "rbxassetid://3769434519",
    ["Minecraft"] = "rbxassetid://4018616850",
    ["TF2"] = "rbxassetid://2868331684"
}

local HitSoundEnabled = false
local HitSoundVolume = 1
local HitSoundPitch = 1

local viewModel = Players.LocalPlayer
    :WaitForChild("PlayerScripts",5)
    :WaitForChild("Modules",5)
    :WaitForChild("ClientReplicatedClasses",5)
    :WaitForChild("ClientFighter",5)
    :WaitForChild("ClientItem",5)
    :WaitForChild("ClientViewModel",5)

local HitSound = Hitsound:Toggle({
    Name = "HitSound",
    Flag = "HeadHitSoundToggle",
    Default = false,
    Callback = function(Value)
        
        HitSoundEnabled = Value
    end
})

local HitSoundDropdown = Hitsound:Dropdown({
    Name = "Select HitSound",
    Flag = "HeadHitSoundDropdown",
    Items = {
        "Default",
        "Gamesense",
        "CS:GO",
        "Among Us",
        "Neverlose",
        "TF2 Critical",
        "Mario",
        "Rust",
        "Call of Duty",
        "Steve",
        "Bamboo",
        "Minecraft",
        "TF2"
    },
    Default = "Default",
    Callback = function(v)
        if sounds[v] then
            soundtochange = sounds[v]
            
        end
    end
})

local HitSoundVolumeSlider = Hitsound:Slider({
    Name = "Volume",
    Flag = "HitSoundVolume",
    Default = 1,
    Min = 0,
    Max = 10,
    Decimals = 1,
    Callback = function(v)
        HitSoundVolume = v
        
    end
})

local HitSoundPitchSlider = Hitsound:Slider({
    Name = "Pitch",
    Flag = "HitSoundPitch",
    Default = 1,
    Min = 0.1,
    Max = 5,
    Decimals = 1,
    Callback = function(v)
        HitSoundPitch = v
        
    end
})

viewModel.ChildAdded:Connect(function(v)
    if HitSoundEnabled and v:IsA("Sound") and v.SoundId ~= "rbxassetid://16537449730" then
        v.SoundId = soundtochange
        v.PlaybackSpeed = HitSoundPitch
        v.Volume = HitSoundVolume
    end
end)


local Crosshair = Combat:Section({ Name = "Crosshair", Side = 1 })

local CrosshairEnabled = false
local CrossSpinEnabled = false
local CrossSpinSpeed = 5
local CrossPulseEnabled = false
local WatermarkEnabled = false
local CrosshairSize = 20
local CrosshairGap = 5

local Drawing = Drawing or nil

local CrosshairHorizontal1 = nil
local CrosshairHorizontal2 = nil
local CrosshairVertical1 = nil
local CrosshairVertical2 = nil
local WatermarkBlue = nil
local WatermarkViolet = nil

if Drawing then
    CrosshairHorizontal1 = Drawing.new("Line")
    CrosshairHorizontal2 = Drawing.new("Line")
    CrosshairVertical1 = Drawing.new("Line")
    CrosshairVertical2 = Drawing.new("Line")
    WatermarkBlue = Drawing.new("Text")
    WatermarkViolet = Drawing.new("Text")
end

local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

Crosshair:Toggle({
    Name = 'Crosshair',
    Flag = 'Crosshair',
    Default = false,
    Callback = function(v)
        CrosshairEnabled = v
        if not v then
            if CrosshairHorizontal1 then CrosshairHorizontal1.Visible = false end
            if CrosshairHorizontal2 then CrosshairHorizontal2.Visible = false end
            if CrosshairVertical1 then CrosshairVertical1.Visible = false end
            if CrosshairVertical2 then CrosshairVertical2.Visible = false end
            if WatermarkBlue then WatermarkBlue.Visible = false end
            if WatermarkViolet then WatermarkViolet.Visible = false end
        end
    end,
})

Crosshair:Toggle({
    Name = 'CrossSpin',
    Flag = 'CrossSpin',
    Default = false,
    Callback = function(v)
        CrossSpinEnabled = v
    end,
})

Crosshair:Toggle({
    Name = 'CrossPulse',
    Flag = 'CrossPulse',
    Default = false,
    Callback = function(v)
        CrossPulseEnabled = v
    end,
})

Crosshair:Toggle({
    Name = 'Crosshair Watermark',
    Flag = 'Crosswatermark',
    Default = false,
    Callback = function(v)
        WatermarkEnabled = v
        if not v then
            if WatermarkBlue then WatermarkBlue.Visible = false end
            if WatermarkViolet then WatermarkViolet.Visible = false end
        end
    end,
})

Crosshair:Slider({
    Name = 'Spin Speed',
    Flag = 'CrossSpinSpeed',
    Default = 5,
    Min = 1,
    Max = 20,
    Decimals = 1,
    Callback = function(v)
        CrossSpinSpeed = v
    end,
})

Crosshair:Slider({
    Name = 'Crosshair Size',
    Flag = 'CrosshairSize',
    Default = 20,
    Min = 5,
    Max = 60,
    Decimals = 1,
    Callback = function(v)
        CrosshairSize = v
    end,
})

Crosshair:Slider({
    Name = 'Crosshair Gap',
    Flag = 'CrosshairGap',
    Default = 5,
    Min = 0,
    Max = 30,
    Decimals = 1,
    Callback = function(v)
        CrosshairGap = v
    end,
})

local function GetGradientColor(t)
    local r = math.abs(math.sin(t * math.pi))
    local g = math.abs(math.sin(t * math.pi + 2 * math.pi / 3))
    local b = math.abs(math.sin(t * math.pi + 4 * math.pi / 3))
    return Color3.new(r, g, b)
end

local function SetLineVisible(line, visible)
    if line then line.Visible = visible end
end

RunService.RenderStepped:Connect(function()
    task.spawn(function()
        task.wait()
    end)
    if not CrosshairEnabled then return end

    local mousePos = UIS:GetMouseLocation()
    local t = tick()

    local size = CrosshairSize
    if CrossPulseEnabled then
        size = CrosshairSize + 8 * math.sin(t * 5)
    end

    local gap = CrosshairGap

    local rotation = 0
    if CrossSpinEnabled then
        rotation = t * CrossSpinSpeed
    end

    local cosRot = math.cos(rotation)
    local sinRot = math.sin(rotation)

    local lineColor = GetGradientColor(t * 0.5)
    local cx, cy = mousePos.X, mousePos.Y

    if CrosshairHorizontal1 then
        CrosshairHorizontal1.From = Vector2.new(cx - size * cosRot, cy - size * sinRot)
        CrosshairHorizontal1.To   = Vector2.new(cx - gap  * cosRot, cy - gap  * sinRot)
        CrosshairHorizontal1.Color = lineColor
        CrosshairHorizontal1.Thickness = 2
        CrosshairHorizontal1.Visible = true
    end

    if CrosshairHorizontal2 then
        CrosshairHorizontal2.From = Vector2.new(cx + gap  * cosRot, cy + gap  * sinRot)
        CrosshairHorizontal2.To   = Vector2.new(cx + size * cosRot, cy + size * sinRot)
        CrosshairHorizontal2.Color = lineColor
        CrosshairHorizontal2.Thickness = 2
        CrosshairHorizontal2.Visible = true
    end

    if CrosshairVertical1 then
        CrosshairVertical1.From = Vector2.new(cx + size * sinRot, cy - size * cosRot)
        CrosshairVertical1.To   = Vector2.new(cx + gap  * sinRot, cy - gap  * cosRot)
        CrosshairVertical1.Color = lineColor
        CrosshairVertical1.Thickness = 2
        CrosshairVertical1.Visible = true
    end

    if CrosshairVertical2 then
        CrosshairVertical2.From = Vector2.new(cx - gap  * sinRot, cy + gap  * cosRot)
        CrosshairVertical2.To   = Vector2.new(cx - size * sinRot, cy + size * cosRot)
        CrosshairVertical2.Color = lineColor
        CrosshairVertical2.Thickness = 2
        CrosshairVertical2.Visible = true
    end

    if WatermarkEnabled then
        local yPos = cy + size + 10

        local blueShift = math.abs(math.sin(t * 1.2))
        local blueColor = Color3.new(blueShift * 0.3, 0.5 + blueShift * 0.5, 1)

        if WatermarkBlue then
            WatermarkBlue.Text = "Elite config lua"
            WatermarkBlue.Size = 14
            WatermarkBlue.Font = 2
            WatermarkBlue.Color = blueColor
            WatermarkBlue.Outline = true
            WatermarkBlue.OutlineColor = Color3.new(0, 0, 0)
            WatermarkBlue.Position = Vector2.new(cx - 52, yPos)
            WatermarkBlue.Visible = true
        end

        local violetShift = math.abs(math.sin(t * 1.2 + 0.5))
        local violetColor = Color3.new(0.5 + violetShift * 0.4, 0, 0.8 + violetShift * 0.2)

        if WatermarkViolet then
            WatermarkViolet.Text = ".VIP"
            WatermarkViolet.Size = 14
            WatermarkViolet.Font = 2
            WatermarkViolet.Color = violetColor
            WatermarkViolet.Outline = true
            WatermarkViolet.OutlineColor = Color3.new(0, 0, 0)
            WatermarkViolet.Position = Vector2.new(cx + 20, yPos)
            WatermarkViolet.Visible = true
        end
    else
        if WatermarkBlue then WatermarkBlue.Visible = false end
        if WatermarkViolet then WatermarkViolet.Visible = false end
    end
end)
local Device = Combat:Section({ Name = "Device", Side = 2 })
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

_G.NvSettings = {
    DeviceSpoofer = false,
    SpoofedDevice = "MouseKeyboard"
}

local function SaveSettings()
    local success, encoded = pcall(function()
        return HttpService:JSONEncode(_G.NvSettings)
    end)
    if success then
        writefile("nvhub_device_spoofer_cfg.json", encoded)
    end
end

local function ApplyDeviceSpoof(deviceName)
    _G.NvSettings.SpoofedDevice = deviceName
    SaveSettings()

    pcall(function()
        local ControlRemote = ReplicatedStorage
            :WaitForChild("Remotes")
            :WaitForChild("Replication")
            :WaitForChild("Fighter")
            :WaitForChild("SetControls")
        ControlRemote:FireServer(deviceName)
    end)
end


local Devices = Device:Toggle({
    Name = "Device Spoofer",
    Flag = "DeviceSpoofer",
    Default = false,
    Callback = function(Value)
        _G.NvSettings.DeviceSpoofer = Value
        if not Value then
            _G.NvSettings.SpoofedDevice = nil
            SaveSettings()
        end
    end
})

local Device = Device:Dropdown({
    Name = "Select Device",
    Flag = "DeviceDropdown",
    Items = { 'MouseKeyboard', 'Gamepad', 'Touch', 'VR' },
    Default = "",
    Callback = function(Value)
        if Value and _G.NvSettings.DeviceSpoofer then
            task.spawn(function()
                task.wait()
                ApplyDeviceSpoof(Value)
            end)
        end
    end
})

local RightSection = Humans:Section({ Name = "Box", Side = 1 })
local Left = Humans:Section({ Name = "Ring", Side = 2 })
local Up = Humans:Section({ Name = "Names", Side = 2})
local dist = Humans:Section({ Name = "Distances", Side = 2})
local Chams = Humans:Section({ Name = "Chams", Side = 2})
local MatchaEsp = loadstring(_http('https://raw.githubusercontent.com/alebinh60/asmobile/refs/heads/main/esplib'))()
local esp = MatchaEsp

local BoxESP = RightSection:Toggle({
    Name = 'Show Box ',
    Flag = 'BoxESPToggle',
    Default = false,
    Callback = function(Value)
        esp.State.BoxEnabled = Value
    end,
})
BoxESP:Colorpicker({
    Flag = 'BoxColorPicker',
    Default = Color3.new(0.403922, 0.349020, 0.701961),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.BoxColor = Value
        for _, espObj in pairs(esp.Caches.BoxCache) do
            espObj.Box.Color = Value
        end
    end,
})


local BoxGradient = RightSection:Toggle({
    Name = 'Box Gradient',
    Flag = 'BoxGradientToggle',
    Default = false,
    Callback = function(Value)
        esp.Config.BoxGradientEnabled = Value
    end,
})
BoxGradient:Colorpicker({
    Flag = 'BoxGradientColor1',
    Default = Color3.new(0.403922, 0.34902, 0.701961),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.BoxGradientColor1 = Value
        for _, espObj in pairs(esp.Caches.BoxCache) do
            espObj.Gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, esp.Config.BoxGradientColor1),
                ColorSequenceKeypoint.new(0.5, esp.Config.BoxGradientColor2),
                ColorSequenceKeypoint.new(1, esp.Config.BoxGradientColor1)
            })
        end
    end,
})
BoxGradient:Colorpicker({
    Flag = 'BoxGradientColor2',
    Default = Color3.new(0.8, 0.4, 1),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.BoxGradientColor2 = Value
        for _, espObj in pairs(esp.Caches.BoxCache) do
            espObj.Gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, esp.Config.BoxGradientColor1),
                ColorSequenceKeypoint.new(0.5, esp.Config.BoxGradientColor2),
                ColorSequenceKeypoint.new(1, esp.Config.BoxGradientColor1)
            })
        end
    end,
})

RightSection:Slider({
    Name = 'Box Fill Transparency',
    Flag = 'BoxFillTransparencySlider',
    Default = 0.5,
    Min = 0,
    Max = 1,
    Decimals = 0.1,
    Suffix = '',
    Callback = function(Value)
        esp.Config.BoxFillTransparency = Value
        for _, espObj in pairs(esp.Caches.BoxCache) do
            espObj.FillFrame.BackgroundTransparency = Value
        end
    end,
})

-- Box Outline
local Box = RightSection:Toggle({
    Name = 'Box Outline',
    Flag = 'BoxOutlineToggle',
    Default = true,
    Callback = function(Value)
        esp.Config.BoxOutlineEnabled = Value
        for _, espObj in pairs(esp.Caches.BoxCache) do
            espObj.Stroke.Enabled = Value
            espObj.BoxOutline.Visible = Value and not esp.Config.BoxGradientEnabled
        end
    end,
})
Box:Colorpicker({
    Flag = 'BoxOutlineColor',
    Default = Color3.new(0, 0, 0),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.BoxOutlineColor = Value
        for _, espObj in pairs(esp.Caches.BoxCache) do
            espObj.Stroke.Color = Value
            espObj.BoxOutline.Color = Value
        end
    end,
})

-- Ring ESP
local Ring = Left:Toggle({
    Name = 'Show Ring ',
    Flag = 'RingESPToggle',
    Default = false,
    Callback = function(Value)
        if Value then
            esp:InitiateRing(Color3.new(1, 1, 1))
        else
            esp.State.RingEnabled = false
        end
    end,
})
Ring:Colorpicker({
    Flag = 'RingColorPicker',
    Default = Color3.new(1, 1, 1),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.RingColor = Value
        for _, data in pairs(esp.Caches.RingCache) do
            data.Ring.Color3 = Value
        end
    end,
})

-- Name ESP
local Names = Up:Toggle({
    Name = 'Show Names ',
    Flag = 'NameESPToggle',
    Default = false,
    Callback = function(Value)
        esp:InitiateName(Value)
    end,
})

local Distances = dist:Toggle({
    Name = 'Show Distance',
    Flag = 'DistanceESPToggle',
    Default = false,
    Callback = function(Value)
        esp:InitiateDistance(Value)
    end,
})
-- Skeleton ESP
local Skeleton = RightSection:Toggle({
    Name = 'Show Skeleton ',
    Flag = 'SkeletonESPToggle',
    Default = false,
    Callback = function(Value)
        if Value then
            esp:InitiateSkeleton(Color3.new(0.403922, 0.349020, 0.701961))
        else
            esp.State.SkeletonEnabled = false
        end
    end,
})
Skeleton:Colorpicker({
    Flag = 'SkeletonColorPicker',
    Default = Color3.new(0.403922, 0.349020, 0.701961),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.SkeletonColor = Value
        for _, skeleton in pairs(esp.Caches.SkeletonCache) do
            for _, line in pairs(skeleton) do
                line.Color = Value
            end
        end
    end,
})

-- Health Bar ESP
RightSection:Toggle({
    Name = 'Show Health Bar',
    Flag = 'HealthBarESPToggle',
    Default = false,
    Callback = function(Value)
        esp.State.HealthBarEnabled = Value
    end,
})

-- Health Text ESP
local HealthText = RightSection:Toggle({
    Name = 'Show Health Text',
    Flag = 'HealthTextESPToggle',
    Default = false,
    Callback = function(Value)
        esp.State.HealthTextEnabled = Value
    end,
})
HealthText:Colorpicker({
    Flag = 'HealthTextColorPicker',
    Default = Color3.new(1, 1, 1),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.HealthTextColor = Value
        for _, espObj in pairs(esp.Caches.HealthCache) do
            espObj.HealthText.Color = Value
        end
    end,
})

RightSection:Slider({
    Name = 'Health Bar Smoothness',
    Flag = 'HealthBarLerpSpeed',
    Default = 0.15,
    Min = 0.05,
    Max = 0.5,
    Decimals = 0.1,
    Suffix = '',
    Callback = function(Value)
        esp.Config.HealthBarLerpSpeed = Value
    end,
})

-- Tracer ESP
local Tracer = RightSection:Toggle({
    Name = 'Show Tracers',
    Flag = 'TracerESPToggle',
    Default = false,
    Callback = function(Value)
        if Value then
            esp:InitiateTracer(Color3.new(0.403922, 0.349020, 0.701961), esp.Config.TracerOrigin)
        else
            esp.State.TracerEnabled = false
        end
    end,
})
Tracer:Colorpicker({
    Flag = 'TracerColorPicker',
    Default = Color3.new(0.403922, 0.349020, 0.701961),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.TracerColor = Value
        for _, tracer in pairs(esp.Caches.TracerCache) do
            tracer.Color = Value
        end
    end,
})

RightSection:Dropdown({
    Name = 'Tracer Origin',
    Flag = 'TracerOriginDropdown',
    Default = 'Bottom Screen',
    Items = {'Bottom Screen', 'Cursor', 'Top Screen'},
    Callback = function(Value)
        esp.Config.TracerOrigin = Value
    end,
})


local Cham = Chams:Toggle({
    Name = 'Chams',
    Flag = 'ChamsToggle',
    Default = false,
    Callback = function(Value)
        if Value then
            esp:InitiateChams(Color3.new(0.403922, 0.34902, 0.701961))
        else
            esp.State.ChamsEnabled = false
        end
    end,
})
Cham:Colorpicker({
    Flag = 'ChamsColorPicker',
    Default = Color3.new(0.403922, 0.34902, 0.701961),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.ChamsColor = Value
        for _, chams in pairs(esp.Caches.ChamsCache) do
            chams.FillColor = Value
        end
    end,
})
Cham:Colorpicker({
    Flag = 'ChamsOutlineColorPicker',
    Default = Color3.new(1, 1, 1),
    Alpha = 1,
    Callback = function(Value)
        esp.Config.ChamsOutlineColor = Value
        for _, chams in pairs(esp.Caches.ChamsCache) do
            chams.OutlineColor = Value
        end
    end,
})
RightSection:Slider({
    Name = 'Chams Transparency',
    Flag = 'ChamFillTransparency',
    Default = 0.5,
    Min = 0,
    Max = 1,
    Decimals = 0.1,
    Suffix = '',
    Callback = function(Value)
        esp.Config.ChamsFillTransparency = Value
        for _, chams in pairs(esp.Caches.ChamsCache) do
            chams.FillTransparency = Value
        end
    end,
})

RightSection:Toggle({
    Name = 'Team Check',
    Flag = 'TeamCheckToggle',
    Default = true,
    Callback = function(Value)
        esp:TeamCheck(Value)
    end,
})

RightSection:Slider({
    Name = 'ESP Distance',
    Flag = 'ESPDistanceSlider',
    Default = 1000,
    Min = 100,
    Max = 1000,
    Decimals = 1,
    Suffix = ' studs',
    Callback = function(Value)
        esp:SetDistance(Value)
    end,
})


esp:Initialize()
task.wait(1)
coroutine.wrap(function()
end)




-- ==========================================
-- MOVEMENT (Fly, Noclip, Walk Speed, Immune)
-- ==========================================
local RS_M = game:GetService("RunService")
local UIS_M = game:GetService("UserInputService")
local LP_M = game:GetService("Players").LocalPlayer

local SM = {fly=false,noclip=false,ijump=false,speed=16,flyspd=50,conns={}}
local fv_m, fg_m, fc_m
local wsEnabled_m = false
local wsConn_m = nil
local immuneEnabled_m = false
local immuneCons_m = {}

local function startFly_m()
    local c=LP_M.Character; if not c then return end
    local r=c:FindFirstChild("HumanoidRootPart"); local h=c:FindFirstChild("Humanoid"); if not r or not h then return end
    SM.fly=true; h.WalkSpeed=0; h.JumpPower=0
    fv_m=Instance.new("BodyVelocity"); fv_m.MaxForce=Vector3.new(9e9,9e9,9e9); fv_m.Velocity=Vector3.zero; fv_m.Parent=r
    fg_m=Instance.new("BodyGyro"); fg_m.MaxTorque=Vector3.new(9e9,9e9,9e9); fg_m.D=100; fg_m.P=10000; fg_m.CFrame=r.CFrame; fg_m.Parent=r
    local cam=workspace.CurrentCamera
    fc_m=RS_M.RenderStepped:Connect(function()
        if not SM.fly or not r or not r.Parent then if fc_m then fc_m:Disconnect() end return end
        local d=Vector3.zero
        if UIS_M:IsKeyDown(Enum.KeyCode.W) then d=d+cam.CFrame.LookVector end
        if UIS_M:IsKeyDown(Enum.KeyCode.S) then d=d-cam.CFrame.LookVector end
        if UIS_M:IsKeyDown(Enum.KeyCode.A) then d=d-cam.CFrame.RightVector end
        if UIS_M:IsKeyDown(Enum.KeyCode.D) then d=d+cam.CFrame.RightVector end
        if UIS_M:IsKeyDown(Enum.KeyCode.Space) then d=d+Vector3.new(0,1,0) end
        if UIS_M:IsKeyDown(Enum.KeyCode.LeftShift) then d=d-Vector3.new(0,1,0) end
        if d==Vector3.zero and h.MoveDirection.Magnitude>0 then
            d=cam.CFrame.LookVector*h.MoveDirection.Z*-1+cam.CFrame.RightVector*h.MoveDirection.X
        end
        fv_m.Velocity=d.Magnitude>0 and d.Unit*SM.flyspd or Vector3.zero
        fg_m.CFrame=CFrame.new(r.Position,r.Position+cam.CFrame.LookVector)
    end)
end
local function stopFly_m()
    SM.fly=false
    local c=LP_M.Character; if c then local h=c:FindFirstChild("Humanoid"); if h then h.WalkSpeed=16; h.JumpPower=50 end end
    if fv_m and fv_m.Parent then fv_m:Destroy() end
    if fg_m and fg_m.Parent then fg_m:Destroy() end
end
local function startNoclip_m()
    SM.noclip=true
    local con; con=RS_M.Stepped:Connect(function()
        if not SM.noclip then con:Disconnect(); return end
        local c=LP_M.Character; if not c then return end
        for _,p in ipairs(c:GetDescendants()) do if p:IsA("BasePart") then pcall(function() p.CanCollide=false end) end end
    end)
end
UIS_M.JumpRequest:Connect(function()
    if not SM.ijump then return end
    local c=LP_M.Character; if not c then return end
    local h=c:FindFirstChild("Humanoid"); if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
end)
local function startImmune_m()
    immuneEnabled_m=true
    local hc; hc=RS_M.Heartbeat:Connect(function()
        if not immuneEnabled_m then hc:Disconnect(); return end
        local c=LP_M.Character; if not c then return end
        local h=c:FindFirstChild("Humanoid"); if not h then return end
        if h.Health<h.MaxHealth then h.Health=h.MaxHealth end
    end)
    table.insert(immuneCons_m,hc)
    pcall(function()
        local mt=getrawmetatable(game); local oldNC=rawget(mt,"__namecall")
        setreadonly(mt,false)
        rawset(mt,"__namecall",newcclosure(function(self,...)
            if immuneEnabled_m and getnamecallmethod()=="TakeDamage" then
                local c=LP_M.Character; if c and self==c:FindFirstChild("Humanoid") then return end
            end
            return oldNC(self,...)
        end))
        setreadonly(mt,true)
    end)
end
local function stopImmune_m()
    immuneEnabled_m=false
    for _,c in ipairs(immuneCons_m) do pcall(function() c:Disconnect() end) end
    table.clear(immuneCons_m)
end
LP_M.CharacterAdded:Connect(function(c)
    task.wait(0.5)
    if SM.fly then stopFly_m(); startFly_m() end
    if immuneEnabled_m then stopImmune_m(); startImmune_m() end
    if wsEnabled_m then
        local h=c:FindFirstChild("Humanoid"); if h then h.WalkSpeed=SM.speed end
    end
end)

local MovPage=Window:Page({Name="Movement"})
local MovSub=MovPage:SubPage({Name="Speed"})
local FlySub=MovPage:SubPage({Name="Fly"})
local MovS=MovSub:Section({Name="Elite config lua",Side=1})
local FlyS=FlySub:Section({Name="Elite config lua",Side=1})

MovS:Toggle({Name="Enable Walk Speed",Flag="WSToggle",Default=false,
    Callback=function(v)
        wsEnabled_m=v
        local c=LP_M.Character; local h=c and c:FindFirstChild("Humanoid")
        if h then
            if v then
                h.WalkSpeed=SM.speed
                if wsConn_m then wsConn_m:Disconnect() end
                wsConn_m=RS_M.Heartbeat:Connect(function()
                    if not wsEnabled_m then wsConn_m:Disconnect(); wsConn_m=nil; return end
                    if h and h.Parent and h.WalkSpeed~=SM.speed then h.WalkSpeed=SM.speed end
                end)
            else
                if wsConn_m then wsConn_m:Disconnect(); wsConn_m=nil end
                h.WalkSpeed=16
            end
        end
    end})
MovS:Slider({Name="Walk Speed",Flag="WSVal",Default=16,Min=0,Max=500,Decimals=1,Suffix=" ",
    Callback=function(v) SM.speed=v; if wsEnabled_m then local c=LP_M.Character; if c then local h=c:FindFirstChild("Humanoid"); if h then h.WalkSpeed=v end end end end})
MovS:Toggle({Name="Noclip",Flag="NoclipT",Default=false,Callback=function(v) if v then startNoclip_m() else SM.noclip=false end end})
MovS:Toggle({Name="Infinite Jump",Flag="InfJumpT",Default=false,Callback=function(v) SM.ijump=v end})
MovS:Toggle({Name="Immune to All",Flag="ImmuneT",Default=false,
    Callback=function(v) if v then startImmune_m() else stopImmune_m() end end})
FlyS:Slider({Name="Fly Speed",Flag="FlySpdT",Default=50,Min=10,Max=300,Decimals=1,Suffix=" ",
    Callback=function(v) SM.flyspd=v end})
FlyS:Toggle({Name="Fly",Flag="FlyT",Default=false,
    Callback=function(v) if v then startFly_m() else stopFly_m() end end})

-- RAGE BOT
local RagePage=Window:Page({Name="Rage Bot"})
local RageSub=RagePage:SubPage({Name="Rage"})
local RageS=RageSub:Section({Name="Elite config lua",Side=1})
local RageS2=RageSub:Section({Name="Config",Side=2})

local RB={orbit=false,silentAuto=false,antiaim=false,autoShoot=false,orbitRadius=6,orbitHeight=4,orbitSpeed=0.18,shootDelay=0.15}
local rbAngle_m=0
local rbLastShot_m=0
local rbCon_m=nil

local function rbGetTarget_m()
    local closest,minDist=nil,math.huge
    local lp=game:GetService("Players").LocalPlayer
    local char=lp.Character; if not char then return nil end
    local root=char:FindFirstChild("HumanoidRootPart"); if not root then return nil end
    for _,p in pairs(game:GetService("Players"):GetPlayers()) do
        if p~=lp and p.Character then
            local hum=p.Character:FindFirstChild("Humanoid")
            if hum and hum.Health>0 then
                local hrp=p.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local d=(hrp.Position-root.Position).Magnitude
                    if d<minDist then minDist=d; closest=p end
                end
            end
        end
    end
    return closest
end

rbCon_m=RS_M.RenderStepped:Connect(function()
    if not RB.orbit and not RB.silentAuto and not RB.antiaim and not RB.autoShoot then return end
    local lp=game:GetService("Players").LocalPlayer
    local char=lp.Character; if not char then return end
    local root=char:FindFirstChild("HumanoidRootPart"); if not root then return end
    local target=rbGetTarget_m(); if not target or not target.Character then return end
    local hrp=target.Character:FindFirstChild("HumanoidRootPart"); if not hrp then return end
    local head=target.Character:FindFirstChild("Head"); if not head then return end
    if RB.orbit then
        rbAngle_m=rbAngle_m+RB.orbitSpeed
        root.CFrame=CFrame.new(hrp.Position+Vector3.new(math.cos(rbAngle_m)*RB.orbitRadius,RB.orbitHeight,math.sin(rbAngle_m)*RB.orbitRadius),hrp.Position)
        root.AssemblyLinearVelocity=Vector3.zero
    end
    if RB.antiaim then
        local t=tick()
        if math.floor(t*30)%2==0 then
            root.CFrame=CFrame.new(root.Position+Vector3.new(math.sin(t*20)*10,0,math.cos(t*20)*10))
        end
    end
    if RB.silentAuto and (tick()-rbLastShot_m)>RB.shootDelay then
        rbLastShot_m=tick()
        pcall(function() game:GetService("ReplicatedStorage").Remotes.Attack:FireServer(head) end)
    end
    if RB.autoShoot and (tick()-rbLastShot_m)>RB.shootDelay then
        local cam=workspace.CurrentCamera
        local params=RaycastParams.new()
        params.FilterType=Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances={char}
        local result=workspace:Raycast(cam.CFrame.Position,head.Position-cam.CFrame.Position,params)
        if result and result.Instance and result.Instance:IsDescendantOf(target.Character) then
            rbLastShot_m=tick()
            pcall(function() game:GetService("ReplicatedStorage").Remotes.Attack:FireServer(head) end)
        end
    end
end)

RageS:Toggle({Name="Orbit",Flag="RBOrbit",Default=false,Callback=function(v) RB.orbit=v end})
RageS:Toggle({Name="Silent Auto-Fire",Flag="RBSilent",Default=false,Callback=function(v) RB.silentAuto=v end})
RageS:Toggle({Name="Anti-Aim / Desync",Flag="RBAntiaim",Default=false,Callback=function(v) RB.antiaim=v end})
RageS:Toggle({Name="Auto-Shoot (LOS)",Flag="RBAutoShoot",Default=false,Callback=function(v) RB.autoShoot=v end})
RageS2:Slider({Name="Orbit Radius",Flag="RBRadius",Default=6,Min=2,Max=20,Decimals=1,Suffix=" ",Callback=function(v) RB.orbitRadius=v end})
RageS2:Slider({Name="Orbit Height",Flag="RBHeight",Default=4,Min=0,Max=20,Decimals=1,Suffix=" ",Callback=function(v) RB.orbitHeight=v end})
RageS2:Slider({Name="Orbit Speed",Flag="RBSpeed",Default=0.18,Min=0.05,Max=1,Decimals=0.01,Suffix=" ",Callback=function(v) RB.orbitSpeed=v end})
RageS2:Slider({Name="Fire Delay",Flag="RBDelay",Default=0.15,Min=0.05,Max=1,Decimals=0.05,Suffix="s",Callback=function(v) RB.shootDelay=v end})

Library:Notification("Elite config lua", 3, Library.Theme["Accent"])


Window:CreateSettingsPage()
--
loadstring(_http("https://pastebin.com/raw/Lm3kgziz"))()