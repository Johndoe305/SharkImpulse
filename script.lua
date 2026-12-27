--// Shark Impulse | SHARK BITE SCRIPT 
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer

--// ============================================
-- CONFIG
--// ============================================
local CONFIG = {
    FORCE_MIN = 30,
    FORCE_MAX = 4000,
    FORCE_DEFAULT = 900,
    STEP = 50,
}

local ativo = true
local forcaAtual = CONFIG.FORCE_DEFAULT

--// ============================================
-- ACHAR SEU SHARK
--// ============================================
local function getShark()
    local sharks = Workspace:FindFirstChild("Sharks")
    if not sharks then return nil end

    local candidates = {}
    for _, shark in ipairs(sharks:GetChildren()) do
        if not shark.Name:find(player.Name) then continue end
        local body = shark:FindFirstChild("Body")
        if not body then continue end
        local pivot = shark:GetPivot()
        local pos = pivot.Position
        if pos.Y < -100 or pos.Y > 5000 then continue end
        if pos.Magnitude > 10000 then continue end
        table.insert(candidates, shark)
    end

    if #candidates == 0 then return nil end
    return candidates[1]
end

--// ============================================
-- APLICAR VELOCIDADE
--// ============================================
local function aplicarVelocity()
    if not ativo then
        warn("[Shark] ❌ Impulse desativado (Z)")
        return
    end

    local shark = getShark()
    if not shark then
        warn("[Shark] ❌ Shark não encontrado")
        return
    end

    local camera = Workspace.CurrentCamera
    if not camera then return end

    local direcaoOlhar = camera.CFrame.LookVector
    local velocity = direcaoOlhar * forcaAtual

    local count = 0
    for _, part in ipairs(shark:GetDescendants()) do
        if part:IsA("BasePart") then
            part.AssemblyLinearVelocity = velocity
            count += 1
        end
    end

    print(string.format("[Shark] ⚡ %d parts | força: %d", count, forcaAtual))
end

--// ============================================
-- GUI
--// ============================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SharkImpulseGui"
screenGui.Parent = CoreGui
screenGui.ResetOnSpawn = false

-- 🔑 Frame MENOR (200x145)
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 145)
frame.Position = UDim2.new(0, 20, 0.5, -72)
frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

-- ============================================
-- TÍTULO
-- ============================================
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 24)
title.Position = UDim2.new(0, 0, 0, 4)
title.BackgroundTransparency = 1
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Text = "⚡ Shark Impulse"
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = frame

-- ============================================
-- LABEL STRENGTH + TEXTBOX (JUNTOS)
-- ============================================
local strengthLabel = Instance.new("TextLabel")
strengthLabel.Size = UDim2.new(0, 70, 0, 20)
strengthLabel.Position = UDim2.new(0, 50, 0, 30)
strengthLabel.BackgroundTransparency = 1
strengthLabel.Text = "━━━ STRENGTH ━━━"
strengthLabel.Font = Enum.Font.GothamBold
strengthLabel.TextSize = 10
strengthLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
strengthLabel.TextXAlignment = Enum.TextXAlignment.Left
strengthLabel.Parent = frame

-- ============================================
-- BOTÃO -
-- ============================================
local btnMinus = Instance.new("TextButton")
btnMinus.Size = UDim2.new(0, 34, 0, 34)
btnMinus.Position = UDim2.new(0, 8, 0, 52)
btnMinus.Text = "-"
btnMinus.Font = Enum.Font.GothamBold
btnMinus.TextSize = 22
btnMinus.BackgroundColor3 = Color3.fromRGB(200, 70, 70)
btnMinus.TextColor3 = Color3.fromRGB(255, 255, 255)
btnMinus.BorderSizePixel = 0
btnMinus.AutoButtonColor = false
btnMinus.Parent = frame
Instance.new("UICorner", btnMinus).CornerRadius = UDim.new(0, 6)

