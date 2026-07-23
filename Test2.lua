-- LocalScript

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- === НАСТРОЙКИ (сохраняемые) ===
local settings = {
    ButtonColor = Color3.fromRGB(200, 0, 0),
    Transparency = 0.85,
    CrosshairColor = Color3.fromRGB(255, 255, 255),
    ButtonSize = 70,
    ShowText = true,
    -- Для RGB-слайдеров кнопки
    ButtonR = 200, ButtonG = 0, ButtonB = 0,
    CrosshairR = 255, CrosshairG = 255, CrosshairB = 255,
    
    MurdererEnabled = true,
    MurdererR = 255, MurdererG = 0, MurdererB = 0,
    MurdererFill = 0.3,
    
    SheriffEnabled = true,
    SheriffR = 255, SheriffG = 215, SheriffB = 0,
    SheriffFill = 0.2,
    
    GunEnabled = true,
    GunR = 0, GunG = 255, GunB = 100,
    GunFill = 0.1,
    
    DroppedGunEnabled = true,
    DroppedGunR = 200, DroppedGunG = 0, DroppedGunB = 255,
    DroppedGunFill = 0.2,
}

local function getColor(rKey, gKey, bKey)
    return Color3.fromRGB(settings[rKey], settings[gKey], settings[bKey])
end

local function setColor(rKey, gKey, bKey, color)
    settings[rKey] = math.round(color.R * 255)
    settings[gKey] = math.round(color.G * 255)
    settings[bKey] = math.round(color.B * 255)
end

local function loadSettings()
    local saved = player:FindFirstChild("MurderSettings")
    if saved then
        for k, _ in pairs(settings) do
            local val = saved:FindFirstChild(k)
            if val then
                if typeof(val) == "Color3Value" then
                    if k == "ButtonColor" then settings.ButtonColor = val.Value
                    elseif k == "CrosshairColor" then settings.CrosshairColor = val.Value
                    end
                elseif typeof(val) == "NumberValue" then
                    settings[k] = val.Value
                elseif typeof(val) == "BoolValue" then
                    settings[k] = val.Value
                end
            end
        end
    end
end

local function saveSettings()
    local saved = player:FindFirstChild("MurderSettings")
    if not saved then
        saved = Instance.new("Folder")
        saved.Name = "MurderSettings"
        saved.Parent = player
    end
    for k, v in pairs(settings) do
        local val = saved:FindFirstChild(k)
        if not val then
            if type(v) == "Color3" then
                val = Instance.new("Color3Value")
            elseif type(v) == "number" then
                val = Instance.new("NumberValue")
            elseif type(v) == "boolean" then
                val = Instance.new("BoolValue")
            end
            val.Name = k
            val.Parent = saved
        end
        val.Value = v
    end
end

loadSettings()

-- === GUI ===
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MurderTargetGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainButton = Instance.new("ImageButton")
mainButton.Name = "ShootButton"
mainButton.Size = UDim2.new(0, settings.ButtonSize, 0, settings.ButtonSize)
mainButton.Position = UDim2.new(0.5, -settings.ButtonSize/2, 0.85, 0)
mainButton.BackgroundColor3 = settings.ButtonColor
mainButton.BackgroundTransparency = 1 - settings.Transparency
mainButton.Image = "rbxassetid://0"
mainButton.Parent = screenGui

local displayLabel = Instance.new("TextLabel")
displayLabel.Name = "DisplayLabel"
displayLabel.Size = UDim2.new(1, 0, 1, 0)
displayLabel.BackgroundTransparency = 1
displayLabel.Text = "🔴"
displayLabel.TextColor3 = settings.CrosshairColor
displayLabel.TextScaled = true
displayLabel.Font = Enum.Font.SourceSansBold
displayLabel.Parent = mainButton

local crosshairLabel = Instance.new("TextLabel")
crosshairLabel.Name = "CrosshairLabel"
crosshairLabel.Size = UDim2.new(1, 0, 1, 0)
crosshairLabel.BackgroundTransparency = 1
crosshairLabel.Text = "✚"
crosshairLabel.TextColor3 = settings.CrosshairColor
crosshairLabel.TextScaled = true
crosshairLabel.Font = Enum.Font.SourceSansBold
crosshairLabel.Visible = not settings.ShowText
crosshairLabel.Parent = mainButton

