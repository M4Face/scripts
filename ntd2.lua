local qot = (getgenv and getgenv().queue_on_teleport) or queue_on_teleport
if qot and not _G.NTD2_AutoReload then
    _G.NTD2_AutoReload = true
    local base = "https://raw.githubusercontent.com/M4Face/scripts/refs/heads/main/ntd2.lua?t="
    qot([[
        if not game:IsLoaded() then game.Loaded:Wait() end
        task.wait(10)
        pcall(function()
            loadstring(game:HttpGet("]] .. base .. [[" .. tostring(os.time())))()
        end)
    ]])
end

task.spawn(function()

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(0.5)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Бесконечный цикл проверки каждые 2 секунды
task.spawn(function()
    while true do
        local otherPlayersCount = 0
        
        for _, player in ipairs(Players:GetPlayers()) do
            -- Явно пропускаем твой аккаунт
            if player ~= LocalPlayer then
                otherPlayersCount = otherPlayersCount + 1
            end
        end
        
        -- 0 других (только ты) -> не кикает
        -- 1 другой (ты + 1 человек = 2) -> КИКАЕТ
        -- 2 и более других (3+ человек) -> не кикает
        if otherPlayersCount == 1 then
            LocalPlayer:Kick("Обнаружен 1 посторонний игрок (всего на сервере: 2). Выход...")
            break
        end
        
        task.wait(2)
    end
end)

end)

task.wait(1.5)

task.spawn(function()

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(5)

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local TOGGLE_KEY = Enum.KeyCode.RightControl -- Клавиша для переключения
local BLACK_SCREEN_FPS = 40 -- Лимит FPS при черном экране
local NORMAL_FPS = 200 -- Лимит FPS при обычном экране (можно поставить 240 или 999)

local isEnabled = true

-- Удаляем старый GUI, если скрипт запущен повторно
local oldGui = CoreGui:FindFirstChild("BlackScreenOverlay")
if oldGui then
    oldGui:Destroy()
end

-- Создаем интерфейс
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "BlackScreenOverlay"
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999999
screenGui.ResetOnSpawn = false
screenGui.Parent = CoreGui

local background = Instance.new("Frame")
background.Name = "Background"
background.Size = UDim2.new(1, 0, 1, 0)
background.BackgroundColor3 = Color3.new(0, 0, 0)
background.BorderSizePixel = 0
background.Visible = isEnabled
background.Parent = screenGui

local label = Instance.new("TextLabel")
label.Name = "StatusLabel"
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.Text = "Black Screen Enabled."
label.TextColor3 = Color3.new(1, 1, 1)
label.TextSize = 28
label.Font = Enum.Font.SourceSans
label.Parent = background

local toggleBtn = Instance.new("TextButton")
toggleBtn.Name = "ToggleBtn"
toggleBtn.Size = UDim2.new(0, 110, 0, 30)
toggleBtn.Position = UDim2.new(1, -120, 0, 10)
toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
toggleBtn.TextColor3 = Color3.new(1, 1, 1)
toggleBtn.TextSize = 14
toggleBtn.Font = Enum.Font.SourceSans
toggleBtn.Text = "Toggle Black"
toggleBtn.Parent = screenGui

-- Функция переключения черного экрана, 3D-рендера и FPS
local function setBlackScreen(state)
    isEnabled = state
    background.Visible = isEnabled
    
    pcall(function()
        RunService:Set3dRenderingEnabled(not isEnabled)
    end)
    
    if setfpscap then
        pcall(function()
            setfpscap(isEnabled and BLACK_SCREEN_FPS or NORMAL_FPS)
        end)
    end
end

-- Применяем сразу при загрузке
setBlackScreen(true)

-- Защита от сброса лимита FPS самой игрой (на случай телепортов или подгрузок)
task.spawn(function()
    while task.wait(5) do
        if isEnabled and setfpscap then
            pcall(function()
                setfpscap(BLACK_SCREEN_FPS)
            end)
        end
    end
end)

-- Переключение по кнопке
toggleBtn.MouseButton1Click:Connect(function()
    setBlackScreen(not isEnabled)
end)

-- Переключение по клавише (RightCtrl)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == TOGGLE_KEY then
        setBlackScreen(not isEnabled)
    end
end)

end)

task.wait(1)

-- Дальше идёт код твоего основного скрипта s1.lua

if not game:IsLoaded() then game.Loaded:Wait() end
task.wait(1.75)

-- Если мы в лобби (нет папки Game с волнами и башнями) — скрипт не запускается и не крашит игру
if not workspace:FindFirstChild("Game") then
    return
end


local RunId = tostring(os.clock())
_G.NTD2_RunId = RunId

pcall(function()
    if game:GetService("CoreGui"):FindFirstChild("NTD2_ProUI") then
        game:GetService("CoreGui").NTD2_ProUI:Destroy()
    end
end)

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer or Players.PlayerAdded:Wait()
local genv = (getgenv and getgenv()) or getfenv()

local SCRIPT_URL = "https://githubusercontent.com"
local TREE_POS = Vector3.new(251.649, 7.204, -5.193)
local AIR_SAFE_POS = Vector3.new(243.57, 70, -10.94)

local FOLDER = "NTD2_Macros"
local CONFIG_FILE = FOLDER .. "/config.json"
pcall(function()
    if makefolder and not isfolder(FOLDER) then makefolder(FOLDER) end
end)

