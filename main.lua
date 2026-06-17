-- Create the main ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TeleportGui"
ScreenGui.Parent = game:GetService("CoreGui") or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

-- Color Palette
local BLACK = Color3.fromRGB(0, 0, 0)
local WHITE = Color3.fromRGB(255, 255, 255)
local DARK_GRAY = Color3.fromRGB(40, 40, 40)

---------------------------------------------------------
-- 1. MAIN WINDOW (The expanded view)
---------------------------------------------------------
local MainWindow = Instance.new("Frame")
MainWindow.Name = "MainWindow"
MainWindow.Size = UDim2.new(0, 300, 0, 220)
MainWindow.Position = UDim2.new(0.5, -150, 0.5, -110)
MainWindow.BackgroundColor3 = BLACK
MainWindow.BorderSizePixel = 0
MainWindow.Active = true
MainWindow.Draggable = true
MainWindow.Parent = ScreenGui

-- Title/Top Bar for Main Window
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 30)
TopBar.BackgroundColor3 = DARK_GRAY
TopBar.BorderSizePixel = 0
TopBar.Parent = MainWindow

-- Close Button (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 1, 0)
CloseBtn.Position = UDim2.new(1, -30, 0, 0)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "X"
CloseBtn.TextColor3 = WHITE
CloseBtn.TextSize = 18
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.Parent = TopBar

-- Minimize Button (–)
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 1, 0)
MinimizeBtn.Position = UDim2.new(1, -60, 0, 0)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "–"
MinimizeBtn.TextColor3 = WHITE
MinimizeBtn.TextSize = 18
MinimizeBtn.Font = Enum.Font.SourceSansBold
MinimizeBtn.Parent = TopBar

-- Main Label ("tp everyone to user:")
local MainLabel = Instance.new("TextLabel")
MainLabel.Size = UDim2.new(1, 0, 0, 60)
MainLabel.Position = UDim2.new(0, 0, 0, 40)
MainLabel.BackgroundTransparency = 1
MainLabel.Text = "tp everyone to\nuser:"
MainLabel.TextColor3 = WHITE
MainLabel.TextSize = 24
MainLabel.Font = Enum.Font.SourceSansBold
MainLabel.Parent = MainWindow

-- TextBox ("type username...")
local TextBox = Instance.new("TextBox")
TextBox.Size = UDim2.new(0, 240, 0, 45)
TextBox.Position = UDim2.new(0.5, -120, 0, 110)
TextBox.BackgroundColor3 = WHITE
TextBox.BorderSizePixel = 0
TextBox.Text = ""
TextBox.PlaceholderText = "type username..."
TextBox.TextColor3 = BLACK
TextBox.TextSize = 20
TextBox.Font = Enum.Font.SourceSans
TextBox.Parent = MainWindow

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 4)
UICorner.Parent = TextBox

-- Teleport Button
local ActionBtn = Instance.new("TextButton")
ActionBtn.Size = UDim2.new(0, 240, 0, 35)
ActionBtn.Position = UDim2.new(0.5, -120, 0, 165)
ActionBtn.BackgroundColor3 = DARK_GRAY
ActionBtn.Text = "Teleport Everyone"
ActionBtn.TextColor3 = WHITE
ActionBtn.TextSize = 16
ActionBtn.Font = Enum.Font.SourceSansBold
ActionBtn.Parent = MainWindow

local ActionCorner = Instance.new("UICorner")
ActionCorner.CornerRadius = UDim.new(0, 4)
ActionCorner.Parent = ActionBtn


---------------------------------------------------------
-- 2. MINIMIZED BAR (The long rectangle/bar view)
---------------------------------------------------------
local MinimizedBar = Instance.new("Frame")
MinimizedBar.Name = "MinimizedBar"
MinimizedBar.Size = UDim2.new(0, 320, 0, 35)
MinimizedBar.Position = MainWindow.Position
MinimizedBar.BackgroundColor3 = BLACK
MinimizedBar.BorderSizePixel = 0
MinimizedBar.Visible = false
MinimizedBar.Active = true
MinimizedBar.Draggable = true
MinimizedBar.Parent = ScreenGui

local BarLabel = Instance.new("TextLabel")
BarLabel.Size = UDim2.new(1, -40, 1, 0)
BarLabel.Position = UDim2.new(0, 10, 0, 0)
BarLabel.BackgroundTransparency = 1
BarLabel.Text = "teleport everyone button"
BarLabel.TextColor3 = WHITE
BarLabel.TextSize = 16
BarLabel.TextXAlignment = Enum.TextXAlignment.Left
BarLabel.Font = Enum.Font.SourceSansBold
BarLabel.Parent = MinimizedBar

local ExpandBtn = Instance.new("TextButton")
ExpandBtn.Size = UDim2.new(0, 35, 1, 0)
ExpandBtn.Position = UDim2.new(1, -35, 0, 0)
ExpandBtn.BackgroundTransparency = 1
ExpandBtn.Text = "⬜"
ExpandBtn.TextColor3 = WHITE
ExpandBtn.TextSize = 14
ExpandBtn.Parent = MinimizedBar


---------------------------------------------------------
-- 3. CORE LOGIC (With Freeze/Lock Mechanism)
---------------------------------------------------------
local Players = game:GetService("Players")

-- Helper function to find a player by partial name
local function findPlayer(nameString)
    if nameString == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if string.lower(p.Name):sub(1, #nameString) == string.lower(nameString) or 
           string.lower(p.DisplayName):sub(1, #nameString) == string.lower(nameString) then
            return p
        end
    end
    return nil
end

-- Teleport and Lock Execution
local function executeTeleport()
    local targetUser = TextBox.Text
    local targetPlayer = findPlayer(targetUser)
    
    if not targetPlayer then
        ActionBtn.Text = "Player not found!"
        task.wait(1.5)
        ActionBtn.Text = "Teleport Everyone"
        return
    end
    
    local targetChar = targetPlayer.Character
    if not targetChar or not targetChar:FindFirstChild("HumanoidRootPart") then
        ActionBtn.Text = "Target has no character!"
        task.wait(1.5)
        ActionBtn.Text = "Teleport Everyone"
        return
    end
    
    local targetRoot = targetChar.HumanoidRootPart
    
    -- Loop and lock everyone EXCEPT the target player
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= targetPlayer then
            pcall(function()
                local char = p.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    -- Teleport them right onto the target player
                    char.HumanoidRootPart.CFrame = targetRoot.CFrame * CFrame.new(0, 2, 0)
                    
                    -- Crucial change: Completely locks them so they cannot move away
                    char.HumanoidRootPart.Anchored = true
                end
            end)
        end
    end
end

-- Wire up Button Events
ActionBtn.MouseButton1Click:Connect(executeTeleport)

-- Minimize/Maximize Events referencing layout shown in "Untitled21_20260617174215.png"
MinimizeBtn.MouseButton1Click:Connect(function()
    MinimizedBar.Position = MainWindow.Position
    MainWindow.Visible = false
    MinimizedBar.Visible = true
end)

ExpandBtn.MouseButton1Click:Connect(function()
    MainWindow.Position = MinimizedBar.Position
    MinimizedBar.Visible = false
    MainWindow.Visible = true
end)

CloseBtn.MouseButton1Click:Connect(function()
    -- Safely unanchor players before removing GUI if desired
    for _, p in ipairs(Players:GetPlayers()) do
        pcall(function()
            if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                p.Character.HumanoidRootPart.Anchored = false
            end
        end)
    end
    ScreenGui:Destroy()
end)
