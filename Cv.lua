--[[
    SCRIPT CHAT FLING v2.0 - ENHANCED UI
    Нажмите Q чтобы схватить игрока
    Отпустите Q чтобы флингнуть
    Используйте /chat текст чтобы написать в чат
    Для включения/выключения скрипта используйте /toggle
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- НАСТРОЙКИ
local FLING_POWER = Vector3.new(0, 5000, 0)
local HOLD_KEY = Enum.KeyCode.Q
local GRAB_RANGE = 15
local HOLD_DISTANCE = 3

-- ПЕРЕМЕННЫЕ
local targetPlayer = nil
local targetChar = nil
local targetHRP = nil
local isGrabbing = false
local scriptEnabled = true
local settingsOpen = false

-- СОЗДАЕМ ГЛАВНЫЙ GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChatFlingUI"
screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

-- ОСНОВНОЙ КОНТЕЙНЕР
local mainContainer = Instance.new("Frame")
mainContainer.Name = "MainContainer"
mainContainer.Size = UDim2.new(0, 420, 0, 350)
mainContainer.Position = UDim2.new(0, 20, 0.5, -175)
mainContainer.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
mainContainer.BackgroundTransparency = 0.1
mainContainer.BorderSizePixel = 0
mainContainer.Parent = screenGui

-- Градиентная рамка
local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 0, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 255, 255))
})
gradient.Rotation = 45
gradient.Parent = mainContainer

-- Внутренний фон
local innerBg = Instance.new("Frame")
innerBg.Size = UDim2.new(1, -4, 1, -4)
innerBg.Position = UDim2.new(0, 2, 0, 2)
innerBg.BackgroundColor3 = Color3.fromRGB(20, 20, 35)
innerBg.BorderSizePixel = 0
innerBg.Parent = mainContainer

-- ЗАГОЛОВОК
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 40)
titleBar.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
titleBar.BorderSizePixel = 0
titleBar.Parent = innerBg

local titleText = Instance.new("TextLabel")
titleText.Size = UDim2.new(1, -50, 1, 0)
titleText.Position = UDim2.new(0, 15, 0, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "🔥 CHAT FLING SYSTEM"
titleText.TextColor3 = Color3.fromRGB(0, 255, 255)
titleText.Font = Enum.Font.GothamBold
titleText.TextSize = 18
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

-- Кнопка настроек
local settingsBtn = Instance.new("TextButton")
settingsBtn.Size = UDim2.new(0, 30, 0, 30)
settingsBtn.Position = UDim2.new(1, -40, 0, 5)
settingsBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
settingsBtn.Text = "⚙"
settingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
settingsBtn.Font = Enum.Font.GothamBold
settingsBtn.TextSize = 18
settingsBtn.BorderSizePixel = 0
settingsBtn.Parent = titleBar

-- СТАТУС БАР
local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1, 0, 0, 25)
statusBar.Position = UDim2.new(0, 0, 0, 40)
statusBar.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
statusBar.BorderSizePixel = 0
statusBar.Parent = innerBg

local statusIndicator = Instance.new("Frame")
statusIndicator.Size = UDim2.new(0, 8, 0, 8)
statusIndicator.Position = UDim2.new(0, 10, 0.5, -4)
statusIndicator.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
statusIndicator.BorderSizePixel = 0
statusIndicator.Parent = statusBar

local statusCorner = Instance.new("UICorner")
statusCorner.CornerRadius = UDim.new(1, 0)
statusCorner.Parent = statusIndicator

local statusText = Instance.new("TextLabel")
statusText.Size = UDim2.new(0, 200, 1, 0)
statusText.Position = UDim2.new(0, 25, 0, 0)
statusText.BackgroundTransparency = 1
statusText.Text = "● ACTIVE"
statusText.TextColor3 = Color3.fromRGB(0, 255, 100)
statusText.Font = Enum.Font.GothamSemibold
statusText.TextSize = 12
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.Parent = statusBar

-- FPS счетчик
local fpsLabel = Instance.new("TextLabel")
fpsLabel.Size = UDim2.new(0, 60, 1, 0)
fpsLabel.Position = UDim2.new(1, -70, 0, 0)
fpsLabel.BackgroundTransparency = 1
fpsLabel.Text = "FPS: 60"
fpsLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
fpsLabel.Font = Enum.Font.GothamSemibold
fpsLabel.TextSize = 11
fpsLabel.TextXAlignment = Enum.TextXAlignment.Right
fpsLabel.Parent = statusBar