local function updateDisplay()
    displayLabel.Visible = settings.ShowText
    crosshairLabel.Visible = not settings.ShowText
    if settings.ShowText then displayLabel.Text = "🔴" end
    displayLabel.TextColor3 = settings.CrosshairColor
    crosshairLabel.TextColor3 = settings.CrosshairColor
    mainButton.BackgroundColor3 = settings.ButtonColor
    mainButton.BackgroundTransparency = 1 - settings.Transparency
    mainButton.Size = UDim2.new(0, settings.ButtonSize, 0, settings.ButtonSize)
end
updateDisplay()

-- Перетаскивание
local dragging = false
local dragStartPos = nil
local startMousePos = nil

mainButton.MouseButton1Down:Connect(function()
    dragging = true
    dragStartPos = mainButton.Position
    startMousePos = Vector2.new(mouse.X, mouse.Y)
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = Vector2.new(mouse.X, mouse.Y) - startMousePos
        local newX = dragStartPos.X.Offset + delta.X
        local newY = dragStartPos.Y.Offset + delta.Y
        newX = math.clamp(newX, 0, screenGui.AbsoluteSize.X - settings.ButtonSize)
        newY = math.clamp(newY, 0, screenGui.AbsoluteSize.Y - settings.ButtonSize)
        mainButton.Position = UDim2.new(0, newX, 0, newY)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- === МЕНЮ НАСТРОЕК ===
local settingsButton = Instance.new("ImageButton")
settingsButton.Name = "SettingsButton"
settingsButton.Size = UDim2.new(0, 30, 0, 30)
settingsButton.Position = UDim2.new(0, 10, 0, 10)
settingsButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
settingsButton.BackgroundTransparency = 0.3
settingsButton.Image = "rbxassetid://6031091046"
settingsButton.ImageColor3 = Color3.fromRGB(255,255,255)
settingsButton.Parent = screenGui

local settingsPanel = Instance.new("Frame")
settingsPanel.Name = "SettingsPanel"
settingsPanel.Size = UDim2.new(0, 440, 0, 460)
settingsPanel.Position = UDim2.new(0.5, -220, 0.5, -230)
settingsPanel.BackgroundColor3 = Color3.fromRGB(28, 28, 32)
settingsPanel.BackgroundTransparency = 0.05
settingsPanel.BorderSizePixel = 0
settingsPanel.Visible = false
settingsPanel.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = settingsPanel

local titleFrame = Instance.new("Frame")
titleFrame.Size = UDim2.new(1, 0, 0, 45)
titleFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
titleFrame.BackgroundTransparency = 0.5
titleFrame.Parent = settingsPanel
local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, 0, 1, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚙ НАСТРОЙКИ ПОДСВЕТОК"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.Parent = titleFrame

-- Вкладки
local tabContainer = Instance.new("Frame")
tabContainer.Size = UDim2.new(1, -20, 0, 35)
tabContainer.Position = UDim2.new(0, 10, 0, 50)
tabContainer.BackgroundTransparency = 1
tabContainer.Parent = settingsPanel

local tabs = {"Убийца", "Шериф", "Пистолет", "Выпавший", "Кнопка"}
local tabButtons = {}
local currentTab = 1

for i, name in ipairs(tabs) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1/#tabs, -4, 1, 0)
    btn.Position = UDim2.new((i-1)/#tabs, 2, 0, 0)
    btn.BackgroundColor3 = (i == 1) and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(45, 45, 52)
    btn.BackgroundTransparency = 0.3
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = (i == 1) and Color3.fromRGB(255,255,255) or Color3.fromRGB(180,180,180)
    btn.TextScaled = true
    btn.Font = Enum.Font.SourceSansBold
    btn.Parent = tabContainer
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = btn
    tabButtons[i] = btn
    
    btn.MouseButton1Click:Connect(function()
        currentTab = i
        for j, b in ipairs(tabButtons) do
            b.BackgroundColor3 = (j == i) and Color3.fromRGB(70, 70, 80) or Color3.fromRGB(45, 45, 52)
            b.TextColor3 = (j == i) and Color3.fromRGB(255,255,255) or Color3.fromRGB(180,180,180)
        end
        updateSettingsPanel()
    end)
end

local contentFrame = Instance.new("ScrollingFrame")
contentFrame.Size = UDim2.new(1, -20, 0, 310)
contentFrame.Position = UDim2.new(0, 10, 0, 90)
contentFrame.BackgroundTransparency = 1
contentFrame.BorderSizePixel = 0
contentFrame.ScrollBarThickness = 4
contentFrame.ScrollBarImageColor3 = Color3.fromRGB(100,100,110)
contentFrame.Parent = settingsPanel

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 80, 0, 32)
closeBtn.Position = UDim2.new(1, -90, 1, -42)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
closeBtn.Text = "Закрыть"
closeBtn.TextColor3 = Color3.fromRGB(255,255,255)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Parent = settingsPanel
local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 8)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    settingsPanel.Visible = false
end)

