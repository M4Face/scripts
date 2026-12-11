--!nocheck
if _G.NTD2_HubLoaded then return end
_G.NTD2_HubLoaded = true

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local VirtualUser = game:GetService("VirtualUser")

local LP = Players.LocalPlayer or Players.PlayerAdded:Wait()
local genv = (getgenv and getgenv()) or getfenv()

-- 1. АВТОЗАПУСК СКРИПТА ПРИ ТЕЛЕПОРТЕ / РЕПЛЕЕ
local qot = genv.queue_on_teleport or queue_on_teleport
if qot then
    LP.OnTeleport:Connect(function(state)
        if state == Enum.TeleportState.Started then
            qot('loadstring(game:HttpGet("https://raw.githubusercontent.com/M4Face/scripts/refs/heads/main/ntd2.lua"))()')
        end
    end)
end

-- 2. АНТИ-АФК (20 МИНУТ)
LP.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new(300, 300))
end)

local FOLDER = "NTD2_Macros"
local CONFIG_FILE = FOLDER .. "/config.json"
if makefolder and not isfolder(FOLDER) then makefolder(FOLDER) end

local Settings = {
    SelectedMacro = "default",
    AutoPlay = false,
    AutoSpeed2x = true,
    AutoCoins = true,
    EndAction = "Replay"
}

if isfile and isfile(CONFIG_FILE) then
    pcall(function()
        local saved = HttpService:JSONDecode(readfile(CONFIG_FILE))
        for k, v in pairs(saved) do Settings[k] = v end
    end)
end

local function saveSettings()
    if writefile then
        pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(Settings)) end)
    end
end

local IsRecording = false
local RecordStartTime = 0
local RecordedActions = {}
local IsPlaying = false
local statusLbl

-- 3. ПЕРЕХВАТ ДЕЙСТВИЙ ЧЕРЕЗ HOOKFUNCTION (КАК В COBALT)
local hookReady = false
pcall(function()
    local hf = genv.hookfunction or hookfunction
    if hf then
        local dummyRF = Instance.new("RemoteFunction")
        local oldInvoke
        oldInvoke = hf(dummyRF.InvokeServer, function(self, ...)
            if IsRecording and not IsPlaying and typeof(self) == "Instance" then
                local rName = self.Name
                local args = {...}
                local elapsed = os.clock() - RecordStartTime

                if rName == "PlaceTower" and typeof(args[2]) == "Vector3" then
                    table.insert(RecordedActions, {
                        t = elapsed,
                        act = "Place",
                        slot = args[1],
                        x = args[2].X,
                        y = args[2].Y,
                        z = args[2].Z
                    })
                    if statusLbl then statusLbl.Text = "Записано шагов: " .. #RecordedActions end
                elseif rName == "TowerAction" then
                    table.insert(RecordedActions, {
                        t = elapsed,
                        act = "TowerAction",
                        mode = args[1],
                        id = args[2]
                    })
                    if statusLbl then statusLbl.Text = "Записано шагов: " .. #RecordedActions end
                end
            end
            return oldInvoke(self, ...)
        end)
        dummyRF:Destroy()
        hookReady = true
    end
end)

local function saveMacro(name)
    if not writefile or name == "" then return end
    writefile(FOLDER .. "/" .. name .. ".json", HttpService:JSONEncode(RecordedActions))
end

local function loadMacro(name)
    local path = FOLDER .. "/" .. name .. ".json"
    if isfile and isfile(path) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
        if ok and type(data) == "table" then return data end
    end
    return nil
end

local function getMacroList()
    local list = {}
    if listfiles and isfolder(FOLDER) then
        for _, file in ipairs(listfiles(FOLDER)) do
            local name = file:match("([^/\\]+)%.json$")
            if name and name ~= "config" then
                table.insert(list, name)
            end
        end
    end
    return list
end