-- ЧАТ КОНТЕЙНЕР
local chatContainer = Instance.new("Frame")
chatContainer.Size = UDim2.new(1, -10, 1, -105)
chatContainer.Position = UDim2.new(0, 5, 0, 70)
chatContainer.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
chatContainer.BackgroundTransparency = 0.3
chatContainer.BorderSizePixel = 0
chatContainer.Parent = innerBg

local chatCorner = Instance.new("UICorner")
chatCorner.CornerRadius = UDim.new(0, 8)
chatCorner.Parent = chatContainer

-- Список сообщений
local messageList = Instance.new("ScrollingFrame")
messageList.Size = UDim2.new(1, -10, 1, -40)
messageList.Position = UDim2.new(0, 5, 0, 5)
messageList.BackgroundTransparency = 1
messageList.BorderSizePixel = 0
messageList.ScrollBarThickness = 4
messageList.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 255)
messageList.CanvasSize = UDim2.new(0, 0, 0, 0)
messageList.Parent = chatContainer

local messageLayout = Instance.new("UIListLayout")
messageLayout.Parent = messageList
messageLayout.SortOrder = Enum.SortOrder.LayoutOrder
messageLayout.Padding = UDim.new(0, 3)

-- ПОЛЕ ВВОДА
local inputContainer = Instance.new("Frame")
inputContainer.Size = UDim2.new(1, -10, 0, 35)
inputContainer.Position = UDim2.new(0, 5, 1, -40)
inputContainer.BackgroundColor3 = Color3.fromRGB(30, 30, 50)
inputContainer.BorderSizePixel = 0
inputContainer.Parent = chatContainer

local inputCorner = Instance.new("UICorner")
inputCorner.CornerRadius = UDim.new(0, 6)
inputCorner.Parent = inputContainer

local inputBox = Instance.new("TextBox")
inputBox.Size = UDim2.new(1, -80, 1, 0)
inputBox.Position = UDim2.new(0, 10, 0, 0)
inputBox.BackgroundTransparency = 1
inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
inputBox.PlaceholderText = "✎ Type message..."
inputBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 150)
inputBox.Font = Enum.Font.GothamSemibold
inputBox.TextSize = 13
inputBox.ClearTextOnFocus = false
inputBox.Parent = inputContainer

local sendButton = Instance.new("TextButton")
sendButton.Size = UDim2.new(0, 70, 0, 28)
sendButton.Position = UDim2.new(1, -75, 0.5, -14)
sendButton.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
sendButton.Text = "SEND ➤"
sendButton.TextColor3 = Color3.fromRGB(255, 255, 255)
sendButton.Font = Enum.Font.GothamBold
sendButton.TextSize = 12
sendButton.BorderSizePixel = 0
sendButton.AutoButtonColor = false
sendButton.Parent = inputContainer

local sendCorner = Instance.new("UICorner")
sendCorner.CornerRadius = UDim.new(0, 6)
sendCorner.Parent = sendButton

-- ПАНЕЛЬ НАСТРОЕК
local settingsPanel = Instance.new("Frame")
settingsPanel.Size = UDim2.new(0, 200, 0, 200)
settingsPanel.Position = UDim2.new(1, 10, 0, 0)
settingsPanel.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
settingsPanel.BorderSizePixel = 0
settingsPanel.Visible = false
settingsPanel.Parent = mainContainer

local settingsCorner = Instance.new("UICorner")
settingsCorner.CornerRadius = UDim.new(0, 10)
settingsCorner.Parent = settingsPanel

-- Слайдер силы
local powerLabel = Instance.new("TextLabel")
powerLabel.Size = UDim2.new(1, 0, 0, 20)
powerLabel.Position = UDim2.new(0, 10, 0, 10)
powerLabel.BackgroundTransparency = 1
powerLabel.Text = "FLING POWER"
powerLabel.TextColor3 = Color3.fromRGB(255, 100, 255)
powerLabel.Font = Enum.Font.GothamBold
powerLabel.TextSize = 12
powerLabel.TextXAlignment = Enum.TextXAlignment.Left
powerLabel.Parent = settingsPanel

