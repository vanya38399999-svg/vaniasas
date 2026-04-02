-- VaniaSas Hub | Natural Disaster GOD MODE v5
-- Fly + Speed + Orbit + Slider Control

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

local Settings = {
    Fly = false,
    FlySpeed = 50, -- Начальная скорость полета
    Orbit = false,
    SpeedEnabled = false,
    WalkSpeedValue = 50
}

-- Обновление персонажа после ресета
local char, root, hum, bv, bg
local function setupChar(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
    Settings.Fly = false -- Выключаем флай при смерти для стабильности
end

player.CharacterAdded:Connect(setupChar)
if player.Character then setupChar(player.Character) end

-- --- СОЗДАНИЕ ИНТЕРФЕЙСА ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VaniaSasV5"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 420)
Main.Position = UDim2.new(0.05, 0, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.Text = "VANIA SAS • V5 HUB"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 80)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, 0, 1, -50)
Container.Position = UDim2.new(0, 0, 0, 50)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 1.4, 0)
Container.ScrollBarThickness = 2
Container.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Parent = Container
UIList.Padding = UDim.new(0, 10)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- ФУНКЦИЯ СЛАЙДЕРА (Для скорости флая и ходьбы)
local function AddSlider(text, min, max, key)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 0, 20)
    label.Text = text .. ": " .. Settings[key]
    label.TextColor3 = Color3.new(1,1,1)
    label.Font = Enum.Font.Gotham
    label.BackgroundTransparency = 1
    label.Parent = Container

    local sliderFrame = Instance.new("TextButton")
    sliderFrame.Size = UDim2.new(0.9, 0, 0, 12)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    sliderFrame.Text = ""
    sliderFrame.Parent = Container
    Instance.new("UICorner", sliderFrame)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new((Settings[key]-min)/(max-min), 0, 1, 0)
    bar.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    bar.Parent = sliderFrame
    Instance.new("UICorner", bar)

    local function updateSlider()
        local mousePos = UserInputService:GetMouseLocation().X
        local relative = math.clamp((mousePos - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X, 0, 1)
        Settings[key] = math.floor(min + (relative * (max - min)))
        bar.Size = UDim2.new(relative, 0, 1, 0)
        label.Text = text .. ": " .. Settings[key]
    end

    sliderFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local conn = RunService.RenderStepped:Connect(updateSlider)
            UserInputService.InputEnded:Connect(function(ended)
                if ended.UserInputType == Enum.UserInputType.MouseButton1 or ended.UserInputType == Enum.UserInputType.Touch then
                    conn:Disconnect()
                end
            end)
        end
    end)
end

-- Кнопки управления
local function AddToggle(text, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(60, 160, 60) or Color3.fromRGB(45, 45, 60)
    end)
end

-- Наполняем меню
AddToggle("Fly Mode (W/S)", "Fly")
AddSlider("Fly Speed", 10, 300, "FlySpeed") -- СЛАЙДЕР СКОРОСТИ ФЛАЯ
AddToggle("Orbit Blocks", "Orbit")
AddToggle("Walk Speed", "SpeedEnabled")
AddSlider("Walk Value", 16, 200, "WalkSpeedValue")

-- --- ЛОГИКА РАБОТЫ ---
RunService.RenderStepped:Connect(function()
    if not root or not hum then return end

    -- Полет
    if Settings.Fly then
        if not bv then
            bv = Instance.new("BodyVelocity", root)
            bg = Instance.new("BodyGyro", root)
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        end
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        bv.Velocity = dir * Settings.FlySpeed
        bg.CFrame = cam.CFrame
    else
        if bv then bv:Destroy() bv = nil end
        if bg then bg:Destroy() bg = nil end
    end

    -- Скорость ходьбы
    hum.WalkSpeed = Settings.SpeedEnabled and Settings.WalkSpeedValue or 16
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
                p.Velocity = (root.Position + Vector3.new(math.cos(angle)*10, 8, math.sin(angle)*10) - p.Position) * 15
            end
        end
    end
end)
