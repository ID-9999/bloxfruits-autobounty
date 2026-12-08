local ApiBaseURL = "https://duanhackroblox.vercel.app"
local FallbackPayloadURL = "https://raw.githubusercontent.com/ID-9999/bloxfruits-autobounty/refs/heads/main/test.lua"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KeyGateUI"
ScreenGui.ResetOnSpawn = false
local success, _ = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not success then ScreenGui.Parent = player:WaitForChild("PlayerGui") end

local isKeyVerified = false
local isCheckingKey = false
local currentVerifiedKey = ""

local function httpGetSafe(url)
    if typeof(game.HttpGet) == "function" then
        return game:HttpGet(url)
    end
    if syn and syn.request then
        local res = syn.request({ Url = url, Method = "GET" })
        return res and res.Body
    end
    if http and http.request then
        local res = http.request({ Url = url, Method = "GET" })
        return res and res.Body
    end
    if request then
        local res = request({ Url = url, Method = "GET" })
        return res and res.Body
    end
    error("Executor không hỗ trợ HttpGet / request")
end

local function verifyKeyWithServer(inputKey)
    local cleanKey = tostring(inputKey or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if cleanKey == "" then
        return false, "Vui lòng nhập key!"
    end

    local userId = tostring(player.UserId)
    local encodedKey = HttpService:UrlEncode(cleanKey)
    local encodedUser = HttpService:UrlEncode(userId)
    local url = string.format("%s/api/checkkey?key=%s&userid=%s", ApiBaseURL, encodedKey, encodedUser)

    local ok, body = pcall(function()
        return httpGetSafe(url)
    end)

    if not ok or not body then
        return false, "Không kết nối được server kiểm tra key!"
    end

    local status = tostring(body):gsub("^%s+", ""):gsub("%s+$", "")

    if status == "SUCCESS" then
        currentVerifiedKey = cleanKey
        return true, "Key hợp lệ! Đang chạy script..."
    elseif status == "INVALID" then
        return false, "Key không tồn tại hoặc sai!"
    elseif status == "EXPIRED" then
        return false, "Key đã hết hạn!"
    elseif status == "USED" then
        return false, "Key đã hết lượt sử dụng!"
    elseif status == "BOUND_OTHER" then
        return false, "Key đã gắn với tài khoản khác!"
    elseif status == "RATE_LIMIT" then
        return false, "Thử quá nhanh, đợi 1 phút rồi thử lại!"
    else
        return false, "Phản hồi lỗi từ server: " .. status
    end
end

local function runInnerScript()
    local source = nil

    if currentVerifiedKey ~= "" then
        local payloadEndpoint = string.format(
            "%s/api/payload?key=%s&userid=%s",
            ApiBaseURL,
            HttpService:UrlEncode(currentVerifiedKey),
            HttpService:UrlEncode(tostring(player.UserId))
        )
        local okPayload, resPayload = pcall(function()
            return httpGetSafe(payloadEndpoint)
        end)
        if okPayload and type(resPayload) == "string" and resPayload ~= "" then
            source = resPayload
        end
    end

    if (type(source) ~= "string" or source == "") and FallbackPayloadURL ~= "" then
        source = httpGetSafe(FallbackPayloadURL)
    end

    if type(source) ~= "string" or source == "" then
        error("Không tải được nội dung script bên trong.")
    end

    local func = loadstring(source)
    if type(func) == "function" then
        task.spawn(func)
    else
        error("Lỗi biên dịch script bên trong.")
    end
end

-- BẢNG NHẬP KEY
local KeyFrame = Instance.new("Frame")
KeyFrame.Name = "KeyFrame"
KeyFrame.Parent = ScreenGui
KeyFrame.AnchorPoint = Vector2.new(0.5, 0.5)
KeyFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
KeyFrame.Size = UDim2.new(0, 300, 0, 195)
KeyFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
KeyFrame.BorderSizePixel = 0
KeyFrame.Active = true
KeyFrame.Draggable = true
local KeyUICorner = Instance.new("UICorner")
KeyUICorner.CornerRadius = UDim.new(0, 10)
KeyUICorner.Parent = KeyFrame

local KeyUIStroke = Instance.new("UIStroke")
KeyUIStroke.Color = Color3.fromRGB(0, 255, 255)
KeyUIStroke.Thickness = 1.5
KeyUIStroke.Parent = KeyFrame

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Parent = KeyFrame
KeyTitle.BackgroundTransparency = 1
KeyTitle.Position = UDim2.new(0, 0, 0, 14)
KeyTitle.Size = UDim2.new(1, 0, 0, 28)
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.Text = "NHẬP KEY"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.TextSize = 18

local KeyStatus = Instance.new("TextLabel")
KeyStatus.Name = "KeyStatus"
KeyStatus.Parent = KeyFrame
KeyStatus.BackgroundTransparency = 1
KeyStatus.Position = UDim2.new(0.08, 0, 0, 42)
KeyStatus.Size = UDim2.new(0.84, 0, 0, 20)
KeyStatus.Font = Enum.Font.Gotham
KeyStatus.Text = ""
KeyStatus.TextColor3 = Color3.fromRGB(255, 190, 60)
KeyStatus.TextSize = 12
KeyStatus.TextWrapped = true

local KeyInput = Instance.new("TextBox")
KeyInput.Parent = KeyFrame
KeyInput.Position = UDim2.new(0.1, 0, 0, 70)
KeyInput.Size = UDim2.new(0.8, 0, 0, 35)
KeyInput.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
KeyInput.BorderSizePixel = 0
KeyInput.Font = Enum.Font.Gotham
KeyInput.PlaceholderText = "Nhập key vào đây..."
KeyInput.Text = ""
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.TextSize = 14

local KeyInputCorner = Instance.new("UICorner")
KeyInputCorner.CornerRadius = UDim.new(0, 6)
KeyInputCorner.Parent = KeyInput

local ConfirmButton = Instance.new("TextButton")
ConfirmButton.Parent = KeyFrame
ConfirmButton.Position = UDim2.new(0.1, 0, 0, 125)
ConfirmButton.Size = UDim2.new(0.8, 0, 0, 35)
ConfirmButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
ConfirmButton.BorderSizePixel = 0
ConfirmButton.Font = Enum.Font.GothamBold
ConfirmButton.Text = "XÁC NHẬN"
ConfirmButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ConfirmButton.TextSize = 16

local ConfirmCorner = Instance.new("UICorner")
ConfirmCorner.CornerRadius = UDim.new(0, 6)
ConfirmCorner.Parent = ConfirmButton

ConfirmButton.MouseButton1Click:Connect(function()
    if isCheckingKey or isKeyVerified then return end
    isCheckingKey = true
    ConfirmButton.Text = "ĐANG XÁC MINH..."
    KeyStatus.TextColor3 = Color3.fromRGB(255, 220, 100)
    KeyStatus.Text = "Đang kiểm tra key..."

    task.spawn(function()
        local ok, msg = verifyKeyWithServer(KeyInput.Text)
        if not ok then
            isCheckingKey = false
            ConfirmButton.Text = "XÁC NHẬN"
            KeyStatus.TextColor3 = Color3.fromRGB(255, 80, 80)
            KeyStatus.Text = msg
            return
        end

        isKeyVerified = true
        isCheckingKey = false
        KeyStatus.TextColor3 = Color3.fromRGB(80, 255, 140)
        KeyStatus.Text = msg

        local keyTweenOut = TweenService:Create(KeyFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            Position = UDim2.new(0.5, 0, -0.5, 0),
            BackgroundTransparency = 1
        })
        keyTweenOut:Play()

        local runOk, runErr = pcall(runInnerScript)
        if not runOk then
            warn("Lỗi chạy script bên trong: " .. tostring(runErr))
        end

        task.wait(0.4)
        ScreenGui:Destroy()
    end)
end)
