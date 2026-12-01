--!strict
--[[
    TÊN FILE: WukongHub_Client.lua
    MÔ TẢ: Bản hoàn chỉnh tích hợp UI 9 tính năng + Adapter tương thích King Legacy
    KEY MẶC ĐỊNH: WUKONG-2026-KL
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================================
-- 1. CẤU HÌNH & DỮ LIỆU NHIỆM VỤ KING LEGACY
-- ============================================================================
local HubConfig = {
    ValidKey = "WUKONG-2026-KL",
    TweenSpeed = 200,
    FarmOffset = CFrame.new(0, 6.5, 1.5),
    SeaBeastOffset = CFrame.new(0, 22, 12),
    SkillKeys = { "Z", "X", "C", "V", "B" },
    StatList = { "Melee", "Defense", "Sword", "Fruit" },
}

local QuestDatabase = {
    { MinLevel = 1,  MaxLevel = 9,   QuestName = "Soldier [Lv. 1]",         MobName = "Soldier",        NPCName = "QuestGiver_1" },
    { MinLevel = 10, MaxLevel = 29,  QuestName = "Clown Pirate [Lv. 10]",   MobName = "Clown Pirate",   NPCName = "QuestGiver_2" },
    { MinLevel = 30, MaxLevel = 49,  QuestName = "Smoky [Lv. 30]",          MobName = "Smoky",          NPCName = "QuestGiver_3" },
    { MinLevel = 50, MaxLevel = 74,  QuestName = "Tashi [Lv. 50]",          MobName = "Tashi",          NPCName = "QuestGiver_4" },
    { MinLevel = 75, MaxLevel = 9999, QuestName = "Clown Swordman [Lv. 75]", MobName = "Clown Swordman", NPCName = "QuestGiver_5" },
}

local HubState = {
    Unlocked = false,
    Minimized = false,
    SelectedStatIndex = 1,
    Flags = {
        AutoFarmLevel = false,
        DoubleHit = false,
        AutoDungeon = false,
        AutoEvents = false,
        AutoBoss = false,
        AutoSkills = false,
        AutoStats = false,
        UnlockSea = false,
        SeaBeastRace = false,
    },
    Connections = {} :: { RBXScriptConnection },
    SkillCooldowns = {} :: { [string]: number },
}

-- ============================================================================
-- 2. HÀM TRUY XUẤT DỮ LIỆU, DI CHUYỂN & CHIẾN ĐẤU
-- ============================================================================
local function GetRemote(name: string): RemoteEvent?
    local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    if remotesFolder then
        local r = remotesFolder:FindFirstChild(name)
        if r and r:IsA("RemoteEvent") then return r end
    end
    local fallback = ReplicatedStorage:FindFirstChild(name, true)
    return if fallback and fallback:IsA("RemoteEvent") then fallback else nil
end

local function GetCurrentLevel(): number
    local pStats = LocalPlayer:FindFirstChild("PlayerStats")
    if pStats then
        local lvl = pStats:FindFirstChild("lvl") or pStats:FindFirstChild("Level")
        if lvl and lvl:IsA("IntValue") then return lvl.Value end
    end
    local lStats = LocalPlayer:FindFirstChild("leaderstats")
    if lStats and lStats:FindFirstChild("Level") then
        return (lStats:FindFirstChild("Level") :: IntValue).Value
    end
    return 1
end

local activeTween: Tween? = nil
local function SmoothMoveTo(targetCFrame: CFrame)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hum or not hrp or hum.Health <= 0 then return end

    local dist = (hrp.Position - targetCFrame.Position).Magnitude
    if dist < 5 then
        hrp.CFrame = targetCFrame
        return
    end

    if activeTween then activeTween:Cancel() end
    local duration = math.clamp(dist / HubConfig.TweenSpeed, 0.05, 3.5)
    activeTween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = targetCFrame })
    activeTween:Play()
end

local function EquipCombatTool(): Tool?
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum then return nil end

    local equipped = char:FindFirstChildOfClass("Tool")
    if equipped then return equipped end

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then
                hum:EquipTool(item)
                return item
            end
        end
    end
    return nil
end