local powerSlider = Instance.new("TextBox")
powerSlider.Size = UDim2.new(1, -20, 0, 25)
powerSlider.Position = UDim2.new(0, 10, 0, 35)
powerSlider.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
powerSlider.Text = "5000"
powerSlider.TextColor3 = Color3.fromRGB(255, 255, 255)
powerSlider.Font = Enum.Font.GothamSemibold
powerSlider.TextSize = 12
powerSlider.BorderSizePixel = 0
powerSlider.Parent = settingsPanel

-- Слайдер радиуса
local rangeLabel = Instance.new("TextLabel")
rangeLabel.Size = UDim2.new(1, 0, 0, 20)
rangeLabel.Position = UDim2.new(0, 10, 0, 70)
rangeLabel.BackgroundTransparency = 1
rangeLabel.Text = "GRAB RANGE"
rangeLabel.TextColor3 = Color3.fromRGB(100, 255, 255)
rangeLabel.Font = Enum.Font.GothamBold
rangeLabel.TextSize = 12
rangeLabel.TextXAlignment = Enum.TextXAlignment.Left
rangeLabel.Parent = settingsPanel

local rangeSlider = Instance.new("TextBox")
rangeSlider.Size = UDim2.new(1, -20, 0, 25)
rangeSlider.Position = UDim2.new(0, 10, 0, 95)
rangeSlider.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
rangeSlider.Text = "15"
rangeSlider.TextColor3 = Color3.fromRGB(255, 255, 255)
rangeSlider.Font = Enum.Font.GothamSemibold
rangeSlider.TextSize = 12
rangeSlider.BorderSizePixel = 0
rangeSlider.Parent = settingsPanel

-- АНИМАЦИИ
local function pulseButton(button)
    local originalSize = button.Size
    local info = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local shrink = {Size = originalSize - UDim2.new(0, 2, 0, 2)}
    local grow = {Size = originalSize}
    
    local shrinkTween = TweenService:Create(button, info, shrink)
    local growTween = TweenService:Create(button, info, grow)
    
    shrinkTween:Play()
    shrinkTween.Completed:Connect(function()
        growTween:Play()
    end)
end

-- Эффект свечения при наведении
local function addHoverEffect(button)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(50, 200, 255)
        }):Play()
    end)
    
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(0, 200, 255)
        }):Play()
    end)
end

-- ФУНКЦИЯ ДОБАВЛЕНИЯ СООБЩЕНИЯ
local function addMessage(text, msgType)
    local timestamp = os.date("%H:%M:%S")
    
    local messageFrame = Instance.new("Frame")
    messageFrame.Size = UDim2.new(1, 0, 0, 0)
    messageFrame.BackgroundTransparency = 1
    messageFrame.Parent = messageList
    
    local timeLabel = Instance.new("TextLabel")
    timeLabel.Size = UDim2.new(0, 45, 0, 18)
    timeLabel.Position = UDim2.new(0, 5, 0, 0)
    timeLabel.BackgroundTransparency = 1
    timeLabel.Text = timestamp
    timeLabel.TextColor3 = Color3.fromRGB(100, 100, 150)
    timeLabel.Font = Enum.Font.GothamLight
    timeLabel.TextSize = 10
    timeLabel.Parent = messageFrame
    
    local iconLabel = Instance.new("TextLabel")
    iconLabel.Size = UDim2.new(0, 20, 0, 18)
    iconLabel.Position = UDim2.new(0, 50, 0, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.TextSize = 12
    iconLabel.Parent = messageFrame
    
    local msgLabel = Instance.new("TextLabel")
    msgLabel.Size = UDim2.new(1, -75, 0, 18)
    msgLabel.Position = UDim2.new(0, 70, 0, 0)
    msgLabel.BackgroundTransparency = 1
    msgLabel.Font = Enum.Font.GothamSemibold
    msgLabel.TextSize = 12
    msgLabel.TextXAlignment = Enum.TextXAlignment.Left
    msgLabel.Text = text
    msgLabel.Parent = messageFrame
    
    -- Цветовое кодирование сообщений
    if msgType == "system" then
        iconLabel.Text = "⚡"
        iconLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
        msgLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
    elseif msgType == "chat" then
        iconLabel.Text = "💬"
        iconLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
        msgLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    elseif msgType == "grab" then
        iconLabel.Text = "🎯"
        iconLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
        msgLabel.TextColor3 = Color3.fromRGB(0, 255, 100)
    elseif msgType == "fling" then
        iconLabel.Text = "🚀"
        iconLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
        msgLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
    
    -- Анимация появления
    messageFrame.Size = UDim2.new(1, 0, 0, 0)
    TweenService:Create(messageFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = UDim2.new(1, 0, 0, 18)
    }):Play()
    
    -- Автоскролл
    task.wait(0.1)
    messageList.CanvasSize = UDim2.new(0, 0, 0, messageLayout.AbsoluteContentSize.Y)
    messageList.CanvasPosition = Vector2.new(0, messageList.AbsoluteCanvasSize.Y)
    
    -- Очистка старых сообщений
    if #messageList:GetChildren() > 100 then
        for i = 1, 20 do
            if messageList:GetChildren()[1] then
                messageList:GetChildren()[1]:Destroy()
            end
        end
    end