-- 4. ИНТЕРФЕЙС (UI)
if CoreGui:FindFirstChild("NTD2_MacroUI") then CoreGui.NTD2_MacroUI:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "NTD2_MacroUI"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 310, 0, 365)
main.Position = UDim2.new(0.05, 0, 0.25, 0)
main.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 35)
title.Position = UDim2.new(0, 12, 0, 0)
title.BackgroundTransparency = 1
title.Text = "NTD2 Macro & Farm"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 15
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 28)
minBtn.Position = UDim2.new(1, -33, 0, 4)
minBtn.BackgroundColor3 = Color3.fromRGB(40, 42, 50)
minBtn.Text = "-"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = main
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local content = Instance.new("Frame")
content.Size = UDim2.new(1, 0, 1, -35)
content.Position = UDim2.new(0, 0, 0, 35)
content.BackgroundTransparency = 1
content.Parent = main

minBtn.MouseButton1Click:Connect(function()
    content.Visible = not content.Visible
    main.Size = content.Visible and UDim2.new(0, 310, 0, 365) or UDim2.new(0, 310, 0, 35)
    minBtn.Text = content.Visible and "-" or "+"
end)

statusLbl = Instance.new("TextLabel")
statusLbl.Size = UDim2.new(1, -20, 0, 22)
statusLbl.Position = UDim2.new(0, 10, 0, 0)
statusLbl.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
statusLbl.Text = hookReady and ("Готов | Макрос: " .. Settings.SelectedMacro) or "Ошибка: инжектор без hookfunction!"
statusLbl.TextColor3 = hookReady and Color3.fromRGB(180, 220, 255) or Color3.fromRGB(255, 100, 100)
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextSize = 12
statusLbl.Parent = content
Instance.new("UICorner", statusLbl).CornerRadius = UDim.new(0, 6)

local nameBox = Instance.new("TextBox")
nameBox.Size = UDim2.new(0.62, 0, 0, 30)
nameBox.Position = UDim2.new(0, 10, 0, 30)
nameBox.BackgroundColor3 = Color3.fromRGB(35, 38, 48)
nameBox.PlaceholderText = "Имя макроса"
nameBox.Text = Settings.SelectedMacro
nameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
nameBox.Font = Enum.Font.Gotham
nameBox.TextSize = 13
nameBox.Parent = content
Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 6)

local selectBtn = Instance.new("TextButton")
selectBtn.Size = UDim2.new(0.32, 0, 0, 30)
selectBtn.Position = UDim2.new(0.65, 0, 0, 30)
selectBtn.BackgroundColor3 = Color3.fromRGB(55, 90, 160)
selectBtn.Text = "Выбрать ↻"
selectBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
selectBtn.Font = Enum.Font.GothamBold
selectBtn.TextSize = 12
selectBtn.Parent = content
Instance.new("UICorner", selectBtn).CornerRadius = UDim.new(0, 6)

