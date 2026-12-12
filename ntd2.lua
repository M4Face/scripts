--!nocheck
local RunId = tostring(os.clock())
_G.NTD2_RunId = RunId

pcall(function()
    if game:GetService("CoreGui"):FindFirstChild("NTD2_ModernUI") then
        game:GetService("CoreGui").NTD2_ModernUI:Destroy()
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

if not _G.NTD2_TeleportHooked then
    _G.NTD2_TeleportHooked = true
    local qot = genv.queue_on_teleport or queue_on_teleport
    if qot then
        LP.OnTeleport:Connect(function(state)
            if state == Enum.TeleportState.Started then
                qot('loadstring(game:HttpGet("' .. SCRIPT_URL .. '"))()')
            end
        end)
    end
    LP.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(300, 300))
    end)
end

local FOLDER = "NTD2_Macros"
local CONFIG_FILE = FOLDER .. "/config.json"
pcall(function()
    if makefolder and not isfolder(FOLDER) then makefolder(FOLDER) end
end)

local Settings = {
    SelectedMacro = "default",
    AutoPlay = false,
    AutoSpeed2x = true,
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

local hookReady = genv.NTD2_HookInstalled == true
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
    Bg = Color3.fromRGB(18, 20, 26),
    Header = Color3.fromRGB(24, 27, 35),
    Card = Color3.fromRGB(26, 29, 38),
    Border = Color3.fromRGB(45, 50, 65),
    Accent = Color3.fromRGB(88, 101, 242),
    Green = Color3.fromRGB(46, 204, 113),
    Red = Color3.fromRGB(231, 76, 60),
    Text = Color3.fromRGB(240, 242, 245),
    SubText = Color3.fromRGB(150, 158, 175)
}

local gui = Instance.new("ScreenGui")
gui.Name = "NTD2_ModernUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 340, 0, 475)
main.Position = UDim2.new(0.04, 0, 0.18, 0)
main.BackgroundColor3 = C.Bg
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", main)
stroke.Color = C.Border
stroke.Thickness = 1.2

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 42)
header.BackgroundColor3 = C.Header
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 14, 0, 0)
title.BackgroundTransparency = 1
title.Text = "⚡ NTD2 AutoFarm & Event"
title.TextColor3 = C.Text
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 26)
minBtn.Position = UDim2.new(1, -34, 0.5, -13)
minBtn.BackgroundColor3 = C.Card
minBtn.Text = "–"
minBtn.TextColor3 = C.Text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -24, 1, -52)
body.Position = UDim2.new(0, 12, 0, 46)
body.BackgroundTransparency = 1
body.Parent = main

minBtn.MouseButton1Click:Connect(function()
    body.Visible = not body.Visible
    main.Size = body.Visible and UDim2.new(0, 340, 0, 475) or UDim2.new(0, 340, 0, 42)
    minBtn.Text = body.Visible and "–" or "+"
end)

local statusCard = Instance.new("Frame")
statusCard.Size = UDim2.new(1, 0, 0, 30)
statusCard.BackgroundColor3 = C.Card
statusCard.Parent = body
Instance.new("UICorner", statusCard).CornerRadius = UDim.new(0, 8)

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 10, 0.5, -4)
statusDot.BackgroundColor3 = hookReady and C.Green or C.Red
statusDot.Parent = statusCard
Instance.new("UICorner", statusDot).CornerRadius = UDim.new(1, 0)

local statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -28, 1, 0)
statusLbl.Position = UDim2.new(0, 24, 0, 0)
statusLbl.BackgroundTransparency = 1
statusLbl.Text = hookReady and ("Активен: " .. Settings.SelectedMacro) or "Ошибка хука инжектора"
statusLbl.TextColor3 = C.Text
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 12
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Parent = statusCard

updateStatus = function(txt, col)
    statusLbl.Text = txt
    if col then statusDot.BackgroundColor3 = col end
end

