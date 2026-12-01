--!strict
--[[
    TÊN FILE: WukongHub_Client.lua
    PHIÊN BẢN: Audited & Patched (Anti-Jitter Tween + PlatformStand Lock + Dynamic Mobile M1 + Quest Anti-Softlock)
    KEY MẶC ĐỊNH: WUKONG-2026-KL
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")

local VirtualUser: any = nil
pcall(function() VirtualUser = game:GetService("VirtualUser") end)

local VirtualInputManager: any = nil
pcall(function() VirtualInputManager = game:GetService("VirtualInputManager") end)

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ============================================================================
-- 1. CẤU HÌNH, DANH SÁCH CODE & BẢNG NHIỆM VỤ THEO CẤP ĐỘ
-- ============================================================================
local HubConfig = {
    ValidKey = "WUKONG-2026-KL",
    TweenSpeed = 220,
    SafeSkyAltitude = 180,
    MinWaterFloorY = 14,
    HoverPresets = { 10, 12, 15, 18 },
    SeaBeastOffset = CFrame.new(0, 26, 14),
    SkillKeys = { "Z", "X", "C", "V", "B" },
    StatList = { "Melee", "Defense", "Sword", "Fruit" },
    WeaponModes = { "Đang cầm", "Fruit", "Sword", "Melee" },
    PromoCodes = {
        "4BVISITS",
        "HALLOWEENRESET",
        "PITYSYSTEM",
        "MYTHICALDRAGON",
        "TRADE8SLOTS",
        "LEGACYISLAND",
        "MOBILEFIXED",
        "<3LEEPUNGG",
        "WELCOMETOKINGLEGACY",
        "FREESTATSRESET",
        "2MFAV",
        "DragonColorRefund",
        "DinoxLive",
        "Peodiz",
        "SKGames",
        "RainbowDragon",
        "UPDATE11PART1",
    },
}

export type QuestEntry = {
    MinLevel: number,
    MaxLevel: number,
    QuestName: string,
    MobName: string,
    NPCName: string,
}

local QuestDatabase: { QuestEntry } = {
    { MinLevel = 1,    MaxLevel = 9,    QuestName = "Soldier [Lv. 1]",           MobName = "Soldier",          NPCName = "QuestGiver_1" },
    { MinLevel = 10,   MaxLevel = 29,   QuestName = "Clown Pirate [Lv. 10]",     MobName = "Clown Pirate",     NPCName = "QuestGiver_2" },
    { MinLevel = 30,   MaxLevel = 49,   QuestName = "Smoky [Lv. 30]",            MobName = "Smoky",            NPCName = "QuestGiver_3" },
    { MinLevel = 50,   MaxLevel = 74,   QuestName = "Tashi [Lv. 50]",            MobName = "Tashi",            NPCName = "QuestGiver_4" },
    { MinLevel = 75,   MaxLevel = 99,   QuestName = "Clown Swordman [Lv. 75]",   MobName = "Clown Swordman",   NPCName = "QuestGiver_5" },
    { MinLevel = 100,  MaxLevel = 149,  QuestName = "The Clown [Lv. 100]",       MobName = "The Clown",       NPCName = "QuestGiver_6" },
    { MinLevel = 150,  MaxLevel = 199,  QuestName = "Commander [Lv. 150]",       MobName = "Commander",       NPCName = "QuestGiver_7" },
    { MinLevel = 200,  MaxLevel = 299,  QuestName = "Captain [Lv. 200]",         MobName = "Captain",         NPCName = "QuestGiver_8" },
    { MinLevel = 300,  MaxLevel = 399,  QuestName = "Desert Thief [Lv. 300]",    MobName = "Desert Thief",     NPCName = "QuestGiver_9" },
    { MinLevel = 400,  MaxLevel = 524,  QuestName = "Snow Soldier [Lv. 400]",    MobName = "Snow Soldier",     NPCName = "QuestGiver_10" },
    { MinLevel = 525,  MaxLevel = 699,  QuestName = "Heavy Guard [Lv. 525]",     MobName = "Heavy Guard",      NPCName = "QuestGiver_11" },
    { MinLevel = 700,  MaxLevel = 899,  QuestName = "Sky Soldier [Lv. 700]",     MobName = "Sky Soldier",      NPCName = "QuestGiver_12" },
    { MinLevel = 900,  MaxLevel = 1199, QuestName = "Ball Man [Lv. 900]",        MobName = "Ball Man",         NPCName = "QuestGiver_13" },
    { MinLevel = 1200, MaxLevel = 1499, QuestName = "Rumble Man [Lv. 1200]",     MobName = "Rumble Man",       NPCName = "QuestGiver_14" },
    { MinLevel = 1500, MaxLevel = 1849, QuestName = "Soldier Fishman [Lv. 1500]",MobName = "Soldier Fishman",  NPCName = "QuestGiver_15" },
    { MinLevel = 1850, MaxLevel = 2249, QuestName = "Karate Fishman [Lv. 1850]", MobName = "Karate Fishman",   NPCName = "QuestGiver_16" },
    { MinLevel = 2250, MaxLevel = 2749, QuestName = "Beast Pirate [Lv. 2250]",   MobName = "Beast Pirate",     NPCName = "QuestGiver_17" },
    { MinLevel = 2750, MaxLevel = 3299, QuestName = "Skull Pirate [Lv. 2750]",   MobName = "Skull Pirate",     NPCName = "QuestGiver_18" },
    { MinLevel = 3300, MaxLevel = 3999, QuestName = "Floresco Pirate [Lv. 3300]",MobName = "Floresco Pirate",  NPCName = "QuestGiver_19" },
    { MinLevel = 4000, MaxLevel = 9999, QuestName = "Dead Troupe [Lv. 4000]",    MobName = "Dead Troupe",      NPCName = "QuestGiver_20" },
}

local HubState = {
    Unlocked = false,
    MenuVisible = true,
    ActiveTab = "Farm",
    SelectedStat = "Fruit",
    WeaponModeIndex = 1,
    HoverPresetIndex = 2,
    SafeHoverHeight = 12,
    IsRedeemingCodes = false,
    CodeStatusText = "Sẵn sàng nhập 17 mã quà tặng",
    FixLagStatusText = "Chưa kích hoạt tối ưu đồ họa",
    FlightPhaseText = "Chờ lệnh",
    LastAcceptedQuestName = "",
    QuestAttemptCount = 0,
    Flags = {
        AutoFarmLevel = false,
        AutoQuest = true,
        AvoidSea = true,
        DoubleHit = false,
        AutoDungeon = false,
        AutoEvents = false,
        AutoBoss = false,
        AutoSkills = false,
        AutoStats = false,
        UnlockSea = false,
        SeaBeastRace = false,
        FixLag = false,
    },
    Connections = {} :: { RBXScriptConnection },
    SkillCooldowns = {} :: { [string]: number },
}

-- ============================================================================
-- 2. HÀM TIỆN ÍCH, DỮ LIỆU LEVEL & CHUẨN HÓA TÊN QUÁI
-- ============================================================================
local function TrimString(str: string): string
    return string.match(str, "^%s*(.-)%s*$") or ""
end

local function GetRemote(name: string): RemoteEvent?
    local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
    if remotesFolder then
        local r = remotesFolder:FindFirstChild(name)
        if r and r:IsA("RemoteEvent") then return r end
    end
    local fallback = ReplicatedStorage:FindFirstChild(name, true)
    return if fallback and fallback:IsA("RemoteEvent") then fallback else nil
end

local function NormalizeMobName(rawName: string): string
    local cleaned = string.gsub(rawName, "%s*%[.-%]", "")
    cleaned = string.gsub(cleaned, "%s*%(.-%)", "")
    cleaned = string.gsub(cleaned, "_", " ")
    return string.lower(TrimString(cleaned))
end

local function IsExactMobMatch(instanceName: string, targetMobName: string): boolean
    local normInst = NormalizeMobName(instanceName)
    local normTarget = NormalizeMobName(targetMobName)
    return normInst == normTarget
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

local function GetQuestForCurrentLevel(): QuestEntry
    local lvl = GetCurrentLevel()
    local chosen = QuestDatabase[1]
    for _, q in ipairs(QuestDatabase) do
        if lvl >= q.MinLevel and lvl <= q.MaxLevel then
            chosen = q
            break
        end
    end
    return chosen
end

-- ============================================================================
-- 3. ĐỘNG CƠ DI CHUYỂN MƯỢT (ANTI-JITTER TWEEN & PLATFORMSTAND LOCK)
-- ============================================================================
local activeTween: Tween? = nil
local isTweenPlaying = false
local lastTweenDest: Vector3? = nil

local function SetFlightPhysicsLock(enabled: boolean)
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?

    if hum then
        hum.PlatformStand = enabled
    end
    if hrp and enabled then
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end
end

local function StopAllFlight()
    if activeTween then
        activeTween:Cancel()
        activeTween = nil
    end
    isTweenPlaying = false
    lastTweenDest = nil
    HubState.FlightPhaseText = "Chờ lệnh"
    SetFlightPhysicsLock(false)
end

local function RunTweenStep(hrp: BasePart, destCFrame: CFrame)
    local dist = (hrp.Position - destCFrame.Position).Magnitude
    if dist < 4 then
        if activeTween then
            activeTween:Cancel()
            activeTween = nil
        end
        isTweenPlaying = false
        lastTweenDest = destCFrame.Position
        hrp.CFrame = destCFrame
        return
    end

    -- Không hủy và tạo lại Tween liên tục nếu đích đến không dịch chuyển đáng kể (tránh giật 60Hz)
    if isTweenPlaying and activeTween and lastTweenDest then
        if (lastTweenDest - destCFrame.Position).Magnitude < 3.5 then
            return
        end
    end

    if activeTween then
        activeTween:Cancel()
    end

    lastTweenDest = destCFrame.Position
    local duration = math.clamp(dist / HubConfig.TweenSpeed, 0.06, 3.5)
    local tween = TweenService:Create(hrp, TweenInfo.new(duration, Enum.EasingStyle.Linear), { CFrame = destCFrame })
    activeTween = tween
    isTweenPlaying = true

    tween.Completed:Connect(function()
        if activeTween == tween then
            isTweenPlaying = false
        end
    end)
    tween:Play()
end

local function SmoothMoveTo(targetCFrame: CFrame, avoidWater: boolean?)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hum or not hrp or hum.Health <= 0 then
        StopAllFlight()
        return
    end

    SetFlightPhysicsLock(true)

    local useSeaAvoidance = if avoidWater ~= nil then avoidWater else HubState.Flags.AvoidSea
    local curPos = hrp.Position
    local destPos = targetCFrame.Position

    if useSeaAvoidance then
        local horizontalDist = Vector3.new(destPos.X - curPos.X, 0, destPos.Z - curPos.Z).Magnitude
        local safeSkyY = math.max(HubConfig.SafeSkyAltitude, destPos.Y + 45)

        if horizontalDist > 90 then
            if curPos.Y < safeSkyY - 12 then
                HubState.FlightPhaseText = "Cất cánh né biển"
                RunTweenStep(hrp, CFrame.new(curPos.X, safeSkyY, curPos.Z))
                return
            else
                HubState.FlightPhaseText = "Bay cao qua biển"
                RunTweenStep(hrp, CFrame.new(destPos.X, safeSkyY, destPos.Z))
                return
            end
        end

        if destPos.Y < HubConfig.MinWaterFloorY and not HubState.Flags.SeaBeastRace then
            destPos = Vector3.new(destPos.X, HubConfig.MinWaterFloorY, destPos.Z)
            targetCFrame = CFrame.new(destPos) * (targetCFrame - targetCFrame.Position)
        end
    end

    HubState.FlightPhaseText = "Tiếp cận mục tiêu"
    RunTweenStep(hrp, targetCFrame)
end

-- ============================================================================
-- 4. TRANG BỊ VŨ KHÍ / FRUIT (DRAGON) & TẤN CÔNG M1 TÂM MÀN HÌNH ĐỘNG
-- ============================================================================
local function EquipSelectedWeapon(): Tool?
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or not hum then return nil end

    local mode = HubConfig.WeaponModes[HubState.WeaponModeIndex]
    local equipped = char:FindFirstChildOfClass("Tool")

    if mode == "Đang cầm" and equipped then
        return equipped
    end

    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not backpack then return equipped end

    if equipped then
        local lowerEq = string.lower(equipped.Name)
        if mode == "Fruit" and (string.find(lowerEq, "fruit") or string.find(lowerEq, "dragon") or equipped:GetAttribute("IsFruit") == true) then
            return equipped
        elseif mode == "Sword" and string.find(lowerEq, "sword") then
            return equipped
        elseif mode == "Melee" and (string.find(lowerEq, "combat") or string.find(lowerEq, "melee") or string.find(lowerEq, "style")) then
            return equipped
        end
    end

    local bestTool: Tool? = nil
    for _, item in ipairs(backpack:GetChildren()) do
        if item:IsA("Tool") then
            local lowerName = string.lower(item.Name)
            if mode == "Fruit" then
                if string.find(lowerName, "fruit") or string.find(lowerName, "dragon") or item:GetAttribute("IsFruit") == true then
                    bestTool = item
                    break
                end
            elseif mode == "Sword" then
                if string.find(lowerName, "sword") or string.find(lowerName, "blade") then
                    bestTool = item
                    break
                end
            elseif mode == "Melee" then
                if string.find(lowerName, "combat") or string.find(lowerName, "melee") or string.find(lowerName, "fist") then
                    bestTool = item
                    break
                end
            else
                if string.find(lowerName, "dragon") or string.find(lowerName, "fruit") then
                    bestTool = item
                    break
                elseif not bestTool then
                    bestTool = item
                end
            end
        end
    end

    if bestTool then
        hum:EquipTool(bestTool)
        return bestTool
    end

    return equipped
end

local lastAttackTick = 0
local function TriggerSingleM1(tool: Tool?, target: Model)
    if tool then
        pcall(function() tool:Activate() end)
    end

    -- Tính tâm màn hình động theo độ phân giải thực tế của điện thoại
    local cam = workspace.CurrentCamera
    local center = if cam then cam.ViewportSize / 2 else Vector2.new(400, 200)

    if VirtualUser then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(center)
        end)
    end

    if VirtualInputManager then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 1)
            VirtualInputManager:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 1)
        end)
    end

    local combatRemote = GetRemote("CombatAttack")
    if combatRemote then
        combatRemote:FireServer(target, if tool then tool.Name else "FruitM1")
    end