settingsButton.MouseButton1Click:Connect(function()
    settingsPanel.Visible = not settingsPanel.Visible
    if settingsPanel.Visible then updateSettingsPanel() end
end)

-- === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ДЛЯ НАСТРОЕК ===
local function createToggle(parent, yPos, labelText, getVal, setVal)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 30)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.5, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220,220,220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSans
    label.Parent = frame
    
    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0, 50, 0, 26)
    toggle.Position = UDim2.new(0.8, 0, 0, 2)
    toggle.BackgroundColor3 = getVal() and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
    toggle.BorderSizePixel = 0
    toggle.Text = getVal() and "ON" or "OFF"
    toggle.TextColor3 = Color3.fromRGB(255,255,255)
    toggle.TextScaled = true
    toggle.Font = Enum.Font.SourceSansBold
    toggle.Parent = frame
    local togCorner = Instance.new("UICorner")
    togCorner.CornerRadius = UDim.new(1, 0)
    togCorner.Parent = toggle
    
    toggle.MouseButton1Click:Connect(function()
        local newVal = not getVal()
        setVal(newVal)
        toggle.BackgroundColor3 = newVal and Color3.fromRGB(70, 200, 70) or Color3.fromRGB(150, 50, 50)
        toggle.Text = newVal and "ON" or "OFF"
        saveSettings()
        updateAllHighlights()
    end)
    return toggle
end

local function createRGBSlider(parent, yPos, labelText, rKey, gKey, bKey, previewCallback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 95)
    frame.Position = UDim2.new(0, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.BackgroundTransparency = 1
    label.Text = labelText
    label.TextColor3 = Color3.fromRGB(220,220,220)
    label.TextScaled = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Font = Enum.Font.SourceSansBold
    label.Parent = frame
    
    local preview = Instance.new("ImageButton")
    preview.Size = UDim2.new(0, 40, 0, 30)
    preview.Position = UDim2.new(0.85, 0, 0, 0)
    preview.BackgroundColor3 = getColor(rKey, gKey, bKey)
    preview.BorderSizePixel = 2
    preview.BorderColor3 = Color3.fromRGB(100,100,100)
    preview.Parent = frame
    local prevCorner = Instance.new("UICorner")
    prevCorner.CornerRadius = UDim.new(0, 6)
    prevCorner.Parent = preview
    
    local function updatePreview()
        local c = getColor(rKey, gKey, bKey)
        preview.BackgroundColor3 = c
        if previewCallback then previewCallback(c) end
        saveSettings()
        updateAllHighlights()
    end
    
    local function createSingleSlider(yOff, channel, key)
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, 22)
        f.Position = UDim2.new(0, 0, 0, 22 + yOff)
        f.BackgroundTransparency = 1
        f.Parent = frame
        
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.08, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = channel
        lbl.TextColor3 = (channel == "R") and Color3.fromRGB(255,80,80) or (channel == "G") and Color3.fromRGB(80,255,80) or Color3.fromRGB(80,80,255)
        lbl.TextScaled = true
        lbl.Font = Enum.Font.SourceSansBold
        lbl.Parent = f
        
        local slider = Instance.new("Slider")
        slider.Size = UDim2.new(0.75, 0, 1, 0)
        slider.Position = UDim2.new(0.12, 0, 0, 0)
        slider.MinValue = 0
        slider.MaxValue = 255
        slider.Step = 1
        slider.Value = settings[key]
        slider.Parent = f
        
        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.new(0.1, 0, 1, 0)
        valLbl.Position = UDim2.new(0.9, 0, 0, 0)
        valLbl.BackgroundTransparency = 1
        valLbl.Text = tostring(math.round(slider.Value))
        valLbl.TextColor3 = Color3.fromRGB(200,200,200)
        valLbl.TextScaled = true
        valLbl.Font = Enum.Font.SourceSans
        valLbl.Parent = f
        
        slider:GetPropertyChangedSignal("Value"):Connect(function()
            settings[key] = math.round(slider.Value)
            valLbl.Text = tostring(settings[key])
            updatePreview()
        end)
    end
    
    createSingleSlider(0, "R", rKey)
    createSingleSlider(24, "G", gKey)
    createSingleSlider(48, "B", bKey)
    
    return preview
