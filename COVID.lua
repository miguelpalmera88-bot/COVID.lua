repeat task.wait() until game and game:IsLoaded()

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer

_G.COVID_HUB = _G.COVID_HUB or {}
local HUB = _G.COVID_HUB

HUB.Config = HUB.Config or {
	Name = "COVID HUB",
	Accent = Color3.fromRGB(165, 80, 255),
	AccentAlt = Color3.fromRGB(0, 200, 255),
	BG = Color3.fromRGB(10, 10, 14),
	Panel = Color3.fromRGB(15, 15, 21),
	Card = Color3.fromRGB(22, 22, 30),
	Text = Color3.fromRGB(242, 242, 248),
	SubText = Color3.fromRGB(165, 165, 180),
	Off = Color3.fromRGB(38, 38, 48),

	NormalSpeed = 60,
	CarrySpeed = 30,
	LaggerSpeed = 15,
	LaggerCarrySpeed = 24.5,
	CarryMode = false,
	LaggerMode = false,

	AutoBat = false,
	TPBat = false,
	TPBatRange = 100,
	AutoSwing = true,
	BatCounter = false,
	BodyLock = false,
	BodyLockRange = 20,

	AutoSteal = false,
	StealRadius = 12,
	HoldMax = 1.5,

	AutoLeft = false,
	AutoRight = false,
	InfJump = false,
	AutoTPDown = false,
	TPDownHeight = 20,

	AntiRagdoll = false,
	AntiFling = false,
	ESP = false,
	AntiLag = false,
	CustomFOV = 70,
	UILocked = false,

	Keys = {
		Speed = Enum.KeyCode.Q,
		Lagger = Enum.KeyCode.R,
		Aimbot = Enum.KeyCode.E,
		TPBat = Enum.KeyCode.T,
		Drop = Enum.KeyCode.X,
		TPDown = Enum.KeyCode.F,
		AutoLeft = Enum.KeyCode.Z,
		AutoRight = Enum.KeyCode.C,
		ToggleUI = Enum.KeyCode.RightShift,
	}
}

HUB.StealInfo = HUB.StealInfo or {
	active = false,
	startTime = 0,
	status = "Idle",
}

local C = HUB.Config

function HUB.GetCharParts()
	local char = LP.Character
	if not char then return nil end
	return char, char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("Head")
end

function HUB.GetActiveSpeed()
	if C.LaggerMode and C.CarryMode then return C.LaggerCarrySpeed
	elseif C.LaggerMode then return C.LaggerSpeed
	elseif C.CarryMode then return C.CarrySpeed
	end
	return C.NormalSpeed
end

