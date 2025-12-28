getgenv().HitboxEnabled = false
getgenv().HitboxSize = Vector3.new(15, 15, 15)
getgenv().HitboxTransparency = 0.8
getgenv().HitboxColor = Color3.fromRGB(0, 0, 0)
getgenv().HitboxPartName = "HumanoidRootPart"
getgenv().HitboxTeamCheck = true

local OriginalProps = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local function storeOriginal(part)
    if OriginalProps[part] then return end
    OriginalProps[part] = {
        Size = part.Size,
        Transparency = part.Transparency,
        Color = part.Color,
        Material = part.Material,
        CanCollide = part.CanCollide
    }
end

local function restoreOriginal(part)
    local data = OriginalProps[part]
    if not data then return end
    pcall(function()
        part.Size = data.Size
        part.Transparency = data.Transparency
        part.Color = data.Color
        part.Material = data.Material
        part.CanCollide = data.CanCollide
    end)
    OriginalProps[part] = nil
end

local function restoreAll()
    for part,_ in pairs(OriginalProps) do
        if part and part.Parent then
            restoreOriginal(part)
        end
    end
end

local function isEnemy(plr)
    if not getgenv().HitboxTeamCheck then
        return true
    end

    local myTeam = LocalPlayer.Team
    local hisTeam = plr.Team

    if myTeam and hisTeam then
        return myTeam ~= hisTeam
    else
        return true
    end
end

local function applyHitbox(plr)
    if not getgenv().HitboxEnabled then return end
    if not plr.Character or plr == LocalPlayer then return end
    if not isEnemy(plr) then return end

    local char = plr.Character
    local part = char:FindFirstChild(getgenv().HitboxPartName)
    if not part or not part:IsA("BasePart") then return end

    pcall(function()
        storeOriginal(part)
        part.Size = getgenv().HitboxSize
        part.Transparency = getgenv().HitboxTransparency
        part.Color = getgenv().HitboxColor
        part.Material = Enum.Material.Neon
        part.CanCollide = false
    end)
end

RunService.Heartbeat:Connect(function()
    for _, plr in ipairs(Players:GetPlayers()) do
        applyHitbox(plr)
    end
end)

local function resetHitbox()
    restoreAll()
end

LocalPlayer:GetPropertyChangedSignal("Team"):Connect(function()
    resetHitbox()
end)

local StarterGui = game:GetService("StarterGui")
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Hitbox Expander";
        Text = "UI loaded (top-left).";
        Duration = 5;
    })
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HitboxUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 260, 0, 160)
MainFrame.Position = UDim2.new(0, 20, 0, 200)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner", MainFrame)
UICorner.CornerRadius = UDim.new(0, 6)

local TitleBar = Instance.new("TextLabel")
TitleBar.Size = UDim2.new(1, -30, 0, 26)
TitleBar.Position = UDim2.new(0, 8, 0, 4)
TitleBar.BackgroundTransparency = 1
TitleBar.Text = "Hitbox Expander"
TitleBar.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleBar.TextXAlignment = Enum.TextXAlignment.Left
TitleBar.Font = Enum.Font.GothamBold
TitleBar.TextSize = 18
TitleBar.Parent = MainFrame

local ClosedBar = Instance.new("TextButton")
ClosedBar.Size = UDim2.new(0, 120, 0, 24)
ClosedBar.Position = UDim2.new(0, 20, 0, 20)
ClosedBar.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ClosedBar.Text = "Open UI"
ClosedBar.TextColor3 = Color3.fromRGB(255, 255, 255)
ClosedBar.Font = Enum.Font.Gotham
ClosedBar.TextSize = 14
ClosedBar.Visible = false
ClosedBar.Parent = ScreenGui
Instance.new("UICorner", ClosedBar).CornerRadius = UDim.new(0, 6)

ClosedBar.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    ClosedBar.Visible = false
end)

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 22, 0, 22)
CloseButton.Position = UDim2.new(1, -26, 0, 6)
CloseButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
CloseButton.Text = "_"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.GothamBold
CloseButton.TextSize = 14
CloseButton.Parent = MainFrame
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(1, 0)

CloseButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    ClosedBar.Visible = true
end)

local EnableButton = Instance.new("TextButton")
EnableButton.Size = UDim2.new(0, 110, 0, 30)
EnableButton.Position = UDim2.new(0, 10, 0, 40)
EnableButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
EnableButton.Text = "Enable: OFF"
EnableButton.TextColor3 = Color3.fromRGB(255, 255, 255)
EnableButton.Font = Enum.Font.Gotham
EnableButton.TextSize = 14
EnableButton.Parent = MainFrame
Instance.new("UICorner", EnableButton).CornerRadius = UDim.new(0, 4)