-- ============================================
-- TEXTBOX FORÇA
-- ============================================
local sizeBox = Instance.new("TextBox")
sizeBox.Size = UDim2.new(0, 86, 0, 34)
sizeBox.Position = UDim2.new(0, 53, 0, 52)
sizeBox.BackgroundColor3 = Color3.fromRGB(253, 144, 21)
sizeBox.Text = tostring(CONFIG.FORCE_DEFAULT)
sizeBox.Font = Enum.Font.GothamBold
sizeBox.TextSize = 18
sizeBox.TextColor3 = Color3.fromRGB(0, 0, 0)
sizeBox.BorderSizePixel = 0
sizeBox.ClearTextOnFocus = false
sizeBox.Parent = frame
Instance.new("UICorner", sizeBox).CornerRadius = UDim.new(0, 6)

local function commitForca()
    local num = tonumber(sizeBox.Text)
    if not num then
        num = CONFIG.FORCE_DEFAULT
    end
    if num < CONFIG.FORCE_MIN then
        num = CONFIG.FORCE_MIN
    elseif num > CONFIG.FORCE_MAX then
        num = CONFIG.FORCE_MAX
    end
    forcaAtual = math.floor(num)
    sizeBox.Text = tostring(forcaAtual)
end

sizeBox.FocusLost:Connect(commitForca)

-- ============================================
-- BOTÃO +
-- ============================================
local btnPlus = Instance.new("TextButton")
btnPlus.Size = UDim2.new(0, 34, 0, 34)
btnPlus.Position = UDim2.new(0, 150, 0, 52)
btnPlus.Text = "+"
btnPlus.Font = Enum.Font.GothamBold
btnPlus.TextSize = 22
btnPlus.BackgroundColor3 = Color3.fromRGB(60, 180, 90)
btnPlus.TextColor3 = Color3.fromRGB(255, 255, 255)
btnPlus.BorderSizePixel = 0
btnPlus.AutoButtonColor = false
btnPlus.Parent = frame
Instance.new("UICorner", btnPlus).CornerRadius = UDim.new(0, 6)

-- ============================================
-- BOTÃO APPLY
-- ============================================
local applyBtn = Instance.new("TextButton")
applyBtn.Size = UDim2.new(1, -16, 0, 32)
applyBtn.Position = UDim2.new(0, 8, 0, 96)
applyBtn.BackgroundColor3 = Color3.fromRGB(220, 120, 0)
applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyBtn.Text = "APPLY"
applyBtn.Font = Enum.Font.GothamBold
applyBtn.TextSize = 12
applyBtn.BorderSizePixel = 0
applyBtn.AutoButtonColor = false
applyBtn.Parent = frame
Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)

-- ============================================
-- HOVER (botão aplicar)
-- ============================================
applyBtn.MouseEnter:Connect(function()
    TweenService:Create(applyBtn, TweenInfo.new(0.15), {
        BackgroundColor3 = Color3.fromRGB(250, 150, 30),
    }):Play()
end)

applyBtn.MouseLeave:Connect(function()
    TweenService:Create(applyBtn, TweenInfo.new(0.15), {
        BackgroundColor3 = Color3.fromRGB(220, 120, 0),
    }):Play()
end)

-- ============================================
-- CONTROLES
-- ============================================
btnPlus.MouseButton1Click:Connect(function()
    local current = tonumber(sizeBox.Text) or CONFIG.FORCE_DEFAULT
    current = current + CONFIG.STEP
    if current > CONFIG.FORCE_MAX then current = CONFIG.FORCE_MAX end
    sizeBox.Text = tostring(current)
    forcaAtual = current
end)

btnMinus.MouseButton1Click:Connect(function()
    local current = tonumber(sizeBox.Text) or CONFIG.FORCE_DEFAULT
    current = current - CONFIG.STEP
    if current < CONFIG.FORCE_MIN then current = CONFIG.FORCE_MIN end
    sizeBox.Text = tostring(current)
    forcaAtual = current
end)

applyBtn.MouseButton1Click:Connect(function()
    commitForca()

    -- Flash visual
    TweenService:Create(applyBtn, TweenInfo.new(0.08), {
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    }):Play()
    task.delay(0.08, function()
        TweenService:Create(applyBtn, TweenInfo.new(0.15), {
            BackgroundColor3 = Color3.fromRGB(220, 120, 0),
        }):Play()
    end)

    aplicarVelocity()
end)

print("????????????????")