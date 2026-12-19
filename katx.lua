-- KP Custom Hub • Edición Enzaciao - Clarent (Whitelist rápida con Tecla G)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local function resolveBoomImage(fileName)
	local ok, asset = pcall(function()
		if type(getcustomasset) == "function" then
			return getcustomasset(fileName)
		end
		return nil
	end)
	if ok and type(asset) == "string" and asset ~= "" then
		return asset
	end
	return ""
end

local GRA_GRA_BOOM_IMAGE = resolveBoomImage("gra gra boom.png")

local ESP_FILL = Color3.fromRGB(16, 12, 14)
local ESP_OUTLINE = Color3.fromRGB(220, 28, 38)
local ESP_TEXT = Color3.fromRGB(245, 242, 244)

local THEME = {
	VantaBlack = Color3.fromRGB(10, 9, 11),
	MainBg = Color3.fromRGB(18, 16, 19),
	HeaderBg = Color3.fromRGB(24, 21, 25),
	CardBg = Color3.fromRGB(22, 19, 23),
	ControlBg = Color3.fromRGB(32, 27, 32),
	Stroke = Color3.fromRGB(58, 42, 46),
	HoverStroke = Color3.fromRGB(225, 28, 38),
	AccentActive = Color3.fromRGB(215, 24, 34),
	AccentSecondary = Color3.fromRGB(242, 112, 29),
	AccentGold = Color3.fromRGB(245, 184, 28),
	TextMain = Color3.fromRGB(245, 243, 245),
	TextDim = Color3.fromRGB(165, 158, 164)
}

local Config = {
	ESPEnabled = false,
	AimbotEnabled = false,
	AimbotPart = "Head",
	AimbotFOV = 240,
	CursorLockE = false,
	FPSBoostEnabled = false,
	AimbotSmoothness = 1.0,
	AimbotPrediction = 0.045,
	VisibilityCheck = false,
	TeamCheck = false,
	MaxLockFOVMultiplier = 2.0
}

local Whitelist = {} -- [UserId] = true
local ActiveAimbotPlayer = nil
local PlayerConnections = {}
local ESPCache = {}
local fpsBoostAppliedOnce = false

local function notify(msg)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "KAT X • Whitelist",
			Text = msg,
			Duration = 3
		})
	end)
end

local function isWhitelisted(player)
	return player and Whitelist[player.UserId] == true
end

local function getWhitelistCount()
	local n = 0
	for _ in pairs(Whitelist) do
		n = n + 1
	end
	return n
end

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or THEME.Stroke
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

local function setZIndexRecursive(root, z)
	if root:IsA("GuiObject") then
		root.ZIndex = z
	end
	for _, child in ipairs(root:GetDescendants()) do
		if child:IsA("GuiObject") then
			child.ZIndex = z
		end
	end
end

local function getGuiParent()
	local ok, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and coreGui then
		return coreGui
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

-- Limpiar instancia previa si ya estaba abierto
pcall(function()
	local old = getGuiParent():FindFirstChild("KP_EnzaciaoClarent_Hub")
	if old then old:Destroy() end
	local oldEsp = getGuiParent():FindFirstChild("KP_EnzaciaoClarent_ESP")
	if oldEsp then oldEsp:Destroy() end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KP_EnzaciaoClarent_Hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = getGuiParent()

local BubbleBtn = Instance.new("TextButton")
BubbleBtn.Name = "MenuBubble"
BubbleBtn.Size = UDim2.new(0, 46, 0, 46)
BubbleBtn.Position = UDim2.new(0, 20, 0.5, -23)
BubbleBtn.BackgroundColor3 = THEME.VantaBlack
BubbleBtn.Text = "EC"
BubbleBtn.TextColor3 = THEME.TextMain
BubbleBtn.Font = Enum.Font.GothamBold
BubbleBtn.TextSize = 14
BubbleBtn.BorderSizePixel = 0
BubbleBtn.Active = true
BubbleBtn.AutoButtonColor = false
BubbleBtn.Parent = ScreenGui
addCorner(BubbleBtn, 23)
local bubbleStroke = addStroke(BubbleBtn, THEME.AccentActive, 1.5)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 390, 0, 195)
MainFrame.Position = UDim2.new(0.5, -195, 0.5, -97)
MainFrame.BackgroundColor3 = THEME.MainBg
MainFrame.BackgroundTransparency = 0.45
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 14)
addStroke(MainFrame, THEME.Stroke, 1.3)