local function GetTargetMob(nameFilter: string?, onlyBoss: boolean): Model?
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hrp then return nil end

    local searchFolders: { Instance } = {}
    local monsterRoot = workspace:FindFirstChild("Monster")
    if monsterRoot then
        if onlyBoss then
            if monsterRoot:FindFirstChild("Boss") then table.insert(searchFolders, monsterRoot.Boss) end
        else
            if monsterRoot:FindFirstChild("Mon") then table.insert(searchFolders, monsterRoot.Mon) end
            if monsterRoot:FindFirstChild("Boss") then table.insert(searchFolders, monsterRoot.Boss) end
        end
    end
    if workspace:FindFirstChild("Enemies") then
        table.insert(searchFolders, workspace.Enemies)
    end

    local nearest: Model? = nil
    local shortest = math.huge

    for _, folder in ipairs(searchFolders) do
        for _, mob in ipairs(folder:GetChildren()) do
            if mob:IsA("Model") then
                local mHum = mob:FindFirstChildOfClass("Humanoid")
                local mHrp = mob:FindFirstChild("HumanoidRootPart") :: BasePart?
                if mHum and mHrp and mHum.Health > 0 then
                    local okName = (not nameFilter) or string.find(mob.Name, nameFilter, 1, true) ~= nil
                    if okName then
                        local d = (hrp.Position - mHrp.Position).Magnitude
                        if d < shortest then
                            shortest = d
                            nearest = mob
                        end
                    end
                end
            end
        end
    end
    return nearest
end

local function PerformAttack(target: Model)
    local tool = EquipCombatTool()
    if tool then
        tool:Activate()
        if HubState.Flags.DoubleHit then
            task.delay(0.06, function()
                if HubState.Flags.DoubleHit and tool.Parent == LocalPlayer.Character and target.Parent then
                    tool:Activate()
                end
            end)
        end
    end

    local combatRemote = GetRemote("CombatAttack")
    if combatRemote then
        combatRemote:FireServer(target)
    end
end

-- ============================================================================
-- 3. CÁC MÔ-ĐUN TÍNH NĂNG (9 TÍNH NĂNG WUKONG HUB)
-- ============================================================================
local lastQuestTick = 0
local function EnsureActiveQuest(): string
    local lvl = GetCurrentLevel()
    local chosen = QuestDatabase[1]
    for _, q in ipairs(QuestDatabase) do
        if lvl >= q.MinLevel and lvl <= q.MaxLevel then
            chosen = q
            break
        end
    end

    local questGui = PlayerGui:FindFirstChild("QuestGui") :: ScreenGui?
    if not questGui or not questGui.Enabled then
        local npcFolder = workspace:FindFirstChild("QuestNPCs") or workspace:FindFirstChild("NPC")
        local npc = npcFolder and npcFolder:FindFirstChild(chosen.NPCName) :: Model?
        if npc and npc.PrimaryPart then
            SmoothMoveTo(npc.PrimaryPart.CFrame * CFrame.new(0, 0, -4))
            if tick() - lastQuestTick >= 1.0 then
                lastQuestTick = tick()
                local questRemote = GetRemote("QuestRemote")
                if questRemote then
                    questRemote:FireServer("AcceptQuest", chosen.QuestName)
                end
            end
        end
    end
    return chosen.MobName
end

-- [1] Auto Farm Level & [2] Double Hit
local function StepAutoFarmLevel()
    if not HubState.Flags.AutoFarmLevel or HubState.Flags.AutoBoss then return end
    local targetMobName = EnsureActiveQuest()
    local mob = GetTargetMob(targetMobName, false) or GetTargetMob(nil, false)
    if mob then
        local mHrp = mob:FindFirstChild("HumanoidRootPart") :: BasePart?
        if mHrp then
            SmoothMoveTo(mHrp.CFrame * HubConfig.FarmOffset)
            PerformAttack(mob)
        end
    end
end

-- [3] Auto Dungeon
local function StepAutoDungeon()
    if not HubState.Flags.AutoDungeon then return end
    local dungeonFolder = workspace:FindFirstChild("Dungeon")
    if not dungeonFolder then return end

    local portal = dungeonFolder:FindFirstChild("NextPortal") :: BasePart?
    if portal then
        SmoothMoveTo(portal.CFrame + Vector3.new(0, 3, 0))
    end
end