function HUB.GetNearestPlayer(maxDist)
	local _, hrp = HUB.GetCharParts()
	if not hrp then return nil, math.huge end
	local bestPlr, bestDist = nil, maxDist or math.huge
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			local tHRP = plr.Character:FindFirstChild("HumanoidRootPart")
			local tHum = plr.Character:FindFirstChildOfClass("Humanoid")
			if tHRP and tHum and tHum.Health > 0 then
				local d = (tHRP.Position - hrp.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestPlr = plr
				end
			end
		end
	end
	return bestPlr, bestDist
end

function HUB.SwingTool(nameList)
	local char = LP.Character
	if not char then return end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool and LP:FindFirstChild("Backpack") then
		for _, item in ipairs(LP.Backpack:GetChildren()) do
			if item:IsA("Tool") then
				local lower = item.Name:lower()
				for _, pat in ipairs(nameList) do
					if lower:find(pat) then
						tool = item
						item.Parent = char
						break
					end
				end
			end
			if tool then break end
		end
	end
	if tool then pcall(function() tool:Activate() end) end
end

local function findNearestPrompt()
	local _, hrp = HUB.GetCharParts()
	if not hrp then return nil end
	local closest, bestDist = nil, C.StealRadius
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			local p = desc.Parent
			local pos = p and (p:IsA("BasePart") and p.Position or (p:IsA("Model") and p:GetPivot().Position))
			if pos then
				local d = (pos - hrp.Position).Magnitude
				if d <= bestDist then
					bestDist = d
					closest = desc
				end
			end
		end
	end
	return closest
end

local function triggerPrompt(prompt)
	if not prompt then return end
	HUB.StealInfo.active = true
	HUB.StealInfo.startTime = tick()
	HUB.StealInfo.status = "Stealing: " .. (prompt.ActionText ~= "" and prompt.ActionText or prompt.Name)

	local ok = pcall(function()
		if fireproximityprompt then
			fireproximityprompt(prompt)
			return
		end
		prompt:InputHoldBegin()
		task.wait(math.min(prompt.HoldDuration > 0 and prompt.HoldDuration or 0.35, C.HoldMax))
		prompt:InputHoldEnd()
	end)

	HUB.StealInfo.active = false
	HUB.StealInfo.status = ok and "Completed" or "Failed"
end

task.spawn(function()
	while true do
		task.wait(0.12)
		if C.AutoSteal and not HUB.StealInfo.active then
			local prompt = findNearestPrompt()
			if prompt then triggerPrompt(prompt) end
		end
	end
end)

local function moveWaypoints(points)
	for _, pos in ipairs(points) do
		if not (C.AutoLeft or C.AutoRight) then break end
		local _, hrp, hum = HUB.GetCharParts()
		if not hrp or not hum then break end
		hum:MoveTo(pos)
		local t0 = tick()
		while (Vector3.new(hrp.Position.X, 0, hrp.Position.Z) - Vector3.new(pos.X, 0, pos.Z)).Magnitude > 3 do
			if not (C.AutoLeft or C.AutoRight) or (tick() - t0) > 6 then break end
			task.wait(0.05)
		end
	end
end

task.spawn(function()
	while true do
		task.wait(0.1)
		local _, hrp = HUB.GetCharParts()
		if hrp then
			local p = hrp.Position
			if C.AutoLeft then
				moveWaypoints({ p + Vector3.new(-25, 0, 0), p + Vector3.new(-25, 0, -25) })
			elseif C.AutoRight then
				moveWaypoints({ p + Vector3.new(25, 0, 0), p + Vector3.new(25, 0, -25) })
			end
		end
	end
end)

function HUB.RunDrop()
	local _, hrp = HUB.GetCharParts()
	if not hrp then return end
	hrp.AssemblyLinearVelocity = Vector3.new(0, 45, 0)
	task.wait(0.15)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LP.Character }
	local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -250, 0), params)
	if hit then hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0)) end
end

function HUB.RunTPDown(force)
	local _, hrp = HUB.GetCharParts()
	if not hrp then return end
	if not force and hrp.Position.Y < C.TPDownHeight then return end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { LP.Character }
	local hit = Workspace:Raycast(hrp.Position, Vector3.new(0, -300, 0), params)
	if hit then hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0)) end
end

UIS.JumpRequest:Connect(function()
	if C.InfJump then
		local _, hrp, hum = HUB.GetCharParts()
		if hrp and hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
			hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 52, hrp.AssemblyLinearVelocity.Z)
		end
	end
end)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local HUB = _G.COVID_HUB
local C = HUB.Config

pcall(function() if CoreGui:FindFirstChild("CovidHubESP") then CoreGui.CovidHubESP:Destroy() end end)

local espFolder = Instance.new("Folder")
espFolder.Name = "CovidHubESP"
espFolder.Parent = CoreGui

function HUB.UpdateESP()
	espFolder:ClearAllChildren()
	if not C.ESP then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP and plr.Character then
			local hl = Instance.new("Highlight")
			hl.Name = plr.Name
			hl.Adornee = plr.Character
			hl.FillColor = C.Accent
			hl.OutlineColor = C.AccentAlt
			hl.FillTransparency = 0.65
			hl.OutlineTransparency = 0.1
			hl.Parent = espFolder
		end
	end