end

local function PerformAttack(target: Model)
    local now = tick()
    if now - lastAttackTick < 0.14 then return end
    lastAttackTick = now

    local tool = EquipSelectedWeapon()
    TriggerSingleM1(tool, target)

    if HubState.Flags.DoubleHit then
        task.delay(0.06, function()
            if HubState.Flags.DoubleHit and target.Parent then
                TriggerSingleM1(tool, target)
            end
        end)
    end
end

local function GetStrictLevelMob(exactMobName: string?, onlyBoss: boolean): Model?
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
            if not exactMobName and monsterRoot:FindFirstChild("Boss") then
                table.insert(searchFolders, monsterRoot.Boss)
            end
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
                local isBossAttr = mob:GetAttribute("IsBoss") == true

                if mHum and mHrp and mHum.Health > 0 then
                    if not onlyBoss and isBossAttr and exactMobName then
                        continue
                    end

                    local okName = (not exactMobName) or IsExactMobMatch(mob.Name, exactMobName)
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

-- ============================================================================
-- 5. HỆ THỐNG NHẬN NHIỆM VỤ ĐA GIAO THỨC (CHỐNG KẸT SOFT-LOCK)
-- ============================================================================
local function FindQuestNPC(questEntry: QuestEntry): Model?
    local searchRoots: { Instance } = {}
    for _, folderName in ipairs({ "QuestNPCs", "NPC", "NPCs" }) do
        local f = workspace:FindFirstChild(folderName)
        if f then table.insert(searchRoots, f) end
    end

    local levelTag = "lv. " .. tostring(questEntry.MinLevel)
    local levelTagAlt = "lv." .. tostring(questEntry.MinLevel)
    local normMob = NormalizeMobName(questEntry.MobName)

    for _, root in ipairs(searchRoots) do
        local exact = root:FindFirstChild(questEntry.NPCName)
        if exact and exact:IsA("Model") then return exact end

        for _, npc in ipairs(root:GetChildren()) do
            if npc:IsA("Model") then
                local qAttr = tostring(npc:GetAttribute("QuestName") or "")
                local combined = string.lower(npc.Name .. " " .. qAttr)
                if string.find(combined, levelTag, 1, true)
                    or string.find(combined, levelTagAlt, 1, true)
                    or NormalizeMobName(npc.Name) == normMob
                    or string.find(combined, normMob, 1, true) then
                    return npc
                end
            end
        end
    end

    for _, obj in ipairs(workspace:GetChildren()) do
        if obj:IsA("Model") and obj ~= LocalPlayer.Character then
            local lowerObj = string.lower(obj.Name)
            if (string.find(lowerObj, "quest", 1, true) or string.find(lowerObj, "giver", 1, true))
                and (string.find(lowerObj, levelTag, 1, true) or string.find(lowerObj, normMob, 1, true)) then
                return obj
            end
        end
    end

    return nil
