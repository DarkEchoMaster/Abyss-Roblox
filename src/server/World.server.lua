local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local RunService = game:GetService("RunService")

local CreatureDex = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureDex"))
local discoveryStore = DataStoreService:GetDataStore("AbyssDiscoveries_v1")

local remotes = ReplicatedStorage:FindFirstChild("AbyssRemotes") or Instance.new("Folder")
remotes.Name = "AbyssRemotes"
remotes.Parent = ReplicatedStorage

local discoveryUpdate = remotes:FindFirstChild("DiscoveryUpdate") or Instance.new("RemoteEvent")
discoveryUpdate.Name = "DiscoveryUpdate"
discoveryUpdate.Parent = remotes

local getDiscoveries = remotes:FindFirstChild("GetDiscoveries") or Instance.new("RemoteFunction")
getDiscoveries.Name = "GetDiscoveries"
getDiscoveries.Parent = remotes

local playerDiscoveries = {}
local lastSave = {}

local function voxel(parent, name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Color = color
    part.Material = material or Enum.Material.Slate
    part.Anchored = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function buildVoxelMap()
    local old = workspace:FindFirstChild("AbyssVoxelWorld")
    if old then old:Destroy() end

    local world = Instance.new("Folder")
    world.Name = "AbyssVoxelWorld"
    world.Parent = workspace

    voxel(world, "OceanFloor", Vector3.new(700, 18, 700), Vector3.new(0, -72, 0), Color3.fromRGB(20, 47, 62), Enum.Material.Slate)

    local rng = Random.new(4812)
    for i = 1, 85 do
        local x = rng:NextNumber(-300, 300)
        local z = rng:NextNumber(-300, 300)
        local height = rng:NextInteger(10, 38)
        local width = rng:NextInteger(8, 22)
        local rock = voxel(world, "VoxelReef", Vector3.new(width, height, width), Vector3.new(x, -63 + height / 2, z), Color3.fromRGB(rng:NextInteger(22, 38), rng:NextInteger(65, 100), rng:NextInteger(78, 115)))
        rock.Orientation = Vector3.new(0, rng:NextInteger(0, 3) * 90, 0)
    end

    local coralColors = {
        Color3.fromRGB(30, 220, 190),
        Color3.fromRGB(89, 145, 255),
        Color3.fromRGB(191, 105, 235),
        Color3.fromRGB(255, 155, 105),
    }
    for i = 1, 65 do
        local x = rng:NextNumber(-280, 280)
        local z = rng:NextNumber(-280, 280)
        local color = coralColors[rng:NextInteger(1, #coralColors)]
        local height = rng:NextInteger(5, 13)
        for segment = 1, rng:NextInteger(2, 4) do
            voxel(world, "VoxelCoral", Vector3.new(3, height / 2, 3), Vector3.new(x + segment * 2, -62 + segment * height / 3, z), color, Enum.Material.Neon)
        end
    end

    local ruins = Instance.new("Folder")
    ruins.Name = "SunkenRuins"
    ruins.Parent = world
    for i = 1, 8 do
        local x = -95 + i * 25
        voxel(ruins, "RuinedPillar", Vector3.new(12, 36, 12), Vector3.new(x, -45, -115), Color3.fromRGB(66, 91, 105))
        voxel(ruins, "PillarCap", Vector3.new(18, 4, 18), Vector3.new(x, -25, -115), Color3.fromRGB(82, 111, 119))
    end

    local spawn = Instance.new("SpawnLocation")
    spawn.Name = "DiverSpawn"
    spawn.Size = Vector3.new(12, 1, 12)
    spawn.Position = Vector3.new(0, -12, 0)
    spawn.Transparency = 1
    spawn.Anchored = true
    spawn.CanCollide = false
    spawn.Neutral = true
    spawn.Parent = world

    local lighting = game:GetService("Lighting")
    lighting.ClockTime = 1
    lighting.Brightness = 1.2
    lighting.Ambient = Color3.fromRGB(25, 63, 83)
    lighting.OutdoorAmbient = Color3.fromRGB(12, 36, 55)
    lighting.FogColor = Color3.fromRGB(8, 42, 62)
    lighting.FogStart = 80
    lighting.FogEnd = 520
end

local function makeLanternjaw()
    local existing = workspace:FindFirstChild("Lanternjaw")
    if existing then existing:Destroy() end

    local model = Instance.new("Model")
    model.Name = "Lanternjaw"
    model:SetAttribute("CreatureId", "Lanternjaw")
    model.Parent = workspace

    local root = voxel(model, "Root", Vector3.new(8, 6, 13), Vector3.new(0, -35, -165), Color3.fromRGB(24, 54, 78))
    root.Transparency = 1
    root.CanCollide = false
    model.PrimaryPart = root

    local bodyColor = Color3.fromRGB(24, 54, 78)
    local finColor = Color3.fromRGB(37, 100, 119)
    local glow = Color3.fromRGB(60, 238, 220)

    local function piece(name, size, offset, color, material)
        local part = voxel(model, name, size, root.Position + offset, color, material)
        part.CanCollide = false
        return part
    end

    piece("MainBody", Vector3.new(10, 7, 15), Vector3.new(0, 0, 0), bodyColor)
    piece("Head", Vector3.new(9, 8, 7), Vector3.new(0, 1, -9), Color3.fromRGB(32, 72, 91))
    piece("LowerJaw", Vector3.new(7, 2, 6), Vector3.new(0, -4, -10), Color3.fromRGB(14, 36, 54))
    piece("TailBase", Vector3.new(5, 5, 5), Vector3.new(0, 0, 10), finColor)
    piece("TailFinTop", Vector3.new(3, 10, 2), Vector3.new(0, 5, 14), finColor)
    piece("TailFinBottom", Vector3.new(3, 7, 2), Vector3.new(0, -4, 14), finColor)
    piece("LeftFin", Vector3.new(9, 2, 6), Vector3.new(-8, -1, 1), finColor)
    piece("RightFin", Vector3.new(9, 2, 6), Vector3.new(8, -1, 1), finColor)
    piece("DorsalFin", Vector3.new(3, 5, 7), Vector3.new(0, 6, 2), finColor)
    piece("LeftEye", Vector3.new(2, 2, 2), Vector3.new(-4, 2, -11), glow, Enum.Material.Neon)
    piece("RightEye", Vector3.new(2, 2, 2), Vector3.new(4, 2, -11), glow, Enum.Material.Neon)
    piece("LureStem", Vector3.new(1, 7, 1), Vector3.new(0, 7, -10), finColor)
    local lure = piece("GlowingLure", Vector3.new(3, 3, 3), Vector3.new(0, 11, -10), glow, Enum.Material.Neon)
    local light = Instance.new("PointLight")
    light.Color = glow
    light.Brightness = 2
    light.Range = 28
    light.Parent = lure

    for side = -1, 1, 2 do
        for i = 1, 3 do
            piece("GlowMark", Vector3.new(1, 1, 3), Vector3.new(side * 5, 1, i * 3 - 4), glow, Enum.Material.Neon)
        end
    end

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Observe"
    prompt.ObjectText = "Unknown Creature"
    prompt.HoldDuration = 1
    prompt.MaxActivationDistance = 18
    prompt.Parent = root

    return model
end

local function loadPlayer(player)
    local data = {}
    local ok, result = pcall(function()
        return discoveryStore:GetAsync("player_" .. player.UserId)
    end)
    if ok and type(result) == "table" then data = result end
    playerDiscoveries[player.UserId] = data
end

local function savePlayer(player)
    local data = playerDiscoveries[player.UserId]
    if not data then return end
    pcall(function()
        discoveryStore:SetAsync("player_" .. player.UserId, data)
    end)
end

getDiscoveries.OnServerInvoke = function(player)
    return playerDiscoveries[player.UserId] or {}
end

local function discover(player, creatureId)
    local discoveries = playerDiscoveries[player.UserId]
    if not discoveries or discoveries[creatureId] then return end
    discoveries[creatureId] = os.time()
    discoveryUpdate:FireClient(player, creatureId, discoveries[creatureId])
    savePlayer(player)
end

local function startDiscoveryScanner()
    local elapsed = 0
    RunService.Heartbeat:Connect(function(dt)
        elapsed += dt
        if elapsed < 1 then return end
        elapsed = 0

        local monster = workspace:FindFirstChild("Lanternjaw")
        if not monster or not monster.PrimaryPart then return end

        for _, player in ipairs(Players:GetPlayers()) do
            local character = player.Character
            local head = character and character:FindFirstChild("Head")
            if head then
                local distance = (head.Position - monster.PrimaryPart.Position).Magnitude
                if distance <= CreatureDex.Creatures.Lanternjaw.DiscoveryDistance then
                    local direction = monster.PrimaryPart.Position - head.Position
                    local params = RaycastParams.new()
                    params.FilterType = Enum.RaycastFilterType.Exclude
                    params.FilterDescendantsInstances = {character}
                    local hit = workspace:Raycast(head.Position, direction, params)
                    if not hit or hit.Instance:IsDescendantOf(monster) then
                        discover(player, "Lanternjaw")
                    end
                end
            end
        end
    end)
end

buildVoxelMap()
local monster = makeLanternjaw()

local monsterHome = monster:GetPivot()
task.spawn(function()
    local phase = 0
    while monster.Parent do
        phase += 0.1
        local bob = math.sin(phase * 0.45) * 2
        local drift = math.sin(phase * 0.2) * 3
        monster:PivotTo(monsterHome * CFrame.new(0, bob, drift) * CFrame.Angles(0, math.sin(phase * 0.18) * 0.12, 0))
        task.wait(0.1)
    end
end)

Players.PlayerAdded:Connect(loadPlayer)
Players.PlayerRemoving:Connect(function(player)
    savePlayer(player)
    playerDiscoveries[player.UserId] = nil
end)

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(loadPlayer, player)
end

startDiscoveryScanner()

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        savePlayer(player)
    end
end)