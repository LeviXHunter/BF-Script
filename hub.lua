-- Quantum Hub | Full Version with Redz Tweening
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local root = character:WaitForChild("HumanoidRootPart")

getgenv().Settings = {
    AutoChest = false,
    AutoQuest = false,
    AutoBerry = false,
    TweenSpeed = 0.75,
    HeightOffset = 6,
    Delay = 0.25
}

-- ==================== REDZ-STYLE TWEEN ====================
local function RedzTween(target)
    if not target or not target.Parent then return end
    local tweenInfo = TweenInfo.new(
        getgenv().Settings.TweenSpeed,
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    local goal = { CFrame = target.CFrame * CFrame.new(0, getgenv().Settings.HeightOffset, 0) }
    local tween = TweenService:Create(root, tweenInfo, goal)
    tween:Play()
    tween.Completed:Wait()
    wait(getgenv().Settings.Delay)
end

-- ==================== AUTO CHEST ====================
spawn(function()
    while true do
        if getgenv().Settings.AutoChest then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj.Name:find("Chest") and obj:FindFirstChild("TouchInterest") then
                    if (root.Position - obj.Position).Magnitude < 600 then
                        RedzTween(obj)
                    end
                end
            end
        end
        wait(0.4)
    end
end)

-- ==================== AUTO BARISTA COUSIN / QUEST ====================
spawn(function()
    while true do
        if getgenv().Settings.AutoQuest then
            for _, npc in ipairs(Workspace.NPCs:GetChildren()) do
                if npc.Name:find("Barista Cousin") or npc.Name:find("Quest") then
                    if (root.Position - npc.Position).Magnitude < 300 then
                        RedzTween(npc)
                        if npc:FindFirstChild("ProximityPrompt") then
                            fireproximityprompt(npc.ProximityPrompt)
                        end
                    end
                end
            end
        end
        wait(1)
    end
end)

-- ==================== AUTO BERRY ====================
spawn(function()
    while true do
        if getgenv().Settings.AutoBerry then
            for _, berry in ipairs(Workspace:GetDescendants()) do
                if berry.Name:find("Berry") and berry:FindFirstChild("TouchInterest") then
                    if (root.Position - berry.Position).Magnitude < 150 then
                        firetouchinterest(root, berry, 0)
                        wait(0.1)
                    end
                end
            end
        end
        wait(0.3)
    end
end)

-- ==================== ORION GUI ====================
local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()
local Window = OrionLib:MakeWindow({Name = "Quantum Hub - Redz Edition", HidePremium = false, SaveConfig = true, ConfigFolder = "QuantumHub"})

local MainTab = Window:MakeTab({Name = "Main"})
local FarmTab = Window:MakeTab({Name = "Farming"})

MainTab:AddToggle({
    Name = "Auto Chest (Redz Tween)",
    Default = false,
    Callback = function(v) getgenv().Settings.AutoChest = v end
})

MainTab:AddToggle({
    Name = "Auto Quest (Barista Cousin)",
    Default = false,
    Callback = function(v) getgenv().Settings.AutoQuest = v end
})

MainTab:AddToggle({
    Name = "Auto Berry",
    Default = false,
    Callback = function(v) getgenv().Settings.AutoBerry = v end
})

MainTab:AddSlider({
    Name = "Tween Speed",
    Min = 0.4,
    Max = 1.3,
    Default = 0.75,
    Color = Color3.fromRGB(255, 140, 0),
    Increment = 0.05,
    Callback = function(v) getgenv().Settings.TweenSpeed = v end
})

OrionLib:Init()

print("Quantum Hub with Redz Tween loaded successfully!")
