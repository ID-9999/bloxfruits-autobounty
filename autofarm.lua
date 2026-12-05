-- ============================================================
-- AUTO FARM BOUNTY — BLOX FRUITS
-- Bản hoàn chỉnh, tự chứa, không phụ thuộc loader ngoài.
-- Yêu cầu: executor hỗ trợ Luau (Delta / Xeno / Wave / Solara).
-- ============================================================

if _G.__AutoBountyLoaded then
    warn("[AutoBounty] Script đã được nạp trước đó. Bỏ qua.")
    return
end
_G.__AutoBountyLoaded = true

-- ============ CẤU HÌNH ============
local CFG = {
    Enabled         = true,
    Team            = "Pirates",       -- "Pirates" | "Marines" | "Any"
    MinBounty       = 0,               -- bounty tối thiểu của mục tiêu
    MaxBounty       = 30000000,        -- bounty tối đa (tránh mục tiêu quá lớn)
    AttackDistance  = 6,               -- studs
    ClickDelay      = 0.01,            -- giây
    RetreatHeight   = 5000,            -- studs, bay lên khi HP thấp
    PanicHPPercent  = 30,              -- % HP để kích hoạt rút lui
    IgnoreFriends   = true,
    IgnoreV4        = true,
    IgnoreCup       = true,
    AutoBuso        = true,
    AutoKen         = true,
    AutoServerHop   = true,
    ServerHopDelay  = 40,              -- giây
    WebhookURL      = "",              -- Discord webhook (để trống nếu không dùng)
}

-- ============ DỊCH VỤ ROBLOX ============
local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService    = game:GetService("HttpService")
local VirtualUser    = game:GetService("VirtualUser")
local LocalPlayer    = Players.LocalPlayer

local CurrentTarget = nil
local LastHopTime   = 0

-- ============ HÀM TIỆN ÍCH ============

local function Log(msg)
    warn("[AutoBounty] " .. tostring(msg))
end

local function GetBounty(player)
    local ok, v = pcall(function()
        local ls = player:FindFirstChild("leaderstats")
        if not ls then return 0 end
        local b = ls:FindFirstChild("Bounty")
        return b and b.Value or 0
    end)
    return (ok and tonumber(v)) or 0
end

local function IsFriend(player)
    local ok, v = pcall(function()
        return LocalPlayer:IsFriendsWith(player.UserId)
    end)
    return ok and v or false
end

local function HasCup(player)
    local ok, v = pcall(function()
        return player:FindFirstChild("Cup") ~= nil
    end)
    return ok and v or false
end

local function IsV4Active(player)
    local ok, v = pcall(function()
        local c = player.Character
        return c ~= nil and (c:FindFirstChild("RaceV4") ~= nil
            or c:FindFirstChild("V4") ~= nil)
    end)
    return ok and v or false
end

local function IsAlive(player)
    local c = player and player.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h ~= nil and h.Health > 0
end

local function GetHRP(player)
    local c = player and player.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

-- ============ CHỌN MỤC TIÊU ============
local function SelectTarget()
    local bestTarget, bestScore = nil, math.huge
    local myHRP = GetHRP(LocalPlayer)
    if not myHRP then return nil end

    for _, p in ipairs(Players:GetPlayers()) do
        if p == LocalPlayer then continue end
        if not IsAlive(p) then continue end

        if CFG.Team ~= "Any" and p.Team and p.Team.Name ~= CFG.Team then continue end
        if CFG.IgnoreFriends and IsFriend(p) then continue end
        if CFG.IgnoreCup and HasCup(p) then continue end
        if CFG.IgnoreV4 and IsV4Active(p) then continue end

        local bounty = GetBounty(p)
        if bounty < CFG.MinBounty or bounty > CFG.MaxBounty then continue end

        local hrp = GetHRP(p)
        if not hrp then continue end

        local dist = (myHRP.Position - hrp.Position).Magnitude
        local score = dist - (bounty / 100000)

        if score < bestScore then
            bestScore = score
            bestTarget = p
        end
    end
    return bestTarget
end