end

local function createFillSlider(parent, yPos, key)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 30)
    f.Position = UDim2.new(0, 0, 0, yPos)
    f.BackgroundTransparency = 1
    f.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, 0, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = "Заполнение (0=контур, 1=заливка)"
    lbl.TextColor3 = Color3.fromRGB(220,220,220)
    lbl.TextScaled = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Font = Enum.Font.SourceSans
    lbl.Parent = f
    local sl = Instance.new("Slider")
    sl.Size = UDim2.new(0.35, 0, 0.7, 0)
    sl.Position = UDim2.new(0.5, 0, 0.15, 0)
    sl.MinValue = 0 sl.MaxValue = 1 sl.Step = 0.05 sl.Value = settings[key]
    sl.Parent = f
    local vl = Instance.new("TextLabel")
    vl.Size = UDim2.new(0.1, 0, 1, 0)
    vl.Position = UDim2.new(0.88, 0, 0, 0)
    vl.BackgroundTransparency = 1
    vl.Text = tostring(math.round(settings[key] * 100) / 100)
    vl.TextColor3 = Color3.fromRGB(200,200,200)
    vl.TextScaled = true
    vl.Font = Enum.Font.SourceSans
    vl.Parent = f
    sl:GetPropertyChangedSignal("Value"):Connect(function()
        settings[key] = sl.Value
        vl.Text = tostring(math.round(sl.Value * 100) / 100)
        saveSettings()
        updateAllHighlights()
    end)
end