local Settings = {
    SelectedMacro = "default",
    AutoPlay = false,
    AutoSpeed2x = true,
    AutoAccept3x = true,
    AutoCollect = true,
    AutoGiftAbuse = false,
    EndAction = "PlayAgain"
}

pcall(function()
    if isfile and isfile(CONFIG_FILE) then
        local saved = HttpService:JSONDecode(readfile(CONFIG_FILE))
        for k, v in pairs(saved) do Settings[k] = v end
    end
end)

local function saveSettings()
    pcall(function()
        if makefolder and not isfolder(FOLDER) then makefolder(FOLDER) end
        if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(Settings)) end
    end)
end

genv.NTD2_RecState = {
    IsRecording = false,
    IsPlaying = false,
    StartTime = 0,
    Actions = {}
}

if not genv.NTD2_HookInstalled then
    pcall(function()
        local hf = genv.hookfunction or hookfunction
        if hf then
            local dummyRF = Instance.new("RemoteFunction")
            local oldInvoke
            oldInvoke = hf(dummyRF.InvokeServer, function(self, ...)
                local st = genv.NTD2_RecState
                if st and st.IsRecording and not st.IsPlaying and typeof(self) == "Instance" then
                    local rName = self.Name
                    if rName == "PlaceTower" or rName == "TowerAction" or rName == "ClearObstacle" then
                        local args = {...}
                        local elapsed = os.clock() - st.StartTime
                        
                        if rName == "PlaceTower" and typeof(args[2]) == "Vector3" then
                            table.insert(st.Actions, {
                                t = elapsed,
                                act = "Place",
                                slot = tonumber(args[1]) or args[1],
                                x = args[2].X,
                                y = args[2].Y,
                                z = args[2].Z
                            })
                        elseif rName == "TowerAction" then
                            table.insert(st.Actions, {
                                t = elapsed,
                                act = "TowerAction",
                                mode = tostring(args[1]),
                                id = tonumber(args[2]) or args[2]
                            })
                        elseif rName == "ClearObstacle" then
                            table.insert(st.Actions, {
                                t = elapsed,
                                act = "ClearObstacle",
                                id = tonumber(args[1]) or args[1]
                            })
                        end
                    end
                end
                return oldInvoke(self, ...)
            end)
            dummyRF:Destroy()
            genv.NTD2_HookInstalled = true
        end
    end)
end


local hookReady = true
local updateStatus

local function cleanName(name)
    local c = tostring(name):gsub("[^%w_%-]", "")
    return c ~= "" and c or "default"
end

local function saveMacro(name)
    local cName = cleanName(name)
    local ok = pcall(function()
        if makefolder and not isfolder(FOLDER) then makefolder(FOLDER) end
        if writefile then
            writefile(FOLDER .. "/" .. cName .. ".json", HttpService:JSONEncode(genv.NTD2_RecState.Actions))
        end
    end)
    return ok, cName
end

local function deleteMacro(name)
    local cName = cleanName(name)
    pcall(function()
        if delfile and isfile and isfile(FOLDER .. "/" .. cName .. ".json") then
            delfile(FOLDER .. "/" .. cName .. ".json")
        end
    end)
end

local function loadMacro(name)
    local cName = cleanName(name)
    local path = FOLDER .. "/" .. cName .. ".json"
    if isfile and isfile(path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and type(data) == "table" then return data end
    end
    return nil
end

local function getMacroList()
    local list = {}
    pcall(function()
        if listfiles and isfolder(FOLDER) then
            for _, file in ipairs(listfiles(FOLDER)) do
                local name = file:match("([^/\\]+)%.json$")
                if name and name ~= "config" then
                    table.insert(list, name)
                end
            end
        end
    end)
    return list
end
local C = {
    Bg = Color3.fromRGB(15, 17, 22),
    Surface = Color3.fromRGB(22, 25, 33),
    Card = Color3.fromRGB(28, 32, 42),
    Border = Color3.fromRGB(52, 58, 76),
    Accent = Color3.fromRGB(99, 102, 241),
    Green = Color3.fromRGB(16, 185, 129),
    Red = Color3.fromRGB(239, 68, 68),
    Text = Color3.fromRGB(244, 246, 250),
    SubText = Color3.fromRGB(148, 157, 178)
}

local gui = Instance.new("ScreenGui")
gui.Name = "NTD2_ProUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

-- Компактная плавающая кнопка при сворачивании
local miniPill = Instance.new("TextButton")
miniPill.Size = UDim2.new(0, 95, 0, 34)
miniPill.Position = UDim2.new(0.03, 0, 0.15, 0)
miniPill.BackgroundColor3 = C.Surface
miniPill.Text = "⚡ NTD2"
miniPill.TextColor3 = C.Text
miniPill.Font = Enum.Font.GothamBold
miniPill.TextSize = 13
miniPill.Visible = false
miniPill.Active = true
miniPill.Draggable = true
miniPill.Parent = gui
Instance.new("UICorner", miniPill).CornerRadius = UDim.new(1, 0)
local miniStroke = Instance.new("UIStroke", miniPill)
miniStroke.Color = C.Accent
miniStroke.Thickness = 1.5

-- Главное окно
local main = Instance.new("Frame")
main.Size = UDim2.new(0, 360, 0, 385)
main.Position = UDim2.new(0.04, 0, 0.20, 0)
main.BackgroundColor3 = C.Bg
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = C.Border
mainStroke.Thickness = 1.2

-- Шапка окна
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = C.Surface
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.65, 0, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ NTD2 Hub  •  v2.0"
title.TextColor3 = C.Text
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local waveBadge = Instance.new("TextLabel")
waveBadge.Size = UDim2.new(0, 72, 0, 22)
waveBadge.Position = UDim2.new(1, -112, 0.5, -11)
waveBadge.BackgroundColor3 = C.Card
waveBadge.Text = "Волна: 0"
waveBadge.TextColor3 = C.Accent
waveBadge.Font = Enum.Font.GothamBold
waveBadge.TextSize = 11
waveBadge.Parent = header
Instance.new("UICorner", waveBadge).CornerRadius = UDim.new(0, 6)

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 26, 0, 26)
hideBtn.Position = UDim2.new(1, -34, 0.5, -13)
hideBtn.BackgroundColor3 = C.Card
hideBtn.Text = "–"
hideBtn.TextColor3 = C.Text
hideBtn.Font = Enum.Font.GothamBold
hideBtn.TextSize = 16
hideBtn.Parent = header
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