local BgImage = Instance.new("ImageLabel")
BgImage.Name = "MainBgImage"
BgImage.Size = UDim2.new(1, 0, 1, 0)
BgImage.Position = UDim2.new(0, 0, 0, 0)
BgImage.BackgroundTransparency = 1
BgImage.BorderSizePixel = 0
BgImage.Image = GRA_GRA_BOOM_IMAGE
BgImage.ImageTransparency = 0.35
BgImage.ScaleType = Enum.ScaleType.Crop
BgImage.ZIndex = 1
BgImage.Parent = MainFrame
addCorner(BgImage, 14)

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, -14, 0, 30)
TopBar.Position = UDim2.new(0, 7, 0, 7)
TopBar.BackgroundColor3 = THEME.HeaderBg
TopBar.BackgroundTransparency = 0.45
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.Parent = MainFrame
addCorner(TopBar, 9)
addStroke(TopBar, THEME.Stroke, 1)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -16, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.RichText = true
Title.Text = 'KAT X  •  <font color="#E11C26">ENZACIAO</font> <font color="#F5B81C">-</font> <font color="#F2701D">CLARENT</font>'
Title.TextColor3 = THEME.TextMain
Title.Font = Enum.Font.GothamBold
Title.TextSize = 12.5
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local LeftCol = Instance.new("Frame")
LeftCol.Name = "LeftColumn"
LeftCol.Size = UDim2.new(0.5, -10, 1, -49)
LeftCol.Position = UDim2.new(0, 7, 0, 42)
LeftCol.BackgroundColor3 = THEME.CardBg
LeftCol.BackgroundTransparency = 0.55
LeftCol.BorderSizePixel = 0
LeftCol.Parent = MainFrame
addCorner(LeftCol, 10)
addStroke(LeftCol, THEME.Stroke, 1)

local RightCol = Instance.new("Frame")
RightCol.Name = "RightColumn"
RightCol.Size = UDim2.new(0.5, -10, 1, -49)
RightCol.Position = UDim2.new(0.5, 3, 0, 42)
RightCol.BackgroundColor3 = THEME.CardBg
RightCol.BackgroundTransparency = 0.55
RightCol.BorderSizePixel = 0
RightCol.Parent = MainFrame
addCorner(RightCol, 10)
addStroke(RightCol, THEME.Stroke, 1)

local function toggleMenuVisibility()
	MainFrame.Visible = not MainFrame.Visible
	bubbleStroke.Color = MainFrame.Visible and THEME.AccentActive or THEME.Stroke
end

local function makeDraggable(handle, target)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			dragInput = input

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(TopBar, MainFrame)
makeDraggable(BubbleBtn, BubbleBtn)

local bubbleClickStart = nil
BubbleBtn.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		bubbleClickStart = input.Position
	end
end)

BubbleBtn.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 and bubbleClickStart then
		local moved = (input.Position - bubbleClickStart).Magnitude
		if moved < 6 then
			toggleMenuVisibility()
		end
		bubbleClickStart = nil
	end
end)