-- === ОБНОВЛЕНИЕ ПАНЕЛИ ===
function updateSettingsPanel()
    for _, child in ipairs(contentFrame:GetChildren()) do child:Destroy() end
    local y = 5
    
    if currentTab == 1 then
        createToggle(contentFrame, y, "Включить подсветку убийцы", 
            function() return settings.MurdererEnabled end,
            function(v) settings.MurdererEnabled = v end)
        y = y + 35
        createRGBSlider(contentFrame, y, "Цвет убийцы", "MurdererR", "MurdererG", "MurdererB")
        y = y + 100
        createFillSlider(contentFrame, y, "MurdererFill")
        
    elseif currentTab == 2 then
        createToggle(contentFrame, y, "Включить подсветку шерифа",
            function() return settings.SheriffEnabled end,
            function(v) settings.SheriffEnabled = v end)
        y = y + 35
        createRGBSlider(contentFrame, y, "Цвет шерифа", "SheriffR", "SheriffG", "SheriffB")
        y = y + 100
        createFillSlider(contentFrame, y, "SheriffFill")
        
    elseif currentTab == 3 then
        createToggle(contentFrame, y, "Включить подсветку пистолета",
            function() return settings.GunEnabled end,
            function(v) settings.GunEnabled = v end)
        y = y + 35
        createRGBSlider(contentFrame, y, "Цвет пистолета", "GunR", "GunG", "GunB")
        y = y + 100
        createFillSlider(contentFrame, y, "GunFill")
        
    elseif currentTab == 4 then
        createToggle(contentFrame, y, "Включить подсветку выпавшего",
            function() return settings.DroppedGunEnabled end,
            function(v) settings.DroppedGunEnabled = v end)
        y = y + 35
        createRGBSlider(contentFrame, y, "Цвет выпавшего", "DroppedGunR", "DroppedGunG", "DroppedGunB")
        y = y + 100
        createFillSlider(contentFrame, y, "DroppedGunFill")
        
    elseif currentTab == 5 then
        -- Прозрачность
        local f1 = Instance.new("Frame")
        f1.Size = UDim2.new(1, 0, 0, 30)
        f1.Position = UDim2.new(0, 0, 0, y)
        f1.BackgroundTransparency = 1
        f1.Parent = contentFrame
        local lbl1 = Instance.new("TextLabel")
        lbl1.Size = UDim2.new(0.5, 0, 1, 0)
        lbl1.BackgroundTransparency = 1
        lbl1.Text = "Прозрачность кнопки"
        lbl1.TextColor3 = Color3.fromRGB(220,220,220)
        lbl1.TextScaled = true
        lbl1.TextXAlignment = Enum.TextXAlignment.Left
        lbl1.Font = Enum.Font.SourceSans
        lbl1.Parent = f1
        local sl1 = Instance.new("Slider")
        sl1.Size = UDim2.new(0.35, 0, 0.7, 0)
        sl1.Position = UDim2.new(0.5, 0, 0.15, 0)
        sl1.MinValue = 0 sl1.MaxValue = 1 sl1.Step = 0.05 sl1.Value = settings.Transparency
        sl1.Parent = f1
        local vl1 = Instance.new("TextLabel")
        vl1.Size = UDim2.new(0.1, 0, 1, 0)
        vl1.Position = UDim2.new(0.88, 0, 0, 0)
        vl1.BackgroundTransparency = 1
        vl1.Text = tostring(math.round(settings.Transparency * 100) / 100)
        vl1.TextColor3 = Color3.fromRGB(200,200,200)
        vl1.TextScaled = true
        vl1.Font = Enum.Font.SourceSans
        vl1.Parent = f1
        sl1:GetPropertyChangedSignal("Value"):Connect(function()
            settings.Transparency = sl1.Value
            vl1.Text = tostring(math.round(sl1.Value * 100) / 100)
            updateDisplay()
            saveSettings()
        end)
        y = y + 38
        
        -- Размер
        local f2 = Instance.new("Frame")
        f2.Size = UDim2.new(1, 0, 0, 30)
        f2.Position = UDim2.new(0, 0, 0, y)
        f2.BackgroundTransparency = 1
        f2.Parent = contentFrame
        local lbl2 = Instance.new("TextLabel")
        lbl2.Size = UDim2.new(0.5, 0, 1, 0)
        lbl2.BackgroundTransparency = 1
        lbl2.Text = "Размер кнопки"
        lbl2.TextColor3 = Color3.fromRGB(220,220,220)
        lbl2.TextScaled = true
        lbl2.TextXAlignment = Enum.TextXAlignment.Left
        lbl2.Font = Enum.Font.SourceSans
        lbl2.Parent = f2
        local sl2 = Instance.new("Slider")
        sl2.Size = UDim2.new(0.35, 0, 0.7, 0)
        sl2.Position = UDim2.new(0.5, 0, 0.15, 0)
        sl2.MinValue = 30 sl2.MaxValue = 150 sl2.Step = 2 sl2.Value = settings.ButtonSize
        sl2.Parent = f2
        local vl2 = Instance.new("TextLabel")
        vl2.Size = UDim2.new(0.1, 0, 1, 0)
        vl2.Position = UDim2.new(0.88, 0, 0, 0)
        vl2.BackgroundTransparency = 1
        vl2.Text = tostring(math.round(settings.ButtonSize))
        vl2.TextColor3 = Color3.fromRGB(200,200,200)
        vl2.TextScaled = true
        vl2.Font = Enum.Font.SourceSans
        vl2.Parent = f2
        sl2:GetPropertyChangedSignal("Value"):Connect(function()
            settings.ButtonSize = math.round(sl2.Value)
            vl2.Text = tostring(settings.ButtonSize)
            updateDisplay()
            saveSettings()
        end)
        y = y + 38
        
        -- Цвет кнопки (RGB)
        createRGBSlider(contentFrame, y, "Цвет кнопки", "ButtonR", "ButtonG", "ButtonB", function(c)
            settings.ButtonColor = c
            updateDisplay()
            saveSettings()
        end)
        y = y + 100
        
        -- Цвет прицела (RGB)
        createRGBSlider(contentFrame, y, "Цвет прицела/текста", "CrosshairR", "CrosshairG", "CrosshairB", function(c)
            settings.CrosshairColor = c
            updateDisplay()
            saveSettings()
        end)
        y = y + 100
        
        -- Режим отображения
        local tf = Instance.new("Frame")
        tf.Size = UDim2.new(1, 0, 0, 30)
        tf.Position = UDim2.new(0, 0, 0, y)
        tf.BackgroundTransparency = 1
        tf.Parent = contentFrame
        local tlbl = Instance.new("TextLabel")
        tlbl.Size = UDim2.new(0.5, 0, 1, 0)
        tlbl.BackgroundTransparency = 1
        tlbl.Text = "Режим отображения"
        tlbl.TextColor3 = Color3.fromRGB(220,220,220)
        tlbl.TextScaled = true
        tlbl.TextXAlignment = Enum.TextXAlignment.Left
        tlbl.Font = Enum.Font.SourceSans
        tlbl.Parent = tf
        local tbtn = Instance.new("TextButton")
        tbtn.Size = UDim2.new(0, 80, 0, 26)
        tbtn.Position = UDim2.new(0.7, 0, 0, 2)
        tbtn.BackgroundColor3 = Color3.fromRGB(60,60,70)
        tbtn.Text = settings.ShowText and "Текст" or "Прицел"
        tbtn.TextColor3 = Color3.fromRGB(255,255,255)
        tbtn.TextScaled = true
        tbtn.Font = Enum.Font.SourceSansBold
        tbtn.Parent = tf
        local modeCorner = Instance.new("UICorner")
        modeCorner.CornerRadius = UDim.new(0, 6)
        modeCorner.Parent = tbtn
        tbtn.MouseButton1Click:Connect(function()
            settings.ShowText = not settings.ShowText
            tbtn.Text = settings.ShowText and "Текст" or "Прицел"
            updateDisplay()
            saveSettings()
        end)
    end