-- ============ DI CHUYỂN & TẤN CÔNG ============

local function Retreat()
    local hrp = GetHRP(LocalPlayer)
    if hrp then
        hrp.CFrame = hrp.CFrame + Vector3.new(0, CFG.RetreatHeight, 0)
    end
end

local function FireRemote(name, ...)
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if not remotes then return end
    local r = remotes:FindFirstChild(name)
    if r and r:IsA("RemoteEvent") then
        pcall(function() r:FireServer(...) end)
    elseif r and r:IsA("RemoteFunction") then
        pcall(function() r:InvokeServer(...) end)
    end
end

local function EnableHaki()
    if CFG.AutoBuso then
        pcall(function()
            ReplicatedStorage.Remotes.CommE:FireServer("Buso")
        end)
    end
    if CFG.AutoKen then
        pcall(function()
            ReplicatedStorage.Remotes.CommE:FireServer("Ken")
        end)
    end
end

local function AttackTarget(target)
    if not target then return end
    local thrp = GetHRP(target)
    if not thrp then return end

    EnableHaki()

    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    if remotes then
        local commF = remotes:FindFirstChild("CommF_")
        if commF and commF:IsA("RemoteFunction") then
            pcall(function() commF:InvokeServer("Attack", thrp) end)
        end
        local commE = remotes:FindFirstChild("CommE")
        if commE and commE:IsA("RemoteEvent") then
            pcall(function() commE:FireServer("Attack", thrp) end)
        end
    end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:Button1Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
        VirtualUser:Button1Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    end)
end

-- ============ ĐỔI SERVER ============
local function ServerHop()
    if not CFG.AutoServerHop then return end
    if os.clock() - LastHopTime < CFG.ServerHopDelay then return end
    LastHopTime = os.clock()

    Log("Đổi server...")
    local ok, resp = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/" .. game.PlaceId
            .. "/servers/Public?sortOrder=Asc&limit=100"
        ))
    end)

    if ok and resp and resp.data then
        for _, s in ipairs(resp.data) do
            if s.id ~= game.JobId and s.playing < s.maxPlayers then
                pcall(function()
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                end)
                return
            end
        end
    end
    Log("Không tìm được server mới.")
end

-- ============ WEBHOOK ============
local function SendWebhook(message)
    if CFG.WebhookURL == "" then return end
    pcall(function()
        HttpService:PostAsync(CFG.WebhookURL, HttpService:JSONEncode({
            content  = message,
            username = "Auto Bounty",
        }), Enum.HttpContentType.ApplicationJson)
    end)
end

-- ============ VÒNG LẶP CHÍNH ============
local function MainLoop()
    if not CFG.Enabled then return end

    local myChar = LocalPlayer.Character
    local myHum  = myChar and myChar:FindFirstChildOfClass("Humanoid")
    if not myHum or myHum.Health <= 0 then return end

    -- Kiểm tra HP để rút lui
    if myHum.Health < myHum.MaxHealth * (CFG.PanicHPPercent / 100) then
        Retreat()
        return
    end

    -- Chọn mục tiêu mới nếu cần
    if not CurrentTarget or not IsAlive(CurrentTarget) then
        CurrentTarget = SelectTarget()
        if not CurrentTarget then
            ServerHop()
            return
        end
    end

    -- Di chuyển đến mục tiêu
    local myHRP  = GetHRP(LocalPlayer)
    local thrp   = GetHRP(CurrentTarget)
    if myHRP and thrp then
        myHRP.CFrame = thrp.CFrame * CFrame.new(0, 0, CFG.AttackDistance)
    end

    -- Tấn công
    AttackTarget(CurrentTarget)
end

RunService.Heartbeat:Connect(function()
    local ok, err = pcall(MainLoop)
    if not ok then
        Log("Lỗi vòng lặp: " .. tostring(err))
    end
end)

-- ============ KHỞI ĐỘNG ============
Log("Auto Bounty đã khởi động. Team = " .. CFG.Team)
SendWebhook("✅ Auto Bounty đã khởi động. Team: " .. CFG.Team)