-- [4] Auto Events
local lastEventTick = 0
local function StepAutoEvents()
    if not HubState.Flags.AutoEvents then return end
    local eventsFolder = workspace:FindFirstChild("Events")
    if not eventsFolder then return end

    for _, ev in ipairs(eventsFolder:GetChildren()) do
        local part = if ev:IsA("BasePart") then ev else ev:FindFirstChildWhichIsA("BasePart")
        if part then
            SmoothMoveTo(part.CFrame + Vector3.new(0, 3, 0))
            if tick() - lastEventTick >= 1.5 then
                lastEventTick = tick()
                local eventRemote = GetRemote("CollectEvent")
                if eventRemote then eventRemote:FireServer(ev.Name) end
            end
            break
        end
    end
end

-- [5] Auto Boss Farming
local function StepAutoBoss()
    if not HubState.Flags.AutoBoss then return end
    local boss = GetTargetMob(nil, true)
    if boss then
        local bHrp = boss:FindFirstChild("HumanoidRootPart") :: BasePart?
        if bHrp then
            local angle = tick() * 3
            local orbit = CFrame.new(math.cos(angle) * 8, 7, math.sin(angle) * 8)
            SmoothMoveTo(bHrp.CFrame * orbit)
            PerformAttack(boss)
        end
    end
end

-- [6] Auto Skills
local function StepAutoSkills()
    if not HubState.Flags.AutoSkills then return end
    local target = GetTargetMob(nil, false)
    if not target then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local tHrp = target:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hrp or not tHrp then return end

    if (hrp.Position - tHrp.Position).Magnitude <= 40 then
        local skillRemote = GetRemote("UseSkill")
        local now = tick()
        for _, key in ipairs(HubConfig.SkillKeys) do
            if now - (HubState.SkillCooldowns[key] or 0) >= 2.0 then
                HubState.SkillCooldowns[key] = now
                if skillRemote then skillRemote:FireServer(key, tHrp.Position) end
                break
            end
        end
    end
end

-- [7] Auto Add All (Stats)
local lastStatTick = 0
local function StepAutoStats()
    if not HubState.Flags.AutoStats then return end
    if tick() - lastStatTick < 0.25 then return end
    lastStatTick = tick()

    local pStats = LocalPlayer:FindFirstChild("PlayerStats")
    local points = pStats and pStats:FindFirstChild("Points") :: IntValue?
    if points and points.Value > 0 then
        local statRemote = GetRemote("AddStat")
        if statRemote then
            statRemote:FireServer(HubConfig.StatList[HubState.SelectedStatIndex], 1)
        end
    end
end

-- [8] Unlock Sea
local function TriggerUnlockSea()
    local seaRemote = GetRemote("UnlockSeaRequest")
    if seaRemote then seaRemote:FireServer(GetCurrentLevel()) end
    local seaPortal = workspace:FindFirstChild("SeaPortal") :: BasePart?
    if seaPortal then
        SmoothMoveTo(seaPortal.CFrame + Vector3.new(0, 4, 0))
    end
end

-- [9] Sea Beast Race
local function StepSeaBeastRace()
    if not HubState.Flags.SeaBeastRace then return end
    local seaFolder = workspace:FindFirstChild("SeaEvents")
    local seaBeast = seaFolder and seaFolder:FindFirstChild("SeaBeast") :: Model?
    if seaBeast then
        local sbPart = seaBeast:FindFirstChild("HumanoidRootPart") :: BasePart?
        if sbPart then
            SmoothMoveTo(sbPart.CFrame * HubConfig.SeaBeastOffset)
            PerformAttack(seaBeast)
        end
    end
end

