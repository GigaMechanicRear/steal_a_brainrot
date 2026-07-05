--[[
    Steal a Brainrot Hub | Rayfield UI
    Auto Steal / ESP / Auto Sell / Speed / Teleport to Items / Anti AFK
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "Steal a Brainrot Hub",
    LoadingTitle = "Steal a Brainrot Hub",
    LoadingSubtitle = "Enjoy!",
    Theme = "Default",
    ConfigurationSaving = { Enabled = false }
})

local State = {
    AutoSteal = false,
    AutoSell = false,
    PlayerESP = false,
    ItemESP = false,
    WalkSpeed = 16,
}

-- ================= Helpers =================
local function getRoot()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    return char:FindFirstChild("HumanoidRootPart")
end

-- Plots folder holds each player's base with brainrots on podiums
local function getPlots()
    return workspace:FindFirstChild("Plots")
end

local function getMyPlot()
    local plots = getPlots()
    if not plots then return nil end
    for _, plot in ipairs(plots:GetChildren()) do
        local sign = plot:FindFirstChild("PlotSign", true)
        local owner = sign and sign:FindFirstChild("YourBase", true)
        if owner and owner.Enabled then
            return plot
        end
    end
    return nil
end

-- Collect brainrot models standing on other players' podiums
local function getStealableBrainrots()
    local result = {}
    local myPlot = getMyPlot()
    local plots = getPlots()
    if not plots then return result end
    for _, plot in ipairs(plots:GetChildren()) do
        if plot ~= myPlot then
            local podiums = plot:FindFirstChild("AnimalPodiums") or plot:FindFirstChild("Podiums")
            if podiums then
                for _, podium in ipairs(podiums:GetChildren()) do
                    local base = podium:FindFirstChild("Base")
                    local spawn = base and base:FindFirstChild("Spawn")
                    local attachment = podium:FindFirstChildWhichIsA("BasePart", true)
                    local overhead = podium:FindFirstChild("Overhead", true)
                    if attachment and overhead then
                        table.insert(result, {podium = podium, part = attachment})
                    end
                end
            end
        end
    end
    return result
end