end

-- === ЛОГИКА ПОДСВЕТОК ===
local murdererHighlight = nil
local sheriffHighlight = nil
local gunHighlight = nil
local droppedGunHighlight = nil

local function createHighlight(obj, color, fill)
    if not obj or not obj:IsDescendantOf(Workspace) then return nil end
    local h = Instance.new("Highlight")
    h.Parent = obj
    h.FillColor = color
    h.FillTransparency = 1 - fill
    h.OutlineColor = color
    h.OutlineTransparency = 0.0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = obj
    return h
end

local function getMurderer()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local role = plr:FindFirstChild("Role")
            if role and role.Value == "Murderer" then return plr end
            if plr.Name == "Murderer" or plr.DisplayName == "Murderer" then return plr end
        end
    end
    return nil
end

local function getSheriff()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local role = plr:FindFirstChild("Role")
            if role and (role.Value == "Sheriff" or role.Value == "Hero") then return plr end
            if plr.Character then
                local tool = plr.Character:FindFirstChildOfClass("Tool")
                if tool and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol") or tool.Name:lower():find("revolver")) then
                    return plr
                end
            end
        end
    end
    return nil
end

local function getDroppedGun()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("Tool") or obj:IsA("Part")) and obj:IsDescendantOf(Workspace) then
            local name = obj.Name:lower()
            if name:find("gun") or name:find("pistol") or name:find("revolver") or name:find("weapon") then
                if not obj:IsDescendantOf(Players) then
                    return obj
                end
            end
        end
    end
    return nil
end

