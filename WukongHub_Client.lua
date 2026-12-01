--!strict
--[[
    TÊN FILE: WukongHub_Client.lua
    PHIÊN BẢN: Mobile Landscape + Auto Quest Level + Fix Fruit M1 + Single-Stat + Auto Code + Safe Fix Lag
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
-- 1. CẤU HÌNH, DANH SÁCH CODE & BẢNG NHIỆM VỤ KING LEGACY
-- ============================================================================
local HubConfig = {
    ValidKey = "WUKONG-2026-KL",
    TweenSpeed = 210,
    FarmOffset = CFrame.new(0, 6.5, 1.5),
    SeaBeastOffset = CFrame.new(0, 22, 12),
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
    { MinLevel = 100,  MaxLevel = 149,  QuestName = "The Clown [Lv. 100]",       MobName = "The Clown",        NPCName = "QuestGiver_6" },
    { MinLevel = 150,  MaxLevel = 199,  QuestName = "Commander [Lv. 150]",       MobName = "Commander",        NPCName = "QuestGiver_7" },
    { MinLevel = 200,  MaxLevel = 299,  QuestName = "Captain [Lv. 200]",         MobName = "Captain",          NPCName = "QuestGiver_8" },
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
    IsRedeemingCodes = false,
    CodeStatusText = "Sẵn sàng nhập 17 mã quà tặng",
    FixLagStatusText = "Chưa kích hoạt tối ưu đồ họa",
    Flags = {
        AutoFarmLevel = false,
        AutoQuest = true,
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
-- 2. TRUY XUẤT REMOTE, DỮ LIỆU & DI CHUYỂN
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

-- ============================================================================
-- 3. TRANG BỊ VŨ KHÍ / FRUIT (DRAGON) & TẤN CÔNG M1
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

    if VirtualUser then
        pcall(function()
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.new(960, 540))
        end)
    end

    if VirtualInputManager then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 1)
            VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 1)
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

-- ============================================================================
-- 4. TỰ NHẬN NHIỆM VỤ THEO LEVEL
-- ============================================================================
local function FindQuestNPC(questEntry: QuestEntry): Model?
    local npcFolders = {
        workspace:FindFirstChild("QuestNPCs"),
        workspace:FindFirstChild("NPC"),
        workspace:FindFirstChild("NPCs"),
    }

    for _, folder in ipairs(npcFolders) do
        if folder then
            local exact = folder:FindFirstChild(questEntry.NPCName)
            if exact and exact:IsA("Model") then return exact end
        end
    end

    for _, folder in ipairs(npcFolders) do
        if folder then
            for _, npc in ipairs(folder:GetChildren()) do
                if npc:IsA("Model") then
                    local qAttr = npc:GetAttribute("QuestName")
                    if (typeof(qAttr) == "string" and string.find(qAttr, questEntry.MobName, 1, true))
                        or string.find(npc.Name, questEntry.MobName, 1, true) then
                        return npc
                    end
                end
            end
            local fallbackNpc = folder:FindFirstChild("QuestGiver_5") or folder:FindFirstChildWhichIsA("Model")
            if fallbackNpc then return fallbackNpc end
        end
    end

    return nil
end

local function HasActiveMatchingQuest(questEntry: QuestEntry): boolean
    local questGui = PlayerGui:FindFirstChild("QuestGui") :: ScreenGui?
    if questGui and questGui.Enabled then
        local label = questGui:FindFirstChild("QuestLabel", true) :: TextLabel?
        if label and string.find(label.Text, questEntry.MobName, 1, true) then
            return true
        end
        local cancelRemote = GetRemote("QuestRemote")
        if cancelRemote then
            cancelRemote:FireServer("CancelQuest")
        end
    end
    return false
end

local lastQuestTick = 0
local function ProcessAutoQuest(): (boolean, string)
    local chosen = GetQuestForCurrentLevel()

    if HasActiveMatchingQuest(chosen) then
        return true, chosen.MobName
    end

    local npc = FindQuestNPC(chosen)
    if npc then
        local npcPart = npc.PrimaryPart or npc:FindFirstChild("HumanoidRootPart") :: BasePart? or npc:FindFirstChildWhichIsA("BasePart")
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart") :: BasePart?

        if npcPart and hrp then
            local dist = (hrp.Position - npcPart.Position).Magnitude
            if dist > 12 then
                SmoothMoveTo(npcPart.CFrame * CFrame.new(0, 0, -4))
                return false, chosen.MobName
            else
                if tick() - lastQuestTick >= 0.75 then
                    lastQuestTick = tick()
                    local questRemote = GetRemote("QuestRemote")
                    if questRemote then
                        questRemote:FireServer("AcceptQuest", chosen.QuestName)
                    end
                    local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
                    if prompt and typeof((getgenv and (getgenv() :: any).fireproximityprompt) or fireproximityprompt) == "function" then
                        pcall(function() (fireproximityprompt :: any)(prompt) end)
                    end
                end
                return false, chosen.MobName
            end
        end
    end

    return true, chosen.MobName
end

-- ============================================================================
-- 5. TÍNH NĂNG MỚI [1]: TỰ NHẬP FULL 17 CODE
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

            -- 1. Gửi qua tất cả các Remote xử lý Code tìm thấy trong game
            for _, rem in ipairs(remotes) do
                if rem:IsA("RemoteEvent") then
                    pcall(function() rem:FireServer(codeStr) end)
                elseif rem:IsA("RemoteFunction") then
                    task.spawn(function()
                        pcall(function() (rem :: RemoteFunction):InvokeServer(codeStr) end)
                    end)
                end
            end

            -- 2. Nếu game dùng giao diện nhập Code trực tiếp trên màn hình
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

-- ============================================================================
-- 6. TÍNH NĂNG MỚI [2]: SIÊU FIX LAG (BẢO VỆ VÙNG FARM & COLLISION)
-- ============================================================================
local function IsProtectedGameplayEntity(inst: Instance): boolean
    -- Giữ nguyên nhân vật người chơi
    local char = LocalPlayer.Character
    if char and (inst == char or inst:IsDescendantOf(char)) then
        return true
    end

    -- Giữ nguyên toàn bộ thư mục phục vụ Auto Farm, Quest, Boss, Dungeon, Sea Event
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

    -- Giữ nguyên các bộ phận cốt lõi của Humanoid khác
    if inst.Name == "HumanoidRootPart" or inst:IsA("Humanoid") then
        return true
    end

    return false
end

local function OptimizeSingleInstance(inst: Instance)
    if IsProtectedGameplayEntity(inst) then return end

    -- Tắt toàn bộ hiệu ứng hạt, tia lửa, vệt sáng (không xóa để tránh lỗi nil reference từ script game)
    if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Smoke")
        or inst:IsA("Fire") or inst:IsA("Sparkles") or inst:IsA("Beam") then
        (inst :: any).Enabled = false
        return
    end

    -- Ẩn toàn bộ hình dán bề mặt & vân nổi
    if inst:IsA("Decal") or inst:IsA("Texture") then
        inst.Transparency = 1
        return
    end

    -- Tắt nguồn sáng phụ trên map
    if inst:IsA("Light") then
        inst.Enabled = false
        return
    end

    -- Tối ưu vật thể 3D trên bản đồ nhưng giữ nguyên sàn va chạm (CanCollide = true)
    if inst:IsA("BasePart") then
        inst.Material = Enum.Material.SmoothPlastic
        inst.CastShadow = false
        inst.Reflectance = 0

        -- Các chi tiết trang trí không có va chạm (cây cỏ, hiệu ứng kỹ năng rơi ra...) -> ẩn hoàn toàn
        if not inst.CanCollide and inst.Name ~= "Baseplate" then
            inst.Transparency = 1
        end
    end
end

local fixLagConnection: RBXScriptConnection? = nil
local function EnableSuperFixLag()
    HubState.Flags.FixLag = true
    HubState.FixLagStatusText = "Đang dọn hiệu ứng & tối ưu FPS..."

    -- 1. Tắt hiệu ứng ánh sáng, sương mù, đổ bóng toàn cục
    pcall(function()
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 1
        for _, eff in ipairs(Lighting:GetChildren()) do
            if eff:IsA("PostEffect") then
                eff.Enabled = false
            end
        end
    end)

    -- 2. Tắt sóng nước & cỏ trang trí của Terrain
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

    -- 3. Quét toàn bộ chi tiết thừa trong Workspace theo từng lô nhỏ để không đứng máy khi bật
    task.spawn(function()
        local allObjects = workspace:GetDescendants()
        local total = #allObjects
        for i, obj in ipairs(allObjects) do
            OptimizeSingleInstance(obj)
            if i % 350 == 0 then
                task.wait()
            end
        end
        HubState.FixLagStatusText = string.format("Đã tối ưu %d đối tượng (Farm an toàn)", total)
    end)

    -- 4. Tự động triệt tiêu các hiệu ứng kỹ năng mới sinh ra trong lúc Farm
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
-- 7. CÁC VÒNG LẶP FARM, BOSS, DUNGEON, SEA & SINGLE-STAT
-- ============================================================================
local function StepAutoFarmLevel()
    if not HubState.Flags.AutoFarmLevel or HubState.Flags.AutoBoss then return end

    local targetMobName: string? = nil
    if HubState.Flags.AutoQuest then
        local questReady, mobName = ProcessAutoQuest()
        if not questReady then return end
        targetMobName = mobName
    end

    local mob = GetTargetMob(targetMobName, false) or GetTargetMob(nil, false)
    if mob then
        local mHrp = mob:FindFirstChild("HumanoidRootPart") :: BasePart?
        if mHrp then
            SmoothMoveTo(mHrp.CFrame * HubConfig.FarmOffset)
            PerformAttack(mob)
        end
    end
end

local function StepAutoDungeon()
    if not HubState.Flags.AutoDungeon then return end
    local dungeonFolder = workspace:FindFirstChild("Dungeon")
    if not dungeonFolder then return end
    local portal = dungeonFolder:FindFirstChild("NextPortal") :: BasePart?
    if portal then
        SmoothMoveTo(portal.CFrame + Vector3.new(0, 3, 0))
    end
end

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
        SmoothMoveTo(seaPortal.CFrame + Vector3.new(0, 4, 0))
    end
end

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
-- 8. GIAO DIỆN NGANG RỘNG TỐI ƯU ĐIỆN THOẠI (520 x 275) - 4 TABS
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

    -- --- KHUNG XÁC THỰC KEY ---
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

    -- --- KHUNG MENU NGANG RỘNG (520 x 275) ---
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
    hubTitle.Text = "WUKONG HUB | King Legacy (Mobile)"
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
        btn.TextSize = 12
        btn.TextWrapped = true
        btn.Text = labelText .. (if HubState.Flags[flagKey] then "\n[BẬT]" else "\n[TẮT]")
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

        btn.MouseButton1Click:Connect(function()
            if onTrigger then
                onTrigger()
                btn.Text = labelText .. "\n[ĐÃ KÍCH HOẠT]"
                task.delay(1.2, function()
                    if btn.Parent then btn.Text = labelText .. "\n[SẴN SÀNG]" end
                end)
                return
            end

            local newState = not HubState.Flags[flagKey]
            HubState.Flags[flagKey] = newState
            if newState then
                btn.BackgroundColor3 = Color3.fromRGB(220, 165, 35)
                btn.TextColor3 = Color3.fromRGB(18, 18, 22)
                btn.Text = labelText .. "\n[BẬT]"
            else
                btn.BackgroundColor3 = Color3.fromRGB(36, 36, 46)
                btn.TextColor3 = Color3.fromRGB(230, 230, 235)
                btn.Text = labelText .. "\n[TẮT]"
            end
        end)
    end

    -- --- TAB 1: FARM & TỰ NHẬN NHIỆM VỤ THEO LEVEL ---
    local questLiveBar = Instance.new("TextLabel")
    questLiveBar.Size = UDim2.new(1, 0, 0, 22)
    questLiveBar.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
    questLiveBar.TextColor3 = Color3.fromRGB(130, 235, 165)
    questLiveBar.Font = Enum.Font.GothamSemibold
    questLiveBar.TextSize = 11
    questLiveBar.Text = "Lv. 1 | NV mục tiêu: Soldier [Lv. 1]"
    questLiveBar.Parent = farmPage
    Instance.new("UICorner", questLiveBar).CornerRadius = UDim.new(0, 5)

    local farmGridHolder = Instance.new("Frame")
    farmGridHolder.Size = UDim2.new(1, 0, 1, -28)
    farmGridHolder.Position = UDim2.new(0, 0, 0, 28)
    farmGridHolder.BackgroundTransparency = 1
    farmGridHolder.Parent = farmPage

    local farmGrid = Instance.new("UIGridLayout", farmGridHolder)
    farmGrid.CellSize = UDim2.new(0.485, 0, 0, 58)
    farmGrid.CellPadding = UDim2.new(0.03, 0, 0, 6)

    CreateGridToggle(farmGridHolder, "Auto Farm Level", "AutoFarmLevel")
    CreateGridToggle(farmGridHolder, "Auto Quest (NV Level)", "AutoQuest")
    CreateGridToggle(farmGridHolder, "Double Hit (M1 x2)", "DoubleHit")
    CreateGridToggle(farmGridHolder, "Auto Boss Farm", "AutoBoss")
    CreateGridToggle(farmGridHolder, "Auto Skills (Z-B)", "AutoSkills")

    local weaponModeBtn = Instance.new("TextButton")
    weaponModeBtn.BackgroundColor3 = Color3.fromRGB(48, 52, 68)
    weaponModeBtn.TextColor3 = Color3.fromRGB(235, 180, 45)
    weaponModeBtn.Font = Enum.Font.GothamBold
    weaponModeBtn.TextSize = 12
    weaponModeBtn.TextWrapped = true
    weaponModeBtn.Text = "Vũ khí: " .. HubConfig.WeaponModes[HubState.WeaponModeIndex] .. "\n(Bấm để đổi)"
    weaponModeBtn.Parent = farmGridHolder
    Instance.new("UICorner", weaponModeBtn).CornerRadius = UDim.new(0, 7)

    weaponModeBtn.MouseButton1Click:Connect(function()
        HubState.WeaponModeIndex = (HubState.WeaponModeIndex % #HubConfig.WeaponModes) + 1
        weaponModeBtn.Text = "Vũ khí: " .. HubConfig.WeaponModes[HubState.WeaponModeIndex] .. "\n(Bấm để đổi)"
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

    -- Cập nhật thông tin trực tiếp trên các Tab
    table.insert(HubState.Connections, RunService.RenderStepped:Connect(function()
        if farmPage.Visible then
            local lvl = GetCurrentLevel()
            local q = GetQuestForCurrentLevel()
            local activeFlag = HasActiveMatchingQuest(q)
            local statusStr = if activeFlag then "Đang làm" else "Chờ nhận"
            questLiveBar.Text = string.format("Lv.%d | %s (%s)", lvl, q.QuestName, statusStr)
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

    -- --- XỬ LÝ KEY & ẨN/HIỆN MENU ---
    verifyBtn.MouseButton1Click:Connect(function()
        if keyInput.Text == HubConfig.ValidKey then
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
        if activeTween then activeTween:Cancel() end
        for _, conn in ipairs(HubState.Connections) do conn:Disconnect() end
        screenGui:Destroy()
    end)
end

-- ============================================================================
-- 9. VÒNG LẶP ĐIỀU PHỐI TRUNG TÂM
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