hideBtn.MouseButton1Click:Connect(function()
    main.Visible = false
    miniPill.Visible = true
end)

miniPill.MouseButton1Click:Connect(function()
    miniPill.Visible = false
    main.Visible = true
end)

-- Панель статуса
local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1, -24, 0, 28)
statusBar.Position = UDim2.new(0, 12, 0, 50)
statusBar.BackgroundColor3 = C.Surface
statusBar.Parent = main
Instance.new("UICorner", statusBar).CornerRadius = UDim.new(0, 8)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 10, 0.5, -4)
statusDot.BackgroundColor3 = hookReady and C.Green or C.Red
statusDot.Parent = statusBar
Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -26, 1, 0)
statusLbl.Position = UDim2.new(0, 24, 0, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = hookReady and ("Готов • Макрос: " .. Settings.SelectedMacro) or "Ошибка хука!"
statusLbl.TextColor3 = C.Text
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 11
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = statusBar

updateStatus = function(txt, col)
    statusLbl.Text = txt
    if col then statusDot.BackgroundColor3 = col end
end

-- Переключатель вкладок
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -24, 0, 32)
tabBar.Position = UDim2.new(0, 12, 0, 84)
tabBar.BackgroundColor3 = C.Surface
tabBar.Parent = main
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)

local tab1Btn = Instance.new("TextButton")
tab1Btn.Size = UDim2.new(0.5, -4, 1, -6)
tab1Btn.Position = UDim2.new(0, 3, 0, 3)
tab1Btn.BackgroundColor3 = C.Accent
tab1Btn.Text = "🎬 Макросы"
tab1Btn.TextColor3 = C.Text
tab1Btn.Font = Enum.Font.GothamBold
tab1Btn.TextSize = 12
tab1Btn.Parent = tabBar
Instance.new("UICorner", tab1Btn).CornerRadius = UDim.new(0, 6)

local tab2Btn = Instance.new("TextButton")
tab2Btn.Size = UDim2.new(0.5, -4, 1, -6)
tab2Btn.Position = UDim2.new(0.5, 1, 0, 3)
tab2Btn.BackgroundTransparency = 1
tab2Btn.Text = "💎 Фарм и Ивент"
tab2Btn.TextColor3 = C.SubText
tab2Btn.Font = Enum.Font.GothamBold
tab2Btn.TextSize = 12
tab2Btn.Parent = tabBar
Instance.new("UICorner", tab2Btn).CornerRadius = UDim.new(0, 6)

local page1 = Instance.new("Frame")
page1.Size = UDim2.new(1, -24, 1, -126)
page1.Position = UDim2.new(0, 12, 0, 122)
page1.BackgroundTransparency = 1
page1.Parent = main

local page2 = Instance.new("Frame")
page2.Size = UDim2.new(1, -24, 1, -126)
page2.Position = UDim2.new(0, 12, 0, 122)
page2.BackgroundTransparency = 1
page2.Visible = false
page2.Parent = main

tab1Btn.MouseButton1Click:Connect(function()
    page1.Visible = true
    page2.Visible = false
    tab1Btn.BackgroundTransparency = 0
    tab1Btn.BackgroundColor3 = C.Accent
    tab1Btn.TextColor3 = C.Text
    tab2Btn.BackgroundTransparency = 1
    tab2Btn.TextColor3 = C.SubText
end)

tab2Btn.MouseButton1Click:Connect(function()
    page1.Visible = false
    page2.Visible = true
    tab2Btn.BackgroundTransparency = 0
    tab2Btn.BackgroundColor3 = C.Accent
    tab2Btn.TextColor3 = C.Text
    tab1Btn.BackgroundTransparency = 1
    tab1Btn.TextColor3 = C.SubText
end)