end

-- УВЕДОМЛЕНИЕ В ЦЕНТРЕ ЭКРАНА
local function showNotification(text, duration)
    local notif = Instance.new("Frame")
    notif.Size = UDim2.new(0, 0, 0, 40)
    notif.Position = UDim2.new(0.5, 0, 0.3, 0)
    notif.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    notif.BackgroundTransparency = 0.3
    notif.BorderSizePixel = 0
    notif.Parent = screenGui
    
    local notifCorner = Instance.new("UICorner")
    notifCorner.CornerRadius = UDim.new(0, 10)
    notifCorner.Parent = notif
    
    local notifText = Instance.new("TextLabel")
    notifText.Size = UDim2.new(1, 0, 1, 0)
    notifText.BackgroundTransparency = 1
    notifText.Text = text
    notifText.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifText.Font = Enum.Font.GothamBold
    notifText.TextSize = 16
    notifText.Parent = notif
    
    TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Back), {
        Size = UDim2.new(0, 300, 0, 40)
    }):Play()
    
    task.wait(duration or 2)
    TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
        Size = UDim2.new(0, 0, 0, 40),
        BackgroundTransparency = 1
    }):Play()
    
    task.wait(0.3)
    notif:Destroy()
end

-- ОБРАБОТКА ЧАТА
local function sendChatMessage(text)
    if text and text ~= "" then
        local message = LocalPlayer.Name .. ": " .. text
        addMessage(message, "chat")
        
        -- Билборд над игроком
        if LocalPlayer.Character then
            local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(0, 300, 0, 30)
                billboard.Adornee = hrp
                billboard.Parent = hrp
                billboard.AlwaysOnTop = true
                
                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                label.BackgroundTransparency = 0.5
                label.TextColor3 = Color3.fromRGB(255, 255, 255)
                label.Text = message
                label.Font = Enum.Font.GothamSemibold
                label.TextSize = 14
                label.Parent = billboard
                
                local billboardCorner = Instance.new("UICorner")
                billboardCorner.CornerRadius = UDim.new(0, 8)
                billboardCorner.Parent = label
                
                task.wait(5)
                billboard:Destroy()
            end
        end
    end
end

-- СОБЫТИЯ ВВОДА
inputBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        sendChatMessage(inputBox.Text)
        inputBox.Text = ""
    end
end)

sendButton.MouseButton1Click:Connect(function()
    pulseButton(sendButton)
    sendChatMessage(inputBox.Text)
    inputBox.Text = ""
end)

addHoverEffect(sendButton)

-- КНОПКА НАСТРОЕК
settingsBtn.MouseButton1Click:Connect(function()
    settingsOpen = not settingsOpen
    settingsPanel.Visible = settingsOpen
    
    if settingsOpen then
        TweenService:Create(settingsPanel, TweenInfo.new(0.3, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 200, 0, 200)
        }):Play()
    else
        TweenService:Create(settingsPanel, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
            Size = UDim2.new(0, 200, 0, 0)
        }):Play()
    end
end)

-- ПРИМЕНЕНИЕ НАСТРОЕК
powerSlider.FocusLost:Connect(function()
    local value = tonumber(powerSlider.Text)
    if value then
        FLING_POWER = Vector3.new(0, value, 0)
        showNotification("⚡ Power set to: " .. value)
    end
end)

rangeSlider.FocusLost:Connect(function()
    local value = tonumber(rangeSlider.Text)
    if value then
        GRAB_RANGE = value
        showNotification("🎯 Range set to: " .. value)
    end
end)