function updateAllHighlights()
    -- Убийца
    if settings.MurdererEnabled then
        local m = getMurderer()
        if m and m.Character and m.Character:IsDescendantOf(Workspace) then
            if not murdererHighlight or not murdererHighlight.Parent then
                murdererHighlight = createHighlight(m.Character, getColor("MurdererR","MurdererG","MurdererB"), settings.MurdererFill)
            else
                murdererHighlight.FillColor = getColor("MurdererR","MurdererG","MurdererB")
                murdererHighlight.FillTransparency = 1 - settings.MurdererFill
                murdererHighlight.OutlineColor = getColor("MurdererR","MurdererG","MurdererB")
            end
        else
            if murdererHighlight then murdererHighlight:Destroy(); murdererHighlight = nil end
        end
    else
        if murdererHighlight then murdererHighlight:Destroy(); murdererHighlight = nil end
    end
    
    -- Шериф
    if settings.SheriffEnabled then
        local s = getSheriff()
        if s and s.Character and s.Character:IsDescendantOf(Workspace) then
            if not sheriffHighlight or not sheriffHighlight.Parent then
                sheriffHighlight = createHighlight(s.Character, getColor("SheriffR","SheriffG","SheriffB"), settings.SheriffFill)
            else
                sheriffHighlight.FillColor = getColor("SheriffR","SheriffG","SheriffB")
                sheriffHighlight.FillTransparency = 1 - settings.SheriffFill
                sheriffHighlight.OutlineColor = getColor("SheriffR","SheriffG","SheriffB")
            end
        else
            if sheriffHighlight then sheriffHighlight:Destroy(); sheriffHighlight = nil end
        end
    else
        if sheriffHighlight then sheriffHighlight:Destroy(); sheriffHighlight = nil end
    end
    
    -- Пистолет
    if settings.GunEnabled then
        local s = getSheriff()
        if s and s.Character then
            local tool = s.Character:FindFirstChildOfClass("Tool")
            if tool and (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol") or tool.Name:lower():find("revolver")) then
                if not gunHighlight or not gunHighlight.Parent then
                    gunHighlight = createHighlight(tool, getColor("GunR","GunG","GunB"), settings.GunFill)
                else
                    gunHighlight.FillColor = getColor("GunR","GunG","GunB")
                    gunHighlight.FillTransparency = 1 - settings.GunFill
                    gunHighlight.OutlineColor = getColor("GunR","GunG","GunB")
                end
            else
                if gunHighlight then gunHighlight:Destroy(); gunHighlight = nil end
            end
        else
            if gunHighlight then gunHighlight:Destroy(); gunHighlight = nil end
        end
    else
        if gunHighlight then gunHighlight:Destroy(); gunHighlight = nil end
    end
    
    -- Выпавший
    if settings.DroppedGunEnabled then
        local d = getDroppedGun()
        if d then
            if not droppedGunHighlight or not droppedGunHighlight.Parent then
                droppedGunHighlight = createHighlight(d, getColor("DroppedGunR","DroppedGunG","DroppedGunB"), settings.DroppedGunFill)
            else
                droppedGunHighlight.FillColor = getColor("DroppedGunR","DroppedGunG","DroppedGunB")
                droppedGunHighlight.FillTransparency = 1 - settings.DroppedGunFill
                droppedGunHighlight.OutlineColor = getColor("DroppedGunR","DroppedGunG","DroppedGunB")
            end
        else
            if droppedGunHighlight then droppedGunHighlight:Destroy(); droppedGunHighlight = nil end
        end
    else
        if droppedGunHighlight then droppedGunHighlight:Destroy(); droppedGunHighlight = nil end
    end
end

RunService.Heartbeat:Connect(updateAllHighlights)
task.wait(0.5)
updateAllHighlights()

-- === ВЫСТРЕЛ ===
local function shootMurderer()
    local murderer = getMurderer()
    if not murderer then
        displayLabel.Text = "❌"
        task.wait(0.8)
        updateDisplay()
        return
    end
    local character = murderer.Character
    if not character or not character:IsDescendantOf(Workspace) then
        displayLabel.Text = "❌"
        task.wait(0.8)
        updateDisplay()
        return
    end
    local torso = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
    if not torso then
        displayLabel.Text = "❌"
        task.wait(0.8)
        updateDisplay()
        return
    end
    
    local isSheriff = player:FindFirstChild("Role") and (player.Role.Value == "Sheriff" or player.Role.Value == "Hero")
    local hasGun = player:FindFirstChild("Backpack"):FindFirstChildOfClass("Tool") or 
                   (player.Character and player.Character:FindFirstChildOfClass("Tool"))
    if not (isSheriff or hasGun) then
        displayLabel.Text = "⛔"
        task.wait(0.8)
        updateDisplay()
        return
    end
    
    local remote = game:GetService("ReplicatedStorage"):FindFirstChild("ShootEvent")
    if remote then
        remote:FireServer(torso.Position, torso)
        displayLabel.Text = "✅"
        task.wait(0.8)
        updateDisplay()
    else
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid.Health = 0
            displayLabel.Text = "💀"
            if murdererHighlight then murdererHighlight:Destroy(); murdererHighlight = nil end
            task.wait(1)
            updateDisplay()
        end
    end
end

mainButton.MouseButton1Click:Connect(shootMurderer)
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Q then
        shootMurderer()
    end
end)

-- Очистка
player:WaitForChild("PlayerGui").ChildRemoved:Connect(function(child)
    if child.Name == "MurderTargetGUI" then
        screenGui:Destroy()
        for _, h in ipairs({murdererHighlight, sheriffHighlight, gunHighlight, droppedGunHighlight}) do
            if h then h:Destroy() end
        end
    end
end)
