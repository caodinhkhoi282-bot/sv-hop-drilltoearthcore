-- [[ DRILL TO EARTH'S CORE - FULL SERVER HOP & TELEPORT TOOL ]]
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- Tạo GUI Giao Diện
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local HopMaxPlayersBtn = Instance.new("TextButton")
local HopMaxDepthBtn = Instance.new("TextButton")
local TeleportBtn = Instance.new("TextButton")
local StatusLabel = Instance.new("TextLabel")
local UICorner = Instance.new("UICorner")

ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

MainFrame.Name = "DrillHopFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MainFrame.Position = UDim2.new(0.35, 0, 0.3, 0)
MainFrame.Size = UDim2.new(0, 300, 0, 290) -- Chiều cao vừa đủ cho 3 nút và 1 dòng trạng thái
MainFrame.Active = true
MainFrame.Draggable = true -- Cho phép vuốt di chuyển bảng trên màn hình điện thoại

UICorner.Parent = MainFrame

-- Tiêu đề GUI
Title.Parent = MainFrame
Title.Text = "DRILL CORE - PRO TOOL"
Title.Size = UDim2.new(1, 0, 0, 40)
Title.TextColor3 = Color3.fromRGB(255, 165, 0) -- Màu cam đặc trưng
Title.BackgroundTransparency = 1
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 20

-- Hàm phụ tạo nút nhanh để tránh lặp code
local function createButton(pos, color, text)
    local btn = Instance.new("TextButton")
    btn.Parent = MainFrame
    btn.Text = text
    btn.Size = UDim2.new(0.9, 0, 0, 45)
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 15
    local corner = Instance.new("UICorner")
    corner.Parent = btn
    return btn
end

-- Tạo 3 nút chức năng
HopMaxPlayersBtn = createButton(UDim2.new(0.05, 0, 0.15, 0), Color3.fromRGB(45, 125, 245), "🔥 Hop SV Đông Nhất")
HopMaxDepthBtn = createButton(UDim2.new(0.05, 0, 0.33, 0), Color3.fromRGB(46, 184, 114), "🚀 Hop SV Đào Sâu Nhất")
TeleportBtn = createButton(UDim2.new(0.05, 0, 0.51, 0), Color3.fromRGB(245, 66, 66), "📍 Tele tới Máy Khoan")

-- Trạng thái hiển thị thông tin dưới cùng
StatusLabel.Parent = MainFrame
StatusLabel.Text = "Sẵn sàng... Hãy chọn tính năng"
StatusLabel.Size = UDim2.new(1, 0, 0, 40)
StatusLabel.Position = UDim2.new(0, 0, 0.8, 0)
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Font = Enum.Font.SourceSansItalic
StatusLabel.TextSize = 14

-- API Lấy danh sách Public Server
local function getPublicServers()
    local servers = {}
    local placeId = game.PlaceId
    local success, result = pcall(function()
        return HttpService:JSONDecode(game:HttpGetAsync("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Desc&limit=50"))
    end)
    if success and result and result.data then
        return result.data
    end
    return nil
end

-- [1] LOGIC HOP SERVER ĐÔNG NHẤT
local function hopMostPlayers()
    StatusLabel.Text = "Đang quét server đông nhất..."
    local servers = getPublicServers()
    if not servers then
        StatusLabel.Text = "Lỗi! Không thể tải danh sách server."
        return
    end
    
    for _, sv in ipairs(servers) do
        if sv.playing < sv.maxPlayers and sv.id ~= game.JobId then
            StatusLabel.Text = "Đang nhảy tới SV: " .. sv.playing .. "/" .. sv.maxPlayers .. " người"
            task.wait(1)
            TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, LocalPlayer)
            return
        end
    end
    StatusLabel.Text = "Không tìm thấy server phù hợp!"
end

-- [2] LOGIC HOP SERVER ĐÀO SÂU NHẤT (Server có từ 4-8 người)
local function hopMostDepth()
    StatusLabel.Text = "Đang quét server tiềm năng..."
    local servers = getPublicServers()
    if not servers then
        StatusLabel.Text = "Lỗi hệ thống!"
        return
    end
    
    local targetServer = nil
    for _, sv in ipairs(servers) do
        if sv.playing >= 4 and sv.playing < sv.maxPlayers and sv.id ~= game.JobId then
            targetServer = sv
            break
        end
    end
    
    if not targetServer then
        for _, sv in ipairs(servers) do
            if sv.playing < sv.maxPlayers and sv.id ~= game.JobId then
                targetServer = sv
                break
            end
        end
    end
    
    if targetServer then
        StatusLabel.Text = "Chuyển sang SV đông (có " .. targetServer.playing .. " người)..."
        task.wait(1)
        TeleportService:TeleportToPlaceInstance(game.PlaceId, targetServer.id, LocalPlayer)
    else
        StatusLabel.Text = "Không tìm thấy server phù hợp!"
    end
end

-- [3] LOGIC TELEPORT ĐẾN MÁY KHOAN (TRONG TRẬN)
local function teleportToDrill()
    StatusLabel.Text = "Đang quét tìm máy khoan..."
    local targetDrill = nil
    
    -- Quét toàn bộ Workspace để dò tìm máy khoan
    for _, obj in pairs(Workspace:GetChildren()) do
        if string.find(obj.Name:lower(), "drill") or string.find(obj.Name:lower(), "truck") then
            targetDrill = obj
            break
        end
    end

    if targetDrill and targetDrill:FindFirstChildWhichIsA("BasePart") then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            -- Teleport lên cao hơn máy khoan một chút (5 đơn vị) để không bị kẹt trong block đất
            hrp.CFrame = targetDrill:FindFirstChildWhichIsA("BasePart").CFrame + Vector3.new(0, 5, 0)
            StatusLabel.Text = "Đã dịch chuyển tới Máy Khoan!"
        else
            StatusLabel.Text = "Lỗi: Không tìm thấy Nhân vật!"
        end
    else
        StatusLabel.Text = "Không tìm thấy máy khoan trên map!"
    end
end

-- Gán sự kiện vào các nút bấm
HopMaxPlayersBtn.MouseButton1Click:Connect(hopMostPlayers)
HopMaxDepthBtn.MouseButton1Click:Connect(hopMostDepth)
TeleportBtn.MouseButton1Click:Connect(teleportToDrill)
