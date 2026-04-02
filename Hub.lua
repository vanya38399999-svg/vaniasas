        -- VaniaSas Hub | V6 FINAL FIXED
-- Полностью рабочий запуск + Слайдеры

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- Ждем загрузки персонажа
local char = player.Character or player.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

local Settings = {
    Fly = false,
    FlySpeed = 50,
    SpeedEnabled = false,
    WalkSpeedValue = 50,
    Orbit = false
}

-- Чистим старое меню, если оно было
if player:WaitForChild("PlayerGui"):FindFirstChild("VaniaSasV6") then
    player.PlayerGui.VaniaSasV6:Destroy()
end

-- --- GUI ---
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "VaniaSasV6"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 260, 0, 380)
Main.Position = UDim2.new(0.1, 0, 0.3, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Main.Active = true
Main.Draggable = true
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "VANIA SAS HUB"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 100)
Title.Parent = Main
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, 0, 1, -50)
Container.Position = UDim2.new(0, 0, 0, 50)
Container.BackgroundTransparency = 1
Container.CanvasSize = UDim2.new(0, 0, 1.5, 0)
Container.Parent = Main

local UIList = Instance.new("UIListLayout")
UIList.Parent = Container
UIList.Padding = UDim.new(0, 10)
UIList.HorizontalAlignment = Enum.HorizontalAlignment.Center

-- Кнопка
local function AddToggle(text, key)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Parent = Container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    btn.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        btn.Text = text .. ": " .. (Settings[key] and "ON" or "OFF")
        btn.BackgroundColor3 = Settings[key] and Color3.fromRGB(50, 150, 50) or Color3.fromRGB(40, 40, 60)
    end)
end

-- Слайдер
local function AddSlider(text, min, max, key)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.9, 0, 0, 20)
    label.Text = text .. ": " .. Settings[key]
    label.TextColor3 = Color3.new(1,1,1)
    label.BackgroundTransparency = 1
    label.Parent = Container

    local slide = Instance.new("TextButton")
    slide.Size = UDim2.new(0.8, 0, 0, 10)
    slide.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
    slide.Text = ""
    slide.Parent = Container
    Instance.new("UICorner", slide)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new((Settings[key]-min)/(max-min), 0, 1, 0)
    bar.BackgroundColor3 = Color3.fromRGB(100, 100, 255)
    bar.Parent = slide
    Instance.new("UICorner", bar)

    slide.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local conn
            conn = RunService.RenderStepped:Connect(function()
                local mousePos = UserInputService:GetMouseLocation().X
                local rel = math.clamp((mousePos - slide.AbsolutePosition.X) / slide.AbsoluteSize.X, 0, 1)
                Settings[key] = math.floor(min + (rel * (max - min)))
                bar.Size = UDim2.new(rel, 0, 1, 0)
                label.Text = text .. ": " .. Settings[key]
            end)
            UserInputService.InputEnded:Connect(function(e)
                if e.UserInputType == Enum.UserInputType.MouseButton1 or e.UserInputType == Enum.UserInputType.Touch then
                    if conn then conn:Disconnect() end
                end
            end)
        end
    end)
end

AddToggle("Fly Mode", "Fly")
AddSlider("Fly Speed", 10, 300, "FlySpeed")
AddToggle("Super Speed", "SpeedEnabled")
AddSlider("Walk Speed", 16, 200, "WalkSpeedValue")
AddToggle("Orbit Blocks", "Orbit")

-- Логика
local bv, bg
RunService.RenderStepped:Connect(function()
    char = player.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end
    root = char.HumanoidRootPart
    hum = char:FindFirstChildOfClass("Humanoid")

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

    if hum then
        hum.WalkSpeed = Settings.SpeedEnabled and Settings.WalkSpeedValue or 16
    end
end)

print("✅ VaniaSas Hub запущен!")
