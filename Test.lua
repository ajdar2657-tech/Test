-- =============================================
--   DELTA FLY SCRIPT ДЛЯ МОБИЛЬНОГО
--   Поддержка тач-управления + клавиатура
-- =============================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local flying = false
local flySpeed = 90
local bv, bg, connection = nil, nil, nil

-- =============== GUI ===============
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaMobileFly"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 280)
MainFrame.Position = UDim2.new(0.5, -160, 0.35, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 16)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundTransparency = 1
Title.Text = "🚀 Delta Fly Mobile"
Title.TextColor3 = Color3.fromRGB(0, 255, 170)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, -20, 0, 40)
SpeedLabel.Position = UDim2.new(0, 10, 0, 55)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "Скорость: " .. flySpeed
SpeedLabel.TextColor3 = Color3.fromRGB(220, 220, 220)
SpeedLabel.TextScaled = true
SpeedLabel.Font = Enum.Font.GothamSemibold
SpeedLabel.Parent = MainFrame

-- Кнопки скорости
local function createSpeedBtn(text, pos)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.4, 0, 0, 50)
	btn.Position = pos
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	btn.Text = text
	btn.TextColor3 = Color3.new(1,1,1)
	btn.TextScaled = true
	btn.Font = Enum.Font.GothamBold
	btn.Parent = MainFrame
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
	return btn
end

local BtnMinus = createSpeedBtn("-", UDim2.new(0.05, 0, 0, 105))
local BtnPlus  = createSpeedBtn("+", UDim2.new(0.55, 0, 0, 105))

-- Toggle
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0.9, 0, 0, 60)
ToggleBtn.Position = UDim2.new(0.05, 0, 0, 165)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 100)
ToggleBtn.Text = "ВКЛЮЧИТЬ ПОЛЁТ"
ToggleBtn.TextColor3 = Color3.new(1,1,1)
ToggleBtn.TextScaled = true
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = MainFrame
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 14)

-- Управление окном
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 45, 0, 45)
MinimizeBtn.Position = UDim2.new(1, -95, 0, 5)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "🗕"
MinimizeBtn.TextColor3 = Color3.new(1,1,1)
MinimizeBtn.TextScaled = true
MinimizeBtn.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 45, 0, 45)
CloseBtn.Position = UDim2.new(1, -45, 0, 5)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 80, 80)
CloseBtn.TextScaled = true
CloseBtn.Parent = MainFrame

-- Минимизированное окно
local MiniFrame = Instance.new("Frame")
MiniFrame.Size = UDim2.new(0, 180, 0, 70)
MiniFrame.Position = UDim2.new(0.5, -90, 0.1, 0)
MiniFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MiniFrame.Visible = false
MiniFrame.Active = true
MiniFrame.Draggable = true
MiniFrame.Parent = ScreenGui
Instance.new("UICorner", MiniFrame).CornerRadius = UDim.new(0, 16)

local MiniToggle = Instance.new("TextButton")
MiniToggle.Size = UDim2.new(1, -20, 1, -20)
MiniToggle.Position = UDim2.new(0, 10, 0, 10)
MiniToggle.BackgroundColor3 = Color3.fromRGB(0, 170, 100)
MiniToggle.Text = "FLY"
MiniToggle.TextColor3 = Color3.new(1,1,1)
MiniToggle.TextScaled = true
MiniToggle.Font = Enum.Font.GothamBold
MiniToggle.Parent = MiniFrame
Instance.new("UICorner", MiniToggle).CornerRadius = UDim.new(0, 12)

-- =============== ТАЧ УПРАВЛЕНИЕ ===============
local MoveFrame = Instance.new("Frame")
MoveFrame.Size = UDim2.new(0, 160, 0, 160)
MoveFrame.Position = UDim2.new(0, 20, 1, -190)
MoveFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
MoveFrame.BackgroundTransparency = 0.4
MoveFrame.Parent = ScreenGui
Instance.new("UICorner", MoveFrame).CornerRadius = UDim.new(1, 0)

local Joystick = Instance.new("Frame")
Joystick.Size = UDim2.new(0, 60, 0, 60)
Joystick.Position = UDim2.new(0.5, -30, 0.5, -30)
Joystick.BackgroundColor3 = Color3.fromRGB(0, 255, 170)
Joystick.Parent = MoveFrame
Instance.new("UICorner", Joystick).CornerRadius = UDim.new(1, 0)

local moveVector = Vector3.new(0,0,0)

-- =============== ФУНКЦИИ ===============
local function StartFlying()
	if flying then return end
	flying = true
	
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	
	bv = Instance.new("BodyVelocity")
	bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
	bv.Parent = root
	
	bg = Instance.new("BodyGyro")
	bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
	bg.P = 12000
	bg.Parent = root
	
	player.Character.Humanoid.PlatformStand = true
	
	connection = RunService.Heartbeat:Connect(function()
		if not flying or not root then return end
		
		local move = Vector3.new()
		local cf = camera.CFrame
		
		-- Клавиатура (на всякий случай)
		if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
		if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
		
		-- Тач управление
		move += moveVector
		
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) or UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3) then 
			move += Vector3.new(0,1,0) 
		end
		if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then 
			move -= Vector3.new(0,1,0) 
		end
		
		bv.Velocity = move.Magnitude > 0 and move.Unit * flySpeed or Vector3.new(0,0,0)
		bg.CFrame = cf
	end)
end

local function StopFlying()
	flying = false
	if connection then connection:Disconnect() end
	if bv then bv:Destroy() end
	if bg then bg:Destroy() end
	if player.Character and player.Character:FindFirstChild("Humanoid") then
		player.Character.Humanoid.PlatformStand = false
	end
end

-- =============== КНОПКИ ===============
BtnPlus.MouseButton1Click:Connect(function()
	flySpeed = flySpeed + 20
	SpeedLabel.Text = "Скорость: " .. flySpeed
end)

BtnMinus.MouseButton1Click:Connect(function()
	flySpeed = math.max(40, flySpeed - 20)
	SpeedLabel.Text = "Скорость: " .. flySpeed
end)

ToggleBtn.MouseButton1Click:Connect(function()
	if flying then
		StopFlying()
		ToggleBtn.Text = "ВКЛЮЧИТЬ ПОЛЁТ"
		ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 100)
	else
		StartFlying()
		ToggleBtn.Text = "ВЫКЛЮЧИТЬ ПОЛЁТ"
		ToggleBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
	end
end)

MiniToggle.MouseButton1Click:Connect(function() ToggleBtn.MouseButton1Click:Fire() end)
MinimizeBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false; MiniFrame.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function() StopFlying(); ScreenGui:Destroy() end)

-- =============== ДЖОЙСТИК ===============
local dragging = false
local center = Vector2.new()

Joystick.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		center = Joystick.AbsolutePosition + Joystick.AbsoluteSize/2
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		local mousePos = input.Position
		local direction = (mousePos - center)
		local distance = math.min(direction.Magnitude, 50)
		local unit = direction.Unit
		
		Joystick.Position = UDim2.new(0.5, -30 + unit.X * distance, 0.5, -30 + unit.Y * distance)
		
		moveVector = Vector3.new(unit.X, 0, unit.Y) * (distance / 50)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = false
		Joystick.Position = UDim2.new(0.5, -30, 0.5, -30)
		moveVector = Vector3.new(0,0,0)