local listIdx = 1
selectBtn.MouseButton1Click:Connect(function()
    local macros = getMacroList()
    if #macros > 0 then
        listIdx = (listIdx % #macros) + 1
        Settings.SelectedMacro = macros[listIdx]
        nameBox.Text = Settings.SelectedMacro
        saveSettings()
        statusLbl.Text = "Выбран: " .. Settings.SelectedMacro
    else
        statusLbl.Text = "Нет сохранённых макросов!"
    end
end)

nameBox.FocusLost:Connect(function()
    if nameBox.Text ~= "" then
        Settings.SelectedMacro = nameBox.Text
        saveSettings()
    end
end)

local recBtn = Instance.new("TextButton")
recBtn.Size = UDim2.new(0.46, 0, 0, 34)
recBtn.Position = UDim2.new(0, 10, 0, 68)
recBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
recBtn.Text = "● Запись: ВЫКЛ"
recBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
recBtn.Font = Enum.Font.GothamBold
recBtn.TextSize = 13
recBtn.Parent = content
Instance.new("UICorner", recBtn).CornerRadius = UDim.new(0, 6)

recBtn.MouseButton1Click:Connect(function()
    IsRecording = not IsRecording
    if IsRecording then
        RecordedActions = {}
        RecordStartTime = os.clock()
        recBtn.BackgroundColor3 = Color3.fromRGB(220, 40, 40)
        recBtn.Text = "■ Стоп и Сохр."
        statusLbl.Text = "Запись... Ставь/качай юнитов"
    else
        recBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
        recBtn.Text = "● Запись: ВЫКЛ"
        local mName = nameBox.Text ~= "" and nameBox.Text or "default"
        Settings.SelectedMacro = mName
        saveSettings()
        saveMacro(mName)
        statusLbl.Text = "Сохранено (" .. #RecordedActions .. " шагов) в " .. mName
    end
end)

local playBtn = Instance.new("TextButton")
playBtn.Size = UDim2.new(0.46, 0, 0, 34)
playBtn.Position = UDim2.new(0.51, 0, 0, 68)
playBtn.BackgroundColor3 = Settings.AutoPlay and Color3.fromRGB(45, 160, 80) or Color3.fromRGB(50, 54, 66)
playBtn.Text = Settings.AutoPlay and "▶ Авто-Макрос: ВКЛ" or "▶ Авто-Макрос: ВЫКЛ"
playBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
playBtn.Font = Enum.Font.GothamBold
playBtn.TextSize = 12
playBtn.Parent = content
Instance.new("UICorner", playBtn).CornerRadius = UDim.new(0, 6)

playBtn.MouseButton1Click:Connect(function()
    Settings.AutoPlay = not Settings.AutoPlay
    saveSettings()
    playBtn.BackgroundColor3 = Settings.AutoPlay and Color3.fromRGB(45, 160, 80) or Color3.fromRGB(50, 54, 66)
    playBtn.Text = Settings.AutoPlay and "▶ Авто-Макрос: ВКЛ" or "▶ Авто-Макрос: ВЫКЛ"
end)

local function makeToggle(text, y, key)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -20, 0, 32)
    b.Position = UDim2.new(0, 10, 0, y)
    b.BackgroundColor3 = Settings[key] and Color3.fromRGB(45, 150, 80) or Color3.fromRGB(45, 48, 58)
    b.Text = text .. ": " .. (Settings[key] and "ВКЛ" or "ВЫКЛ")
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.Parent = content
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)

    b.MouseButton1Click:Connect(function()
        Settings[key] = not Settings[key]
        saveSettings()
        b.BackgroundColor3 = Settings[key] and Color3.fromRGB(45, 150, 80) or Color3.fromRGB(45, 48, 58)
        b.Text = text .. ": " .. (Settings[key] and "ВКЛ" or "ВЫКЛ")
    end)
end

makeToggle("Авто-скорость x2", 112, "AutoSpeed2x")
makeToggle("Авто-сбор монет на карте", 152, "AutoCoins")

local endBtn = Instance.new("TextButton")
endBtn.Size = UDim2.new(1, -20, 0, 34)
endBtn.Position = UDim2.new(0, 10, 0, 192)
endBtn.BackgroundColor3 = Color3.fromRGB(70, 65, 130)
endBtn.Text = "После матча: " .. Settings.EndAction
endBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
endBtn.Font = Enum.Font.GothamBold
endBtn.TextSize = 13
endBtn.Parent = content
Instance.new("UICorner", endBtn).CornerRadius = UDim.new(0, 6)

