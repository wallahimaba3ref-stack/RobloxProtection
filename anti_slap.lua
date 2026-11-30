-- [[ سكربت الحماية من الصفعة V2 - Anti-Slap Enhanced ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local function getGuiParent()
	local ok, res = pcall(function()
		return gethui and gethui() or CoreGui
	end)
	return (ok and res) or PlayerGui
end

local parentGui = getGuiParent()
local old = parentGui:FindFirstChild("AntiSlapV2Gui")
if old then
	old:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntiSlapV2Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = parentGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 275, 0, 132)
MainFrame.Position = UDim2.new(0.5, -137, 0.35, -65)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 22, 28)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(55, 200, 135)
Stroke.Thickness = 1.5
Stroke.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 0, 32)
Title.Position = UDim2.new(0, 10, 0, 6)
Title.BackgroundTransparency = 1
Title.Text = "الحماية من الصفعة V2"
Title.TextColor3 = Color3.fromRGB(230, 255, 242)
Title.TextSize = 14
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Right
Title.Parent = MainFrame

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(1, -24, 0, 46)
ToggleBtn.Position = UDim2.new(0, 12, 0, 54)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 150, 98)
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.Text = "الحماية V2: مفعّلة"
ToggleBtn.TextSize = 14
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = MainFrame
Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(0, 8)

-- سحب الواجهة
do
	local dragging, dragStart, startPos
	MainFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = MainFrame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local enabled = true
local MAX_SAFE_SPEED = 55
local MAX_SAFE_ANGULAR = 20

local function clearKnockbackForces(char)
	for _, obj in ipairs(char:GetDescendants()) do
		if obj:IsA("BodyVelocity")
			or obj:IsA("BodyAngularVelocity")
			or obj:IsA("BodyThrust")
			or obj:IsA("LinearVelocity")
			or obj:IsA("AngularVelocity") then
			pcall(function()
				if obj:IsA("BodyVelocity") or obj:IsA("BodyAngularVelocity") or obj:IsA("BodyThrust") then
					obj:Destroy()
				else
					obj.Enabled = false
				end
			end)
		end
	end
end

ToggleBtn.MouseButton1Click:Connect(function()
	enabled = not enabled
	ToggleBtn.Text = enabled and "الحماية V2: مفعّلة" or "الحماية V2: متوقفة"
	ToggleBtn.BackgroundColor3 = enabled and Color3.fromRGB(35, 150, 98) or Color3.fromRGB(135, 45, 55)
end)

RunService.Heartbeat:Connect(function()
	if not enabled then return end

	local char = LocalPlayer.Character
	if not char then return end

	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")

	clearKnockbackForces(char)

	if hum then
		if hum.PlatformStand then
			hum.PlatformStand = false
		end
		local state = hum:GetState()
		if state == Enum.HumanoidStateType.Ragdoll
			or state == Enum.HumanoidStateType.FallingDown
			or state == Enum.HumanoidStateType.Physics then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	if root then
		local linVel = root.AssemblyLinearVelocity
		local angVel = root.AssemblyAngularVelocity

		if linVel.Magnitude > MAX_SAFE_SPEED then
			root.AssemblyLinearVelocity = Vector3.new(0, math.clamp(linVel.Y, -20, 20), 0)
		end

		if angVel.Magnitude > MAX_SAFE_ANGULAR then
			root.AssemblyAngularVelocity = Vector3.zero
		end
	end
end)