end

local function HasActiveMatchingQuest(questEntry: QuestEntry): boolean
    local normMob = NormalizeMobName(questEntry.MobName)
    -- Xử lý trường hợp tên số nhiều trong UI (ví dụ: "desert thief" -> "desert thie")
    local stemMob = if #normMob > 4 then string.sub(normMob, 1, #normMob - 1) else normMob

    for _, gui in ipairs(PlayerGui:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled and gui.Name ~= "WukongHub_UI" then
            local lowerGuiName = string.lower(gui.Name)
            for _, desc in ipairs(gui:GetDescendants()) do
                if desc:IsA("TextLabel") and desc.Visible and desc.Text ~= "" then
                    local lowerText = string.lower(desc.Text)
                    local isQuestContext = string.find(lowerGuiName, "quest", 1, true) ~= nil
                        or string.find(lowerText, "quest", 1, true) ~= nil
                        or string.find(lowerText, "nhiệm vụ", 1, true) ~= nil
                        or string.find(lowerText, "defeat", 1, true) ~= nil
                        or string.find(lowerText, "%d+%s*/%s*%d+") ~= nil

                    if isQuestContext and (string.find(lowerText, normMob, 1, true) or string.find(lowerText, stemMob, 1, true)) then
                        return true
                    end
                end
            end
        end
    end

    local questValFolder = LocalPlayer:FindFirstChild("Quest") or LocalPlayer:FindFirstChild("QuestData")
    if questValFolder then
        for _, v in ipairs(questValFolder:GetDescendants()) do
            if v:IsA("StringValue") then
                local lowVal = string.lower(v.Value)
                if string.find(lowVal, normMob, 1, true) or string.find(lowVal, stemMob, 1, true) then
                    return true
                end
            end
        end
    end

    return false
end

local function InvokeExecutorHelper(fnName: string, arg: any)
    local env: any = getfenv()
    if type(env[fnName]) == "function" then
        pcall(function() env[fnName](arg) end)
        return
    end
    if type(env.getgenv) == "function" then
        local ok, g = pcall(env.getgenv)
        if ok and type(g) == "table" and type(g[fnName]) == "function" then
            pcall(function() g[fnName](arg) end)
        end
    end
end

local function TriggerAcceptQuest(npc: Model, questEntry: QuestEntry)
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            local lowerName = string.lower(obj.Name)
            if string.find(lowerName, "quest", 1, true) or string.find(lowerName, "mission", 1, true) then
                pcall(function() obj:FireServer("AcceptQuest", questEntry.QuestName) end)
                pcall(function() obj:FireServer(questEntry.QuestName) end)
            end
        elseif obj:IsA("RemoteFunction") then
            local lowerName = string.lower(obj.Name)
            if string.find(lowerName, "quest", 1, true) or string.find(lowerName, "mission", 1, true) then
                task.spawn(function()
                    pcall(function() (obj :: RemoteFunction):InvokeServer("AcceptQuest", questEntry.QuestName) end)
                end)
            end
        end
    end

    local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt then
        InvokeExecutorHelper("fireproximityprompt", prompt)
    end

    local clickDet = npc:FindFirstChildWhichIsA("ClickDetector", true)
    if clickDet then
        InvokeExecutorHelper("fireclickdetector", clickDet)
    end

    for _, gui in ipairs(PlayerGui:GetDescendants()) do
        if gui:IsA("TextButton") and gui.Visible then
            local btnText = TrimString(string.lower(gui.Text))
            if btnText == "accept" or btnText == "yes" or btnText == "confirm" or btnText == "nhận" then
                InvokeExecutorHelper("firesignal", gui.MouseButton1Click)
            end
        end
    end
end

local lastQuestTick = 0
local function ProcessAutoQuest(): (boolean, string, Model?)
    local chosen = GetQuestForCurrentLevel()
    local npc = FindQuestNPC(chosen)

    if HasActiveMatchingQuest(chosen) then
        HubState.QuestAttemptCount = 0
        return true, chosen.MobName, npc
    end

    if HubState.LastAcceptedQuestName ~= "" and HubState.LastAcceptedQuestName ~= chosen.QuestName then
        local qRem = GetRemote("QuestRemote")
        if qRem then
            pcall(function() qRem:FireServer("CancelQuest") end)
        end
        HubState.LastAcceptedQuestName = ""
        HubState.QuestAttemptCount = 0
    end

    -- Nếu đã thử nhận 4 lần tại NPC nhưng game không mở Quest (ví dụ vượt cấp map thử nghiệm) -> bỏ qua nhận Quest để tiếp tục Farm
    if HubState.QuestAttemptCount >= 4 then
        return true, chosen.MobName, npc
    end

    if npc then
        local npcPart = npc.PrimaryPart or npc:FindFirstChild("HumanoidRootPart") :: BasePart? or npc:FindFirstChildWhichIsA("BasePart")
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?

        if npcPart and hrp then
            local dist = (hrp.Position - npcPart.Position).Magnitude
            if dist > 10 then
                SmoothMoveTo(npcPart.CFrame * CFrame.new(0, 2, -5), true)
                return false, chosen.MobName, npc
            else
                if tick() - lastQuestTick >= 0.8 then
                    lastQuestTick = tick()
                    HubState.LastAcceptedQuestName = chosen.QuestName
                    HubState.QuestAttemptCount += 1
                    TriggerAcceptQuest(npc, chosen)
                end
                return false, chosen.MobName, npc
            end
        end
    end

    return true, chosen.MobName, nil
end

-- ============================================================================
-- 6. AUTO FARM LEVEL (KHÓA BÃI LEVEL & GIỮ KHOẢNG CÁCH AN TOÀN)
-- ============================================================================
local function GetSafeHoverCFrame(targetPart: BasePart, hoverHeight: number): CFrame
    local hoverPos = targetPart.Position + Vector3.new(0, hoverHeight, 0)
    return CFrame.lookAt(hoverPos, targetPart.Position)
end

local function StepAutoFarmLevel()
    local chosen = GetQuestForCurrentLevel()
    local targetMobName = chosen.MobName
    local campNpc: Model? = nil

    if HubState.Flags.AutoQuest then
        local questReady, mobName, foundNpc = ProcessAutoQuest()
        campNpc = foundNpc
        if not questReady then return end
        targetMobName = mobName
    else
        campNpc = FindQuestNPC(chosen)
    end

    local mob = GetStrictLevelMob(targetMobName, false)
    if mob then
        local mHrp = mob:FindFirstChild("HumanoidRootPart") :: BasePart?
        if mHrp then
            local safeCFrame = GetSafeHoverCFrame(mHrp, HubState.SafeHoverHeight)
            SmoothMoveTo(safeCFrame, true)

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
            if hrp and (hrp.Position - safeCFrame.Position).Magnitude <= 14 then
                PerformAttack(mob)
            end
        end
    else
        if campNpc then
            local anchorPart = campNpc.PrimaryPart or campNpc:FindFirstChild("HumanoidRootPart") :: BasePart? or campNpc:FindFirstChildWhichIsA("BasePart")
            if anchorPart then
                SmoothMoveTo(CFrame.new(anchorPart.Position + Vector3.new(0, HubState.SafeHoverHeight + 4, 0)), true)
            end
        end
    end
end

-- ============================================================================
-- 7. TỰ NHẬP FULL 17 CODE & SIÊU FIX LAG (BẢO VỆ VẬT PHẨM & QUÁI)
-- ============================================================================
local function FindCodeRemotes(): { Instance }
    local found: { Instance } = {}
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
            local lowerName = string.lower(obj.Name)
            if string.find(lowerName, "code") or string.find(lowerName, "redeem") or string.find(lowerName, "promo") or string.find(lowerName, "gift") then
                table.insert(found, obj)
            end
        end
    end
    return found
end

local function FindCodeUITextBox(): TextBox?
    for _, gui in ipairs(PlayerGui:GetDescendants()) do
        if gui:IsA("TextBox") and gui.Name ~= "KeyInputBox" then
            local combined = string.lower(gui.Name .. " " .. gui.PlaceholderText)
            if string.find(combined, "code") or string.find(combined, "twitter") or string.find(combined, "redeem") then
                return gui
            end
        end
    end
    return nil
end

local function RunAutoRedeemFullCodes()
    if HubState.IsRedeemingCodes then return end
    HubState.IsRedeemingCodes = true

    task.spawn(function()
        local remotes = FindCodeRemotes()
        local codeBox = FindCodeUITextBox()
        local total = #HubConfig.PromoCodes

        for idx, codeStr in ipairs(HubConfig.PromoCodes) do
            HubState.CodeStatusText = string.format("Đang nhập (%d/%d): %s", idx, total, codeStr)

            for _, rem in ipairs(remotes) do
                if rem:IsA("RemoteEvent") then
                    pcall(function() rem:FireServer(codeStr) end)
                elseif rem:IsA("RemoteFunction") then
                    task.spawn(function()
                        pcall(function() (rem :: RemoteFunction):InvokeServer(codeStr) end)
                    end)
                end
            end

            if codeBox and codeBox.Parent then
                pcall(function()
                    codeBox.Text = codeStr
                    codeBox:CaptureFocus()
                    task.wait(0.05)
                    codeBox:ReleaseFocus(true)
                end)
            end

            task.wait(0.35)
        end

        HubState.CodeStatusText = string.format("Hoàn tất gửi %d/%d mã code!", total, total)
        HubState.IsRedeemingCodes = false
    end)
end

local function IsProtectedGameplayEntity(inst: Instance): boolean
    local char = LocalPlayer.Character
    if char and (inst == char or inst:IsDescendantOf(char)) then
        return true
    end

    -- Không ẩn các Tool hoặc Trái ác quỷ rơi trên bản đồ
    if inst:IsA("Tool") or inst:FindFirstAncestorOfClass("Tool") then
        return true
    end

    local protectedRoots = {
        workspace:FindFirstChild("Monster"),
        workspace:FindFirstChild("Enemies"),
        workspace:FindFirstChild("QuestNPCs"),
        workspace:FindFirstChild("NPC"),
        workspace:FindFirstChild("NPCs"),
        workspace:FindFirstChild("Dungeon"),
        workspace:FindFirstChild("Events"),
        workspace:FindFirstChild("SeaEvents"),
        workspace:FindFirstChild("SeaPortal"),
    }

    for _, root in ipairs(protectedRoots) do
        if root and (inst == root or inst:IsDescendantOf(root)) then
            return true
        end
    end

    if inst.Name == "HumanoidRootPart" or inst:IsA("Humanoid") then
        return true
    end

    return false
end

local function OptimizeSingleInstance(inst: Instance)
    if IsProtectedGameplayEntity(inst) then return end

    if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke")
        or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Beam") then
        (inst :: any).Enabled = false
        return
    end

    if inst:IsA("Decal") or inst:IsA("Texture") then
        inst.Transparency = 1
        return
    end

    if inst:IsA("Light") then
        inst.Enabled = false
        return
    end

    if inst:IsA("BasePart") then
        inst.Material = Enum.Material.SmoothPlastic
        inst.CastShadow = false
        inst.Reflectance = 0
        if not inst.CanCollide and inst.Name ~= "Baseplate" then
            inst.Transparency = 1
        end
    end
end

local fixLagConnection: RBXScriptConnection? = nil
local function EnableSuperFixLag()
    HubState.Flags.FixLag = true
    HubState.FixLagStatusText = "Đang dọn hiệu ứng & tối ưu FPS..."

    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("PostEffect") then eff.Enabled = false end
        end
    end)

    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0
            terrain.Decoration = false
        end
    end)

    task.spawn(function()
        local allObjects = workspace:GetDescendants()
        local total = #allObjects
        for i, obj in ipairs(allObjects) do
            OptimizeSingleInstance(obj)
            if i % 350 == 0 then task.wait() end
        end
        HubState.FixLagStatusText = string.format("Đã tối ưu %d đối tượng (Farm an toàn)", total)
    end)

    if not fixLagConnection then
        fixLagConnection = workspace.DescendantAdded:Connect(function(newObj)
            if HubState.Flags.FixLag then
                OptimizeSingleInstance(newObj)
            end
        end)
        table.insert(HubState.Connections, fixLagConnection)
    end
