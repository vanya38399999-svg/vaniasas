-- VaniaSas Hub | Natural Disaster GOD MODE v3
-- Auto-Reconnect + Fly Speed Slider + Orbit

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local Settings = {
    Fly = false,
    FlySpeed = 50,
    Orbit = false,
    SpeedEnabled = false,
    WalkSpeedValue = 50,
    OrbitRange = 10
}

-- Переменные персонажа (обновляются при ресете)
local char, root, hum, bv, bg

local function UpdateCharacter(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
    
    -- Если флай был включен до ресета, выключаем его визуально для стабильности
    Settings.Fly = false 
end

player.CharacterAdded:Connect(UpdateCharacter)
if player.Character then UpdateCharacter(player.Character) end

-- --- GUI ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VaniaSasV3"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 400)
Main.Position = UDim2.new(0.1, 0, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "VANIA SAS • V3"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 10)

local Container = Instance.new("Frame")
Container.Size = UDim2.new(1, 0, 1, -50)
Container.Position = UDim2.new(0, 0, 0, 50)
Container.BackgroundTransparency = 1
Container.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Parent = Container
UIList.Padding = UDim.new(0, 10)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Функция кнопки
local function AddToggle(text, key, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(60, 150, 60) or Color3.fromRGB(45, 45, 60)
        if callback then callback(Settings[key]) end
    end)
end

-- Регулировка скорости (Слайдер)
local function AddSlider(text, min, max, key)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 0, 20)
    label.Text = text .. ": " .. Settings[key]
    label.TextColor3 = Color3.new(1,1,1)
    label.BackgroundTransparency = 1
    label.Parent = Container

    local sliderFrame = Instance.new("TextButton")
    sliderFrame.Size = UDim2.new(0.9, 0, 0, 10)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(100, 100, 120)
    sliderFrame.Text = ""
    sliderFrame.Parent = Container
    Instance.new("UICorner", sliderFrame)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new((Settings[key]-min)/(max-min), 0, 1, 0)
    bar.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    bar.Parent = sliderFrame
    Instance.new("UICorner", bar)

    sliderFrame.MouseButton1Down:Connect(function()
        local moveConn
        moveConn = RunService.RenderStepped:Connect(function()
            local mousePos = UserInputService:GetMouseLocation().X
            local relativePos = math.clamp((mousePos - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X, 0, 1)
            Settings[key] = math.floor(min + (relativePos * (max - min)))
            bar.Size = UDim2.new(relativePos, 0, 1, 0)
            label.Text = text .. ": " .. Settings[key]
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                if moveConn then moveConn:Disconnect() end
            end
        end)
    end)
end

-- Логика полета
local function ToggleFly(state)
    if state and root then
        bv = Instance.new("BodyVelocity", root)
        bg = Instance.new("BodyGyro", root)
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    else
        if bv then bv:Destroy() end
        if bg then bg:Destroy() end
    end
end

AddToggle("Fly Mode", "Fly", ToggleFly)
AddSlider("Fly Speed", 10, 250, "FlySpeed")
AddToggle("Orbit Blocks", "Orbit")
AddToggle("Super Speed", "SpeedEnabled")
AddSlider("Walk Speed", 16, 200, "WalkSpeedValue")

-- Цикл
RunService.RenderStepped:Connect(function()
    if Settings.Fly and bv and root then
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        bv.Velocity = dir * Settings.FlySpeed
        bg.CFrame = cam.CFrame
    end
    if hum then
        hum.WalkSpeed = Settings.SpeedEnabled and Settings.WalkSpeedValue or 16
    end
end)

-- Орбита
RunService.Heartbeat:Connect(function()
    if Settings.Orbit and root then
        local time = tick() * 3
        local parts = workspace:GetPartBoundsInRadius(root.Position, 30)
        local count = 0
        for _, p in ipairs(parts) do
            if p:IsA("BasePart") and not p.Anchored and p.Parent ~= char then
                count = count + 1
                if count > 8 then break end
                p.CanCollide = false
                local angle = time + (count * (math.pi * 2 / 8))
                p.Velocity = (root.Position + Vector3.new(math.cos(angle)*Settings.OrbitRange, 7, math.sin(angle)*Settings.OrbitRange) - p.Position) * 15
            end
        end
    end
end)