local function createToggle(parent, name, posY, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -14, 0, 26)
	btn.Position = UDim2.new(0, 7, 0, posY)
	btn.BackgroundColor3 = THEME.ControlBg
	btn.BackgroundTransparency = 0.4
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = parent
	addCorner(btn, 7)
	local stroke = addStroke(btn, THEME.Stroke, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -46, 1, 0)
	lbl.Position = UDim2.new(0, 8, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = name
	lbl.TextColor3 = THEME.TextMain
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = btn

	local pill = Instance.new("Frame")
	pill.Size = UDim2.new(0, 30, 0, 15)
	pill.Position = UDim2.new(1, -37, 0.5, -7.5)
	pill.BackgroundColor3 = Color3.fromRGB(48, 42, 46)
	pill.BorderSizePixel = 0
	pill.Parent = btn
	addCorner(pill, 7.5)

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 11, 0, 11)
	dot.Position = UDim2.new(0, 2, 0.5, -5.5)
	dot.BackgroundColor3 = THEME.TextDim
	dot.BorderSizePixel = 0
	dot.Parent = pill
	addCorner(dot, 5.5)

	local state = false
	local function setState(newState)
		state = newState
		if state then
			pill.BackgroundColor3 = THEME.AccentActive
			dot.Position = UDim2.new(1, -13, 0.5, -5.5)
			dot.BackgroundColor3 = THEME.TextMain
			stroke.Color = THEME.HoverStroke
		else
			pill.BackgroundColor3 = Color3.fromRGB(48, 42, 46)
			dot.Position = UDim2.new(0, 2, 0.5, -5.5)
			dot.BackgroundColor3 = THEME.TextDim
			stroke.Color = THEME.Stroke
		end
		callback(state)
	end

	btn.MouseEnter:Connect(function()
		if not state then
			stroke.Color = THEME.AccentSecondary
		end
	end)

	btn.MouseLeave:Connect(function()
		if not state then
			stroke.Color = THEME.Stroke
		end
	end)

	btn.MouseButton1Click:Connect(function()
		setState(not state)
	end)

	return btn, setState
end

local function applyLightFPSBoost()
	if fpsBoostAppliedOnce then return end
	fpsBoostAppliedOnce = true

	pcall(function()
		settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
	end)
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 1e6
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") or v:IsA("Atmosphere") then
				v.Enabled = false
			end
		end
	end)
	pcall(function()
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 1
		end
	end)

	task.spawn(function()
		local desc = workspace:GetDescendants()
		for i = 1, #desc do
			local obj = desc[i]
			if obj:IsA("BasePart") then
				obj.Material = Enum.Material.SmoothPlastic
				obj.CastShadow = false
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 1
			elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
				obj.Enabled = false
			end
			if i % 400 == 0 then
				task.wait()
			end
		end
	end)
end

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "KP_EnzaciaoClarent_ESP"
ESPFolder.Parent = getGuiParent()

local function clearESPForPlayer(player)
	if ActiveAimbotPlayer == player then
		ActiveAimbotPlayer = nil
	end
	local cached = ESPCache[player.UserId]
	if cached then
		if cached.Tag then cached.Tag:Destroy() end
		if cached.Highlight then cached.Highlight:Destroy() end
		ESPCache[player.UserId] = nil
	elseif player.Character then
		local hl = player.Character:FindFirstChild("KP_DarkHL")
		if hl then hl:Destroy() end
	end
end