local macroCard = Instance.new("Frame")
macroCard.Size = UDim2.new(1, 0, 0, 136)
macroCard.Position = UDim2.new(0, 0, 0, 38)
macroCard.BackgroundColor3 = C.Card
macroCard.Parent = body
Instance.new("UICorner", macroCard).CornerRadius = UDim.new(0, 8)

local mTitle = Instance.new("TextLabel")
mTitle.Size = UDim2.new(1, -20, 0, 24)
mTitle.Position = UDim2.new(0, 10, 0, 4)
mTitle.BackgroundTransparency = 1
mTitle.Text = "УПРАВЛЕНИЕ МАКРОСОМ"
mTitle.TextColor3 = C.SubText
mTitle.Font = Enum.Font.GothamBold
mTitle.TextSize = 10
mTitle.TextXAlignment = Enum.TextXAlignment.Left
mTitle.Parent = macroCard

local newBox = Instance.new("TextBox")
newBox.Size = UDim2.new(1, -86, 0, 28)
newBox.Position = UDim2.new(0, 10, 0, 28)
newBox.BackgroundColor3 = C.Bg
newBox.PlaceholderText = "Имя нового макроса..."
newBox.Text = ""
newBox.TextColor3 = C.Text
newBox.PlaceholderColor3 = C.SubText
newBox.Font = Enum.Font.Gotham
newBox.TextSize = 12
newBox.Parent = macroCard
Instance.new("UICorner", newBox).CornerRadius = UDim.new(0, 6)

local createBtn = Instance.new("TextButton")
createBtn.Size = UDim2.new(0, 62, 0, 28)
createBtn.Position = UDim2.new(1, -72, 0, 28)
createBtn.BackgroundColor3 = C.Accent
createBtn.Text = "+ Создать"
createBtn.TextColor3 = C.Text
createBtn.Font = Enum.Font.GothamBold
createBtn.TextSize = 11
createBtn.Parent = macroCard
Instance.new("UICorner", createBtn).CornerRadius = UDim.new(0, 6)

local dropBtn = Instance.new("TextButton")
dropBtn.Size = UDim2.new(1, -52, 0, 28)
dropBtn.Position = UDim2.new(0, 10, 0, 62)
dropBtn.BackgroundColor3 = C.Bg
dropBtn.Text = "  📂 " .. Settings.SelectedMacro .. "  ▼"
dropBtn.TextColor3 = C.Text
dropBtn.Font = Enum.Font.GothamBold
dropBtn.TextSize = 12
dropBtn.TextXAlignment = Enum.TextXAlignment.Left
dropBtn.Parent = macroCard
Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 6)

local delBtn = Instance.new("TextButton")
delBtn.Size = UDim2.new(0, 28, 0, 28)
delBtn.Position = UDim2.new(1, -38, 0, 62)
delBtn.BackgroundColor3 = Color3.fromRGB(60, 30, 35)
delBtn.Text = "🗑"
delBtn.TextColor3 = C.Red
delBtn.Font = Enum.Font.GothamBold
delBtn.TextSize = 13
delBtn.Parent = macroCard
Instance.new("UICorner", delBtn).CornerRadius = UDim.new(0, 6)

local recBtn = Instance.new("TextButton")
recBtn.Size = UDim2.new(1, -20, 0, 32)
recBtn.Position = UDim2.new(0, 10, 0, 96)
recBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
recBtn.Text = "● Записать на [" .. Settings.SelectedMacro .. "]"
recBtn.TextColor3 = C.Text
recBtn.Font = Enum.Font.GothamBold
recBtn.TextSize = 12
recBtn.Parent = macroCard
Instance.new("UICorner", recBtn).CornerRadius = UDim.new(0, 6)

local dropList = Instance.new("ScrollingFrame")
dropList.Size = UDim2.new(1, -52, 0, 110)
dropList.Position = UDim2.new(0, 10, 0, 92)
dropList.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
dropList.BorderSizePixel = 0
dropList.Visible = false
dropList.ZIndex = 10
dropList.ScrollBarThickness = 3
dropList.Parent = macroCard
Instance.new("UICorner", dropList).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", dropList).Color = C.Border

