-- VaniaSas Hub | Natural Disaster GOD MODE v2
-- Orbit + Fly + Speed + UI Custom

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

local Settings = {
    Fly = false,
    FlySpeed = 50,
    Orbit = false,
    SpeedEnabled = false,
    WalkSpeedValue = 50,
    OrbitRange = 10
}

-- --- СОЗДАНИЕ КРАСИВОГО GUI ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VaniaSasNatural"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 350)
Main.Position = UDim2.new(0.1, 0, 0.4, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 60)
Title.Text = "VANIA SAS • NATURAL"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

local List = Instance.new("UIListLayout")
List.Parent = Main
List.Padding = UDim.new(0, 10)
List.HorizontalAlignment = Enum.HorizontalAlignment.Center

local Padding = Instance.new("UIPadding")
Padding.Parent = Main
Padding.PaddingTop = UDim.new(0, 50)

-- Функция для кнопок
local function AddToggle(text, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Parent = Main
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(60, 150, 60) or Color3.fromRGB(45, 45, 65)
        
        if key == "Fly" then ToggleFly(Settings.Fly) end
    end)
end

AddToggle("Fly Mode", "Fly")
AddToggle("Orbit Blocks", "Orbit")
AddToggle("Super Speed", "SpeedEnabled")

-- --- ЛОГИКА ПОЛЕТА ---
local bv, bg
function ToggleFly(state)
    if state then
        bv = Instance.new("BodyVelocity", root)
        bg = Instance.new("BodyGyro", root)
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    else
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end

-- --- ОСНОВНОЙ ЦИКЛ ---
RunService.RenderStepped:Connect(function()
    -- Полет
    if Settings.Fly and bv then
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        bv.Velocity = dir * Settings.FlySpeed
        bg.CFrame = cam.CFrame
    end
    
    -- Скорость
    if hum then
        hum.WalkSpeed = Settings.SpeedEnabled and Settings.WalkSpeedValue or 16
    end
end)

-- --- ОРБИТА ---
RunService.Heartbeat:Connect(function()
    if Settings.Orbit then
        local time = tick() * 3
        local parts = workspace:GetPartBoundsInRadius(root.Position, 30)
        local count = 0
        for _, p in ipairs(parts) do
            if p:IsA("BasePart") and not p.Anchored and p.Parent ~= char then
                count = count + 1
                if count > 8 then break end
                p.CanCollide = false
                local angle = time + (count * (math.pi * 2 / 8))
                p.Velocity = (root.Position + Vector3.new(math.cos(angle)*Settings.OrbitRange, 5, math.sin(angle)*Settings.OrbitRange) - p.Position) * 15
            end
        end
    end
end)

print("✅ Natural Hub V2 Loaded!")