local function updateESPForPlayer(player)
	if player == LocalPlayer then return end

	if not Config.ESPEnabled then
		clearESPForPlayer(player)
		return
	end

	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
	local head = char and char:FindFirstChild("Head")

	if not char or not hum or hum.Health <= 0 or not root then
		clearESPForPlayer(player)
		return
	end

	local cached = ESPCache[player.UserId]
	if not cached then
		local hl = char:FindFirstChild("KP_DarkHL") or Instance.new("Highlight")
		hl.Name = "KP_DarkHL"
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.FillColor = ESP_FILL
		hl.FillTransparency = 0.45
		hl.OutlineColor = ESP_OUTLINE
		hl.OutlineTransparency = 0.1
		hl.Adornee = char
		hl.Parent = char

		local tag = Instance.new("BillboardGui")
		tag.Name = "EnzaciaoClarentTag_" .. tostring(player.UserId)
		tag.Size = UDim2.new(0, 120, 0, 16)
		tag.StudsOffset = Vector3.new(0, 2.3, 0)
		tag.AlwaysOnTop = true
		tag.Parent = ESPFolder

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Name = "NameLbl"
		nameLbl.Size = UDim2.new(1, 0, 1, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.TextColor3 = ESP_TEXT
		nameLbl.TextStrokeColor3 = THEME.AccentActive
		nameLbl.TextStrokeTransparency = 0.35
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 9.5
		nameLbl.Parent = tag

		cached = {
			Highlight = hl,
			Tag = tag,
			NameLbl = nameLbl
		}
		ESPCache[player.UserId] = cached
	end

	cached.Highlight.Adornee = char
	cached.Tag.Adornee = head or root
	if isWhitelisted(player) then
		cached.NameLbl.Text = "[WL] " .. player.Name
		cached.NameLbl.TextColor3 = THEME.AccentGold
	else
		cached.NameLbl.Text = player.Name
		cached.NameLbl.TextColor3 = ESP_TEXT
	end
end

local function refreshAllESP()
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			updateESPForPlayer(player)
		end
	end
end

local function hookPlayer(player)
	if player == LocalPlayer then return end
	if PlayerConnections[player.UserId] then
		for _, conn in ipairs(PlayerConnections[player.UserId]) do
			conn:Disconnect()
		end
	end

	local conns = {}
	local function bindCharacter()
		task.defer(function()
			updateESPForPlayer(player)
		end)
	end

	if player.Character then
		bindCharacter()
	end

	table.insert(conns, player.CharacterAdded:Connect(bindCharacter))
	table.insert(conns, player.CharacterRemoving:Connect(function()
		clearESPForPlayer(player)
	end))

	PlayerConnections[player.UserId] = conns
end

for _, player in ipairs(Players:GetPlayers()) do
	hookPlayer(player)
end

Players.PlayerAdded:Connect(hookPlayer)
Players.PlayerRemoving:Connect(function(player)
	clearESPForPlayer(player)
	if PlayerConnections[player.UserId] then
		for _, conn in ipairs(PlayerConnections[player.UserId]) do
			conn:Disconnect()
		end
		PlayerConnections[player.UserId] = nil
	end
end)

task.spawn(function()
	while true do
		task.wait(0.5)
		if Config.ESPEnabled then
			refreshAllESP()
		end
	end
end)

-- COLUMNA IZQUIERDA
createToggle(LeftCol, "FPS Boost (Optimizar)", 8, function(v)
	Config.FPSBoostEnabled = v
	if v then
		applyLightFPSBoost()
	end
end)

local WLInfo = Instance.new("TextLabel")
WLInfo.Size = UDim2.new(1, -14, 0, 32)
WLInfo.Position = UDim2.new(0, 7, 0, 44)
WLInfo.BackgroundTransparency = 1
WLInfo.Text = "Apunta y pulsa [G]\npara agregar/quitar WL"
WLInfo.TextColor3 = THEME.TextDim
WLInfo.Font = Enum.Font.GothamMedium
WLInfo.TextSize = 10.5
WLInfo.TextXAlignment = Enum.TextXAlignment.Left
WLInfo.Parent = LeftCol

local WLCountLbl = Instance.new("TextLabel")
WLCountLbl.Size = UDim2.new(1, -14, 0, 18)
WLCountLbl.Position = UDim2.new(0, 7, 0, 80)
WLCountLbl.BackgroundTransparency = 1
WLCountLbl.Text = "En Whitelist: 0"
WLCountLbl.TextColor3 = THEME.AccentGold
WLCountLbl.Font = Enum.Font.GothamBold
WLCountLbl.TextSize = 11
WLCountLbl.TextXAlignment = Enum.TextXAlignment.Left
WLCountLbl.Parent = LeftCol

local function syncWLCount()
	WLCountLbl.Text = "En Whitelist: " .. tostring(getWhitelistCount())
end

local ClearWLBtn = Instance.new("TextButton")
ClearWLBtn.Size = UDim2.new(1, -14, 0, 26)
ClearWLBtn.Position = UDim2.new(0, 7, 0, 102)
ClearWLBtn.BackgroundColor3 = THEME.ControlBg
ClearWLBtn.BackgroundTransparency = 0.4
ClearWLBtn.Text = "Limpiar Whitelist"
ClearWLBtn.TextColor3 = THEME.TextMain
ClearWLBtn.Font = Enum.Font.GothamBold
ClearWLBtn.TextSize = 11
ClearWLBtn.AutoButtonColor = false
ClearWLBtn.Parent = LeftCol
addCorner(ClearWLBtn, 7)
addStroke(ClearWLBtn, THEME.AccentActive, 1)

ClearWLBtn.MouseButton1Click:Connect(function()
	table.clear(Whitelist)
	ActiveAimbotPlayer = nil
	syncWLCount()
	refreshAllESP()
	notify("Whitelist limpiada.")
end)

-- COLUMNA DERECHA
createToggle(RightCol, "ESP Clarent (Todos)", 8, function(v)
	Config.ESPEnabled = v
	refreshAllESP()
end)

local _, setAimbotState = createToggle(RightCol, "Aimbot [Tecla Q]", 38, function(v)
	Config.AimbotEnabled = v
	if not v then
		ActiveAimbotPlayer = nil
	end
end)

local _, setCursorLockState = createToggle(RightCol, "Fijar Cursor [Tecla E]", 68, function(v)
	Config.CursorLockE = v
	if not v then
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
	end
end)

local AimPartBtn = Instance.new("TextButton")
AimPartBtn.Size = UDim2.new(1, -14, 0, 26)
AimPartBtn.Position = UDim2.new(0, 7, 0, 98)
AimPartBtn.BackgroundColor3 = THEME.ControlBg
AimPartBtn.BackgroundTransparency = 0.4
AimPartBtn.Text = "Objetivo [F]: Cabeza"
AimPartBtn.TextColor3 = THEME.TextMain
AimPartBtn.Font = Enum.Font.GothamBold
AimPartBtn.TextSize = 11
AimPartBtn.AutoButtonColor = false
AimPartBtn.Parent = RightCol
addCorner(AimPartBtn, 7)
local aimStroke = addStroke(AimPartBtn, THEME.AccentSecondary, 1)

local function syncAimPartUI()
	if Config.AimbotPart == "Head" then
		AimPartBtn.Text = "Objetivo [F]: Cabeza"
	else
		AimPartBtn.Text = "Objetivo [F]: Pecho"
	end
	AimPartBtn.BackgroundColor3 = THEME.ControlBg
	aimStroke.Color = THEME.AccentSecondary
end

local function toggleAimPart()
	if Config.AimbotPart == "Head" then
		Config.AimbotPart = "Chest"
	else
		Config.AimbotPart = "Head"
	end
	syncAimPartUI()
end

AimPartBtn.MouseButton1Click:Connect(toggleAimPart)

setZIndexRecursive(TopBar, 5)
setZIndexRecursive(LeftCol, 5)
setZIndexRecursive(RightCol, 5)

local function getTargetPart(char)
	if Config.AimbotPart == "Head" then
		return char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	end
	return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("Head")
end

-- Buscar jugador más cercano a la mira (incluso si ya está en WL, para poder quitarlo con G)
local function getClosestPlayerForWL()
	local closest = nil
	local shortestDist = Config.AimbotFOV
	local vp = Camera.ViewportSize
	local origin = Config.CursorLockE and Vector2.new(vp.X * 0.5, vp.Y * 0.5) or UserInputService:GetMouseLocation()

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local hum = player.Character:FindFirstChildOfClass("Humanoid")
			local part = getTargetPart(player.Character)
			if hum and hum.Health > 0 and part and part:IsA("BasePart") then
				local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
				if onScreen and screenPos.Z > 0 then
					local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - origin).Magnitude
					if dist2D < shortestDist then
						shortestDist = dist2D
						closest = player
					end
				end
			end
		end
	end
	return closest