local listLayout = Instance.new("UIListLayout", dropList)
listLayout.Padding = UDim.new(0, 2)

local function syncMacroUI(mName)
    dropBtn.Text = "  📂 " .. mName .. "  ▼"
    if not genv.NTD2_RecState.IsRecording then
        recBtn.Text = "● Записать на [" .. mName .. "]"
    end
end

local function refreshDropdown()
    for _, ch in ipairs(dropList:GetChildren()) do
        if ch:IsA("TextButton") then ch:Destroy() end
    end
    local macros = getMacroList()
    if #macros == 0 then macros = {"default"} end
    dropList.CanvasSize = UDim2.new(0, 0, 0, #macros * 26)
    
    for _, mName in ipairs(macros) do
        local item = Instance.new("TextButton")
        item.Size = UDim2.new(1, 0, 0, 24)
        item.BackgroundColor3 = (mName == Settings.SelectedMacro) and C.Accent or C.Card
        item.Text = "  " .. mName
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
    updateStatus("Удалён. Выбран: " .. Settings.SelectedMacro, C.Red)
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
        updateStatus("Идёт запись в " .. Settings.SelectedMacro .. "...", C.Red)
    else
        recBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
        recBtn.Text = "● Записать на [" .. Settings.SelectedMacro .. "]"
        local ok, cName = saveMacro(Settings.SelectedMacro)
        if ok then
            updateStatus("Сохранено (" .. #st.Actions .. " шагов) в " .. cName, C.Green)
        else
            updateStatus("Ошибка сохранения файла!", C.Red)
        end
    end
end)
local togglesCard = Instance.new("Frame")
togglesCard.Size = UDim2.new(1, 0, 0, 238)
togglesCard.Position = UDim2.new(0, 0, 0, 182)
togglesCard.BackgroundColor3 = C.Card
togglesCard.Parent = body
Instance.new("UICorner", togglesCard).CornerRadius = UDim.new(0, 8)

local function createSwitch(labelText, yPos, settingKey)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -20, 0, 34)
    row.Position = UDim2.new(0, 10, 0, yPos)
    row.BackgroundTransparency = 1
    row.Parent = togglesCard

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -55, 1, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = labelText
    lbl.TextColor3 = C.Text
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 44, 0, 22)
    pill.Position = UDim2.new(1, -44, 0.5, -11)
    pill.BackgroundColor3 = Settings[settingKey] and C.Green or Color3.fromRGB(55, 60, 75)
    pill.Text = ""
    pill.Parent = row
    Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = Settings[settingKey] and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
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
        TweenService:Create(pill, TweenInfo.new(0.18), {
            BackgroundColor3 = state and C.Green or Color3.fromRGB(55, 60, 75)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.18), {
            Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
    end)
end

createSwitch("Воспроизводить макрос", 8, "AutoPlay")
createSwitch("Авто-скорость x2", 44, "AutoSpeed2x")
createSwitch("Авто-сбор монет и пряников", 80, "AutoCollect")
createSwitch("Абуз подарка с 14 волны", 116, "AutoGiftAbuse")

local endRow = Instance.new("Frame")
endRow.Size = UDim2.new(1, -20, 0, 38)
endRow.Position = UDim2.new(0, 10, 0, 158)
endRow.BackgroundTransparency = 1
endRow.Parent = togglesCard

local endLbl = Instance.new("TextLabel")
endLbl.Size = UDim2.new(0.48, 0, 1, 0)
endLbl.BackgroundTransparency = 1
endLbl.Text = "Конец матча:"
endLbl.TextColor3 = C.Text
endLbl.Font = Enum.Font.GothamBold
endLbl.TextSize = 13
endLbl.TextXAlignment = Enum.TextXAlignment.Left
endLbl.Parent = endRow

local endCycleBtn = Instance.new("TextButton")
endCycleBtn.Size = UDim2.new(0.5, 0, 0, 28)
endCycleBtn.Position = UDim2.new(0.5, 0, 0.5, -14)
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

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 30)
hint.Position = UDim2.new(0, 10, 0, 200)
hint.BackgroundTransparency = 1
hint.Text = "Сбор из Camera.Drops + точный детект 14 волны."
hint.TextColor3 = C.SubText
hint.Font = Enum.Font.Gotham
hint.TextSize = 11
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.Parent = togglesCard

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 30)

