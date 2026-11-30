local ScriptTitle = "الحماية الشاملة"
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

if CoreGui:FindFirstChild("MaxShieldGUI") then
	CoreGui.MaxShieldGUI:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MaxShieldGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 115)
MainFrame.Position = UDim2.new(0.5, -110, 0.35, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 12)
FrameCorner.Parent = MainFrame

local FrameStroke = Instance.new("UIStroke")
FrameStroke.Color = Color3.fromRGB(0, 170, 255)
FrameStroke.Thickness = 1.5
FrameStroke.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, 0, 0, 35)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = ScriptTitle
TitleLabel.TextColor3 = Color3.fromRGB(235, 240, 255)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 14
TitleLabel.Parent = MainFrame

local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0.84, 0, 0, 46)
ToggleButton.Position = UDim2.new(0.08, 0, 0.42, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
ToggleButton.Text = "تشغيل الحماية"
ToggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextSize = 15
ToggleButton.AutoButtonColor = false
ToggleButton.Parent = MainFrame

local BtnCorner = Instance.new("UICorner")
BtnCorner.CornerRadius = UDim.new(0, 10)
BtnCorner.Parent = ToggleButton

local BtnStroke = Instance.new("UIStroke")
BtnStroke.Color = Color3.fromRGB(70, 75, 90)
BtnStroke.Thickness = 1
BtnStroke.Parent = ToggleButton

local isProtected = false
local shieldConnection = nil

local function enableProtection()
	shieldConnection = RunService.Heartbeat:Connect(function()
		local character = player.Character
		if character then
			if not character:FindFirstChildOfClass("ForceField") then
				local ff = Instance.new("ForceField")
				ff.Visible = true
				ff.Parent = character
			end
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					part.CanTouch = false
					if part.Anchored then
						part.Anchored = false
					end
				end
			end
			for _, obj in ipairs(character:GetChildren()) do
				if obj:IsA("BodyVelocity") or obj:IsA("BodyPosition") or obj:IsA("BodyGyro") then
					obj:Destroy()
				end
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
				humanoid.MaxHealth = math.huge
				humanoid.Health = math.huge
				if humanoid.WalkSpeed < 16 then
					humanoid.WalkSpeed = 16
				end
				if humanoid.JumpPower < 50 then
					humanoid.JumpPower = 50
				end
			end
		end
	end)
end

local function disableProtection()
	if shieldConnection then
		shieldConnection:Disconnect()
		shieldConnection = nil
	end
	local character = player.Character
	if character then
		local ff = character:FindFirstChildOfClass("ForceField")
		if ff then ff:Destroy() end
		for _, part in ipairs(character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanTouch = true
			end
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if humanoid then
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
			humanoid.MaxHealth = 100
			humanoid.Health = 100
		end
	end
end

ToggleButton.MouseButton1Click:Connect(function()
	isProtected = not isProtected
	if isProtected then
		ToggleButton.Text = "الحماية مفعّلة ✓"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
		BtnStroke.Color = Color3.fromRGB(74, 222, 128)
		FrameStroke.Color = Color3.fromRGB(74, 222, 128)
		enableProtection()
	else
		ToggleButton.Text = "تشغيل الحماية"
		ToggleButton.BackgroundColor3 = Color3.fromRGB(35, 39, 48)
		BtnStroke.Color = Color3.fromRGB(70, 75, 90)
		FrameStroke.Color = Color3.fromRGB(0, 170, 255)
		disableProtection()
	end
end)