end

Players.PlayerAdded:Connect(function() if C.ESP then task.wait(1); HUB.UpdateESP() end end)
Players.PlayerRemoving:Connect(function() if C.ESP then HUB.UpdateESP() end end)

function HUB.SetAntiLag(enabled)
	pcall(function()
		Lighting.GlobalShadows = not enabled
		for _, v in ipairs(Workspace:GetDescendants()) do
			if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Beam") then
				v.Enabled = not enabled
			elseif v:IsA("BasePart") then
				v.Material = enabled and Enum.Material.SmoothPlastic or v.Material
			end
		end
	end)
end

RunService.Heartbeat:Connect(function()
	local char, hrp, hum = HUB.GetCharParts()
	if not char or not hrp or not hum then return end

	hum.WalkSpeed = HUB.GetActiveSpeed()

	if C.AntiFling then
		local v = hrp.AssemblyLinearVelocity
		if Vector3.new(v.X, 0, v.Z).Magnitude > 85 or math.abs(v.Y) > 120 then
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end
	end

	if C.AntiRagdoll then
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.FallingDown then
			hum:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end

	if C.AutoTPDown and hrp.Position.Y >= C.TPDownHeight then
		HUB.RunTPDown(true)
	end

	if C.BatCounter then
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Physics then
			HUB.SwingTool({ "bat", "slap" })
		end
	end

	if C.BodyLock then
		local target = HUB.GetNearestPlayer(C.BodyLockRange)
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
			local tPos = target.Character.HumanoidRootPart.Position
			hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(tPos.X, hrp.Position.Y, tPos.Z))
		end
	end

	if C.AutoBat or C.TPBat then
		local target, dist = HUB.GetNearestPlayer(C.TPBat and C.TPBatRange or 75)
		if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
			local tHRP = target.Character.HumanoidRootPart
			local dir = (tHRP.Position - hrp.Position)
			if C.TPBat then
				hrp.CFrame = tHRP.CFrame * CFrame.new(0, 0, 3.2)
			elseif dist > 3 then
				local flat = Vector3.new(dir.X, 0, dir.Z).Unit
				hrp.AssemblyLinearVelocity = Vector3.new(flat.X * 62, hrp.AssemblyLinearVelocity.Y, flat.Z * 62)
			end
			if C.AutoSwing then HUB.SwingTool({ "bat", "slap" }) end
		end
	end

	if Camera and Camera.FieldOfView ~= C.CustomFOV then
		Camera.FieldOfView = C.CustomFOV
	end
end)
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LP = game:GetService("Players").LocalPlayer

local HUB = _G.COVID_HUB
local C = HUB.Config
local IsMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

local function cleanupUI()
	for _, n in ipairs({ "CovidHub", "CovidHubMobile" }) do
		pcall(function() if CoreGui:FindFirstChild(n) then CoreGui[n]:Destroy() end end)
		local pg = LP:FindFirstChild("PlayerGui")
		if pg then pcall(function() if pg:FindFirstChild(n) then pg[n]:Destroy() end end) end
	end
end
cleanupUI()

local gui = Instance.new("ScreenGui")
gui.Name = "CovidHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = CoreGui