-- Функция красивого тумблера
local function createSwitch(parent, labelText, yPos, settingKey)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 36)
    row.Position = UDim2.new(0, 0, 0, yPos)
    row.BackgroundColor3 = C.Surface
    row.Parent = parent
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = C.Text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 42, 0, 22)
    pill.Position = UDim2.new(1, -52, 0.5, -11)
    pill.BackgroundColor3 = Settings[settingKey] and C.Green or C.Card
    pill.Text = ""
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = Settings[settingKey] and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = pill
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    pill.MouseButton1Click:Connect(function()
        Settings[settingKey] = not Settings[settingKey]
        saveSettings()
        local state = Settings[settingKey]
        if settingKey == "AutoPlay" and not state then
            genv.NTD2_RecState.IsPlaying = false
        end
        TweenService:Create(pill, TweenInfo.new(0.16), {
            BackgroundColor3 = state and C.Green or C.Card
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {
            Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
        }):Play()
    end)
end

-- === ВКЛАДКА 1: МАКРОСЫ ===
local newBox = Instance.new("TextBox")
newBox.Size = UDim2.new(1, -86, 0, 32)
newBox.Position = UDim2.new(0, 0, 0, 0)
newBox.BackgroundColor3 = C.Surface
newBox.PlaceholderText = "Новый макрос..."
newBox.Text = ""
newBox.TextColor3 = C.Text
newBox.PlaceholderColor3 = C.SubText
newBox.Font = Enum.Font.Gotham
newBox.TextSize = 12
newBox.Parent = page1
Instance.new("UICorner", newBox).CornerRadius = UDim.new(0, 8)

local createBtn = Instance.new("TextButton")
createBtn.Size = UDim2.new(0, 80, 0, 32)
createBtn.Position = UDim2.new(1, -80, 0, 0)
createBtn.BackgroundColor3 = C.Accent
createBtn.Text = "+ Создать"
createBtn.TextColor3 = C.Text
createBtn.Font = Enum.Font.GothamBold
createBtn.TextSize = 12
createBtn.Parent = page1
Instance.new("UICorner", createBtn).CornerRadius = UDim.new(0, 8)

local dropBtn = Instance.new("TextButton")
dropBtn.Size = UDim2.new(1, -40, 0, 32)
dropBtn.Position = UDim2.new(0, 0, 0, 38)
dropBtn.BackgroundColor3 = C.Surface
dropBtn.Text = "  📂 " .. Settings.SelectedMacro .. "  ▼"
dropBtn.TextColor3 = C.Text
dropBtn.Font = Enum.Font.GothamBold
dropBtn.TextSize = 12
dropBtn.TextXAlignment = Enum.TextXAlignment.Left
dropBtn.Parent = page1
Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 8)

local delBtn = Instance.new("TextButton")
delBtn.Size = UDim2.new(0, 34, 0, 32)
delBtn.Position = UDim2.new(1, -34, 0, 38)
delBtn.BackgroundColor3 = Color3.fromRGB(65, 30, 35)
delBtn.Text = "🗑"
delBtn.TextColor3 = C.Red
delBtn.Font = Enum.Font.GothamBold
delBtn.TextSize = 14
delBtn.Parent = page1
Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 8)

local recBtn = Instance.new("TextButton")
recBtn.Size = UDim2.new(1, 0, 0, 34)
recBtn.Position = UDim2.new(0, 0, 0, 76)
recBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 55)
recBtn.Text = "● Записать на [" .. Settings.SelectedMacro .. "]"
recBtn.TextColor3 = C.Text
recBtn.Font = Enum.Font.GothamBold
recBtn.TextSize = 12
recBtn.Parent = page1
Instance.new("UICorner", recBtn).CornerRadius = UDim.new(0, 8)

createSwitch(page1, "▶ Воспроизводить макрос", 118, "AutoPlay")

local endRow = Instance.new("Frame")
endRow.Size = UDim2.new(1, 0, 0, 36)
endRow.Position = UDim2.new(0, 0, 0, 160)
endRow.BackgroundColor3 = C.Surface
endRow.Parent = page1
Instance.new("UICorner", endRow).CornerRadius = UDim.new(0, 8)

local endLbl = Instance.new("TextLabel")
endLbl.Size = UDim2.new(0.5, 0, 1, 0)
endLbl.Position = UDim2.new(0, 12, 0, 0)
endLbl.BackgroundTransparency = 1
endLbl.Text = "После матча:"
endLbl.TextColor3 = C.Text
endLbl.Font = Enum.Font.GothamBold
endLbl.TextSize = 12
endLbl.TextXAlignment = Enum.TextXAlignment.Left
endLbl.Parent = endRow

local endCycleBtn = Instance.new("TextButton")
endCycleBtn.Size = UDim2.new(0.42, 0, 0, 26)
endCycleBtn.Position = UDim2.new(0.55, 0, 0.5, -13)
endCycleBtn.BackgroundColor3 = C.Accent
endCycleBtn.Text = Settings.EndAction
endCycleBtn.TextColor3 = C.Text
endCycleBtn.Font = Enum.Font.GothamBold
endCycleBtn.TextSize = 12
endCycleBtn.Parent = endRow
Instance.new("UICorner", endCycleBtn).CornerRadius = UDim.new(0, 6)

