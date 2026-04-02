-- VaniaSas Hub | V10 VISUALS EDITION
-- Полный ESP (Boxes/Names/Health) + Глоу-меню + Радуга + Флинг

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local currentCamera = workspace.CurrentCamera

local Settings = {
    Fly = false,
    FlySpeed = 50,
    SpeedEnabled = false,
    WalkSpeedValue = 50,
    NoAnim = false,
    Fling = false,
    -- НОВЫЕ НАСТРОЙКИ ВИЗУАЛОВ
    RainbowUI = true, -- Радужная обводка меню
    ESPPlayers = true, -- Показывать игроков
    ESPBoxes = true,   -- Рамки вокруг игроков
    ESPNames = true,   -- Имена
    ESPHealth = true,  -- Здоровье
    ESPDistance = true, -- Дистанция
    ESPRange = 500,    -- Дальность работы ESP
    ESPColor = Color3.fromRGB(255, 0, 0) -- Красный ESP по умолчанию
}

-- Удаляем старое меню
local oldGui = player:WaitForChild("PlayerGui"):FindFirstChild("VaniaSasV10")
if oldGui then oldGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VaniaSasV10"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

-- ОСНОВНОЕ ОКНО (ГЛОУ И НЕОН)
local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 280, 0, 480)
Main.Position = UDim2.new(0.05, 0, 0.2, 0)
Main.BackgroundColor3 = Color3.fromRGB(10, 10, 15) -- Очень темный фон
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 15)

-- Обводка (UIStroke) — Неоновый эффект
local GlowStroke = Instance.new("UIStroke")
GlowStroke.Thickness = 2.5
GlowStroke.Color = Color3.fromRGB(255, 0, 0)
GlowStroke.Transparency = 0.1
GlowStroke.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.Text = "VANIA SAS HUB V10"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = Main
local TitleCorner = Instance.new("UICorner", Title)
TitleCorner.CornerRadius = UDim.new(0, 15)

-- Разделы (Scrolling)
local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, 0, 1, -55)
Container.Position = UDim2.new(0, 0, 0, 55)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 2.5, 0)
Container.ScrollBarThickness = 3
Container.Parent = Main
Instance.new("UIListLayout", Container).Padding = UDim.new(0, 10)

-- --- ФУНКЦИИ GUI ---
local function CreateSection(text, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 0, 30)
    label.Text = "—— " .. text .. " ——"
    label.TextColor3 = color or Color3.new(1,1,1)
    label.Font = Enum.Font.GothamSemibold
    label.TextSize = 14
    label.BackgroundTransparency = 1
    label.Parent = Container
end

local function AddToggle(text, key, parent, colorOn, colorOff)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.BackgroundColor3 = colorOff or Color3.fromRGB(25, 25, 35)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.Parent = parent or Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    
    local defStroke = Instance.new("UIStroke")
    defStroke.Thickness = 1.5
    defStroke.Color = Color3.fromRGB(50, 50, 70)
    defStroke.Parent = btn

    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[key] and (colorOn or Color3.fromRGB(0, 100, 0)) or (colorOff or Color3.fromRGB(25, 25, 35))
        defStroke.Color = Settings[key] and GlowStroke.Color or Color3.fromRGB(50, 50, 70)
    end)
    return btn
end

local function AddSlider(text, min, max, key, parent, color)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 0, 20)
    label.Text = text .. ": " .. Settings[key]
    label.TextColor3 = color or Color3.new(1,1,1)
    label.Font = Enum.Font.Gotham
    label.BackgroundTransparency = 1
    label.Parent = parent or Container

    local slide = Instance.new("TextButton")
    slide.Size = UDim2.new(0.85, 0, 0, 12)
    slide.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    slide.Text = ""
    slide.Parent = parent or Container
    Instance.new("UICorner", slide).CornerRadius = UDim.new(0, 6)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new((Settings[key]-min)/(max-min), 0, 1, 0)
    bar.BackgroundColor3 = color or GlowStroke.Color
    bar.Parent = slide
    Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 6)

    slide.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local conn = RunService.RenderStepped:Connect(function()
                local pos = UserInputService:GetMouseLocation().X - slide.AbsolutePosition.X
                local rel = math.clamp(pos / slide.AbsoluteSize.X, 0, 1)
                Settings[key] = math.floor(min + (rel * (max - min)))
                bar.Size = UDim2.new(rel, 0, 1, 0)
                label.Text = text .. ": " .. Settings[key]
            end)
            UserInputService.InputEnded:Connect(function(endInp)
                if endInp.UserInputType == Enum.UserInputType.MouseButton1 or endInp.UserInputType == Enum.UserInputType.Touch then
                    conn:Disconnect()
                end
            end)
        end
        end)
end

-- --- НАПОЛНЕНИЕ МЕНЮ ---
CreateSection("MOVEMENT", Color3.fromRGB(0, 255, 255))
AddToggle("FLY MODE", "Fly")
AddSlider("Fly Speed", 10, 300, "FlySpeed")
AddToggle("SUPER SPEED", "SpeedEnabled")
AddSlider("Walk Speed", 16, 250, "WalkSpeedValue")

CreateSection("DESTRUCTION", Color3.fromRGB(255, 0, 0))
AddToggle("NO ANIMATIONS", "NoAnim")
AddToggle("FLING MODE", "Fling", nil, Color3.fromRGB(150, 0, 0), Color3.fromRGB(50, 0, 0))

CreateSection("VISUALS", Color3.fromRGB(255, 255, 0))
AddToggle("RAINBOW UI", "RainbowUI")
AddToggle("PLAYER ESP", "ESPPlayers")
AddToggle("ESP BOXES", "ESPBoxes")
AddToggle("ESP NAMES", "ESPNames")
AddToggle("ESP HEALTH", "ESPHealth")
AddToggle("ESP DISTANCE", "ESPDistance")
AddSlider("ESP RANGE", 100, 2000, "ESPRange")

-- --- ОСНОВНАЯ ЛОГИКА ---
local bv, bg, flingAV

-- Хелпер для создания текста ESP
local function CreateESPText(parent)
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "VaniaESP_Text"
    billboard.Size = UDim2.new(0, 100, 0, 60)
    billboard.AlwaysOnTop = true
    billboard.Parent = parent
    
    local nameL = Instance.new("TextLabel")
    nameL.Name = "NameLabel"
    nameL.Size = UDim2.new(1, 0, 0.4, 0)
    nameL.BackgroundTransparency = 1
    nameL.Font = Enum.Font.GothamBold
    nameL.TextSize = 14
    nameL.Parent = billboard
    
    local statsL = Instance.new("TextLabel")
    statsL.Name = "StatsLabel"
    statsL.Size = UDim2.new(1, 0, 0.4, 0)
    statsL.Position = UDim2.new(0, 0, 0.4, 0)
    statsL.BackgroundTransparency = 1
    statsL.Font = Enum.Font.Gotham
    statsL.TextSize = 12
    statsL.Parent = billboard
    return billboard
end

RunService.Heartbeat:Connect(function()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    local animate = char:FindFirstChild("Animate")

    -- NoAnim
    if animate then animate.Disabled = Settings.NoAnim end
    -- Speed
    if hum then hum.WalkSpeed = Settings.SpeedEnabled and Settings.WalkSpeedValue or 16 end
    
    -- Fly
    if root and Settings.Fly then
        if not bv or bv.Parent ~= root then
            bv = Instance.new("BodyVelocity", root)
            bg = Instance.new("BodyGyro", root)
            bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        end
        local cam = workspace.CurrentCamera
        local dir = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam
