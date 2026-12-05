local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("AbyssRemotes")
local discoveryUpdate = remotes:WaitForChild("DiscoveryUpdate")
local getDiscoveries = remotes:WaitForChild("GetDiscoveries")
local CreatureDex = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CreatureDex"))

local discoveries = {}
local ok, saved = pcall(function()
    return getDiscoveries:InvokeServer()
end)
if ok and type(saved) == "table" then discoveries = saved end

local gui = Instance.new("ScreenGui")
gui.Name = "AbyssDiscoveryBook"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local openButton = Instance.new("TextButton")
openButton.Name = "BookButton"
openButton.Size = UDim2.fromOffset(150, 44)
openButton.Position = UDim2.new(0, 22, 1, -72)
openButton.BackgroundColor3 = Color3.fromRGB(11, 38, 55)
openButton.TextColor3 = Color3.fromRGB(120, 244, 229)
openButton.Text = "FIELD JOURNAL"
openButton.Font = Enum.Font.GothamBold
openButton.TextSize = 14
openButton.Parent = gui
Instance.new("UICorner", openButton).CornerRadius = UDim.new(0, 10)

local panel = Instance.new("Frame")
panel.Name = "JournalPanel"
panel.Size = UDim2.fromOffset(430, 360)
panel.Position = UDim2.new(0.5, -215, 0.5, -180)
panel.BackgroundColor3 = Color3.fromRGB(7, 25, 39)
panel.Visible = false
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 0, 48)
title.Position = UDim2.fromOffset(18, 8)
title.BackgroundTransparency = 1
title.Text = "ABYSS  /  FIELD JOURNAL"
title.TextColor3 = Color3.fromRGB(112, 239, 225)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(36, 36)
close.Position = UDim2.new(1, -46, 0, 12)
close.BackgroundColor3 = Color3.fromRGB(25, 55, 69)
close.Text = "×"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 24
close.Font = Enum.Font.Gotham
close.Parent = panel
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 8)

local count = Instance.new("TextLabel")
count.Size = UDim2.new(1, -36, 0, 24)
count.Position = UDim2.fromOffset(18, 55)
count.BackgroundTransparency = 1
count.TextColor3 = Color3.fromRGB(155, 181, 194)
count.Font = Enum.Font.Gotham
count.TextSize = 13
count.TextXAlignment = Enum.TextXAlignment.Left
count.Parent = panel

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -36, 1, -100)
list.Position = UDim2.fromOffset(18, 88)
list.BackgroundColor3 = Color3.fromRGB(12, 39, 55)
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = panel
Instance.new("UICorner", list).CornerRadius = UDim.new(0, 10)

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = list

local function clearEntries()
    for _, child in ipairs(list:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
end

local function render()
    clearEntries()
    local total = 0
    local unlocked = 0
    for _ in pairs(CreatureDex.Creatures) do total += 1 end
    for _ in pairs(discoveries) do unlocked += 1 end
    count.Text = string.format("SPECIES CATALOG  •  %d / %d DISCOVERED", unlocked, total)

    for id, creature in pairs(CreatureDex.Creatures) do
        local found = discoveries[id] ~= nil
        local entry = Instance.new("Frame")
        entry.Size = UDim2.new(1, -8, 0, found and 124 or 76)
        entry.BackgroundColor3 = Color3.fromRGB(18, 51, 68)
        entry.BorderSizePixel = 0
        entry.Parent = list
        Instance.new("UICorner", entry).CornerRadius = UDim.new(0, 8)

        local name = Instance.new("TextLabel")
        name.Size = UDim2.new(1, -24, 0, 28)
        name.Position = UDim2.fromOffset(12, 8)
        name.BackgroundTransparency = 1
        name.TextXAlignment = Enum.TextXAlignment.Left
        name.TextColor3 = found and Color3.fromRGB(117, 241, 223) or Color3.fromRGB(139, 158, 169)
        name.Font = Enum.Font.GothamBold
        name.TextSize = 16
        name.Text = found and creature.Name or "UNKNOWN SPECIES  •  ???"
        name.Parent = entry

        local detail = Instance.new("TextLabel")
        detail.Size = UDim2.new(1, -24, 0, found and 78 or 30)
        detail.Position = UDim2.fromOffset(12, 38)
        detail.BackgroundTransparency = 1
        detail.TextXAlignment = Enum.TextXAlignment.Left
        detail.TextYAlignment = Enum.TextYAlignment.Top
        detail.TextWrapped = true
        detail.Font = Enum.Font.Gotham
        detail.TextSize = 12
        detail.TextColor3 = Color3.fromRGB(175, 199, 208)
        detail.Text = found
            and string.format("%s  •  %s\nDepth: %s\n%s\n\n%s", creature.Rarity, creature.Habitat, creature.Depth, creature.Description, creature.ResearchNote)
            or "Explore the ocean. This entry unlocks when the creature is clearly spotted."
        detail.Parent = entry
    end
end

openButton.MouseButton1Click:Connect(function()
    panel.Visible = not panel.Visible
    if panel.Visible then render() end
end)
close.MouseButton1Click:Connect(function() panel.Visible = false end)

discoveryUpdate.OnClientEvent:Connect(function(creatureId)
    discoveries[creatureId] = os.time()
    render()
    openButton.Text = "NEW DISCOVERY!"
    task.delay(3, function()
        openButton.Text = "FIELD JOURNAL"
    end)
end)

render()