-- ============================================================================
-- 4. XÂY DỰNG GIAO DIỆN NỔI (FLOATING GUI & KEY SYSTEM)
-- ============================================================================
local function MakeDraggable(frame: Frame, handle: GuiObject)
    local dragging = false
    local dragStart: Vector3
    local startPos: UDim2

    table.insert(HubState.Connections, handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end))

    table.insert(HubState.Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))

    table.insert(HubState.Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local function BuildHubUI()
    local old = PlayerGui:FindFirstChild("WukongHub_UI")
    if old then old:Destroy() end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "WukongHub_UI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    -- Khung nhập Key
    local keyFrame = Instance.new("Frame")
    keyFrame.Size = UDim2.new(0, 320, 0, 175)
    keyFrame.Position = UDim2.new(0.5, -160, 0.5, -87)
    keyFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    keyFrame.Parent = screenGui
    Instance.new("UICorner", keyFrame).CornerRadius = UDim.new(0, 10)
    local ks = Instance.new("UIStroke", keyFrame)
    ks.Color = Color3.fromRGB(235, 180, 45)
    ks.Thickness = 1.5

    local keyTitle = Instance.new("TextLabel")
    keyTitle.Size = UDim2.new(1, 0, 0, 38)
    keyTitle.BackgroundTransparency = 1
    keyTitle.Text = "WUKONG HUB - KEY SYSTEM"
    keyTitle.TextColor3 = Color3.fromRGB(235, 180, 45)
    keyTitle.Font = Enum.Font.GothamBold
    keyTitle.TextSize = 15
    keyTitle.Parent = keyFrame

    local keyInput = Instance.new("TextBox")
    keyInput.Size = UDim2.new(0.86, 0, 0, 36)
    keyInput.Position = UDim2.new(0.07, 0, 0.28, 0)
    keyInput.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    keyInput.TextColor3 = Color3.new(1, 1, 1)
    keyInput.PlaceholderText = "Key: WUKONG-2026-KL"
    keyInput.Text = ""
    keyInput.Font = Enum.Font.Gotham
    keyInput.TextSize = 13
    keyInput.Parent = keyFrame
    Instance.new("UICorner", keyInput).CornerRadius = UDim.new(0, 6)

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.86, 0, 0, 20)
    statusLabel.Position = UDim2.new(0.07, 0, 0.53, 0)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Trạng thái: Chờ xác thực..."
    statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 12
    statusLabel.Parent = keyFrame

    local verifyBtn = Instance.new("TextButton")
    verifyBtn.Size = UDim2.new(0.86, 0, 0, 36)
    verifyBtn.Position = UDim2.new(0.07, 0, 0.70, 0)
    verifyBtn.BackgroundColor3 = Color3.fromRGB(235, 180, 45)
    verifyBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
    verifyBtn.Text = "XÁC NHẬN KEY"
    verifyBtn.Font = Enum.Font.GothamBold
    verifyBtn.TextSize = 14
    verifyBtn.Parent = keyFrame
    Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 6)

    -- Khung Menu chính
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 340, 0, 415)
    mainFrame.Position = UDim2.new(0.03, 0, 0.2, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    mainFrame.Visible = false
    mainFrame.Parent = screenGui
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
    local ms = Instance.new("UIStroke", mainFrame)
    ms.Color = Color3.fromRGB(235, 180, 45)
    ms.Thickness = 1.5

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 40)
    topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    topBar.Parent = mainFrame
    Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

    local hubTitle = Instance.new("TextLabel")
    hubTitle.Size = UDim2.new(0.7, 0, 1, 0)
    hubTitle.Position = UDim2.new(0.04, 0, 0, 0)
    hubTitle.BackgroundTransparency = 1
    hubTitle.Text = "WUKONG HUB | King Legacy"
    hubTitle.TextColor3 = Color3.fromRGB(235, 180, 45)
    hubTitle.TextXAlignment = Enum.TextXAlignment.Left
    hubTitle.Font = Enum.Font.GothamBold
    hubTitle.TextSize = 14
    hubTitle.Parent = topBar

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.new(0, 28, 0, 28)
    minBtn.Position = UDim2.new(1, -66, 0.5, -14)
    minBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 62)
    minBtn.Text = "-"
    minBtn.TextColor3 = Color3.new(1, 1, 1)
    minBtn.Font = Enum.Font.GothamBold
    minBtn.Parent = topBar
    Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 28)
    closeBtn.Position = UDim2.new(1, -34, 0.5, -14)
    closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Parent = topBar
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

    MakeDraggable(keyFrame, keyTitle)
    MakeDraggable(mainFrame, topBar)

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(0.92, 0, 1, -52)
    scroll.Position = UDim2.new(0.04, 0, 0, 46)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 4
    scroll.CanvasSize = UDim2.new(0, 0, 0, 465)
    scroll.Parent = mainFrame

    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 7)

    local function CreateToggle(labelText: string, flagKey: string, onTrigger: (() -> ())?)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -6, 0, 36)
        btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
        btn.TextColor3 = Color3.fromRGB(230, 230, 235)
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 13
        btn.Text = labelText .. " : [TẮT]"
        btn.Parent = scroll
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            if onTrigger then
                onTrigger()
                btn.Text = labelText .. " : [ĐÃ KÍCH HOẠT]"
                task.delay(1.2, function()
                    if btn.Parent then btn.Text = labelText .. " : [SẴN SÀNG]" end
                end)
                return
            end

            local newState = not HubState.Flags[flagKey]
            HubState.Flags[flagKey] = newState
            if newState then
                btn.BackgroundColor3 = Color3.fromRGB(215, 155, 30)
                btn.TextColor3 = Color3.fromRGB(18, 18, 22)
                btn.Text = labelText .. " : [BẬT]"
            else
                btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
                btn.TextColor3 = Color3.fromRGB(230, 230, 235)
                btn.Text = labelText .. " : [TẮT]"
            end
        end)
    end

    CreateToggle("1. Auto Farm Level", "AutoFarmLevel")
    CreateToggle("2. Double Hit / Attack", "DoubleHit")
    CreateToggle("3. Auto Dungeon", "AutoDungeon")
    CreateToggle("4. Auto Events", "AutoEvents")
    CreateToggle("5. Auto Boss Farming", "AutoBoss")
    CreateToggle("6. Auto Skills (Z/X/C/V/B)", "AutoSkills")
    CreateToggle("7. Auto Add All (Stats)", "AutoStats")

    local statCycleBtn = Instance.new("TextButton")
    statCycleBtn.Size = UDim2.new(1, -6, 0, 32)
    statCycleBtn.BackgroundColor3 = Color3.fromRGB(48, 48, 62)
    statCycleBtn.TextColor3 = Color3.fromRGB(235, 180, 45)
    statCycleBtn.Font = Enum.Font.Gotham
    statCycleBtn.TextSize = 12
    statCycleBtn.Text = "Chỉ số ưu tiên: " .. HubConfig.StatList[HubState.SelectedStatIndex] .. " (Bấm để đổi)"
    statCycleBtn.Parent = scroll
    Instance.new("UICorner", statCycleBtn).CornerRadius = UDim.new(0, 6)

    statCycleBtn.MouseButton1Click:Connect(function()
        HubState.SelectedStatIndex = (HubState.SelectedStatIndex % #HubConfig.StatList) + 1
        statCycleBtn.Text = "Chỉ số ưu tiên: " .. HubConfig.StatList[HubState.SelectedStatIndex] .. " (Bấm để đổi)"
    end)

    CreateToggle("8. Unlock Sea", "UnlockSea", TriggerUnlockSea)
    CreateToggle("9. Sea Beast Race", "SeaBeastRace")

    verifyBtn.MouseButton1Click:Connect(function()
        if keyInput.Text == HubConfig.ValidKey then
            HubState.Unlocked = true
            statusLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
            statusLabel.Text = "Xác thực thành công!"
            task.wait(0.35)
            keyFrame.Visible = false
            mainFrame.Visible = true
        else
            statusLabel.TextColor3 = Color3.fromRGB(235, 80, 80)
            statusLabel.Text = "Sai Key! Nhập: WUKONG-2026-KL"
        end
    end)

    minBtn.MouseButton1Click:Connect(function()
        HubState.Minimized = not HubState.Minimized
        scroll.Visible = not HubState.Minimized
        mainFrame.Size = if HubState.Minimized then UDim2.new(0, 340, 0, 40) else UDim2.new(0, 340, 0, 415)
    end)

    closeBtn.MouseButton1Click:Connect(function()
        for k in pairs(HubState.Flags) do HubState.Flags[k] = false end
        if activeTween then activeTween:Cancel() end
        for _, conn in ipairs(HubState.Connections) do conn:Disconnect() end
        screenGui:Destroy()
    end)
end

-- ============================================================================
-- 5. VÒNG LẶP ĐIỀU PHỐI TRUNG TÂM
-- ============================================================================
BuildHubUI()

table.insert(HubState.Connections, RunService.Heartbeat:Connect(function()
    if not HubState.Unlocked then return end
    StepAutoBoss()
    StepAutoFarmLevel()
    StepAutoDungeon()
    StepAutoEvents()
    StepAutoSkills()
    StepAutoStats()
    StepSeaBeastRace()
end))
