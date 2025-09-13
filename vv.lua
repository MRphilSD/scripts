local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")

local player = Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")
local hrp = char:WaitForChild("HumanoidRootPart")

-- Create ScreenGui
local mainGui = Instance.new("ScreenGui")
mainGui.Name = "FlyGui"
mainGui.Parent = player:WaitForChild("PlayerGui")
mainGui.ResetOnSpawn = false
mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Main Frame
local frame = Instance.new("Frame")
frame.Parent = mainGui
frame.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
frame.Size = UDim2.new(0, 250, 0, 320)
frame.Position = UDim2.new(0.05, 0, 0.3, 0)
frame.ClipsDescendants = true
frame.BorderSizePixel = 0
frame.AnchorPoint = Vector2.new(0, 0)
frame.Active = true
frame.Draggable = true
frame.Name = "MainFrame"
frame.BackgroundTransparency = 0.15
frame.BorderColor3 = Color3.new(0,0,0)
frame.Roundness = 5

-- UIListLayout for buttons
local layout = Instance.new("UIListLayout")
layout.Parent = frame
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 10)

-- Title Label
local titleLabel = Instance.new("TextLabel")
titleLabel.Parent = frame
titleLabel.Size = UDim2.new(1, 0, 0, 40)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "FLY GUI V4"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 24
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextStrokeTransparency = 0.6
titleLabel.LayoutOrder = 0
titleLabel.TextWrapped = true

-- Function to create a styled button with description inside
local function createButton(name, text, color, description)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Parent = frame
    button.Size = UDim2.new(1, -20, 0, 50)
    button.BackgroundColor3 = color
    button.Text = text
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 20
    button.TextColor3 = Color3.new(0,0,0)
    button.AutoButtonColor = true
    button.LayoutOrder = #frame:GetChildren() + 1

    -- Description Label inside button
    local descLabel = Instance.new("TextLabel")
    descLabel.Parent = button
    descLabel.Size = UDim2.new(1, -10, 0, 18)
    descLabel.Position = UDim2.new(0, 5, 1, -20)
    descLabel.BackgroundTransparency = 1
    descLabel.Text = description
    descLabel.Font = Enum.Font.Gotham
    descLabel.TextSize = 14
    descLabel.TextColor3 = Color3.fromRGB(30,30,30)
    descLabel.TextWrapped = true
    descLabel.TextXAlignment = Enum.TextXAlignment.Left
    descLabel.RichText = true

    return button
end

-- Variables
local flying = false
local speed = 1
local maxSpeed = 50
local minSpeed = 1
local ctrl = {f = 0, b = 0, l = 0, r = 0}
local lastctrl = {f = 0, b = 0, l = 0, r = 0}
local bg, bv

-- Update speed display button text
local function updateSpeedDisplay()
    speedDisplay.Text = tostring(speed)
end

-- Fly toggle button
local flyButton = createButton("FlyToggle", "Toggle Fly", Color3.fromRGB(255, 223, 82), "Press to toggle flying mode ON/OFF.")
flyButton.LayoutOrder = 1

-- Speed Increase button
local speedIncrease = createButton("SpeedIncrease", "Speed +", Color3.fromRGB(102, 204, 255), "Increase flying speed by 1.")
speedIncrease.LayoutOrder = 2

-- Speed Decrease button
local speedDecrease = createButton("SpeedDecrease", "Speed -", Color3.fromRGB(255, 102, 102), "Decrease flying speed by 1, minimum is 1.")
speedDecrease.LayoutOrder = 3

-- Speed display label (readonly)
local speedDisplay = Instance.new("TextLabel")
speedDisplay.Parent = frame
speedDisplay.Size = UDim2.new(1, -20, 0, 40)
speedDisplay.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
speedDisplay.TextColor3 = Color3.new(1,1,1)
speedDisplay.Font = Enum.Font.GothamBold
speedDisplay.TextSize = 22
speedDisplay.Text = tostring(speed)
speedDisplay.LayoutOrder = 4
speedDisplay.TextWrapped = true
speedDisplay.TextXAlignment = Enum.TextXAlignment.Center
speedDisplay.TextYAlignment = Enum.TextYAlignment.Center
speedDisplay.Name = "SpeedDisplay"

-- Up button
local upButton = createButton("UpButton", "Up", Color3.fromRGB(144, 238, 144), "Hold to ascend while flying.")
upButton.LayoutOrder = 5

-- Down button
local downButton = createButton("DownButton", "Down", Color3.fromRGB(255, 182, 193), "Hold to descend while flying.")
downButton.LayoutOrder = 6

-- Close button (top right)
local closeButton = Instance.new("TextButton")
closeButton.Parent = mainGui.MainFrame
closeButton.Size = UDim2.new(0, 30, 0, 30)
closeButton.Position = UDim2.new(1, -35, 0, 5)
closeButton.BackgroundColor3 = Color3.fromRGB(255, 85, 85)
closeButton.Text = "X"
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 20
closeButton.TextColor3 = Color3.new(1,1,1)
closeButton.AutoButtonColor = true
closeButton.Name = "CloseButton"

-- Variables for Up/Down hold
local movingUp = false
local movingDown = false

