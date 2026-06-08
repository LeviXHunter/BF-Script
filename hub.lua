-- Quantum Berry Farm - Auto Check → Marines → Collect All → Hop
-- Optimized for 2-4 berries per server

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local root = player.Character:WaitForChild("HumanoidRootPart")

getgenv().BerryFarm = {
    Enabled = true,
    TweenSpeed = 0.7,
    CheckDistance = 850
}

local function TweenTo(target)
    if not target then return end
    local tween = TweenService:Create(root, TweenInfo.new(getgenv().BerryFarm.TweenSpeed, Enum.EasingStyle.Quad), {
        CFrame = target.CFrame * CFrame.new(0, 6, 0)
    })
    tween:Play()
    tween.Completed:Wait()
    task.wait(0.22)
end

local function CountBerries()
    local count = 0
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name:find("Berry") and obj:FindFirstChild("TouchInterest") then
            count = count + 1
        end
    end
    return count
end

local function HasBerries()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj.Name:find("Berry") and obj:FindFirstChild("TouchInterest") then
            return true
        end
    end
    return false
end

local function JoinMarines()
    if player.Team and player.Team.Name ~= "Pirates" then return end
    for _, npc in ipairs(Workspace.NPCs:GetChildren()) do
        if npc.Name:find("Marine") or npc.Name:find("Quest") then
            TweenTo(npc)
            if npc:FindFirstChildOfClass("ProximityPrompt") then
                fireproximityprompt(npc.ProximityPrompt)
            end
            task.wait(2)
            break
        end
    end
end

spawn(function()
    while getgenv().BerryFarm.Enabled do
        if not HasBerries() then
            print("No berries → Hopping server")
            TeleportService:Teleport(game.PlaceId, player)
            task.wait(6)
            continue
        end

        local total = CountBerries()
        print("Found " .. total .. " berries! Joining Marines...")
        JoinMarines()

        local collected = 0
        print("Collecting all berries...")

        while collected < total and getgenv().BerryFarm.Enabled do
            local found = false
            for _, berry in ipairs(Workspace:GetDescendants()) do
                if berry.Name:find("Berry") and berry:FindFirstChild("TouchInterest") then
                    if (root.Position - berry.Position).Magnitude < getgenv().BerryFarm.CheckDistance then
                        TweenTo(berry)
                        firetouchinterest(root, berry, 0)
                        collected = collected + 1
                        print("Collected " .. collected .. "/" .. total)
                        task.wait(0.35)
                        found = true
                        break
                    end
                end
            end
            if not found then break end
        end

        print("Finished server → Hopping...")
        TeleportService:Teleport(game.PlaceId, player)
        task.wait(6)
    end
end)

print("Berry Farm Loaded Successfully!")