local function updateEnableText()
    EnableButton.Text = "Enable: " .. (getgenv().HitboxEnabled and "ON" or "OFF")
    EnableButton.BackgroundColor3 = getgenv().HitboxEnabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(60, 60, 60)
end

updateEnableText()

EnableButton.MouseButton1Click:Connect(function()
    getgenv().HitboxEnabled = not getgenv().HitboxEnabled
    if not getgenv().HitboxEnabled then
        resetHitbox()
    end
    updateEnableText()
end)

local TeamButton = Instance.new("TextButton")
TeamButton.Size = UDim2.new(0, 110, 0, 30)
TeamButton.Position = UDim2.new(0, 10, 0, 80)
TeamButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
TeamButton.Text = "Team Check: ON"
TeamButton.TextColor3 = Color3.fromRGB(255, 255, 255)
TeamButton.Font = Enum.Font.Gotham
TeamButton.TextSize = 14
TeamButton.Parent = MainFrame
Instance.new("UICorner", TeamButton).CornerRadius = UDim.new(0, 4)

local function updateTeamText()
    TeamButton.Text = "Team Check: " .. (getgenv().HitboxTeamCheck and "ON" or "OFF")
end

updateTeamText()

TeamButton.MouseButton1Click:Connect(function()
    getgenv().HitboxTeamCheck = not getgenv().HitboxTeamCheck
    if getgenv().HitboxTeamCheck then
        resetHitbox()
    end
    updateTeamText()
end)

local PartButton = Instance.new("TextButton")
PartButton.Size = UDim2.new(0, 110, 0, 30)
PartButton.Position = UDim2.new(0, 10, 0, 120)
PartButton.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
PartButton.Text = "Part: HumanoidRootPart"
PartButton.TextColor3 = Color3.fromRGB(255, 255, 255)
PartButton.Font = Enum.Font.Gotham
PartButton.TextSize = 14
PartButton.Parent = MainFrame
Instance.new("UICorner", PartButton).CornerRadius = UDim.new(0, 4)

local partsList = {"HumanoidRootPart", "Head", "Torso"}
local partIndex = 1

local function updatePartText()
    PartButton.Text = "Part: " .. getgenv().HitboxPartName
end

updatePartText()

PartButton.MouseButton1Click:Connect(function()
    resetHitbox()
    partIndex = partIndex + 1
    if partIndex > #partsList then partIndex = 1 end
    getgenv().HitboxPartName = partsList[partIndex]
    updatePartText()
end)

local SizeBox = Instance.new("TextBox")
SizeBox.Size = UDim2.new(0, 110, 0, 30)
SizeBox.Position = UDim2.new(0, 140, 0, 40)
SizeBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
SizeBox.Text = ""
SizeBox.PlaceholderText = "Size:"
SizeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SizeBox.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
SizeBox.Font = Enum.Font.Gotham
SizeBox.TextSize = 14
SizeBox.ClearTextOnFocus = true
SizeBox.Parent = MainFrame
Instance.new("UICorner", SizeBox).CornerRadius = UDim.new(0, 4)

SizeBox.FocusLost:Connect(function(enter)
    if not enter then return end
    local n = tonumber(SizeBox.Text:gsub("[^%d%.]", ""))
    if n and n > 0 then
        getgenv().HitboxSize = Vector3.new(n, n, n)
    end
    SizeBox.Text = ""
end)

local TranspBox = Instance.new("TextBox")
TranspBox.Size = UDim2.new(0, 110, 0, 30)
TranspBox.Position = UDim2.new(0, 140, 0, 80)
TranspBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
TranspBox.Text = ""
TranspBox.PlaceholderText = "Transparency (0-1):"
TranspBox.TextColor3 = Color3.fromRGB(255, 255, 255)
TranspBox.PlaceholderColor3 = Color3.fromRGB(160, 160, 160)
TranspBox.Font = Enum.Font.Gotham
TranspBox.TextSize = 14
TranspBox.ClearTextOnFocus = true
TranspBox.Parent = MainFrame
Instance.new("UICorner", TranspBox).CornerRadius = UDim.new(0, 4)

TranspBox.FocusLost:Connect(function(enter)
    if not enter then return end
    local n = tonumber(TranspBox.Text:gsub("[^%d%.]", ""))
    if n and n >= 0 and n <= 1 then
        getgenv().HitboxTransparency = n
    end
    TranspBox.Text = ""
end)