-- Fly control functions
local function startFly()
    if flying then return end
    flying = true

    local torsoPart
    if hum.RigType == Enum.HumanoidRigType.R6 then
        torsoPart = char:FindFirstChild("Torso") or hrp
    else
        torsoPart = char:FindFirstChild("UpperTorso") or hrp
    end

    bg = Instance.new("BodyGyro", torsoPart)
    bg.P = 9000
    bg.maxTorque = Vector3.new(1e6, 1e6, 1e6)
    bg.cframe = torsoPart.CFrame

    bv = Instance.new("BodyVelocity", torsoPart)
    bv.velocity = Vector3.new(0, 0.1, 0)
    bv.maxForce = Vector3.new(1e6, 1e6, 1e6)

    hum.PlatformStand = true

    -- Disable default animations
    player.Character.Animate.Disabled = true
    
    -- Flying loop
    spawn(function()
        while flying and char.Parent do
            RunService.RenderStepped:Wait()
            -- Calculate speed acceleration/deceleration
            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                speed = math.min(speed + 0.5 + (speed / maxSpeed), maxSpeed)
            else
                speed = math.max(speed - 1, 0)
            end
            
            -- Movement vector calculation
            if ctrl.l + ctrl.r ~= 0 or ctrl.f + ctrl.b ~= 0 then
                local camCFrame = workspace.CurrentCamera.CFrame
                bv.velocity = ((camCFrame.LookVector * (ctrl.f + ctrl.b)) + ((camCFrame * CFrame.new(ctrl.l + ctrl.r, (ctrl.f + ctrl.b) * 0.2, 0)).p - camCFrame.p)) * speed
                lastctrl = {f = ctrl.f, b = ctrl.b, l = ctrl.l, r = ctrl.r}
            elseif speed > 0 then
                local camCFrame = workspace.CurrentCamera.CFrame
                bv.velocity = ((camCFrame.LookVector * (lastctrl.f + lastctrl.b)) + ((camCFrame * CFrame.new(lastctrl.l + lastctrl.r, (lastctrl.f + lastctrl.b) * 0.2, 0)).p - camCFrame.p)) * speed
            else
                bv.velocity = Vector3.new(0, 0, 0)
            end

            -- Up/Down vertical movement
            if movingUp then
                bv.velocity = bv.velocity + Vector3.new(0, speed / 2, 0)
            elseif movingDown then
                bv.velocity = bv.velocity - Vector3.new(0, speed / 2, 0)
            end

            bg.cframe = workspace.CurrentCamera.CFrame * CFrame.Angles(-math.rad((ctrl.f + ctrl.b) * 50 * speed / maxSpeed), 0, 0)
        end
    end)
end

local function stopFly()
    if not flying then return end
    flying = false
    hum.PlatformStand = false
    player.Character.Animate.Disabled = false
    if bg then bg:Destroy() bg = nil end
    if bv then bv:Destroy() bv = nil end
    speed = math.max(speed, minSpeed)
    updateSpeedDisplay()
end

-- Toggle fly button connection
flyButton.MouseButton1Click:Connect(function()
    if flying then
        stopFly()
    else
        startFly()
    end
end)

-- Speed increase button connection
speedIncrease.MouseButton1Click:Connect(function()
    if speed < maxSpeed then
        speed = speed + 1
        updateSpeedDisplay()
    end
end)

-- Speed decrease button connection
speedDecrease.MouseButton1Click:Connect(function()
    if speed > minSpeed then
        speed = speed - 1
        updateSpeedDisplay()
    end
end)

-- Up button connections (hold to ascend)
upButton.MouseButton1Down:Connect(function()
    movingUp = true
end)
upButton.MouseButton1Up:Connect(function()
    movingUp = false
end)
upButton.MouseLeave:Connect(function()
    movingUp = false
end)

-- Down button connections (hold to descend)
downButton.MouseButton1Down:Connect(function()
    movingDown = true
end)
downButton.MouseButton1Up:Connect(function()
    movingDown = false
end)
downButton.MouseLeave:Connect(function()
    movingDown = false
end)

-- Close button connection
closeButton.MouseButton1Click:Connect(function()
    stopFly()
    mainGui:Destroy()
end)

-- Keyboard input detection for movement controls (WASD)
local UserInputService = game:GetService("UserInputService")
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then
            ctrl.f = 1
        elseif input.KeyCode == Enum.KeyCode.S then
            ctrl.b = -1
        elseif input.KeyCode == Enum.KeyCode.A then
            ctrl.l = -1
        elseif input.KeyCode == Enum.KeyCode.D then
            ctrl.r = 1
        end
    end
end)

UserInputService.InputEnded:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == Enum.KeyCode.W then
            ctrl.f = 0
        elseif input.KeyCode == Enum.KeyCode.S then
            ctrl.b = 0
        elseif input.KeyCode == Enum.KeyCode.A then
            ctrl.l = 0
        elseif input.KeyCode == Enum.KeyCode.D then
            ctrl.r = 0
        end
    end
end)

-- Reset flying state if character respawns
player.CharacterAdded:Connect(function(newChar)
    char = newChar
    hum = char:WaitForChild("Humanoid")
    hrp = char:WaitForChild("HumanoidRootPart")
    flying = false
    if bg then bg:Destroy() bg = nil end
    if bv then bv:Destroy() bv = nil end
    player.Character.Animate.Disabled = false
end)

-- Notification on load
StarterGui:SetCore("SendNotification", {
    Title = "FLY GUI V4",
    Text = "Created by XNEO - Fly toggle and speed control with smooth UI",
    Duration = 5,
    Icon = "rbxthumb://type=Asset&id=5107182114&w=150&h=150"
})
