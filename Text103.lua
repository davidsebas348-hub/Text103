-- Esperar a que el juego cargue
if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Servicios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- Variables generales
local infiniteJumpEnabled = false
local noclipOn = false
local noclipConn
local flyEnabled = false
local flySpeed = 50
local velocidadDeseada = nil
local saltoDeseado = nil

-- Crear ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerSettingsGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

-- Crear Frame movible
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 300)
frame.Position = UDim2.new(0.5, -125, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(40,40,40)
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local originalSize = frame.Size

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1,0,0,30)
title.Position = UDim2.new(0,0,0,0)
title.Text = "Player Hub"
title.BackgroundColor3 = Color3.fromRGB(30,30,30)
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextScaled = true
title.Parent = frame

-- Botón minimizar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0,30,0,30)
minimizeBtn.Position = UDim2.new(1,-30,0,0)
minimizeBtn.Text = "-"
minimizeBtn.BackgroundColor3 = Color3.fromRGB(80,0,0)
minimizeBtn.TextColor3 = Color3.fromRGB(255,255,255)
minimizeBtn.TextScaled = true
minimizeBtn.Parent = frame

-- ScrollFrame
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1,0,1,-30)
scrollFrame.Position = UDim2.new(0,0,0,30)
scrollFrame.CanvasSize = UDim2.new(0,0,0,600)
scrollFrame.ScrollBarThickness = 8
scrollFrame.BackgroundTransparency = 1
scrollFrame.Parent = frame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0,5)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = scrollFrame

-- Minimizar funcionalidad
local minimized = false
minimizeBtn.MouseButton1Click:Connect(function()
    minimized = not minimized
    if minimized then
        scrollFrame.Visible = false
        frame.Size = UDim2.new(frame.Size.X.Scale, frame.Size.X.Offset, 0, title.Size.Y.Offset)
    else
        scrollFrame.Visible = true
        frame.Size = originalSize
    end
    minimizeBtn.Text = minimized and "+" or "-"
end)

-- Función para crear TextBox
local function createTextBox(name, placeholder)
    local tb = Instance.new("TextBox")
    tb.Name = name
    tb.Size = UDim2.new(1,-20,0,40)
    tb.PlaceholderText = placeholder
    tb.ClearTextOnFocus = false
    tb.Text = ""
    tb.BackgroundColor3 = Color3.fromRGB(60,60,60)
    tb.TextColor3 = Color3.fromRGB(255,255,255)
    tb.TextScaled = true
    tb.Parent = scrollFrame
    return tb
end

-- Función para crear botón
local function createButton(name,text,color)
    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(1,-20,0,40)
    btn.Text = text
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.fromRGB(255,255,255)
    btn.TextScaled = true
    btn.Parent = scrollFrame
    return btn
end

-- Crear TextBoxes y botones
local speedBox = createTextBox("SpeedBox","Velocidad")
local jumpBox = createTextBox("JumpBox","JumpPower")
local gravityBox = createTextBox("GravityBox","Gravedad")

local resetButton = createButton("ResetButton","Reset Stats",Color3.fromRGB(70,0,0))
local infiniteJumpButton = createButton("InfiniteJumpButton","Salto Infinito: OFF",Color3.fromRGB(0,70,0))
local noclipButton = createButton("NoclipButton","Noclip: OFF",Color3.fromRGB(0,0,70))
local flyButton = createButton("FlyButton","Fly: OFF",Color3.fromRGB(100,50,150))
local flySpeedBox = createTextBox("FlySpeedBox","Velocidad Fly")
flySpeedBox.LayoutOrder = flyButton.LayoutOrder + 1

-- Humanoide
local humanoid
local hrp
local cam = workspace.CurrentCamera

local function setupHumanoid(h)
    h.UseJumpPower = true
end

local function getHumanoid()
    local char = player.Character or player.CharacterAdded:Wait()
    humanoid = char:WaitForChild("Humanoid")
    hrp = humanoid.Parent:WaitForChild("HumanoidRootPart")
    setupHumanoid(humanoid)
end

getHumanoid()

-- Guardar stats originales del juego
local originalWalkSpeed = humanoid.WalkSpeed
local originalJumpPower = humanoid.JumpPower
local originalGravity = workspace.Gravity