end

local function toggleWhitelistAtCursor()
	local target = getClosestPlayerForWL()
	if not target then
		notify("No hay ningún jugador cerca de la mira.")
		return
	end
	if Whitelist[target.UserId] then
		Whitelist[target.UserId] = nil
		notify("Quitado de WL: " .. target.Name)
	else
		Whitelist[target.UserId] = true
		if ActiveAimbotPlayer == target then
			ActiveAimbotPlayer = nil
		end
		notify("Agregado a WL: " .. target.Name)
	end
	syncWLCount()
	refreshAllESP()
end

-- Atajos: V Menú, Q Aimbot, E Cursor, F Cabeza/Pecho, G Whitelist
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.V then
		toggleMenuVisibility()
	elseif input.KeyCode == Enum.KeyCode.Q then
		setAimbotState(not Config.AimbotEnabled)
	elseif input.KeyCode == Enum.KeyCode.E then
		setCursorLockState(not Config.CursorLockE)
	elseif input.KeyCode == Enum.KeyCode.F then
		toggleAimPart()
	elseif input.KeyCode == Enum.KeyCode.G then
		toggleWhitelistAtCursor()
	end
end)

local function isSameTeam(player)
	if not Config.TeamCheck then return false end
	if LocalPlayer.Team and player.Team then
		return LocalPlayer.Team == player.Team
	end
	return false