local w = IsMobile and 275 or 410
local h = IsMobile and 370 or 450

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(w, h)
main.Position = UDim2.new(0.5, -w/2, 0.5, -h/2)
main.BackgroundColor3 = C.BG
main.BorderSizePixel = 0
main.Active = true
main.Draggable = not C.UILocked
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", main).Color = C.Accent

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 44)
header.BackgroundColor3 = C.Panel
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -90, 1, 0)
titleLbl.Position = UDim2.fromOffset(14, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = C.Name .. "  •  V1"
titleLbl.TextColor3 = C.Text
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 15
titleLbl.Parent = header

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(32, 28)
minBtn.Position = UDim2.new(1, -72, 0.5, -14)
minBtn.BackgroundColor3 = C.Card
minBtn.Text = "-"
minBtn.TextColor3 = C.Text
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16
minBtn.Parent = header
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(32, 28)
closeBtn.Position = UDim2.new(1, -36, 0.5, -14)
closeBtn.BackgroundColor3 = Color3.fromRGB(160, 35, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = C.Text
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = header
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local stealBar = Instance.new("Frame")
stealBar.Size = UDim2.fromOffset(230, 26)
stealBar.Position = UDim2.new(0.5, -115, 0, 10)
stealBar.BackgroundColor3 = C.Panel
stealBar.BorderSizePixel = 0
stealBar.Parent = gui
Instance.new("UICorner", stealBar).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", stealBar).Color = C.AccentAlt

local stealFill = Instance.new("Frame")
stealFill.Size = UDim2.new(0, 0, 1, 0)
stealFill.BackgroundColor3 = C.Accent
stealFill.BorderSizePixel = 0
stealFill.Parent = stealBar
Instance.new("UICorner", stealFill).CornerRadius = UDim.new(0, 8)

local stealText = Instance.new("TextLabel")
stealText.Size = UDim2.fromScale(1, 1)
stealText.BackgroundTransparency = 1
stealText.Text = "Steal: Idle"
stealText.TextColor3 = C.Text
stealText.Font = Enum.Font.GothamBold
stealText.TextSize = 11
stealText.ZIndex = 2
stealText.Parent = stealBar

RunService.RenderStepped:Connect(function()
	if HUB.StealInfo.active then
		local pct = math.clamp((tick() - HUB.StealInfo.startTime) / C.HoldMax, 0, 1)
		stealFill.Size = UDim2.new(pct, 0, 1, 0)
		stealText.Text = HUB.StealInfo.status
	else
		stealFill.Size = UDim2.new(0, 0, 1, 0)
		stealText.Text = "Auto Steal: " .. (C.AutoSteal and HUB.StealInfo.status or "OFF")
	end
end)

local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(0, 104, 1, -52)
tabBar.Position = UDim2.fromOffset(8, 48)
tabBar.BackgroundColor3 = C.Panel
tabBar.BorderSizePixel = 0
tabBar.Parent = main
Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 10)

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.Padding = UDim.new(0, 6)
tabLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Instance.new("UIPadding", tabBar).PaddingTop = UDim.fromOffset(8)

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -124, 1, -52)
contentArea.Position = UDim2.fromOffset(118, 48)
contentArea.BackgroundTransparency = 1
contentArea.Parent = main

local pages, tabButtons = {}, {}

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.fromScale(1, 1)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 3
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.Visible = false
	page.Parent = contentArea
	Instance.new("UIListLayout", page).Padding = UDim.new(0, 7)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -10, 0, 32)
	btn.BackgroundColor3 = C.Card
	btn.Text = name
	btn.TextColor3 = C.SubText
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.Parent = tabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 7)

	btn.MouseButton1Click:Connect(function()
		for k, p in pairs(pages) do p.Visible = (k == name) end
		for k, b in pairs(tabButtons) do
			b.BackgroundColor3 = (k == name) and C.Accent or C.Card
			b.TextColor3 = (k == name) and C.Text or C.SubText
		end
	end)

	pages[name] = page
	tabButtons[name] = btn
	return page
end

local function addToggle(page, label, initial, callback)
	local state = initial or false
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 34)
	row.BackgroundColor3 = C.Card
	row.BorderSizePixel = 0
	row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = C.Text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.Parent = row

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.fromOffset(46, 22)
	sw.Position = UDim2.new(1, -54, 0.5, -11)
	sw.BackgroundColor3 = state and C.Accent or C.Off
	sw.Text = state and "ON" or "OFF"
	sw.TextColor3 = C.Text
	sw.Font = Enum.Font.GothamBold
	sw.TextSize = 10
	sw.Parent = row
	Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

	sw.MouseButton1Click:Connect(function()
		state = not state
		sw.BackgroundColor3 = state and C.Accent or C.Off
		sw.Text = state and "ON" or "OFF"
		if callback then callback(state) end
	end)
