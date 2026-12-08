local TargetURL = "https://raw.githubusercontent.com/phamcuong190420922-creator/CuongDzHub/refs/heads/main/BountyVIP.lua"

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomWrapperUI"
ScreenGui.ResetOnSpawn = false
local success, _ = pcall(function() ScreenGui.Parent = game:GetService("CoreGui") end)
if not success then ScreenGui.Parent = player:WaitForChild("PlayerGui") end

local scriptThread = nil
local isRunning = false

-- BẢNG NHẬP KEY
local KeyFrame = Instance.new("Frame")
KeyFrame.Name = "KeyFrame"
KeyFrame.Parent = ScreenGui
KeyFrame.AnchorPoint = Vector2.new(0.5, 0.5)
KeyFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
KeyFrame.Size = UDim2.new(0, 300, 0, 180)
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
KeyTitle.Position = UDim2.new(0, 0, 0, 20)
KeyTitle.Size = UDim2.new(1, 0, 0, 30)
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.Text = "NHẬP KEY"
KeyTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyTitle.TextSize = 18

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

local EnterButton = Instance.new("TextButton")
EnterButton.Parent = KeyFrame
EnterButton.Position = UDim2.new(0.1, 0, 0, 120)
EnterButton.Size = UDim2.new(0.8, 0, 0, 35)
EnterButton.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
EnterButton.BorderSizePixel = 0
EnterButton.Font = Enum.Font.GothamBold
EnterButton.Text = "NHẬP"
EnterButton.TextColor3 = Color3.fromRGB(255, 255, 255)
EnterButton.TextSize = 16

local EnterCorner = Instance.new("UICorner")
EnterCorner.CornerRadius = UDim.new(0, 6)
EnterCorner.Parent = EnterButton

-- MENU CHÍNH
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.Position = UDim2.new(0.5, 0, 1.5, 0)
MainFrame.Size = UDim2.new(0, 350, 0, 250)
MainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false

local MainUICorner = Instance.new("UICorner")
MainUICorner.CornerRadius = UDim.new(0, 10)
MainUICorner.Parent = MainFrame

local MainUIStroke = Instance.new("UIStroke")
MainUIStroke.Color = Color3.fromRGB(255, 0, 0)
MainUIStroke.Thickness = 2
MainUIStroke.Parent = MainFrame

local MainTitle = Instance.new("TextLabel")
MainTitle.Parent = MainFrame
MainTitle.BackgroundTransparency = 1
MainTitle.Position = UDim2.new(0, 0, 0, 30)
MainTitle.Size = UDim2.new(1, 0, 0, 40)
MainTitle.Font = Enum.Font.GothamBold
MainTitle.Text = "SẼ GAY Ớ Ớ Ớ Ớ..."
MainTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
MainTitle.TextSize = 20

local RunButton = Instance.new("TextButton")
RunButton.Parent = MainFrame
RunButton.Position = UDim2.new(0.1, 0, 0, 100)
RunButton.Size = UDim2.new(0.35, 0, 0, 40)
RunButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
RunButton.BorderSizePixel = 0
RunButton.Font = Enum.Font.GothamBold
RunButton.Text = "CHẠY"
RunButton.TextColor3 = Color3.fromRGB(255, 255, 255)
RunButton.TextSize = 16

local RunCorner = Instance.new("UICorner")
RunCorner.CornerRadius = UDim.new(0, 6)
RunCorner.Parent = RunButton

local StopButton = Instance.new("TextButton")
StopButton.Parent = MainFrame
StopButton.Position = UDim2.new(0.55, 0, 0, 100)
StopButton.Size = UDim2.new(0.35, 0, 0, 40)
StopButton.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
StopButton.BorderSizePixel = 0
StopButton.Font = Enum.Font.GothamBold
StopButton.Text = "DỪNG"
StopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
StopButton.TextSize = 16

local StopCorner = Instance.new("UICorner")
StopCorner.CornerRadius = UDim.new(0, 6)
StopCorner.Parent = StopButton

-- HIỆU ỨNG CHUYỂN CẢNH
EnterButton.MouseButton1Click:Connect(function()
    local keyTweenOut = TweenService:Create(KeyFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, -0.5, 0),
        BackgroundTransparency = 1
    })
    keyTweenOut:Play()
    
    task.wait(0.4)
    KeyFrame.Visible = false
    MainFrame.Visible = true
    
    local mainTweenIn = TweenService:Create(MainFrame, TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Position = UDim2.new(0.5, 0, 0.5, 0)
    })
    mainTweenIn:Play()
end)

-- LOGIC CHẠY / DỪNG
local function toggleScript()
    if isRunning then
        if scriptThread then
            task.cancel(scriptThread)
            scriptThread = nil
        end
        isRunning = false
        RunButton.Text = "CHẠY"
        RunButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    else
        isRunning = true
        RunButton.Text = "ĐANG CHẠY..."
        RunButton.BackgroundColor3 = Color3.fromRGB(255, 165, 0)
        
        scriptThread = task.spawn(function()
            local success, err = pcall(function()
                -- Tải nội dung file odmmmm.lua từ link raw GitHub
                local source = game:HttpGet(TargetURL)
                
                -- Biên dịch và thực thi đoạn code trong file đó
                local func = loadstring(source)
                if func then
                    func()
                else
                    error("Lỗi biên dịch script từ URL.")
                end
            end)
            
            if not success then
                warn("Lỗi thực thi script: " .. tostring(err))
            end
        end)
    end
end

RunButton.MouseButton1Click:Connect(function()
    toggleScript()
end)

StopButton.MouseButton1Click:Connect(function()
    if scriptThread then
        task.cancel(scriptThread)
        scriptThread = nil
    end
    isRunning = false
    RunButton.Text = "CHẠY"
    RunButton.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
end)