-- КОМАНДЫ
local function handleCommand(text)
    if text:sub(1, 1) == "/" then
        local cmd = text:sub(2):lower()
        if cmd == "toggle" then
            scriptEnabled = not scriptEnabled
            if scriptEnabled then
                statusText.Text = "● ACTIVE"
                statusText.TextColor3 = Color3.fromRGB(0, 255, 100)
                statusIndicator.BackgroundColor3 = Color3.fromRGB(0, 255, 100)
                showNotification("✅ Script Activated")
            else
                statusText.Text = "● DISABLED"
                statusText.TextColor3 = Color3.fromRGB(255, 50, 50)
                statusIndicator.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
                showNotification("❌ Script Disabled")
            end
            addMessage("Script " .. (scriptEnabled and "enabled" or "disabled"), "system")
            return true
        end
    end
    return false
end

-- ПЕРЕОПРЕДЕЛЯЕМ ОТПРАВКУ
local originalSend = sendChatMessage
sendChatMessage = function(text)
    if not handleCommand(text) then
        originalSend(text)
    end
end

-- ФУНКЦИИ ФЛИНГА
local function getClosestPlayer()
    if not scriptEnabled then return nil end
    
    local closest = nil
    local shortestDistance = GRAB_RANGE
    
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            
            if hrp and humanoid and humanoid.Health > 0 then
                local myChar = LocalPlayer.Character
                if myChar and myChar:FindFirstChild("HumanoidRootPart") then
                    local distance = (myChar.HumanoidRootPart.Position - hrp.Position).Magnitude
                    if distance < shortestDistance then
                        shortestDistance = distance
                        closest = player
                    end
                end
            end
        end
    end
    
    return closest
end

local function grabPlayer(player)
    if not player or not player.Character then return end
    
    targetPlayer = player
    targetChar = player.Character
    targetHRP = targetChar:FindFirstChild("HumanoidRootPart")
    
    if not targetHRP then return end
    
    isGrabbing = true
    addMessage("🎯 Grabbed " .. player.Name, "grab")
    showNotification("🎯 Grabbed " .. player.Name)
    
    for _, part in pairs(targetChar:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
            part.Massless = true
        end
    end
    
    local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = true
    end
end

local function flingTarget()
    if not targetChar or not targetHRP then return end
    
    addMessage("🚀 Flung " .. targetPlayer.Name .. "!", "fling")
    showNotification("🚀 YEET " .. targetPlayer.Name .. "!")
    
    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = FLING_POWER
    bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bodyVelocity.P = 1000
    bodyVelocity.Parent = targetHRP
    
    for _, part in pairs(targetChar:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
            part.Massless = false
        end
    end
    
    local humanoid = targetChar:FindFirstChildOfClass("Humanoid")
    if humanoid then
        humanoid.PlatformStand = false
    end
    
    task.wait(1)
    bodyVelocity:Destroy()
    
    targetPlayer = nil
    targetChar = nil
    targetHRP = nil
    isGrabbing = false
end

-- ЦИКЛ УДЕРЖАНИЯ
RunService.Heartbeat:Connect(function()
    -- Обновление FPS
    local fps = math.floor(1 / RunService.Heartbeat:Wait())
    fpsLabel.Text = "FPS: " .. fps
    
    if scriptEnabled and isGrabbing and targetHRP and LocalPlayer.Character then
        local myHRP = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myHRP then
            local lookVector = myHRP.CFrame.LookVector
            local newPos = myHRP.Position + lookVector * HOLD_DISTANCE
            targetHRP.CFrame = CFrame.new(newPos)
            targetHRP.Velocity = Vector3.zero
        end
    end
end)

-- ОБРАБОТКА ВВОДА
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if scriptEnabled and input.KeyCode == HOLD_KEY then
        local closest = getClosestPlayer()
        if closest then
            grabPlayer(closest)
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if scriptEnabled and input.KeyCode == HOLD_KEY and isGrabbing then
        flingTarget()
    end
end)

-- ИНИЦИАЛИЗАЦИЯ
addMessage("⚡ Chat Fling System v2.0 Loaded", "system")
addMessage("Press Q to grab/fling players", "system")
addMessage("Use /toggle to enable/disable", "system")
showNotification("🔥 Chat Fling System Ready!")