local endModes = {"PlayAgain", "Lobby", "None"}
endCycleBtn.MouseButton1Click:Connect(function()
    local idx = table.find(endModes, Settings.EndAction) or 1
    Settings.EndAction = endModes[(idx % #endModes) + 1]
    saveSettings()
    endCycleBtn.Text = Settings.EndAction
end)

local dropList = Instance.new("ScrollingFrame")
dropList.Size = UDim2.new(1, -40, 0, 115)
dropList.Position = UDim2.new(0, 0, 0, 72)
dropList.BackgroundColor3 = C.Bg
dropList.BorderSizePixel = 0
dropList.Visible = false
dropList.ZIndex = 10
dropList.ScrollBarThickness = 3
dropList.Parent = page1
Instance.new("UICorner", dropList).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", dropList).Color = C.Accent

local listLayout = Instance.new("UIListLayout", dropList)
listLayout.Padding = UDim.new(0, 2)

local function syncMacroUI(mName)
    local acts = loadMacro(mName)
    local count = acts and #acts or 0
    dropBtn.Text = string.format("  📂 %s (%d шагов)  ▼", mName, count)
    if not genv.NTD2_RecState.IsRecording then
        recBtn.Text = "● Записать на [" .. mName .. "]"
    end
end
syncMacroUI(Settings.SelectedMacro)

local function refreshDropdown()
    for _, ch in ipairs(dropList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local macros = getMacroList()
    if #macros == 0 then macros = {"default"} end
    dropList.CanvasSize = UDim2.new(0, 0, 0, #macros * 28)
    
    for _, mName in ipairs(macros) do
        local acts = loadMacro(mName)
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 26)
        item.BackgroundColor3 = (mName == Settings.SelectedMacro) and C.Accent or C.Surface
        item.Text = string.format("  %s  (%d шагов)", mName, acts and #acts or 0)
        item.TextColor3 = C.Text
        item.Font = Enum.Font.Gotham
        item.TextSize = 12
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.ZIndex = 11
        item.Parent = dropList
        
        item.MouseButton1Click:Connect(function()
            Settings.SelectedMacro = mName
            saveSettings()
            syncMacroUI(mName)
            dropList.Visible = false
            genv.NTD2_RecState.IsPlaying = false
            updateStatus("Выбран: " .. mName, C.Green)
        end)
    end
end

dropBtn.MouseButton1Click:Connect(function()
    dropList.Visible = not dropList.Visible
    if dropList.Visible then refreshDropdown() end
end)

createBtn.MouseButton1Click:Connect(function()
    if newBox.Text == "" then return end
    genv.NTD2_RecState.Actions = {}
    local ok, cName = saveMacro(newBox.Text)
    if ok then
        Settings.SelectedMacro = cName
        saveSettings()
        syncMacroUI(cName)
        newBox.Text = ""
        dropList.Visible = false
        updateStatus("Создан: " .. cName, C.Accent)
    end
end)

delBtn.MouseButton1Click:Connect(function()
    deleteMacro(Settings.SelectedMacro)
    local macros = getMacroList()
    Settings.SelectedMacro = macros[1] or "default"
    saveSettings()
    syncMacroUI(Settings.SelectedMacro)
    dropList.Visible = false
    updateStatus("Удалён • Выбран: " .. Settings.SelectedMacro, C.Red)
end)

recBtn.MouseButton1Click:Connect(function()
    local st = genv.NTD2_RecState
    st.IsRecording = not st.IsRecording
    if st.IsRecording then
        st.IsPlaying = false
        st.Actions = {}
        st.StartTime = os.clock()
        recBtn.BackgroundColor3 = C.Red
        recBtn.Text = "■ Остановить и сохранить"
        updateStatus("Запись в " .. Settings.SelectedMacro .. "...", C.Red)
    else
        recBtn.BackgroundColor3 = Color3.fromRGB(190, 50, 55)
        local ok, cName = saveMacro(Settings.SelectedMacro)
        syncMacroUI(cName)
        if ok then
            updateStatus("Сохранено (" .. #st.Actions .. " шагов) в " .. cName, C.Green)
        else
            updateStatus("Ошибка сохранения!", C.Red)
        end
    end
end)

-- === ВКЛАДКА 2: ФАРМ И ИВЕНТ ===
createSwitch(page2, "⚡ Авто-скорость x3 (Предлагать)", 0, "AutoSpeed2x")
createSwitch(page2, "🚀 Авто-принятие x3 (Соглашаться)", 42, "AutoAccept3x")
createSwitch(page2, "💰 Авто-сбор монет и пряников", 84, "AutoCollect")
createSwitch(page2, "🎄 Абуз подарка на 15 волне (26с)", 126, "AutoGiftAbuse")

local resetPosBtn = Instance.new("TextButton")
resetPosBtn.Size = UDim2.new(1, 0, 0, 34)
resetPosBtn.Position = UDim2.new(0, 0, 0, 172)

resetPosBtn.BackgroundColor3 = C.Card
resetPosBtn.Text = "⬇ Вернуть персонажа на землю"
resetPosBtn.TextColor3 = C.Text
resetPosBtn.Font = Enum.Font.GothamBold
resetPosBtn.TextSize = 12
resetPosBtn.Parent = page2
Instance.new("UICorner", resetPosBtn).CornerRadius = UDim.new(0, 8)

resetPosBtn.MouseButton1Click:Connect(function()
    pcall(function()
        local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if r then
            r.Anchored = false
            r.CFrame = CFrame.new(TREE_POS + Vector3.new(5, 2, 5))
        end
    end)
    updateStatus("Персонаж возвращён на землю", C.Accent)
end)
local Remotes = ReplicatedStorage:WaitForChild("Remotes", 30)

local currentWave = 0
if Remotes and Remotes:FindFirstChild("WaveThreats") then
    Remotes.WaveThreats.OnClientEvent:Connect(function(waveNum)
        if _G.NTD2_RunId == RunId then
            local num = tonumber(waveNum)
            if num then
                currentWave = num
                waveBadge.Text = "Волна: " .. num
            end
        end
    end)
end

local function getWaveSafe()
    local w = tonumber(currentWave) or 0
    if w > 0 then return w end
    local pGui = LP:FindFirstChild("PlayerGui")
    if pGui then
        for _, lbl in ipairs(pGui:GetDescendants()) do
            if lbl:IsA("TextLabel") and lbl.Visible then
                local num = lbl.Text:match("(%d+)%s*/%s*15") or lbl.Text:lower():match("wave%s*:?%s*(%d+)")
                if num then
                    local n = tonumber(num) or 0
                    if n > 0 then waveBadge.Text = "Волна: " .. n end
                    return n
                end
            end
        end
    end
    return 0
end

local handlingGift = false
local isCollectingCoins = false
local isPlacingStep = false
local battleStartedAt = nil

local function isGameLoaded()
    return getWaveSafe() >= 1
end


local function isNearAnyPresent(pos, presentsFolder)
    if not presentsFolder then return false end
    for _, item in ipairs(presentsFolder:GetChildren()) do
        if item.Name == "Present" then
            local part = item:IsA("BasePart") and item or item:FindFirstChildWhichIsA("BasePart", true)
            if part and (part.Position - pos).Magnitude < 14 then
                return true
            end
        end
    end
    return false
end

local activeCoins = {}
if Remotes and Remotes:FindFirstChild("CoinDrop") then
    Remotes.CoinDrop.OnClientEvent:Connect(function(dropId, amount, dropPos)
        if _G.NTD2_RunId == RunId and dropId and typeof(dropPos) == "Vector3" then
            activeCoins[dropId] = { pos = dropPos, time = os.clock() }
        end
    end)
end

-- Удержание в воздухе (работает только когда персонаж НЕ собирает монеты и НЕ несёт подарок)
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(0.35) do
        if not isGameLoaded() then continue end
        if Settings.AutoGiftAbuse and not handlingGift and not isCollectingCoins then
            pcall(function()
                local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if root then
                    root.Anchored = true
                    if (root.Position - AIR_SAFE_POS).Magnitude > 5 then
                        root.CFrame = CFrame.new(AIR_SAFE_POS)
                    end
                end
            end)
        end
    end
end)

-- Сбор монет и пряников (работает на всех волнах, пока не заняты руки подарком)
task.spawn(function()
    local coinCollect = Remotes and Remotes:FindFirstChild("CoinCollect")
    local gbCollect = Remotes and Remotes:FindFirstChild("GingerbreadCollect")
    
    while _G.NTD2_RunId == RunId and task.wait(1.2) do
        if Settings.AutoCollect and not handlingGift and not isPlacingStep then
            if not isGameLoaded() then continue end

            pcall(function()
                local cam = Workspace.CurrentCamera
                local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if not cam or not root then return end

                local gameFolder = Workspace:FindFirstChild("Game")
                local actorsFolder = gameFolder and gameFolder:FindFirstChild("Actors")
                local presentsFolder = actorsFolder and actorsFolder:FindFirstChild("Presents")
                local avoidPresents = Settings.AutoGiftAbuse

                local gbFolder = cam:FindFirstChild("GingerbreadDrops")
                local hasCoins = next(activeCoins) ~= nil
                local hasGb = gbFolder and #gbFolder:GetChildren() > 0

                if not hasCoins and not hasGb then return end

                isCollectingCoins = true
                root.Anchored = false
                local moved = false

                -- 1. Сбор обычных монет
                local coinIds = {}
                for id, info in pairs(activeCoins) do
                    if os.clock() - info.time > 20 then
                        activeCoins[id] = nil
                    elseif not (avoidPresents and isNearAnyPresent(info.pos, presentsFolder)) then
                        root.CFrame = CFrame.new(info.pos)
                        moved = true
                        task.wait(0.08)
                        table.insert(coinIds, id)
                        activeCoins[id] = nil
                    end
                end
                if #coinIds > 0 and coinCollect then
                    coinCollect:FireServer(coinIds)
                end

                -- 2. Сбор пряников
                if gbFolder then
                    local gbIds = {}
                    for _, drop in ipairs(gbFolder:GetChildren()) do
                        local part = drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true)
                        if part and not (avoidPresents and isNearAnyPresent(part.Position, presentsFolder)) then
                            root.CFrame = part.CFrame
                            moved = true
                            task.wait(0.07)
                            local id = tonumber(drop.Name) or drop:GetAttribute("Id") or drop:GetAttribute("ID")
                            if id then table.insert(gbIds, id) end
                        end
                    end
                    if #gbIds > 0 and gbCollect then
                        gbCollect:FireServer(gbIds)
                    end
                end

                -- Возврат в воздух при активном абузе подарков
                if moved and Settings.AutoGiftAbuse then
                    root.CFrame = CFrame.new(AIR_SAFE_POS)
                    root.Anchored = true
                end
                isCollectingCoins = false
            end)
            isCollectingCoins = false
        end
    end
end)

local trackedPresents = {}
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(0.4) do
        if not isGameLoaded() then continue end
        pcall(function()
            if not Settings.AutoGiftAbuse then
                table.clear(trackedPresents)
                return
            end

            local gameFolder = Workspace:FindFirstChild("Game")
            local actorsFolder = gameFolder and gameFolder:FindFirstChild("Actors")
            local presentsFolder = actorsFolder and actorsFolder:FindFirstChild("Presents")
            if not presentsFolder then return end

            for _, item in ipairs(presentsFolder:GetChildren()) do
                if item.Name == "Present" and not trackedPresents[item] then
                    trackedPresents[item] = os.clock()
                end
            end

            for item, _ in pairs(trackedPresents) do
                if not item or not item.Parent then
                    trackedPresents[item] = nil
                end
            end

            local w = getWaveSafe()
            if w >= 15 and not handlingGift then
                local bestItem, newestTime = nil, 0
                for item, spawnTime in pairs(trackedPresents) do
                    if item and item.Parent and spawnTime > newestTime then
                        bestItem = item
                        newestTime = spawnTime
                    end
                end

                if bestItem then
                    local targetPart = bestItem:IsA("BasePart") and bestItem or bestItem:FindFirstChildWhichIsA("BasePart", true)
                    local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")

                    if targetPart and root then
                        handlingGift = true
                        while _G.NTD2_RunId == RunId and Settings.AutoGiftAbuse and bestItem and bestItem.Parent do
                            local age = os.clock() - newestTime
                            if age >= 24 then break end
                            updateStatus(string.format("15 волна: жду на земле (%.1f/24с)", age), C.Accent)
                            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                                LP.Character.HumanoidRootPart.Anchored = true
                                LP.Character.HumanoidRootPart.CFrame = CFrame.new(AIR_SAFE_POS)
                            end
                            task.wait(0.5)
                        end

                        if bestItem and bestItem.Parent and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                            updateStatus("Забираю подарок в руки!", C.Accent)
                            local r = LP.Character.HumanoidRootPart
                            r.Anchored = false
                            r.CFrame = targetPart.CFrame + Vector3.new(0, 1.5, 0)
                            task.wait(0.25)
                            r.CFrame = targetPart.CFrame
                            task.wait(0.5)
                        end

                        for sec = 40, 1, -1 do
                            if _G.NTD2_RunId ~= RunId or not Settings.AutoGiftAbuse then break end
                            updateStatus("Держу подарок: сдача через " .. sec .. "с...", C.Green)
                            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                                local r = LP.Character.HumanoidRootPart
                                r.Anchored = true
                                r.CFrame = CFrame.new(AIR_SAFE_POS)
                            end
                            task.wait(1)
                        end

                        if _G.NTD2_RunId == RunId and Settings.AutoGiftAbuse and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                            updateStatus("Сдаю подарок на ёлку!", C.Green)
                            local r = LP.Character.HumanoidRootPart
                            r.Anchored = false
                            r.CFrame = CFrame.new(TREE_POS)
                            task.wait(0.4)
                            r.CFrame = CFrame.new(TREE_POS + Vector3.new(0, 2, 0))
                            task.wait(1.5)
                        end

                        trackedPresents[bestItem] = nil
                        handlingGift = false
                    end
                end
            end
        end)
    end
end)

-- Раздельная логика скорости (раз в 4 сек, чтобы не забивать канал)
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(4) do
        if Remotes and (Settings.AutoSpeed2x or Settings.AutoAccept3x) then
            local sv = Remotes:FindFirstChild("SpeedVote")
            local pGui = LP:FindFirstChild("PlayerGui")
            local votePopupVisible = false

            if pGui then
                for _, btn in ipairs(pGui:GetDescendants()) do
                    if (btn:IsA("TextButton") or btn:IsA("ImageButton")) and btn.Visible then
                        local n = btn.Name:upper()
                        local pName = btn.Parent and btn.Parent.Name:upper() or ""
                        local lbl = btn:FindFirstChildWhichIsA("TextLabel")
                        local txt = (btn:IsA("TextButton") and btn.Text or (lbl and lbl.Text or "")):upper()

                        if n:find("SPEED") or n:find("VOTE") or pName:find("SPEED") or pName:find("VOTE") then
                            if txt == "YES" or txt == "ACCEPT" or txt == "3X" or txt == "X3" or txt == "✓" or n:find("ACCEPT") or n:find("YES") then
                                votePopupVisible = true
                                if Settings.AutoAccept3x then
                                    local getconns = genv.getconnections or getconnections
                                    if getconns then
                                        for _, c in ipairs(getconns(btn.MouseButton1Click)) do pcall(function() c:Fire() end) end
                                        for _, c in ipairs(getconns(btn.Activated)) do pcall(function() c:Fire() end) end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            if sv then
                pcall(function()
                    if Settings.AutoAccept3x then
                        sv:InvokeServer("Vote", true)
                        sv:InvokeServer("Vote", 3)
                    end
                    if Settings.AutoSpeed2x and not (Settings.AutoAccept3x and votePopupVisible) then
                        sv:InvokeServer("Propose", 3)
                        if not Settings.AutoAccept3x then
                            sv:InvokeServer("Vote", true)
                        end
                    end
                end)
            end
        end
    end
end)

-- Воспроизведение макроса: строго последовательное ожидание выполнения каждого шага
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(1) do
        local st = genv.NTD2_RecState
        if Settings.AutoPlay and not st.IsRecording and not st.IsPlaying and Remotes then
            if not isGameLoaded() then
                updateStatus("Жду загрузку карты и старт волны...", C.SubText)
                continue
            end

            local actions = loadMacro(Settings.SelectedMacro)
            if actions and #actions > 0 then
                st.IsPlaying = true
                updateStatus("Запуск: " .. Settings.SelectedMacro, C.Green)
                local startTime = os.clock()

                local function tryExecuteStep(step)
                    isPlacingStep = true
                    local ok, res = pcall(function()
                        if step.act == "Place" and Remotes:FindFirstChild("PlaceTower") then
                            return Remotes.PlaceTower:InvokeServer(step.slot, Vector3.new(step.x, step.y, step.z))
                        elseif step.act == "TowerAction" and Remotes:FindFirstChild("TowerAction") then
                            return Remotes.TowerAction:InvokeServer(step.mode, step.id)
                        elseif step.act == "ClearObstacle" and Remotes:FindFirstChild("ClearObstacle") then
                            return Remotes.ClearObstacle:InvokeServer(step.id)
                        end
                        return nil
                    end)
                    isPlacingStep = false

                    local resStr = type(res) == "table" and HttpService:JSONEncode(res) or tostring(res)
                    local low = resStr:lower()
                    local noCash = (res == false)
                        or low:find("cash")
                        or low:find("money")
                        or low:find("afford")
                        or low:find("enough")
                        or (type(res) == "table" and (res.Success == false or res.Placed == false or res.Upgraded == false))

                    return (ok and not noCash), resStr
                end

                for i, step in ipairs(actions) do
                    if _G.NTD2_RunId ~= RunId or not Settings.AutoPlay or st.IsRecording then break end

                    -- Ждём базовый тайминг шага
                    local waitTime = (step.t + 0.3) - (os.clock() - startTime)
                    if waitTime > 0 then
                        updateStatus(string.format("Тайминг %d/%d (%.1fс)...", i, #actions, waitTime), C.SubText)
                        task.wait(waitTime)
                    end

                    -- Бесконечное ожидание выполнения текущего шага без спама попытками в UI
                    local done = false
                    local statusShown = false
                    while not done and _G.NTD2_RunId == RunId and Settings.AutoPlay and not st.IsRecording do
                        local sOk = tryExecuteStep(step)
                        if sOk then
                            done = true
                        else
                            if not statusShown then
                                updateStatus(string.format("Выполняю шаг %d/%d...", i, #actions), C.Accent)
                                statusShown = true
                            end
                            task.wait(0.8)
                        end
                    end

                    if done then
                        updateStatus(string.format("Шаг %d/%d выполнен", i, #actions), C.Green)
                    end


                    if done then
                        updateStatus(string.format("Шаг %d/%d выполнен", i, #actions), C.Green)
                    end
                end
                
                st.IsPlaying = false
                if _G.NTD2_RunId == RunId and Settings.AutoPlay then
                    updateStatus("Макрос завершён • Жду финал", C.Green)
                    while _G.NTD2_RunId == RunId and Settings.AutoPlay and not st.IsRecording do
                        task.wait(2)
                    end
                end
            end
        end
    end
end)

-- Безопасный авто-финал матча (не убивает макрос во время боя)
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(2.5) do
        if Settings.EndAction ~= "None" and Remotes then
            local pGui = LP:FindFirstChild("PlayerGui")
            local targetBtn = nil
            local foundEndScreen = false

            if pGui then
                for _, obj in ipairs(pGui:GetDescendants()) do
                    if obj:IsA("GuiObject") and obj.Visible then
                        local n = obj.Name:lower()
                        -- Ищем только явные экраны победы или поражения
                        if n == "defeat" or n == "victory" or n == "defeatscreen" or n == "victoryscreen" or n == "endscreen" or n == "gameresults" then
                            foundEndScreen = true
                        end

                        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
                            local lbl = obj:FindFirstChildWhichIsA("TextLabel")
                            local txt = (obj:IsA("TextButton") and obj.Text or (lbl and lbl.Text or "")):upper()
                            local btnName = obj.Name:upper()

                            if Settings.EndAction == "PlayAgain" and (txt:find("PLAY AGAIN") or txt:find("REPLAY") or btnName:find("PLAYAGAIN") or btnName:find("REPLAY")) then
                                foundEndScreen = true
                                targetBtn = obj
                            elseif Settings.EndAction == "Lobby" and (txt == "LOBBY" or txt:find("RETURN TO LOBBY") or btnName == "LOBBY") then
                                foundEndScreen = true
                                targetBtn = obj
                            end
                        end
                    end
                end
            end

            if foundEndScreen then
                updateStatus("Конец матча -> " .. Settings.EndAction, C.Accent)
                pcall(function()
                    if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                        LP.Character.HumanoidRootPart.Anchored = false
                    end
                end)

                local rem = Remotes:FindFirstChild("DefeatAction") or Remotes:FindFirstChild("VictoryAction")
                if rem then
                    pcall(function() rem:InvokeServer(Settings.EndAction) end)
                    if Settings.EndAction == "PlayAgain" then
                        pcall(function() rem:InvokeServer("Replay") end)
                    end
                end

                -- Если кнопка на экране — пробуем активировать её стандартным способом
                if targetBtn then
                    pcall(function()
                        local vim = game:GetService("VirtualInputManager")
                        local pos = targetBtn.AbsolutePosition + (targetBtn.AbsoluteSize / 2)
                        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 1)
                        task.wait(0.05)
                        vim:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 1)
                    end)
                end

                genv.NTD2_RecState.IsPlaying = false
                currentWave = 0
                waveBadge.Text = "Волна: 0"
                table.clear(activeCoins)
                table.clear(trackedPresents)
                task.wait(6)
            end
        end
    end
end)