-- Función para aplicar velocidad persistente
local function applySpeed(num)
    velocidadDeseada = num
    if humanoid then
        humanoid.WalkSpeed = num
        humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
            if humanoid.WalkSpeed ~= velocidadDeseada then
                humanoid.WalkSpeed = velocidadDeseada
            end
        end)
    end
end

-- Función para aplicar salto persistente
local function applyJump(num)
    saltoDeseado = num
    if humanoid then
        humanoid.JumpPower = num
        humanoid:GetPropertyChangedSignal("JumpPower"):Connect(function()
            if humanoid.JumpPower ~= saltoDeseado then
                humanoid.JumpPower = saltoDeseado
            end
        end)
    end
end

-- Aplicar valores desde TextBoxes + flySpeed
local function applyValues()
    local speed = tonumber(speedBox.Text)
    local jump = tonumber(jumpBox.Text)
    local gravity = tonumber(gravityBox.Text)
    local flyVal = tonumber(flySpeedBox.Text)

    if speed then applySpeed(speed) end
    if jump then applyJump(jump) end
    if gravity then workspace.Gravity = gravity end
    if flyVal then flySpeed = flyVal end
end

speedBox:GetPropertyChangedSignal("Text"):Connect(applyValues)
jumpBox:GetPropertyChangedSignal("Text"):Connect(applyValues)
gravityBox:GetPropertyChangedSignal("Text"):Connect(applyValues)
flySpeedBox:GetPropertyChangedSignal("Text"):Connect(applyValues)

-- Reset Stats (restaura valores originales del juego)
resetButton.MouseButton1Click:Connect(function()
    speedBox.Text = ""
    jumpBox.Text = ""
    gravityBox.Text = ""
    if humanoid then
        applySpeed(originalWalkSpeed)
        applyJump(originalJumpPower)
    end
    workspace.Gravity = originalGravity
end)

-- Infinite Jump
infiniteJumpButton.MouseButton1Click:Connect(function()
    infiniteJumpEnabled = not infiniteJumpEnabled
    infiniteJumpButton.Text = infiniteJumpEnabled and "Salto Infinito: ON" or "Salto Infinito: OFF"
end)

UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled then
        humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- Noclip
local function toggleNoclip()
    noclipOn = not noclipOn
    if noclipOn then
        noclipConn = RunService.Stepped:Connect(function()
            local char = player.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn=nil end
    end
end

noclipButton.MouseButton1Click:Connect(function()
    toggleNoclip()
    noclipButton.Text = noclipOn and "Noclip: ON" or "Noclip: OFF"
end)

-- Fly
local flyConn
local function startFly()
    if flyEnabled then return end
    flyEnabled = true
    local bg = Instance.new("BodyGyro", hrp)
    bg.MaxTorque = Vector3.new(9e9,9e9,9e9)
    bg.P = 9e4
    local bv = Instance.new("BodyVelocity", hrp)
    bv.MaxForce = Vector3.new(9e9,9e9,9e9)
    humanoid.PlatformStand = true
    flyConn = RunService.RenderStepped:Connect(function()
        if not flyEnabled then return end
        bg.CFrame = cam.CFrame
        local move = humanoid.MoveDirection
        local vertical = cam.CFrame.LookVector.Y
        bv.Velocity = Vector3.new(move.X*flySpeed, vertical*flySpeed, move.Z*flySpeed)
    end)
end

local function stopFly()
    flyEnabled = false
    humanoid.PlatformStand = false
    if flyConn then pcall(function() flyConn:Disconnect() end) end
    for _, v in pairs(hrp:GetChildren()) do
        if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then v:Destroy() end
    end
end

flyButton.MouseButton1Click:Connect(function()
    if flyEnabled then stopFly() else startFly() end
    flyButton.Text = flyEnabled and "Fly: ON" or "Fly: OFF"
end)

-- Reaplicar stats al respawnear
player.CharacterAdded:Connect(function(char)
    humanoid = char:WaitForChild("Humanoid")
    hrp = humanoid.Parent:WaitForChild("HumanoidRootPart")
    setupHumanoid(humanoid)
    
    -- Restaurar velocidad y salto persistentes
    if velocidadDeseada then applySpeed(velocidadDeseada) else applySpeed(originalWalkSpeed) end
    if saltoDeseado then applyJump(saltoDeseado) else applyJump(originalJumpPower) end

    -- Restaurar fly si estaba activo
    if flyEnabled then startFly() end
    -- Restaurar noclip si estaba activo
    if noclipOn then toggleNoclip() end
end)