end

-- ============================================================================
-- 8. CÁC TÍNH NĂNG BOSS, DUNGEON, SEA & SINGLE-STAT
-- ============================================================================
local function StepAutoDungeon()
    local dungeonFolder = workspace:FindFirstChild("Dungeon")
    if not dungeonFolder then return end
    local portal = dungeonFolder:FindFirstChild("NextPortal") :: BasePart?
    if portal then
        SmoothMoveTo(portal.CFrame + Vector3.new(0, 3, 0), false)
    end
end

local lastEventTick = 0
local function StepAutoEvents()
    local eventsFolder = workspace:FindFirstChild("Events")
    if not eventsFolder then return end

    for _, ev in ipairs(eventsFolder:GetChildren()) do
        local part = if ev:IsA("BasePart") then ev else ev:FindFirstChildWhichIsA("BasePart")
        if part then
            SmoothMoveTo(part.CFrame + Vector3.new(0, 4, 0), true)
            if tick() - lastEventTick >= 1.5 then
                lastEventTick = tick()
                local eventRemote = GetRemote("CollectEvent")
                if eventRemote then eventRemote:FireServer(ev.Name) end
            end
            break
        end
    end
end

local function StepAutoBoss()
    local boss = GetStrictLevelMob(nil, true)
    if boss then
        local bHrp = boss:FindFirstChild("HumanoidRootPart") :: BasePart?
        if bHrp then
            local angle = tick() * 2.5
            local hoverPos = bHrp.Position + Vector3.new(math.cos(angle) * 14, HubState.SafeHoverHeight + 2, math.sin(angle) * 14)
            local orbitCFrame = CFrame.lookAt(hoverPos, bHrp.Position)
            SmoothMoveTo(orbitCFrame, true)

            local char = LocalPlayer.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
            if hrp and (hrp.Position - hoverPos).Magnitude <= 16 then
                PerformAttack(boss)
            end
        end
    end