local currentWave = 0
if Remotes and Remotes:FindFirstChild("WaveThreats") then
    Remotes.WaveThreats.OnClientEvent:Connect(function(waveNum)
        if _G.NTD2_RunId == RunId then
            local num = tonumber(waveNum)
            if num then currentWave = num end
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
                if num then return tonumber(num) or 0 end
            end
        end
    end
    return 0
end

local AIR_SAFE_POS = Vector3.new(243.57, 70, -10.94)
local handlingGift = false

-- Проверка: исчез ли экран загрузки "LOADING WORLD"
local function isGameLoaded()
    if not game:IsLoaded() then return false end
    local pGui = LP:FindFirstChild("PlayerGui")
    if pGui then
        for _, obj in ipairs(pGui:GetDescendants()) do
            if obj:IsA("TextLabel") and obj.Visible then
                local txt = obj.Text:upper()
                if txt:find("LOADING") then
                    return false
                end
            end
        end
    end
    return true
end

-- Удерживаем персонажа в воздухе ТОЛЬКО после исчезновения экрана LOADING
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(0.5) do
        if not isGameLoaded() then continue end
        if Settings.AutoGiftAbuse and not handlingGift then
            local w = getWaveSafe()
            if w < 15 then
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
    end
end)

-- Удерживаем персонажа в воздухе до 15 волны, чтобы не задевал подарки
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(0.5) do
        if Settings.AutoGiftAbuse and not handlingGift then
            local w = getWaveSafe()
            if w < 15 then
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
    end
end)

-- Кэш точных координат и ID обычных монет из сетевых пакетов сервера
local activeCoins = {}
if Remotes and Remotes:FindFirstChild("CoinDrop") then
    Remotes.CoinDrop.OnClientEvent:Connect(function(dropId, amount, dropPos)
        if _G.NTD2_RunId == RunId and dropId and typeof(dropPos) == "Vector3" then
            activeCoins[dropId] = { pos = dropPos, time = os.clock() }
        end
    end)
end

-- Удерживаем персонажа в воздухе ТОЛЬКО после старта 1-й волны (чтобы карта не ломалась при загрузке)
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(0.5) do
        if Settings.AutoGiftAbuse and not handlingGift then
            local w = getWaveSafe()
            if w >= 1 and w < 15 then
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
    end
end)