local modes = {"Replay", "Lobby", "None"}
endBtn.MouseButton1Click:Connect(function()
    local cur = table.find(modes, Settings.EndAction) or 1
    Settings.EndAction = modes[(cur % #modes) + 1]
    saveSettings()
    endBtn.Text = "После матча: " .. Settings.EndAction
end)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -20, 0, 80)
info.Position = UDim2.new(0, 10, 0, 235)
info.BackgroundTransparency = 1
info.Text = "1. Нажми 'Запись', ставь/качай юнитов.\n2. Нажми 'Стоп и Сохр.', включи 'Авто-Макрос'.\n3. Для автозапуска кинь ссылку в Auto-Execute."
info.TextColor3 = Color3.fromRGB(160, 165, 180)
info.Font = Enum.Font.Gotham
info.TextSize = 11
info.TextWrapped = true
info.TextYAlignment = Enum.TextYAlignment.Top
info.Parent = content

local Remotes = ReplicatedStorage:WaitForChild("Remotes", 30)

task.spawn(function()
    while task.wait(2) do
        if not Remotes then continue end
        if Settings.AutoSpeed2x and Remotes:FindFirstChild("SpeedVote") then
            pcall(function() Remotes.SpeedVote:InvokeServer("Propose", 2) end)
        end
        if Settings.AutoCoins and Remotes:FindFirstChild("CoinCollect") then
            pcall(function() Remotes.CoinCollect:FireServer({1, 1}) end)
        end
    end
end)

task.spawn(function()
    while task.wait(1) do
        if Settings.AutoPlay and not IsRecording and not IsPlaying and Remotes then
            local actions = loadMacro(Settings.SelectedMacro)
            if actions and #actions > 0 then
                IsPlaying = true
                statusLbl.Text = "Выполняю: " .. Settings.SelectedMacro
                local startTime = os.clock()

                for i, step in ipairs(actions) do
                    if not Settings.AutoPlay then break end
                    local waitTime = step.t - (os.clock() - startTime)
                    if waitTime > 0 then task.wait(waitTime) end

                    local done = false
                    local attempts = 0
                    while not done and attempts < 15 and Settings.AutoPlay do
                        attempts = attempts + 1
                        pcall(function()
                            if step.act == "Place" and Remotes:FindFirstChild("PlaceTower") then
                                local res = Remotes.PlaceTower:InvokeServer(step.slot, Vector3.new(step.x, step.y, step.z))
                                if res == true or (type(res) == "table" and res.Placed) then done = true end
                            elseif step.act == "TowerAction" and Remotes:FindFirstChild("TowerAction") then
                                local res = Remotes.TowerAction:InvokeServer(step.mode, step.id)
                                if res ~= false then done = true end
                            end
                        end)
                        if not done then task.wait(0.8) end
                    end
                    statusLbl.Text = string.format("Шаг %d/%d (%s)", i, #actions, Settings.SelectedMacro)
                end
                statusLbl.Text = "Макрос завершён! Жду финал..."
            end
        end
    end
end)

task.spawn(function()
    while task.wait(3) do
        if Settings.EndAction ~= "None" and Remotes then
            local pGui = LP:FindFirstChild("PlayerGui")
            if pGui then
                for _, obj in ipairs(pGui:GetDescendants()) do
                    if (obj:IsA("TextButton") or obj:IsA("ImageButton")) and obj.Visible then
                        local lbl = obj:FindFirstChildWhichIsA("TextLabel")
                        local txt = (obj:IsA("TextButton") and obj.Text or (lbl and lbl.Text or "")):upper()

                        if (Settings.EndAction == "Replay" and (string.find(txt, "REPLAY") or string.find(txt, "AGAIN")))
                        or (Settings.EndAction == "Lobby" and string.find(txt, "LOBBY")) then
                            statusLbl.Text = "Нажимаю: " .. Settings.EndAction
                            local getconns = genv.getconnections or getconnections
                            if getconns then
                                for _, c in ipairs(getconns(obj.MouseButton1Click)) do c:Fire() end
                                for _, c in ipairs(getconns(obj.Activated)) do c:Fire() end
                            end
                            if Remotes:FindFirstChild("DefeatAction") then
                                pcall(function() Remotes.DefeatAction:InvokeServer(Settings.EndAction) end)
                            end
                            IsPlaying = false
                            task.wait(5)
                        end
                    end
                end
            end
        end
    end
end)