end

local function StepSeaBeastRace()
    local seaFolder = workspace:FindFirstChild("SeaEvents")
    local seaBeast = seaFolder and seaFolder:FindFirstChild("SeaBeast") :: Model?
    if seaBeast then
        local sbPart = seaBeast:FindFirstChild("HumanoidRootPart") :: BasePart?
        if sbPart then
            SmoothMoveTo(sbPart.CFrame * HubConfig.SeaBeastOffset, false)
            PerformAttack(seaBeast)
        end
    end
end

local function StepAutoSkills()
    if not HubState.Flags.AutoSkills then return end
    local target: Model? = nil

    if HubState.Flags.SeaBeastRace then
        local seaFolder = workspace:FindFirstChild("SeaEvents")
        target = seaFolder and seaFolder:FindFirstChild("SeaBeast") :: Model?
    elseif HubState.Flags.AutoBoss then
        target = GetStrictLevelMob(nil, true)
    else
        local chosen = GetQuestForCurrentLevel()
        target = GetStrictLevelMob(chosen.MobName, false)
    end

    if not target then return end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?
    local tHrp = target:FindFirstChild("HumanoidRootPart") :: BasePart?
    if not hrp or not tHrp then return end

    if (hrp.Position - tHrp.Position).Magnitude <= 45 then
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

local lastStatTick = 0
local function AllocatePointsToSelectedStat(pointsToSpend: number)
    local statRemote = GetRemote("AddStat")
    if statRemote and pointsToSpend > 0 then
        statRemote:FireServer(HubState.SelectedStat, pointsToSpend)
    end
end

local function StepAutoStats()
    if not HubState.Flags.AutoStats then return end
    if tick() - lastStatTick < 0.2 then return end
    lastStatTick = tick()

    local pStats = LocalPlayer:FindFirstChild("PlayerStats")
    local points = pStats and pStats:FindFirstChild("Points") :: IntValue?
    if points and points.Value > 0 then
        AllocatePointsToSelectedStat(1)
    end
end

local function TriggerUnlockSea()
    local seaRemote = GetRemote("UnlockSeaRequest")
    if seaRemote then seaRemote:FireServer(GetCurrentLevel()) end
    local seaPortal = workspace:FindFirstChild("SeaPortal") :: BasePart?
    if seaPortal then
        SmoothMoveTo(seaPortal.CFrame + Vector3.new(0, 4, 0), true)
    end
end