-- 1. РАБОЧИЙ АВТО-СБОР И МОНЕТ, И ПРЯНИКОВ (СТАРТУЕТ С 1-Й ВОЛНЫ)
task.spawn(function()
    local coinCollect = Remotes and Remotes:FindFirstChild("CoinCollect")
    local gbCollect = Remotes and Remotes:FindFirstChild("GingerbreadCollect")
    
    while _G.NTD2_RunId == RunId and task.wait(1) do
        if Settings.AutoCollect and not handlingGift then
            local w = getWaveSafe()
            -- Ждём старта 1-й волны, чтобы карта успела полностью прогрузиться
            if Settings.AutoGiftAbuse and w >= 15 then
                continue
            end

            pcall(function()
                local cam = Workspace.CurrentCamera
                local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if not cam or not root then return end

                local gameFolder = Workspace:FindFirstChild("Game")
                local actorsFolder = gameFolder and gameFolder:FindFirstChild("Actors")
                local presentsFolder = actorsFolder and actorsFolder:FindFirstChild("Presents")
                local avoidPresents = Settings.AutoGiftAbuse and (w < 15)

                local moved = false

                -- А. Собираем обычные монеты
                local coinIds = {}
                for id, info in pairs(activeCoins) do
                    if os.clock() - info.time > 20 then
                        activeCoins[id] = nil
                    elseif not (avoidPresents and isNearAnyPresent(info.pos, presentsFolder)) then
                        root.Anchored = false
                        root.CFrame = CFrame.new(info.pos)
                        moved = true
                        task.wait(0.07)
                        table.insert(coinIds, id)
                        activeCoins[id] = nil
                    end
                end
                if #coinIds > 0 and coinCollect then
                    coinCollect:FireServer(coinIds)
                end

                -- Б. Собираем пряники
                local gbFolder = cam:FindFirstChild("GingerbreadDrops")
                if gbFolder then
                    local gbIds = {}
                    for _, drop in ipairs(gbFolder:GetChildren()) do
                        local part = drop:IsA("BasePart") and drop or drop:FindFirstChildWhichIsA("BasePart", true)
                        if part and not (avoidPresents and isNearAnyPresent(part.Position, presentsFolder)) then
                            root.Anchored = false
                            root.CFrame = part.CFrame
                            moved = true
                            task.wait(0.05)
                            local id = tonumber(drop.Name) or drop:GetAttribute("Id") or drop:GetAttribute("ID")
                            if id then table.insert(gbIds, id) end
                        end
                    end
                    if #gbIds > 0 and gbCollect then
                        gbCollect:FireServer(gbIds)
                    end
                end

                -- Возвращаем персонажа в воздух только если включен абуз подарков
                if moved and Settings.AutoGiftAbuse then
                    root.CFrame = CFrame.new(AIR_SAFE_POS)
                    root.Anchored = true
                end
            end)
        end
    end
end)

-- 2. АБУЗ ПОДАРКА НА 15-Й ВОЛНЕ
local trackedPresents = {}

task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(0.4) do
        pcall(function()
            if not Settings.AutoGiftAbuse then
                local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if root then root.Anchored = false end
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
                        
                        -- Ждем в воздухе 24 сек (пока подарок лежит на земле, но еще не исчез)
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

                        -- Спускаемся и забираем подарок в руки
                        if bestItem and bestItem.Parent and LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                            updateStatus("Забираю подарок в руки!", C.Accent)
                            local r = LP.Character.HumanoidRootPart
                            r.Anchored = false
                            r.CFrame = targetPart.CFrame + Vector3.new(0, 1.5, 0)
                            task.wait(0.25)
                            r.CFrame = targetPart.CFrame
                            task.wait(0.5)
                        end

                        -- Держим подарок в руках в воздухе 41 секунду
                        for sec = 26, 1, -1 do
                            if _G.NTD2_RunId ~= RunId or not Settings.AutoGiftAbuse then break end
                            updateStatus("Держу подарок: сдача через " .. sec .. "с...", C.Green)
                            if LP.Character and LP.Character:FindFirstChild("HumanoidRootPart") then
                                local r = LP.Character.HumanoidRootPart
                                r.Anchored = true
                                r.CFrame = CFrame.new(AIR_SAFE_POS)
                            end
                            task.wait(1)
                        end

                        -- Спускаемся на ёлку и сдаем подарок для победы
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
-- Поток авто-скорости x2
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(2) do
        if Remotes and Settings.AutoSpeed2x and Remotes:FindFirstChild("SpeedVote") then
            pcall(function() Remotes.SpeedVote:InvokeServer("Propose", 2) end)
        end
    end
end)