end

local function addAction(page, label, btnText, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 34)
	row.BackgroundColor3 = C.Card
	row.BorderSizePixel = 0
	row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -96, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = C.Text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.Parent = row

	local act = Instance.new("TextButton")
	act.Size = UDim2.fromOffset(80, 24)
	act.Position = UDim2.new(1, -88, 0.5, -12)
	act.BackgroundColor3 = C.AccentAlt
	act.Text = btnText
	act.TextColor3 = C.BG
	act.Font = Enum.Font.GothamBold
	act.TextSize = 11
	act.Parent = row
	Instance.new("UICorner", act).CornerRadius = UDim.new(0, 6)

	act.MouseButton1Click:Connect(function() if callback then callback() end end)
end

local function addNumberBox(page, label, defaultVal, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -4, 0, 34)
	row.BackgroundColor3 = C.Card
	row.BorderSizePixel = 0
	row.Parent = page
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -76, 1, 0)
	lbl.Position = UDim2.fromOffset(10, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = label
	lbl.TextColor3 = C.Text
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.fromOffset(58, 24)
	box.Position = UDim2.new(1, -66, 0.5, -12)
	box.BackgroundColor3 = C.Panel
	box.Text = tostring(defaultVal)
	box.TextColor3 = C.Text
	box.Font = Enum.Font.GothamBold
	box.TextSize = 11
	box.ClearTextOnFocus = false
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

	box.FocusLost:Connect(function()
		local n = tonumber(box.Text)
		if n and callback then callback(n) else box.Text = tostring(defaultVal) end
	end)
end

local pSpeed = createPage("Speed")
local pCombat = createPage("Combat")
local pMove = createPage("Move")
local pVisual = createPage("Visual")
local pMisc = createPage("Misc")

addToggle(pSpeed, "Carry Speed Mode", false, function(v) C.CarryMode = v end)
addToggle(pSpeed, "Lagger Mode", false, function(v) C.LaggerMode = v end)
addNumberBox(pSpeed, "Normal Speed", C.NormalSpeed, function(v) C.NormalSpeed = v end)
addNumberBox(pSpeed, "Carry Speed", C.CarrySpeed, function(v) C.CarrySpeed = v end)
addNumberBox(pSpeed, "Lagger Speed", C.LaggerSpeed, function(v) C.LaggerSpeed = v end)
addNumberBox(pSpeed, "Lagger Carry", C.LaggerCarrySpeed, function(v) C.LaggerCarrySpeed = v end)

addToggle(pCombat, "Auto Steal", false, function(v) C.AutoSteal = v end)
addNumberBox(pCombat, "Steal Radius", C.StealRadius, function(v) C.StealRadius = v end)
addToggle(pCombat, "Bat Aimbot", false, function(v) C.AutoBat = v end)
addToggle(pCombat, "TP Bat", false, function(v) C.TPBat = v end)
addToggle(pCombat, "Auto Swing", true, function(v) C.AutoSwing = v end)
addToggle(pCombat, "Bat Counter", false, function(v) C.BatCounter = v end)
addToggle(pCombat, "Body Lock", false, function(v) C.BodyLock = v end)

addToggle(pMove, "Auto Left (Z)", false, function(v) C.AutoLeft = v end)
addToggle(pMove, "Auto Right (C)", false, function(v) C.AutoRight = v end)
addToggle(pMove, "Infinite Jump", false, function(v) C.InfJump = v end)
addToggle(pMove, "Auto TP Down", false, function(v) C.AutoTPDown = v end)
addNumberBox(pMove, "TP Down Height", C.TPDownHeight, function(v) C.TPDownHeight = v end)
addAction(pMove, "Drop Brainrot (X)", "DROP", HUB.RunDrop)
addAction(pMove, "TP Floor (F)", "TP", function() HUB.RunTPDown(true) end)

addToggle(pVisual, "Player ESP", false, function(v) C.ESP = v; HUB.UpdateESP() end)
addToggle(pVisual, "Anti Lag / FPS Boost", false, function(v) C.AntiLag = v; HUB.SetAntiLag(v) end)
addNumberBox(pVisual, "Camera FOV", C.CustomFOV, function(v) C.CustomFOV = math.clamp(v, 35, 120) end)

addToggle(pMisc, "Anti Ragdoll", false, function(v) C.AntiRagdoll = v end)
addToggle(pMisc, "Anti Fling", false, function(v) C.AntiFling = v end)
addToggle(pMisc, "Lock UI Drag", false, function(v) C.UILocked = v; main.Draggable = not v end)

pages.Speed.Visible = true
tabButtons.Speed.BackgroundColor3 = C.Accent
tabButtons.Speed.TextColor3 = C.Text

local minimized = false
minBtn.MouseButton1Click:Connect(function()
	minimized = not minimized
	tabBar.Visible = not minimized
	contentArea.Visible = not minimized
	main.Size = minimized and UDim2.fromOffset(w, 44) or UDim2.fromOffset(w, h)
end)

closeBtn.MouseButton1Click:Connect(function()
	gui:Destroy()
	pcall(function() CoreGui:FindFirstChild("CovidHubMobile"):Destroy() end)
end)

if IsMobile then
	local mGui = Instance.new("ScreenGui")
	mGui.Name = "CovidHubMobile"
	mGui.ResetOnSpawn = false
	mGui.Parent = CoreGui

	local mFrame = Instance.new("Frame")
	mFrame.Size = UDim2.fromOffset(150, 96)
	mFrame.Position = UDim2.new(1, -162, 0.5, -48)
	mFrame.BackgroundTransparency = 1
	mFrame.Parent = mGui

	local grid = Instance.new("UIGridLayout", mFrame)
	grid.CellSize = UDim2.fromOffset(70, 44)
	grid.CellPadding = UDim2.fromOffset(6, 6)

	local function quickBtn(text, fn)
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = C.Panel
		b.Text = text
		b.TextColor3 = C.Text
		b.Font = Enum.Font.GothamBold
		b.TextSize = 10
		b.Parent = mFrame
		Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
		Instance.new("UIStroke", b).Color = C.Accent
		b.MouseButton1Click:Connect(fn)
	end

	quickBtn("AIMBOT", function() C.AutoBat = not C.AutoBat end)
	quickBtn("DROP", HUB.RunDrop)
	quickBtn("TP DOWN", function() HUB.RunTPDown(true) end)
	quickBtn("STEAL", function() C.AutoSteal = not C.AutoSteal end)
end

UIS.InputBegan:Connect(function(input, gp)
	if gp then return end
	local kc = input.KeyCode
	if kc == C.Keys.ToggleUI then main.Visible = not main.Visible
	elseif kc == C.Keys.Speed then C.CarryMode = not C.CarryMode
	elseif kc == C.Keys.Lagger then C.LaggerMode = not C.LaggerMode
	elseif kc == C.Keys.Aimbot then C.AutoBat = not C.AutoBat
	elseif kc == C.Keys.TPBat then C.TPBat = not C.TPBat
	elseif kc == C.Keys.Drop then HUB.RunDrop()
	elseif kc == C.Keys.TPDown then HUB.RunTPDown(true)
	elseif kc == C.Keys.AutoLeft then C.AutoLeft = not C.AutoLeft
	elseif kc == C.Keys.AutoRight then C.AutoRight = not C.AutoRight
	end
end)
