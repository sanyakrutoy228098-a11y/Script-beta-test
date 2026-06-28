-- [[ NATURAL DISASTER SURVIVAL HUB ]] --
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

-- Создание современного GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NDS_Hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 250, 0, 350)
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 10)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 50)
Title.Text = "🌪️ NDS Hub"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 18
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 10)
TitleCorner.Parent = Title

local Container = Instance.new("ScrollingFrame")
Container.Size = UDim2.new(1, 0, 1, -50)
Container.Position = UDim2.new(0, 0, 0, 50)
Container.BackgroundTransparency = 1
Container.ScrollBarThickness = 4
Container.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 10)
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.Parent = Container

-- Функция создания кнопок
local function CreateButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 14
    btn.Parent = Container
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    
    btn.MouseButton1Click:Connect(callback)
    return btn
end

-- ==========================================
-- ЛОГИКА ФУНКЦИЙ
-- ==========================================

-- 1. FE Флинг (Отталкивание)
local flingEnabled = false
local function ToggleFling(btn)
    flingEnabled = not flingEnabled
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChild("Humanoid")
    
    if flingEnabled then
        btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        btn.Text = "💥 Отталкивание: ВКЛ"
        
        if root and hum then
            -- Фиксируем позицию игрока, чтобы он не улетал
            local bv = Instance.new("BodyVelocity")
            bv.Name = "FlingVelocity"
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0, 0, 0)
            bv.Parent = root
            
            -- Добавляем сумасшедшее вращение для отбрасывания других
            local bav = Instance.new("BodyAngularVelocity")
            bav.Name = "FlingSpin"
            bav.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bav.AngularVelocity = Vector3.new(0, 999999, 0)
            bav.Parent = root
            
            -- Позволяем игроку ходить, обновляя вектор направления
            RunService:BindToRenderStep("FlingMove", 1, function()
                if char and hum and root and root:FindFirstChild("FlingVelocity") then
                    root.FlingVelocity.Velocity = hum.MoveDirection * hum.WalkSpeed + Vector3.new(0, root.Velocity.Y, 0)
                end
            end)
        end
    else
        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        btn.Text = "💥 Отталкивание: ВЫКЛ"
        RunService:UnbindFromRenderStep("FlingMove")
        if root then
            if root:FindFirstChild("FlingVelocity") then root.FlingVelocity:Destroy() end
            if root:FindFirstChild("FlingSpin") then root.FlingSpin:Destroy() end
            root.AssemblyLinearVelocity = Vector3.new(0,0,0)
            root.AssemblyAngularVelocity = Vector3.new(0,0,0)
        end
    end
end

-- 2. Анти-урон от падения (Удаляет скрипт игры)
local function NoFallDamage()
    local char = player.Character
    if char and char:FindFirstChild("FallDamageScript") then
        char.FallDamageScript:Destroy()
        -- Создаем уведомление
        local msg = Instance.new("Message", CoreGui)
        msg.Text = "Урон от падения отключен!"
        task.wait(2)
        msg:Destroy()
    end
end

-- 3. Авто-Выживание (Платформа в небе)
local safeZonePart = nil
local function AutoSurvive()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    
    if not safeZonePart then
        safeZonePart = Instance.new("Part")
        safeZonePart.Size = Vector3.new(50, 2, 50)
        safeZonePart.Position = Vector3.new(0, 1500, 0) -- Высоко в небе
        safeZonePart.Anchored = true
        safeZonePart.Parent = workspace
    end
    
    if root then
        root.CFrame = CFrame.new(0, 1505, 0)
    end
end

-- ==========================================
-- ДОБАВЛЕНИЕ КНОПОК В МЕНЮ
-- ==========================================

local btnFling = CreateButton("💥 Отталкивание: ВЫКЛ", function() end)
btnFling.MouseButton1Click:Connect(function() ToggleFling(btnFling) end)

CreateButton("🛡️ Авто-Выживание (ТП в небо)", AutoSurvive)

CreateButton("🚫 Анти-Урон от падения", NoFallDamage)

CreateButton("⚡ Скорость: 50", function()
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = 50
    end
end)

CreateButton("🚀 Высокий прыжок: 100", function()
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.JumpPower = 100
        player.Character.Humanoid.UseJumpPower = true
    end
end)

CreateButton("❌ Закрыть меню", function()
    ScreenGui:Destroy()
    RunService:UnbindFromRenderStep("FlingMove")
end)