-- Поток воспроизведения макроса
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(1) do
        local st = genv.NTD2_RecState
        if Settings.AutoPlay and not st.IsRecording and not st.IsPlaying and Remotes then
            local actions = loadMacro(Settings.SelectedMacro)
            if actions and #actions > 0 then
                st.IsPlaying = true
                updateStatus("Запуск: " .. Settings.SelectedMacro, C.Green)
                local startTime = os.clock()

                for i, step in ipairs(actions) do
                    if _G.NTD2_RunId ~= RunId or not Settings.AutoPlay or st.IsRecording then break end

                    local waitTime = (step.t + 0.3) - (os.clock() - startTime)
                    if waitTime > 0 then
                        updateStatus(string.format("Жду тайминг %d/%d (%.1fс)...", i, #actions, waitTime), C.SubText)
                        task.wait(waitTime)
                    end

                    local done = false
                    local tries = 0
                    while not done and _G.NTD2_RunId == RunId and Settings.AutoPlay and not st.IsRecording do
                        tries = tries + 1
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

                        local resStr = type(res) == "table" and HttpService:JSONEncode(res) or tostring(res)
                        local low = resStr:lower()

                        local noCash = (res == false)
                            or low:find("cash")
                            or low:find("money")
                            or low:find("afford")
                            or low:find("enough")
                            or (type(res) == "table" and (res.Success == false or res.Placed == false or res.Upgraded == false))

                        if ok and not noCash then
                            done = true
                        else
                            updateStatus(string.format("Шаг %d/%d: жду (%s)", i, #actions, resStr:sub(1, 20)), C.Accent)
                            task.wait(0.8)
                        end
                    end
                    if done then
                        updateStatus(string.format("Шаг %d/%d выполнен", i, #actions), C.Green)
                    end
                end
                
                st.IsPlaying = false
                if _G.NTD2_RunId == RunId and Settings.AutoPlay then
                    updateStatus("Макрос завершён. Жду финал...", C.Green)
                    while _G.NTD2_RunId == RunId and Settings.AutoPlay and not st.IsRecording do
                        task.wait(2)
                    end
                end
            end
        end
    end
end)

-- Поток авто-завершения матча
task.spawn(function()
    while _G.NTD2_RunId == RunId and task.wait(2) do
        if Settings.EndAction ~= "None" and Remotes then
            local pGui = LP:FindFirstChild("PlayerGui")
            local foundEndUI = false
            
            if pGui then
                for _, obj in ipairs(pGui:GetDescendants()) do
                    if obj:IsA("GuiObject") and obj.Visible then
                        local n = obj.Name:lower()
                        if n:find("defeat") or n:find("victory") or n:find("result") or n:find("end") or n:find("reward") or n:find("summary") or n:find("gameover") then
                            foundEndUI = true
                        end
                        
                        if obj:IsA("TextButton") or obj:IsA("ImageButton") then
                            local lbl = obj:FindFirstChildWhichIsA("TextLabel")
                            local txt = (obj:IsA("TextButton") and obj.Text or (lbl and lbl.Text or "")):upper()
                            local btnName = obj.Name:upper()
                            
                            if (Settings.EndAction == "PlayAgain" and (txt:find("REPLAY") or txt:find("AGAIN") or btnName:find("REPLAY") or btnName:find("AGAIN")))
                            or (Settings.EndAction == "Lobby" and (txt:find("LOBBY") or txt:find("RETURN") or txt:find("EXIT") or btnName:find("LOBBY"))) then
                                foundEndUI = true
                                local getconns = genv.getconnections or getconnections
                                if getconns then
                                    for _, c in ipairs(getconns(obj.MouseButton1Click)) do pcall(function() c:Fire() end) end
                                    for _, c in ipairs(getconns(obj.Activated)) do pcall(function() c:Fire() end) end
                                end
                            end
                        end
                    end
                end
            end
            
            if foundEndUI then
                updateStatus("Отправляю: " .. Settings.EndAction, C.Accent)
                for _, remoteName in ipairs({"DefeatAction", "VictoryAction", "MatchAction", "EndAction"}) do
                    local rem = Remotes:FindFirstChild(remoteName)
                    if rem then
                        local actionsToTry = (Settings.EndAction == "PlayAgain") and {"PlayAgain", "Replay", "Restart", "Retry"} or {Settings.EndAction}
                        for _, actStr in ipairs(actionsToTry) do
                            pcall(function()
                                if rem:IsA("RemoteFunction") then
                                    rem:InvokeServer(actStr)
                                elseif rem:IsA("RemoteEvent") then
                                    rem:FireServer(actStr)
                                end
                            end)
                        end
                    end
                end
                genv.NTD2_RecState.IsPlaying = false
                task.wait(5)
            end
        end
    end
end)