-- ================= Auto Steal =================
task.spawn(function()
    while task.wait(1) do
        if State.AutoSteal then
            local root = getRoot()
            local targets = getStealableBrainrots()
            if root and #targets > 0 then
                local target = targets[math.random(1, #targets)]
                -- teleport to the podium and trigger the steal prompt
                root.CFrame = target.part.CFrame + Vector3.new(0, 4, 0)
                task.wait(0.4)
                for _, prompt in ipairs(target.podium:GetDescendants()) do
                    if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                        pcall(fireproximityprompt, prompt)
                    end
                end
                task.wait(0.4)
                -- run back to our base to secure the brainrot
                local myPlot = getMyPlot()
                if myPlot then
                    local basePart = myPlot:FindFirstChildWhichIsA("BasePart", true)
                    if basePart then
                        root.CFrame = basePart.CFrame + Vector3.new(0, 6, 0)
                    end
                end
            end
        end
    end
end)

-- ================= Auto Sell =================
task.spawn(function()
    while task.wait(5) do
        if State.AutoSell then
            local remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:FindFirstChild("Events")
            if remotes then
                for _, name in ipairs({"SellBrainrot", "Sell", "SellAll"}) do
                    local remote = remotes:FindFirstChild(name)
                    if remote and remote:IsA("RemoteEvent") then
                        remote:FireServer()
                        break
                    end
                end
            end
        end
    end
end)

-- ================= ESP =================
local espFolder = Instance.new("Folder")
espFolder.Name = "BrainrotESP"
espFolder.Parent = game:GetService("CoreGui")

local function makeHighlight(target, color, text, adorneePart)
    local hl = Instance.new("Highlight")
    hl.Adornee = target
    hl.FillColor = color
    hl.FillTransparency = 0.55
    hl.OutlineColor = Color3.new(1, 1, 1)
    hl.Parent = espFolder
    if adorneePart then
        local billboard = Instance.new("BillboardGui")
        billboard.Adornee = adorneePart
        billboard.Size = UDim2.new(0, 120, 0, 22)
        billboard.StudsOffset = Vector3.new(0, 3.5, 0)
        billboard.AlwaysOnTop = true
        billboard.Parent = espFolder
        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = color
        label.TextStrokeTransparency = 0
        label.TextScaled = true
        label.Parent = billboard
    end
end

task.spawn(function()
    while task.wait(1.2) do
        espFolder:ClearAllChildren()
        if State.PlayerESP then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    local root = plr.Character:FindFirstChild("HumanoidRootPart")
                    makeHighlight(plr.Character, Color3.fromRGB(255, 60, 60), plr.Name, root)
                end
            end
        end
        if State.ItemESP then
            for _, item in ipairs(getStealableBrainrots()) do
                makeHighlight(item.podium, Color3.fromRGB(60, 160, 255), "Brainrot", item.part)
            end
        end
    end
end)

-- ================= Speed =================
task.spawn(function()
    while task.wait(0.5) do
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum and hum.WalkSpeed ~= State.WalkSpeed then
            hum.WalkSpeed = State.WalkSpeed
        end
    end
end)

-- ================= UI =================
local MainTab = Window:CreateTab("Main", 4483362458)

MainTab:CreateToggle({
    Name = "Auto Steal Brainrots",
    CurrentValue = false,
    Callback = function(Value) State.AutoSteal = Value end
})

MainTab:CreateToggle({
    Name = "Auto Sell",
    CurrentValue = false,
    Callback = function(Value) State.AutoSell = Value end
})

MainTab:CreateButton({
    Name = "Steal Nearest Brainrot Once",
    Callback = function()
        local root = getRoot()
        local targets = getStealableBrainrots()
        if not root or #targets == 0 then
            Rayfield:Notify({Title = "Steal", Content = "No brainrots found.", Duration = 3})
            return
        end
        table.sort(targets, function(a, b)
            return (a.part.Position - root.Position).Magnitude < (b.part.Position - root.Position).Magnitude
        end)
        root.CFrame = targets[1].part.CFrame + Vector3.new(0, 4, 0)
        task.wait(0.3)
        for _, prompt in ipairs(targets[1].podium:GetDescendants()) do
            if prompt:IsA("ProximityPrompt") and prompt.Enabled then
                pcall(fireproximityprompt, prompt)
            end
        end
    end
})

local VisualTab = Window:CreateTab("ESP", 4483362458)

VisualTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = false,
    Callback = function(Value) State.PlayerESP = Value end
})

VisualTab:CreateToggle({
    Name = "Brainrot / Item ESP",
    CurrentValue = false,
    Callback = function(Value) State.ItemESP = Value end
})

local PlayerTab = Window:CreateTab("Player", 4483362458)

PlayerTab:CreateSlider({
    Name = "Walk Speed",
    Range = {16, 150},
    Increment = 1,
    CurrentValue = 16,
    Callback = function(Value) State.WalkSpeed = Value end
})

PlayerTab:CreateButton({
    Name = "Teleport to My Base",
    Callback = function()
        local root = getRoot()
        local myPlot = getMyPlot()
        if root and myPlot then
            local part = myPlot:FindFirstChildWhichIsA("BasePart", true)
            if part then
                root.CFrame = part.CFrame + Vector3.new(0, 6, 0)
            end
        end
    end
})

PlayerTab:CreateButton({
    Name = "Teleport to Nearest Item",
    Callback = function()
        local root = getRoot()
        local targets = getStealableBrainrots()
        if root and #targets > 0 then
            table.sort(targets, function(a, b)
                return (a.part.Position - root.Position).Magnitude < (b.part.Position - root.Position).Magnitude
            end)
            root.CFrame = targets[1].part.CFrame + Vector3.new(0, 4, 0)
        end
    end
})

-- Anti AFK
LocalPlayer.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

Rayfield:Notify({Title = "Steal a Brainrot Hub", Content = "Loaded successfully!", Duration = 4})