end

local function isPartVisible(part)
	if not Config.VisibilityCheck then return true end
	local origin = Camera.CFrame.Position
	local direction = part.Position - origin
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local ignoreList = {}
	if LocalPlayer.Character then
		table.insert(ignoreList, LocalPlayer.Character)
	end
	params.FilterDescendantsInstances = ignoreList

	local result = workspace:Raycast(origin, direction, params)
	if not result then
		return true
	end
	return result.Instance:IsDescendantOf(part.Parent)
end

local function getPredictedPosition(part)
	if Config.AimbotPrediction <= 0 then
		return part.Position
	end
	local vel = part.AssemblyLinearVelocity or Vector3.zero
	return part.Position + (vel * Config.AimbotPrediction)
end

local function isValidAimbotPlayer(player, maxFovOverride)
	if not player or player == LocalPlayer or not player.Parent then
		return false, nil, nil
	end
	if isWhitelisted(player) then
		return false, nil, nil
	end
	if isSameTeam(player) then
		return false, nil, nil
	end
	local char = player.Character
	if not char then
		return false, nil, nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return false, nil, nil
	end
	local part = getTargetPart(char)
	if not part or not part:IsA("BasePart") then
		return false, nil, nil
	end

	local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
	if not onScreen or screenPos.Z <= 0 then
		return false, nil, nil
	end

	local vp = Camera.ViewportSize
	local origin = Config.CursorLockE and Vector2.new(vp.X * 0.5, vp.Y * 0.5) or UserInputService:GetMouseLocation()
	local fovLimit = maxFovOverride or Config.AimbotFOV
	local dist2D = (Vector2.new(screenPos.X, screenPos.Y) - origin).Magnitude
	if dist2D > fovLimit then
		return false, nil, nil
	end

	if not isPartVisible(part) then
		return false, nil, nil
	end

	return true, part, dist2D
end

local function getClosestPlayer()
	local closestPlayer = nil
	local closestPart = nil
	local shortestDist = Config.AimbotFOV

	for _, player in ipairs(Players:GetPlayers()) do
		local valid, targetPart, dist2D = isValidAimbotPlayer(player, Config.AimbotFOV)
		if valid and targetPart and dist2D and dist2D < shortestDist then
			shortestDist = dist2D
			closestPlayer = player
			closestPart = targetPart
		end
	end
	return closestPlayer, closestPart
end

local function aimAtPart(part)
	local targetPos = getPredictedPosition(part)
	local desiredCF = CFrame.lookAt(Camera.CFrame.Position, targetPos)
	if Config.AimbotSmoothness >= 1.0 then
		Camera.CFrame = desiredCF
	else
		Camera.CFrame = Camera.CFrame:Lerp(desiredCF, Config.AimbotSmoothness)
	end
end

RunService.RenderStepped:Connect(function()
	Camera = workspace.CurrentCamera

	if Config.CursorLockE then
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCurrentPosition
	end

	local newLockedPlayer = nil
	if Config.AimbotEnabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
		if ActiveAimbotPlayer then
			local stillValid, currentPart = isValidAimbotPlayer(
				ActiveAimbotPlayer,
				Config.AimbotFOV * Config.MaxLockFOVMultiplier
			)
			if stillValid and currentPart then
				newLockedPlayer = ActiveAimbotPlayer
				aimAtPart(currentPart)
			end
		end

		if not newLockedPlayer then
			local lockedPlr, targetPart = getClosestPlayer()
			if lockedPlr and targetPart then
				newLockedPlayer = lockedPlr
				aimAtPart(targetPart)
			end
		end
	end

	ActiveAimbotPlayer = newLockedPlayer
end)

notify("Listo! Usa [G] para Whitelist.")