-- ============================================================================
-- 9. GIAO DIỆN NGANG RỘNG TỐI ƯU ĐIỆN THOẠI (520 x 275)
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
    screenGui.IgnoreGuiInset = true
    screenGui.Parent = PlayerGui

    local mobileTogglePill = Instance.new("TextButton")
    mobileTogglePill.Name = "MobileTogglePill"
    mobileTogglePill.Size = UDim2.new(0, 88, 0, 34)
    mobileTogglePill.Position = UDim2.new(0, 14, 0, 52)
    mobileTogglePill.BackgroundColor3 = Color3.fromRGB(24, 24, 32)
    mobileTogglePill.TextColor3 = Color3.fromRGB(235, 180, 45)
    mobileTogglePill.Font = Enum.Font.GothamBold
    mobileTogglePill.TextSize = 13
    mobileTogglePill.Text = "WK MENU"
    mobileTogglePill.Visible = false
    mobileTogglePill.Parent = screenGui
    Instance.new("UICorner", mobileTogglePill).CornerRadius = UDim.new(0, 17)
    local pillStroke = Instance.new("UIStroke", mobileTogglePill)
    pillStroke.Color = Color3.fromRGB(235, 180, 45)
    pillStroke.Thickness = 1.5

    local keyFrame = Instance.new("Frame")
    keyFrame.Size = UDim2.new(0, 340, 0, 165)
    keyFrame.Position = UDim2.new(0.5, -170, 0.5, -82)
    keyFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    keyFrame.Parent = screenGui
    Instance.new("UICorner", keyFrame).CornerRadius = UDim.new(0, 10)
    local ks = Instance.new("UIStroke", keyFrame)
    ks.Color = Color3.fromRGB(235, 180, 45)
    ks.Thickness = 1.5

    local keyTitle = Instance.new("TextLabel")
    keyTitle.Size = UDim2.new(1, 0, 0, 36)
    keyTitle.BackgroundTransparency = 1
    keyTitle.Text = "WUKONG HUB MOBILE - KEY SYSTEM"
    keyTitle.TextColor3 = Color3.fromRGB(235, 180, 45)
    keyTitle.Font = Enum.Font.GothamBold
    keyTitle.TextSize = 14
    keyTitle.Parent = keyFrame

    local keyInput = Instance.new("TextBox")
    keyInput.Name = "KeyInputBox"
    keyInput.Size = UDim2.new(0.88, 0, 0, 36)
    keyInput.Position = UDim2.new(0.06, 0, 0.27, 0)
    keyInput.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
    keyInput.TextColor3 = Color3.new(1, 1, 1)
    keyInput.PlaceholderText = "Nhập Key: WUKONG-2026-KL"
    keyInput.Text = ""
    keyInput.Font = Enum.Font.Gotham
    keyInput.TextSize = 13
    keyInput.Parent = keyFrame
    Instance.new("UICorner", keyInput).CornerRadius = UDim.new(0, 6)

    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.88, 0, 0, 18)
    statusLabel.Position = UDim2.new(0.06, 0, 0.53, 0)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Trạng thái: Chờ xác thực..."
    statusLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 11
    statusLabel.Parent = keyFrame

    local verifyBtn = Instance.new("TextButton")
    verifyBtn.Size = UDim2.new(0.88, 0, 0, 36)
    verifyBtn.Position = UDim2.new(0.06, 0, 0.69, 0)
    verifyBtn.BackgroundColor3 = Color3.fromRGB(235, 180, 45)
    verifyBtn.TextColor3 = Color3.fromRGB(20, 20, 25)
    verifyBtn.Text = "XÁC NHẬN KEY"
    verifyBtn.Font = Enum.Font.GothamBold
    verifyBtn.TextSize = 14
    verifyBtn.Parent = keyFrame
    Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 6)

    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainLandscapeFrame"
    mainFrame.Size = UDim2.new(0, 520, 0, 275)
    mainFrame.Position = UDim2.new(0.5, -260, 0.5, -137)
    mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
    mainFrame.Visible = false
    mainFrame.Parent = screenGui
    Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
    local ms = Instance.new("UIStroke", mainFrame)
    ms.Color = Color3.fromRGB(235, 180, 45)
    ms.Thickness = 1.5

    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 34)
    topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 38)
    topBar.Parent = mainFrame
    Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 10)

    local hubTitle = Instance.new("TextLabel")
    hubTitle.Size = UDim2.new(0.75, 0, 1, 0)
    hubTitle.Position = UDim2.new(0.03, 0, 0, 0)
    hubTitle.BackgroundTransparency = 1
    hubTitle.Text = "WUKONG HUB | King Legacy (Safe Mobile)"
    hubTitle.TextColor3 = Color3.fromRGB(235, 180, 45)
    hubTitle.TextXAlignment = Enum.TextXAlignment.Left
    hubTitle.Font = Enum.Font.GothamBold
    hubTitle.TextSize = 13
    hubTitle.Parent = topBar

    local hideBtn = Instance.new("TextButton")
    hideBtn.Size = UDim2.new(0, 54, 0, 24)
    hideBtn.Position = UDim2.new(1, -92, 0.5, -12)
    hideBtn.BackgroundColor3 = Color3.fromRGB(52, 52, 66)
    hideBtn.Text = "Ẩn"
    hideBtn.TextColor3 = Color3.new(1, 1, 1)
    hideBtn.Font = Enum.Font.GothamBold
    hideBtn.TextSize = 12
    hideBtn.Parent = topBar
    Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 28, 0, 24)
    closeBtn.Position = UDim2.new(1, -34, 0.5, -12)
    closeBtn.BackgroundColor3 = Color3.fromRGB(190, 55, 55)
    closeBtn.Text = "X"
    closeBtn.TextColor3 = Color3.new(1, 1, 1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 12
    closeBtn.Parent = topBar
    Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

    MakeDraggable(keyFrame, keyTitle)
    MakeDraggable(mainFrame, topBar)

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 122, 1, -42)
    sidebar.Position = UDim2.new(0, 8, 0, 38)
    sidebar.BackgroundColor3 = Color3.fromRGB(26, 26, 34)
    sidebar.Parent = mainFrame
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)

    local sideLayout = Instance.new("UIListLayout", sidebar)
    sideLayout.Padding = UDim.new(0, 6)
    sideLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    local sidePad = Instance.new("UIPadding", sidebar)
    sidePad.PaddingTop = UDim.new(0, 8)

    local contentHolder = Instance.new("Frame")
    contentHolder.Size = UDim2.new(1, -142, 1, -42)
    contentHolder.Position = UDim2.new(0, 136, 0, 38)
    contentHolder.BackgroundTransparency = 1
    contentHolder.Parent = mainFrame

    local pages: { [string]: Frame } = {}
    local tabButtons: { [string]: TextButton } = {}

    local function SwitchTab(tabKey: string)
        HubState.ActiveTab = tabKey
        for k, page in pairs(pages) do
            page.Visible = (k == tabKey)
        end
        for k, tBtn in pairs(tabButtons) do
            if k == tabKey then
                tBtn.BackgroundColor3 = Color3.fromRGB(235, 180, 45)
                tBtn.TextColor3 = Color3.fromRGB(20, 20, 26)
            else
                tBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
                tBtn.TextColor3 = Color3.fromRGB(225, 225, 235)
            end
        end
    end

    local function CreateTab(tabKey: string, title: string): Frame
        local tBtn = Instance.new("TextButton")
        tBtn.Size = UDim2.new(0.9, 0, 0, 40)
        tBtn.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
        tBtn.TextColor3 = Color3.fromRGB(225, 225, 235)
        tBtn.Font = Enum.Font.GothamBold
        tBtn.TextSize = 12
        tBtn.Text = title
        tBtn.Parent = sidebar
        Instance.new("UICorner", tBtn).CornerRadius = UDim.new(0, 6)
        tabButtons[tabKey] = tBtn

        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, 0, 1, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.Parent = contentHolder
        pages[tabKey] = page

        tBtn.MouseButton1Click:Connect(function() SwitchTab(tabKey) end)
        return page
    end

    local farmPage = CreateTab("Farm", "Farm & NV")
    local statsPage = CreateTab("Stats", "Nâng 1 Stat")
    local seaPage = CreateTab("Sea", "Dungeon & Sea")
    local miscPage = CreateTab("Misc", "Code & Lag")

    local function CreateGridToggle(parent: Instance, labelText: string, flagKey: string, onTrigger: (() -> ())?)
        local btn = Instance.new("TextButton")
        btn.BackgroundColor3 = if HubState.Flags[flagKey] then Color3.fromRGB(220, 165, 35) else Color3.fromRGB(36, 36, 46)
        btn.TextColor3 = if HubState.Flags[flagKey] then Color3.fromRGB(18, 18, 22) else Color3.fromRGB(230, 230, 235)
        btn.Font = Enum.Font.GothamSemibold
        btn.TextSize = 11
        btn.TextWrapped = true
        btn.Text = labelText .. (if HubState.Flags[flagKey] then " [BẬT]" else " [TẮT]")
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

        btn.MouseButton1Click:Connect(function()
            if onTrigger then
                onTrigger()
                btn.Text = labelText .. " [OK]"
                task.delay(1.2, function()
                    if btn.Parent then btn.Text = labelText .. " [SẴN SÀNG]" end
                end)
                return
            end

            local newState = not HubState.Flags[flagKey]
            HubState.Flags[flagKey] = newState
            if newState then
                btn.BackgroundColor3 = Color3.fromRGB(220, 165, 35)
                btn.TextColor3 = Color3.fromRGB(18, 18, 22)
                btn.Text = labelText .. " [BẬT]"
            else
                btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
                btn.TextColor3 = Color3.fromRGB(230, 230, 235)
                btn.Text = labelText .. " [TẮT]"
                -- Dừng bay ngay lập tức nếu người dùng tắt tính năng di chuyển
                if flagKey == "AutoFarmLevel" or flagKey == "AutoBoss" or flagKey == "AutoDungeon" or flagKey == "AutoEvents" or flagKey == "SeaBeastRace" then
                    StopAllFlight()
                end
            end
        end)
    end

    -- --- TAB 1: FARM, AUTO QUEST LEVEL, NÉ BIỂN & KHOẢNG CÁCH AN TOÀN ---
    local questLiveBar = Instance.new("TextLabel")
    questLiveBar.Size = UDim2.new(1, 0, 0, 22)
    questLiveBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    questLiveBar.TextColor3 = Color3.fromRGB(130, 235, 165)
    questLiveBar.Font = Enum.Font.GothamSemibold
    questLiveBar.TextSize = 11
    questLiveBar.Text = "Lv.1 | Soldier [Lv. 1] | Chờ lệnh"
    questLiveBar.Parent = farmPage
    Instance.new("UICorner", questLiveBar).CornerRadius = UDim.new(0, 5)

    local farmGridHolder = Instance.new("Frame")
    farmGridHolder.Size = UDim2.new(1, 0, 1, -26)
    farmGridHolder.Position = UDim2.new(0, 0, 0, 26)
    farmGridHolder.BackgroundTransparency = 1
    farmGridHolder.Parent = farmPage

    local farmGrid = Instance.new("UIGridLayout", farmGridHolder)
    farmGrid.CellSize = UDim2.new(0.485, 0, 0, 46)
    farmGrid.CellPadding = UDim2.new(0.03, 0, 0, 5)

    CreateGridToggle(farmGridHolder, "Auto Farm Level", "AutoFarmLevel")
    CreateGridToggle(farmGridHolder, "Auto Quest (NV)", "AutoQuest")
    CreateGridToggle(farmGridHolder, "Né Biển (Bay Cao)", "AvoidSea")
    CreateGridToggle(farmGridHolder, "Double Hit (M1 x2)", "DoubleHit")
    CreateGridToggle(farmGridHolder, "Auto Boss Farm", "AutoBoss")
    CreateGridToggle(farmGridHolder, "Auto Skills (Z-B)", "AutoSkills")

    local weaponModeBtn = Instance.new("TextButton")
    weaponModeBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 68)
    weaponModeBtn.TextColor3 = Color3.fromRGB(235, 180, 45)
    weaponModeBtn.Font = Enum.Font.GothamBold
    weaponModeBtn.TextSize = 11
    weaponModeBtn.TextWrapped = true
    weaponModeBtn.Text = "Vũ khí: " .. HubConfig.WeaponModes[HubState.WeaponModeIndex]
    weaponModeBtn.Parent = farmGridHolder
    Instance.new("UICorner", weaponModeBtn).CornerRadius = UDim.new(0, 7)

    weaponModeBtn.MouseButton1Click:Connect(function()
        HubState.WeaponModeIndex = (HubState.WeaponModeIndex % #HubConfig.WeaponModes) + 1
        weaponModeBtn.Text = "Vũ khí: " .. HubConfig.WeaponModes[HubState.WeaponModeIndex]
    end)

    local safeDistBtn = Instance.new("TextButton")
    safeDistBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 68)
    safeDistBtn.TextColor3 = Color3.fromRGB(130, 225, 255)
    safeDistBtn.Font = Enum.Font.GothamBold
    safeDistBtn.TextSize = 11
    safeDistBtn.TextWrapped = true
    safeDistBtn.Text = "Cao an toàn: " .. tostring(HubState.SafeHoverHeight) .. " st"
    safeDistBtn.Parent = farmGridHolder
    Instance.new("UICorner", safeDistBtn).CornerRadius = UDim.new(0, 7)

    safeDistBtn.MouseButton1Click:Connect(function()
        HubState.HoverPresetIndex = (HubState.HoverPresetIndex % #HubConfig.HoverPresets) + 1
        HubState.SafeHoverHeight = HubConfig.HoverPresets[HubState.HoverPresetIndex]
        safeDistBtn.Text = "Cao an toàn: " .. tostring(HubState.SafeHoverHeight) .. " st"
    end)

    -- --- TAB 2: NÂNG STAT VÀO 1 CHỈ SỐ CỤ THỂ ---
    local statHeader = Instance.new("TextLabel")
    statHeader.Size = UDim2.new(1, 0, 0, 24)
    statHeader.BackgroundTransparency = 1
    statHeader.TextColor3 = Color3.fromRGB(235, 180, 45)
    statHeader.Font = Enum.Font.GothamBold
    statHeader.TextSize = 12
    statHeader.TextXAlignment = Enum.TextXAlignment.Left
    statHeader.Text = "Chọn 1 chỉ số duy nhất để cộng điểm:"
    statHeader.Parent = statsPage

    local statChoiceRow = Instance.new("Frame")
    statChoiceRow.Size = UDim2.new(1, 0, 0, 42)
    statChoiceRow.Position = UDim2.new(0, 0, 0, 28)
    statChoiceRow.BackgroundTransparency = 1
    statChoiceRow.Parent = statsPage

    local choiceLayout = Instance.new("UIListLayout", statChoiceRow)
    choiceLayout.FillDirection = Enum.FillDirection.Horizontal
    choiceLayout.Padding = UDim.new(0, 6)

    local statChoiceButtons: { [string]: TextButton } = {}
    local autoSingleStatBtn: TextButton
    local dumpAllStatBtn: TextButton

    local function RefreshStatSelectionUI()
        for _, sName in ipairs(HubConfig.StatList) do
            local b = statChoiceButtons[sName]
            if b then
                if HubState.SelectedStat == sName then
                    b.BackgroundColor3 = Color3.fromRGB(235, 180, 45)
                    b.TextColor3 = Color3.fromRGB(18, 18, 22)
                else
                    b.BackgroundColor3 = Color3.fromRGB(38, 38, 48)
                    b.TextColor3 = Color3.fromRGB(230, 230, 235)
                end
            end
        end
        if autoSingleStatBtn then
            local stateText = if HubState.Flags.AutoStats then "[BẬT]" else "[TẮT]"
            autoSingleStatBtn.Text = "Auto Nâng Vào " .. HubState.SelectedStat .. " : " .. stateText
        end
        if dumpAllStatBtn then
            dumpAllStatBtn.Text = "Dồn Toàn Bộ Điểm Vào " .. HubState.SelectedStat
        end
    end

    for _, statName in ipairs(HubConfig.StatList) do
        local sBtn = Instance.new("TextButton")
        sBtn.Size = UDim2.new(0.235, 0, 1, 0)
        sBtn.Font = Enum.Font.GothamBold
        sBtn.TextSize = 12
        sBtn.Text = statName
        sBtn.Parent = statChoiceRow
        Instance.new("UICorner", sBtn).CornerRadius = UDim.new(0, 6)
        statChoiceButtons[statName] = sBtn

        sBtn.MouseButton1Click:Connect(function()
            HubState.SelectedStat = statName
            RefreshStatSelectionUI()
        end)
    end

    local statLiveInfo = Instance.new("TextLabel")
    statLiveInfo.Size = UDim2.new(1, 0, 0, 24)
    statLiveInfo.Position = UDim2.new(0, 0, 0, 76)
    statLiveInfo.BackgroundTransparency = 1
    statLiveInfo.TextColor3 = Color3.fromRGB(160, 220, 175)
    statLiveInfo.Font = Enum.Font.Gotham
    statLiveInfo.TextSize = 12
    statLiveInfo.TextXAlignment = Enum.TextXAlignment.Left
    statLiveInfo.Text = "Điểm khả dụng: 0 | Đang chọn: Fruit"
    statLiveInfo.Parent = statsPage

    autoSingleStatBtn = Instance.new("TextButton")
    autoSingleStatBtn.Size = UDim2.new(1, 0, 0, 44)
    autoSingleStatBtn.Position = UDim2.new(0, 0, 0, 106)
    autoSingleStatBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
    autoSingleStatBtn.TextColor3 = Color3.fromRGB(230, 230, 235)
    autoSingleStatBtn.Font = Enum.Font.GothamBold
    autoSingleStatBtn.TextSize = 13
    autoSingleStatBtn.Parent = statsPage
    Instance.new("UICorner", autoSingleStatBtn).CornerRadius = UDim.new(0, 7)

    autoSingleStatBtn.MouseButton1Click:Connect(function()
        HubState.Flags.AutoStats = not HubState.Flags.AutoStats
        if HubState.Flags.AutoStats then
            autoSingleStatBtn.BackgroundColor3 = Color3.fromRGB(220, 165, 35)
            autoSingleStatBtn.TextColor3 = Color3.fromRGB(18, 18, 22)
        else
            autoSingleStatBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
            autoSingleStatBtn.TextColor3 = Color3.fromRGB(230, 230, 235)
        end
        RefreshStatSelectionUI()
    end)

    dumpAllStatBtn = Instance.new("TextButton")
    dumpAllStatBtn.Size = UDim2.new(1, 0, 0, 44)
    dumpAllStatBtn.Position = UDim2.new(0, 0, 0, 158)
    dumpAllStatBtn.BackgroundColor3 = Color3.fromRGB(52, 85, 130)
    dumpAllStatBtn.TextColor3 = Color3.new(1, 1, 1)
    dumpAllStatBtn.Font = Enum.Font.GothamBold
    dumpAllStatBtn.TextSize = 13
    dumpAllStatBtn.Parent = statsPage
    Instance.new("UICorner", dumpAllStatBtn).CornerRadius = UDim.new(0, 7)

    dumpAllStatBtn.MouseButton1Click:Connect(function()
        local pStats = LocalPlayer:FindFirstChild("PlayerStats")
        local points = pStats and pStats:FindFirstChild("Points") :: IntValue?
        if points and points.Value > 0 then
            AllocatePointsToSelectedStat(points.Value)
        end
    end)

    RefreshStatSelectionUI()

    -- --- TAB 3: DUNGEON & SEA ---
    local seaGrid = Instance.new("UIGridLayout", seaPage)
    seaGrid.CellSize = UDim2.new(0.485, 0, 0, 58)
    seaGrid.CellPadding = UDim2.new(0.03, 0, 0, 8)

    CreateGridToggle(seaPage, "Auto Dungeon", "AutoDungeon")
    CreateGridToggle(seaPage, "Auto Events", "AutoEvents")
    CreateGridToggle(seaPage, "Sea Beast Race", "SeaBeastRace")
    CreateGridToggle(seaPage, "Unlock Sea", "UnlockSea", TriggerUnlockSea)

    -- --- TAB 4: TỰ NHẬP FULL CODE & SIÊU FIX LAG ---
    local codeTitle = Instance.new("TextLabel")
    codeTitle.Size = UDim2.new(1, 0, 0, 20)
    codeTitle.BackgroundTransparency = 1
    codeTitle.TextColor3 = Color3.fromRGB(235, 180, 45)
    codeTitle.Font = Enum.Font.GothamBold
    codeTitle.TextSize = 12
    codeTitle.TextXAlignment = Enum.TextXAlignment.Left
    codeTitle.Text = "Quà tặng & Tối ưu hiệu năng Mobile:"
    codeTitle.Parent = miscPage

    local redeemAllBtn = Instance.new("TextButton")
    redeemAllBtn.Size = UDim2.new(1, 0, 0, 46)
    redeemAllBtn.Position = UDim2.new(0, 0, 0, 24)
    redeemAllBtn.BackgroundColor3 = Color3.fromRGB(45, 135, 85)
    redeemAllBtn.TextColor3 = Color3.new(1, 1, 1)
    redeemAllBtn.Font = Enum.Font.GothamBold
    redeemAllBtn.TextSize = 13
    redeemAllBtn.Text = "Tự Nhập Full 17 Code (Gems / x2 EXP / Reset)"
    redeemAllBtn.Parent = miscPage
    Instance.new("UICorner", redeemAllBtn).CornerRadius = UDim.new(0, 7)

    local codeLiveLabel = Instance.new("TextLabel")
    codeLiveLabel.Size = UDim2.new(1, 0, 0, 20)
    codeLiveLabel.Position = UDim2.new(0, 0, 0, 73)
    codeLiveLabel.BackgroundTransparency = 1
    codeLiveLabel.TextColor3 = Color3.fromRGB(160, 230, 180)
    codeLiveLabel.Font = Enum.Font.Gotham
    codeLiveLabel.TextSize = 11
    codeLiveLabel.TextXAlignment = Enum.TextXAlignment.Left
    codeLiveLabel.Text = HubState.CodeStatusText
    codeLiveLabel.Parent = miscPage

    redeemAllBtn.MouseButton1Click:Connect(function()
        RunAutoRedeemFullCodes()
    end)

    local fixLagBtn = Instance.new("TextButton")
    fixLagBtn.Size = UDim2.new(1, 0, 0, 46)
    fixLagBtn.Position = UDim2.new(0, 0, 0, 102)
    fixLagBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
    fixLagBtn.TextColor3 = Color3.fromRGB(235, 180, 45)
    fixLagBtn.Font = Enum.Font.GothamBold
    fixLagBtn.TextSize = 13
    fixLagBtn.Text = "Siêu Fix Lag (Xóa VFX & Map - Giữ Farm)"
    fixLagBtn.Parent = miscPage
    Instance.new("UICorner", fixLagBtn).CornerRadius = UDim.new(0, 7)

    local fixLagLiveLabel = Instance.new("TextLabel")
    fixLagLiveLabel.Size = UDim2.new(1, 0, 0, 34)
    fixLagLiveLabel.Position = UDim2.new(0, 0, 0, 152)
    fixLagLiveLabel.BackgroundTransparency = 1
    fixLagLiveLabel.TextColor3 = Color3.fromRGB(185, 190, 205)
    fixLagLiveLabel.Font = Enum.Font.Gotham
    fixLagLiveLabel.TextSize = 11
    fixLagLiveLabel.TextWrapped = true
    fixLagLiveLabel.TextXAlignment = Enum.TextXAlignment.Left
    fixLagLiveLabel.Text = "Xóa hạt hiệu ứng, bóng đổ, sương mù, chi tiết map; giữ nguyên quái, NPC & sàn đứng."
    fixLagLiveLabel.Parent = miscPage

    fixLagBtn.MouseButton1Click:Connect(function()
        if not HubState.Flags.FixLag then
            EnableSuperFixLag()
            fixLagBtn.BackgroundColor3 = Color3.fromRGB(220, 165, 35)
            fixLagBtn.TextColor3 = Color3.fromRGB(18, 18, 22)
            fixLagBtn.Text = "Siêu Fix Lag : [ĐANG BẬT]"
        else
            HubState.Flags.FixLag = false
            HubState.FixLagStatusText = "Đã tạm dừng dọn hiệu ứng mới"
            fixLagBtn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
            fixLagBtn.TextColor3 = Color3.fromRGB(235, 180, 45)
            fixLagBtn.Text = "Siêu Fix Lag : [TẠM DỪNG]"
        end
    end)

    table.insert(HubState.Connections, RunService.RenderStepped:Connect(function()
        if farmPage.Visible then
            local lvl = GetCurrentLevel()
            local q = GetQuestForCurrentLevel()
            local activeFlag = HasActiveMatchingQuest(q)
            local statusStr = if activeFlag then "Đang làm" else "Chờ nhận"
            questLiveBar.Text = string.format("Lv.%d | %s (%s) | %s", lvl, q.QuestName, statusStr, HubState.FlightPhaseText)
        end
        if statsPage.Visible then
            local pStats = LocalPlayer:FindFirstChild("PlayerStats")
            if pStats then
                local pts = pStats:FindFirstChild("Points") :: IntValue?
                local curStat = pStats:FindFirstChild(HubState.SelectedStat) :: IntValue?
                local ptsVal = if pts then pts.Value else 0
                local statVal = if curStat then curStat.Value else 1
                statLiveInfo.Text = string.format("Điểm khả dụng: %d  |  %s hiện tại: %d", ptsVal, HubState.SelectedStat, statVal)
            end
        end
        if miscPage.Visible then
            codeLiveLabel.Text = HubState.CodeStatusText
            if HubState.Flags.FixLag then
                fixLagLiveLabel.Text = HubState.FixLagStatusText
            end
        end
    end))

    verifyBtn.MouseButton1Click:Connect(function()
        if TrimString(keyInput.Text) == HubConfig.ValidKey then
            HubState.Unlocked = true
            statusLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
            statusLabel.Text = "Xác thực thành công!"
            task.wait(0.3)
            keyFrame.Visible = false
            mainFrame.Visible = true
            mobileTogglePill.Visible = true
            SwitchTab("Farm")
        else
            statusLabel.TextColor3 = Color3.fromRGB(235, 80, 80)
            statusLabel.Text = "Sai Key! Nhập: WUKONG-2026-KL"
        end
    end)

    hideBtn.MouseButton1Click:Connect(function()
        HubState.MenuVisible = false
        mainFrame.Visible = false
    end)

    mobileTogglePill.MouseButton1Click:Connect(function()
        HubState.MenuVisible = not HubState.MenuVisible
        mainFrame.Visible = HubState.MenuVisible
    end)

    closeBtn.MouseButton1Click:Connect(function()
        for k in pairs(HubState.Flags) do HubState.Flags[k] = false end
        StopAllFlight()
        for _, conn in ipairs(HubState.Connections) do conn:Disconnect() end
        screenGui:Destroy()
    end)
end

-- ============================================================================
-- 10. VÒNG LẶP ĐIỀU PHỐI TRUNG TÂM (PHÂN TẦNG ƯU TIÊN CHỐNG XUNG ĐỘT)
-- ============================================================================
BuildHubUI()

table.insert(HubState.Connections, RunService.Heartbeat:Connect(function()
    if not HubState.Unlocked then return end

    -- Phân tầng ưu tiên di chuyển: chỉ 1 luồng điều khiển vị trí nhân vật tại một thời điểm
    if HubState.Flags.SeaBeastRace then
        StepSeaBeastRace()
    elseif HubState.Flags.AutoBoss then
        StepAutoBoss()
    elseif HubState.Flags.AutoDungeon then
        StepAutoDungeon()
    elseif HubState.Flags.AutoEvents then
        StepAutoEvents()
    elseif HubState.Flags.AutoFarmLevel then
        StepAutoFarmLevel()
    else
        if isTweenPlaying then
            StopAllFlight()
        end
    end

    StepAutoSkills()
    StepAutoStats()
end))
