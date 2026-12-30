-- SPIDER HUB | Chess Battlegrounds: SO LOCK-ON, no maximo
-- Calibrado com dados reais do jogo: Piece, Blocking, Down, StunUntil, UltOn, ping da tela
print("[SPIDER] lock-on carregando...")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VIM = game:GetService("VirtualInputManager")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local RANGE = 120
local lockOn = false
local target, targetRoot, targetHum, highlight = nil, nil, nil, nil
local camYaw, camPitch = 0, 0.32
local lastSwitch = 0

local BG = Color3.fromRGB(8, 20, 15)
local PANEL = Color3.fromRGB(13, 32, 23)
local PANEL2 = Color3.fromRGB(18, 44, 31)
local ACCENT = Color3.fromRGB(0, 255, 150)
local RED = Color3.fromRGB(225, 35, 55)
local TEXT = Color3.fromRGB(235, 245, 240)
local MUTED = Color3.fromRGB(140, 175, 158)

local gui = Instance.new("ScreenGui")
gui.Name = "SPIDER_LOCKON"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parentOk = false
if gethui then parentOk = pcall(function() gui.Parent = gethui() end) end
if not parentOk then parentOk = pcall(function() gui.Parent = game:GetService("CoreGui") end) end
if not parentOk then gui.Parent = player:WaitForChild("PlayerGui") end

local function corner(obj, r)
	Instance.new("UICorner", obj).CornerRadius = UDim.new(0, r or 8)
end
local function label(parent, text, size, pos, font, textSize, color, align)
	local l = Instance.new("TextLabel", parent)
	l.Size, l.Position = size, pos
	l.BackgroundTransparency = 1
	l.Text = text
	l.Font = font or Enum.Font.Gotham
	l.TextSize = textSize or 13
	l.TextColor3 = color or TEXT
	l.TextXAlignment = align or Enum.TextXAlignment.Left
	l.ZIndex = 12
	return l
end
local function addClickAnim(btn)
	local sc = Instance.new("UIScale", btn)
	local function tweenTo(v)
		TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = v}):Play()
	end
	btn.MouseButton1Down:Connect(function() tweenTo(0.9) end)
	btn.MouseButton1Up:Connect(function() tweenTo(1) end)
	btn.MouseLeave:Connect(function() tweenTo(1) end)
end

-- Foto do gato girando com gorro de Natal
local LOGO_URL = "https://i.pinimg.com/736x/0e/64/d9/0e64d9605d3726e910df168444275228.jpg"
local logoImageId = nil
local function loadLogo()
	if not getcustomasset then return end
	if isfile and isfile("spider-hub-logo.jpg") then
		local ok, id = pcall(getcustomasset, "spider-hub-logo.jpg")
		if ok then logoImageId = id return end
	end
	if writefile then
		local ok, data = pcall(function() return game:HttpGet(LOGO_URL) end)
		if ok and data and #data > 1000 then
			pcall(writefile, "spider-hub-logo.jpg", data)
			local ok2, id = pcall(getcustomasset, "spider-hub-logo.jpg")
			if ok2 then logoImageId = id end
		end
	end
end
loadLogo()
local spinning = {}
local function addLogo(parent, size)
	local img = Instance.new("ImageLabel", parent)
	img.Size = UDim2.fromOffset(size, size)
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.ZIndex = 14
	corner(img, 99)
	if logoImageId then img.Image = logoImageId end
	local cone = Instance.new("Frame", img)
	cone.Size = UDim2.fromScale(0.62, 0.5)
	cone.AnchorPoint = Vector2.new(0.5, 1)
	cone.Position = UDim2.fromScale(0.58, 0.16)
	cone.Rotation = 24
	cone.BackgroundColor3 = Color3.fromRGB(220, 30, 45)
	cone.BorderSizePixel = 0
	cone.ZIndex = 15
	corner(cone, 99)
	local brim = Instance.new("Frame", img)
	brim.Size = UDim2.fromScale(0.78, 0.2)
	brim.AnchorPoint = Vector2.new(0.5, 0.5)
	brim.Position = UDim2.fromScale(0.5, 0.14)
	brim.Rotation = -6
	brim.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
	brim.BorderSizePixel = 0
	brim.ZIndex = 16
	corner(brim, 99)
	local pom = Instance.new("Frame", img)
	pom.Size = UDim2.fromScale(0.3, 0.3)
	pom.AnchorPoint = Vector2.new(0.5, 0.5)
	pom.Position = UDim2.fromScale(0.86, -0.08)
	pom.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
	pom.BorderSizePixel = 0
	pom.ZIndex = 16
	corner(pom, 99)
	table.insert(spinning, img)
	if not logoImageId then
		task.spawn(function()
			for _ = 1, 20 do
				task.wait(0.5)
				if logoImageId then
					if img.Parent then img.Image = logoImageId end
					break
				end
				loadLogo()
			end
		end)
	end
	return img
end
RunService.RenderStepped:Connect(function(dt)
	for _, img in ipairs(spinning) do
		img.Rotation = (img.Rotation + dt * 180) % 360
	end
end)

-- Janela
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(420, 500)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.BackgroundColor3 = BG
frame.BackgroundTransparency = 0.25
frame.BorderSizePixel = 0
frame.ZIndex = 10
corner(frame, 14)
local grad = Instance.new("UIGradient", frame)
grad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 38, 24)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(8, 20, 15)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 10, 14)),
})
grad.Rotation = 35
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2.5
stroke.Color = ACCENT

local snow = {}
for _ = 1, 22 do
	local f = Instance.new("Frame", frame)
	local sz = math.random(2, 5)
	f.Size = UDim2.fromOffset(sz, sz)
	f.Position = UDim2.fromOffset(math.random(6, 408), math.random(0, 386))
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BackgroundTransparency = math.random(25, 65) / 100
	f.BorderSizePixel = 0
	f.ZIndex = 10
	corner(f, 99)
	table.insert(snow, {o = f, v = math.random(18, 46), sway = math.random(6, 18), ph = math.random() * 6.28})
end
RunService.RenderStepped:Connect(function(dt)
	if not frame.Visible then return end
	local t = tick()
	for _, f in ipairs(snow) do
		local p = f.o.Position
		local y = p.Y.Offset + f.v * dt
		if y > 392 then y = -6 end
		local x = math.clamp(p.X.Offset + math.sin(t * 1.6 + f.ph) * f.sway * dt, 2, 412)
		f.o.Position = UDim2.fromOffset(x, y)
	end
end)

local uiScale = Instance.new("UIScale", frame)
local function fit()
	local vp = camera.ViewportSize
	uiScale.Scale = math.min(0.85, (vp.X - 16) / 420, (vp.Y - 16) / 500)
end
fit()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)

local logoBox = Instance.new("Frame", frame)
logoBox.Size = UDim2.fromOffset(34, 34)
logoBox.Position = UDim2.fromOffset(12, 8)
logoBox.BackgroundColor3 = PANEL2
logoBox.BorderSizePixel = 0
logoBox.ZIndex = 12
corner(logoBox, 17)
label(logoBox, "A", UDim2.new(1, 0, 1, 0), UDim2.fromOffset(0, 0), Enum.Font.GothamBold, 16, ACCENT, Enum.TextXAlignment.Center).ZIndex = 13
addLogo(logoBox, 32)
label(frame, "SPIDER HUB", UDim2.fromOffset(180, 20), UDim2.fromOffset(54, 6), Enum.Font.GothamBold, 16, TEXT)
label(frame, "LOCK-ON MAXIMO - NATAL", UDim2.fromOffset(200, 16), UDim2.fromOffset(54, 27), Enum.Font.GothamBold, 9, MUTED)
local closeBtn = Instance.new("TextButton", frame)
closeBtn.Size = UDim2.fromOffset(30, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 8)
closeBtn.BackgroundColor3 = PANEL
closeBtn.Text = "-"
closeBtn.TextColor3 = TEXT
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 18
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 13
corner(closeBtn, 9)
addClickAnim(closeBtn)

-- Botao grande de lock
local lockBtn = Instance.new("TextButton", frame)
lockBtn.Size = UDim2.new(1, -24, 0, 64)
lockBtn.Position = UDim2.fromOffset(12, 52)
lockBtn.BackgroundColor3 = PANEL
lockBtn.BackgroundTransparency = 0.1
lockBtn.Text = ""
lockBtn.AutoButtonColor = false
lockBtn.ZIndex = 12
corner(lockBtn, 12)
local lockStroke = Instance.new("UIStroke", lockBtn)
lockStroke.Color = Color3.fromRGB(30, 70, 50)
lockStroke.Thickness = 1.5
label(lockBtn, "LOCK-ON", UDim2.fromOffset(220, 26), UDim2.fromOffset(16, 8), Enum.Font.GothamBold, 20, TEXT)
label(lockBtn, "Trava camera e personagem no melhor alvo", UDim2.fromOffset(280, 18), UDim2.fromOffset(16, 36), Enum.Font.Gotham, 11, MUTED)
local pill = Instance.new("TextLabel", lockBtn)
pill.Size = UDim2.fromOffset(64, 34)
pill.Position = UDim2.new(1, -76, 0, 15)
pill.BackgroundColor3 = Color3.fromRGB(45, 55, 50)
pill.Text = "OFF"
pill.TextColor3 = TEXT
pill.Font = Enum.Font.GothamBold
pill.TextSize = 14
pill.ZIndex = 13
corner(pill, 17)
addClickAnim(lockBtn)

local downBtn = Instance.new("TextButton", frame)
downBtn.Size = UDim2.new(1, -24, 0, 48)
downBtn.Position = UDim2.fromOffset(12, 176)
downBtn.BackgroundColor3 = RED
downBtn.BackgroundTransparency = 0.08
downBtn.Text = ""
downBtn.AutoButtonColor = false
downBtn.ZIndex = 12
corner(downBtn, 12)
local downTitle = label(downBtn, "AUTO DOWNSLAM: OFF", UDim2.fromOffset(280, 24), UDim2.fromOffset(16, 4), Enum.Font.GothamBold, 17, TEXT)
label(downBtn, "Bate 3x no alvo que ele pula e derruba sozinho", UDim2.fromOffset(340, 18), UDim2.fromOffset(16, 27), Enum.Font.Gotham, 11, TEXT)
addClickAnim(downBtn)

local statusLabel = label(frame, "Alvo: nenhum", UDim2.new(1, -24, 0, 22), UDim2.fromOffset(14, 232), Enum.Font.GothamBold, 13, MUTED)
local infoLabel = label(frame, "", UDim2.new(1, -24, 0, 20), UDim2.fromOffset(14, 254), Enum.Font.Gotham, 11, MUTED)

-- Lista de jogadores
local listBox = Instance.new("Frame", frame)
listBox.Size = UDim2.new(1, -24, 0, 196)
listBox.Position = UDim2.fromOffset(12, 280)
listBox.BackgroundColor3 = PANEL
listBox.BackgroundTransparency = 0.18
listBox.BorderSizePixel = 0
listBox.ZIndex = 11
corner(listBox, 10)
local lbStroke = Instance.new("UIStroke", listBox)
lbStroke.Color = Color3.fromRGB(30, 70, 50)
lbStroke.Thickness = 1
label(listBox, "JOGADORES E DUMMIES - toca pra travar so nele", UDim2.fromOffset(300, 18), UDim2.fromOffset(12, 6), Enum.Font.GothamBold, 10, MUTED)
local playerList = Instance.new("ScrollingFrame", listBox)
playerList.Size = UDim2.new(1, -16, 1, -34)
playerList.Position = UDim2.fromOffset(8, 28)
playerList.BackgroundTransparency = 1
playerList.BorderSizePixel = 0
playerList.ScrollBarThickness = 4
playerList.ScrollBarImageColor3 = ACCENT
playerList.CanvasSize = UDim2.new(0, 0, 0, 0)
playerList.ZIndex = 12
local listLayout = Instance.new("UIListLayout", playerList)
listLayout.Padding = UDim.new(0, 5)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder

-- Minimizar
local floatBtn = Instance.new("TextButton", gui)
floatBtn.Size = UDim2.fromOffset(52, 52)
floatBtn.Position = UDim2.fromOffset(16, 120)
floatBtn.BackgroundColor3 = BG
floatBtn.Text = "A"
floatBtn.TextColor3 = ACCENT
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 22
floatBtn.AutoButtonColor = false
floatBtn.Visible = false
floatBtn.ZIndex = 20
corner(floatBtn, 26)
addClickAnim(floatBtn)
addLogo(floatBtn, 46)
local floatStroke = Instance.new("UIStroke", floatBtn)
floatStroke.Thickness = 2
floatStroke.Color = ACCENT
closeBtn.MouseButton1Click:Connect(function()
	frame.Visible = false
	floatBtn.Visible = true
end)
floatBtn.MouseButton1Click:Connect(function()
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Visible = true
	floatBtn.Visible = false
end)

-- Nucleo do lock-on
local function myParts()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return char, root, hum
end

local PIECE_NAME = {Bauer = "Pawn", Pferd = "Knight", Laeufer = "Bishop", Turm = "Rook", Dame = "Queen", Koenig = "King", Stockfish = "Stockfish", ChessTuber = "Gotham"}

local function hasLOS(fromPos, entry)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {player.Character, entry.model}
	local dir = entry.root.Position - fromPos
	local hit = workspace:Raycast(fromPos, dir, params)
	return not hit or hit.Distance >= dir.Magnitude - 2
end

local function getTargets()
	local char, myRoot = myParts()
	if not myRoot then return {} end
	local list = {}
	local function consider(model)
		if not model or model == char then return end
		local hum = model:FindFirstChildOfClass("Humanoid")
		local root = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso")
		if not hum or not root or hum.Health <= 0 then return end
		if model:GetAttribute("Down") then return end
		local dist = (root.Position - myRoot.Position).Magnitude
		if dist > RANGE then return end
		local aim = camera.CFrame.LookVector:Dot((root.Position - camera.CFrame.Position).Unit)
		local entry = {model = model, root = root, hum = hum, dist = dist, aim = aim}
		if (aim > 0.25 or dist < 30) and hasLOS(camera.CFrame.Position, entry) then
			table.insert(list, entry)
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then consider(plr.Character) end
	end
	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid")
			and not Players:GetPlayerFromCharacter(model) then
			consider(model)
		end
	end
	local function score(e)
		local sc = e.aim * 70 - e.dist
		if (e.model:GetAttribute("StunUntil") or 0) > os.time() or e.model:GetAttribute("Dizzy") then sc = sc + 40 end
		if e.model:GetAttribute("Slammed") then sc = sc + 20 end
		if e.model:GetAttribute("UltOn") then sc = sc - 30 end
		if e.hum.Health < 30 then sc = sc + 18 end
		if e.model:GetAttribute("Blocking") then sc = sc - 8 end
		return sc
	end
	table.sort(list, function(a, b) return score(a) > score(b) end)
	return list
end

local function setTarget(entry)
	if highlight then highlight:Destroy() highlight = nil end
	target, targetRoot, targetHum = nil, nil, nil
	if not entry then return end
	target, targetRoot, targetHum = entry.model, entry.root, entry.hum
	highlight = Instance.new("Highlight", target)
	highlight.FillTransparency, highlight.OutlineTransparency = 0.85, 0
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
end

local function releaseCamera()
	camera.CameraType = Enum.CameraType.Custom
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then camera.CameraSubject, hum.AutoRotate = hum, true end
end

local function setLock(state, entry)
	lockOn = state
	if lockOn then
		setTarget(entry or getTargets()[1])
		if not target then
			lockOn = false
		else
			local look = camera.CFrame.LookVector
			camYaw = math.atan2(-look.X, -look.Z)
			camera.CameraType = Enum.CameraType.Custom
		end
	else
		setTarget(nil)
		releaseCamera()
	end
	pill.Text = lockOn and "ON" or "OFF"
	pill.BackgroundColor3 = lockOn and Color3.fromRGB(0, 170, 95) or Color3.fromRGB(45, 55, 50)
end

lockBtn.MouseButton1Click:Connect(function() setLock(not lockOn) end)

local function entryForPlayer(plr)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return nil end
	local _, myRoot = myParts()
	local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 999
	return {model = char, root = root, hum = hum, dist = dist, aim = 1}
end

local function refreshList()
	for _, child in ipairs(playerList:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
	local order = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			order = order + 1
			local entry = entryForPlayer(plr)
			local isTarget = lockOn and target and plr.Character == target
			local b = Instance.new("TextButton", playerList)
			b.Size = UDim2.new(1, -6, 0, 46)
			b.BackgroundColor3 = isTarget and Color3.fromRGB(90, 18, 28) or PANEL2
			b.BackgroundTransparency = 0.1
			b.Text = ""
			b.AutoButtonColor = false
			b.LayoutOrder = order
			b.ZIndex = 13
			corner(b, 10)
			local bst = Instance.new("UIStroke", b)
			bst.Color = isTarget and RED or Color3.fromRGB(35, 85, 60)
			bst.Thickness = isTarget and 2 or 1
			local avatar = Instance.new("ImageLabel", b)
			avatar.Size = UDim2.fromOffset(36, 36)
			avatar.Position = UDim2.fromOffset(5, 5)
			avatar.BackgroundColor3 = PANEL
			avatar.BorderSizePixel = 0
			avatar.ZIndex = 14
			corner(avatar, 18)
			task.spawn(function()
				local ok, thumb = pcall(function()
					return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
				end)
				if ok and avatar.Parent then avatar.Image = thumb end
			end)
			local piece = plr.Character and PIECE_NAME[plr.Character:GetAttribute("Piece")] or ""
			local nameLabel = label(b, (isTarget and "> " or "") .. plr.DisplayName, UDim2.fromOffset(200, 20), UDim2.fromOffset(48, 4), Enum.Font.GothamBold, 13, entry and TEXT or MUTED)
			nameLabel.ZIndex = 14
			local sub = label(b, "@" .. plr.Name .. (piece ~= "" and ("  |  " .. piece) or ""), UDim2.fromOffset(220, 16), UDim2.fromOffset(48, 24), Enum.Font.Gotham, 10, MUTED)
			sub.ZIndex = 14
			local distLabel = label(b, entry and (math.floor(entry.dist) .. " studs") or "morto", UDim2.fromOffset(80, 20), UDim2.new(1, -88, 0, 4), Enum.Font.GothamBold, 12, isTarget and RED or ACCENT, Enum.TextXAlignment.Right)
			distLabel.ZIndex = 14
			if entry then
				local hpBack = Instance.new("Frame", b)
				hpBack.Size = UDim2.fromOffset(72, 5)
				hpBack.Position = UDim2.new(1, -80, 0, 32)
				hpBack.BackgroundColor3 = Color3.fromRGB(40, 50, 45)
				hpBack.BorderSizePixel = 0
				hpBack.ZIndex = 14
				corner(hpBack, 3)
				local hpFill = Instance.new("Frame", hpBack)
				local frac = math.clamp(entry.hum.Health / math.max(1, entry.hum.MaxHealth), 0, 1)
				hpFill.Size = UDim2.fromScale(frac, 1)
				hpFill.BackgroundColor3 = frac > 0.35 and Color3.fromRGB(0, 220, 120) or RED
				hpFill.BorderSizePixel = 0
				hpFill.ZIndex = 15
				corner(hpFill, 3)
			end
			addClickAnim(b)
			b.MouseButton1Click:Connect(function()
				local e = entryForPlayer(plr)
				if e then
					setLock(true, e)
					refreshList()
				end
			end)
		end
	end
	local npcModels = {}
	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid")
			and not Players:GetPlayerFromCharacter(model) and model ~= player.Character then
			table.insert(npcModels, model)
			if #npcModels >= 12 then break end
		end
	end
	do
		for _, model in ipairs(npcModels) do
			if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
				order = order + 1
				local isTarget = lockOn and target == model
				local b = Instance.new("TextButton", playerList)
				b.Size = UDim2.new(1, -6, 0, 46)
				b.BackgroundColor3 = isTarget and Color3.fromRGB(90, 18, 28) or Color3.fromRGB(24, 34, 52)
				b.BackgroundTransparency = 0.1
				b.Text = ""
				b.AutoButtonColor = false
				b.LayoutOrder = order
				b.ZIndex = 13
				corner(b, 10)
				local bst = Instance.new("UIStroke", b)
				bst.Color = isTarget and RED or Color3.fromRGB(50, 80, 120)
				bst.Thickness = isTarget and 2 or 1
				local icon = label(b, "D", UDim2.fromOffset(36, 36), UDim2.fromOffset(5, 5), Enum.Font.GothamBold, 18, ACCENT, Enum.TextXAlignment.Center)
				icon.ZIndex = 14
				local nameLabel = label(b, (isTarget and "> " or "") .. model.Name, UDim2.fromOffset(220, 20), UDim2.fromOffset(48, 4), Enum.Font.GothamBold, 13, TEXT)
				nameLabel.ZIndex = 14
				local sub = label(b, "dummy de treino", UDim2.fromOffset(220, 16), UDim2.fromOffset(48, 24), Enum.Font.Gotham, 10, MUTED)
				sub.ZIndex = 14
				local _, myRoot = myParts()
				local root = model:FindFirstChild("HumanoidRootPart")
				local dist = (myRoot and root) and math.floor((root.Position - myRoot.Position).Magnitude) or 0
				local distLabel = label(b, dist .. " studs", UDim2.fromOffset(80, 20), UDim2.new(1, -88, 0, 4), Enum.Font.GothamBold, 12, isTarget and RED or ACCENT, Enum.TextXAlignment.Right)
				distLabel.ZIndex = 14
				addClickAnim(b)
				b.MouseButton1Click:Connect(function()
					local r = model:FindFirstChild("HumanoidRootPart")
					local h = model:FindFirstChildOfClass("Humanoid")
					if r and h then
						setLock(true, {model = model, root = r, hum = h, dist = dist, aim = 1})
						refreshList()
					end
				end)
			end
		end
	end
	playerList.CanvasSize = UDim2.new(0, 0, 0, order * 51)
end
Players.PlayerAdded:Connect(refreshList)
Players.PlayerRemoving:Connect(function() task.wait(0.2) refreshList() end)
task.spawn(function()
	while true do
		refreshList()
		task.wait(2)
	end
end)

-- Lock automatico em quem te atacar (LastHitBy)
local lastHealth = 100
local function watchHealth(char)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	lastHealth = hum.Health
	hum.HealthChanged:Connect(function(hp)
		-- alvo fixo: nao troca nem pra quem te atacou
		lastHealth = hp
	end)
end
if player.Character then task.spawn(watchHealth, player.Character) end
player.CharacterAdded:Connect(function(char)
	task.spawn(watchHealth, char)
	if lockOn then setLock(false) end
end)

-- Predicao com ping real da tela
local cachedPing, pingAt = 120, 0
local function currentPing()
	if tick() - pingAt < 2 then return cachedPing end
	pingAt = tick()
	local guiRoot = player:FindFirstChild("PlayerGui")
	local stats = guiRoot and guiRoot:FindFirstChild("CBG_NetStats")
	local pingLabel = stats and stats:FindFirstChild("Stats") and stats.Stats:FindFirstChild("Ping")
	local n = pingLabel and tonumber(tostring(pingLabel.Text):match("%d+"))
	if n then cachedPing = n end
	return cachedPing
end
local function predictedPos()
	local vel = targetRoot.AssemblyLinearVelocity
	local lead = math.clamp(currentPing() / 1000 * 0.6, 0.08, 0.35)
	local predict = Vector3.new(vel.X, 0, vel.Z) * lead
	if predict.Magnitude > 6 then predict = predict.Unit * 6 end
	return targetRoot.Position + predict
end

local function angleLerp(a, b, t)
	local diff = (b - a + math.pi) % (math.pi * 2) - math.pi
	return a + diff * t
end

RunService:BindToRenderStep("SpiderLockOn", Enum.RenderPriority.Last.Value, function(dt)
	if not lockOn then return end
	local char, myRoot, myHum = myParts()
	if not myRoot or not myHum or myHum.Health <= 0 then setLock(false) return end
	-- ultimate/cutscene: devolve a camera
	if myRoot.Anchored or (char and char:GetAttribute("UltOn")) then
		if camera.CameraType == Enum.CameraType.Scriptable then releaseCamera() end
		return
	end
	-- DASH: solta a camera e nao gira o boneco, pro dash do jogo funcionar livre
	local dashSpeed = Vector3.new(myRoot.AssemblyLinearVelocity.X, 0, myRoot.AssemblyLinearVelocity.Z).Magnitude
	local dashing = dashSpeed > 42 or (char and (char:GetAttribute("EvadeUntil") or 0) > os.time())
	if dashing then
		if camera.CameraType == Enum.CameraType.Scriptable then
			releaseCamera()
		end
		return
	end
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		-- acabou o dash: retoma mirando no alvo
		camera.CameraType = Enum.CameraType.Custom
		if targetRoot then
			local d = targetRoot.Position - myRoot.Position
			camYaw = math.atan2(-d.X, -d.Z)
		end
	end
	if not targetRoot or not targetRoot.Parent or not targetHum or targetHum.Health <= 0 then
		-- alvo fixo: morreu/sumiu, desliga em vez de pular pra outra pessoa
		setLock(false)
		return
	end
	local tPos = predictedPos()
	local flat = Vector3.new(tPos.X - myRoot.Position.X, 0, tPos.Z - myRoot.Position.Z)
	local dist = flat.Magnitude
	if dist < 0.5 then return end
	local dir = flat.Unit
	local desiredYaw = math.atan2(-dir.X, -dir.Z)
	-- dash: camera acompanha rapido pra nao ficar pra tras no alvo
	local mySpeed = Vector3.new(myRoot.AssemblyLinearVelocity.X, 0, myRoot.AssemblyLinearVelocity.Z).Magnitude
	local evading = char and (char:GetAttribute("EvadeUntil") or 0) > os.time()
	local camRate = (mySpeed > 30 or evading) and 32 or 12
	camYaw = angleLerp(camYaw, desiredYaw, 1 - math.exp(-camRate * dt))
	local back = Vector3.new(math.sin(camYaw), 0, math.cos(camYaw))
	local camDist = math.clamp(dist * 0.7, 11, 16)
	local headPos = myRoot.Position + Vector3.new(0, 2, 0)
	local camPos = headPos + back * camDist + Vector3.new(0, 4.5, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {char, target}
	local hit = workspace:Raycast(headPos, camPos - headPos, params)
	if hit then camPos = hit.Position + hit.Normal * 0.5 end
	-- camera livre do jogo: nao mexe no CFrame (evita HUD sumir)
	myHum.AutoRotate = false
	local myVel = myRoot.AssemblyLinearVelocity
	if myHum.WalkSpeed > 0 then
		local look = myRoot.CFrame.LookVector
		local currentYaw = math.atan2(-look.X, -look.Z)
		local newYaw = angleLerp(currentYaw, desiredYaw, 1 - math.exp(-((mySpeed > 30 or evading) and 30 or 16) * dt))
		local savedVel, savedAng = myRoot.AssemblyLinearVelocity, myRoot.AssemblyAngularVelocity
		myRoot.CFrame = CFrame.new(myRoot.Position) * CFrame.Angles(0, newYaw, 0)
		myRoot.AssemblyLinearVelocity, myRoot.AssemblyAngularVelocity = savedVel, savedAng
	end
end)

-- Status + cor do alvo pelo estado
task.spawn(function()
	while true do
		task.wait(0.1)
		local rgb = Color3.fromHSV((tick() % 4) / 4, 1, 1)
		stroke.Color = rgb
		floatStroke.Color = rgb
		if lockOn and target and targetRoot then
			local _, myRoot = myParts()
			local dist = myRoot and math.floor((targetRoot.Position - myRoot.Position).Magnitude) or 0
			local piece = PIECE_NAME[target:GetAttribute("Piece")] or ""
			statusLabel.Text = "Alvo: " .. target.Name .. (piece ~= "" and (" (" .. piece .. ")") or "") .. " - " .. dist .. " studs"
			local states = {}
			if target:GetAttribute("Blocking") then table.insert(states, "BLOQUEANDO") end
			if (target:GetAttribute("StunUntil") or 0) > os.time() or target:GetAttribute("Dizzy") then table.insert(states, "ATORDOADO") end
			if target:GetAttribute("UltOn") then table.insert(states, "ULTIMATE") end
			local ult = target:GetAttribute("Ult")
			infoLabel.Text = (ult and ("Ult dele: " .. math.floor(ult) .. "%  ") or "") .. table.concat(states, "  ")
			if highlight then
				local c = rgb
				if target:GetAttribute("UltOn") then c = Color3.fromRGB(255, 40, 40)
				elseif target:GetAttribute("Blocking") then c = Color3.fromRGB(60, 140, 255)
				elseif (target:GetAttribute("StunUntil") or 0) > os.time() or target:GetAttribute("Dizzy") then c = Color3.fromRGB(255, 210, 40) end
				highlight.OutlineColor, highlight.FillColor = c, c
			end
		else
			statusLabel.Text = "Alvo: nenhum"
			infoLabel.Text = "Ping: " .. currentPing() .. "ms (compensado na mira)"
		end
	end
end)


-- AUTO DOWN: 3 M1 + pulo + M1 no ar
local function tapGui(btn)
	if not btn then return false end
	local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
	pcall(function()
		VIM:SendMouseButtonEvent(pos.X + size.X / 2, pos.Y + size.Y / 2, 0, true, game, 0)
		task.wait(0.05)
		VIM:SendMouseButtonEvent(pos.X + size.X / 2, pos.Y + size.Y / 2, 0, false, game, 0)
	end)
	return true
end
local function touchBtn(name)
	local guiRoot = player:FindFirstChild("PlayerGui")
	if not guiRoot then return nil end
	local touch = guiRoot:FindFirstChild("CBG_Touch")
	if touch and touch:FindFirstChild(name) then return touch:FindFirstChild(name) end
	-- qualquer battlegrounds: procura botao pelo nome/texto
	local nomes = {PUNCH = {"punch", "attack", "m1", "hit", "soco", "atacar"},
		BLOCK = {"block", "defend", "guard", "bloquear"},
		DASH = {"dash", "evade", "roll", "esquiva"}}
	local alvos = nomes[name] or {string.lower(name)}
	for _, obj in ipairs(guiRoot:GetDescendants()) do
		if obj:IsA("TextButton") or obj:IsA("ImageButton") then
			local n = string.lower(obj.Name)
			local t = obj:IsA("TextButton") and string.lower(obj.Text) or ""
			for _, alvo in ipairs(alvos) do
				if n:find(alvo, 1, true) or t:find(alvo, 1, true) then return obj end
			end
		end
	end
	return nil
end
local downBusy, autoDown = false, false
local function doDownslam()
	if downBusy then return end
	downBusy = true
	task.spawn(function()
		local punch = touchBtn("PUNCH")
		local _, _, hum = myParts()
		if hum then
			hum.Jump = true
			pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
		end
		task.wait(0.28)
		tapGui(punch)
		task.wait(0.6)
		downBusy = false
	end)
end
downBtn.MouseButton1Click:Connect(function()
	autoDown = not autoDown
	downTitle.Text = autoDown and "AUTO DOWNSLAM: ON" or "AUTO DOWNSLAM: OFF"
	downBtn.BackgroundColor3 = autoDown and Color3.fromRGB(0, 170, 95) or RED
end)
-- Conta golpes que ACERTARAM (CombatUntil muda a cada acerto); no 3o, downslam
task.spawn(function()
	local hits, lastHitAt, lastCombat = 0, 0, nil
	while true do
		task.wait(0.03)
		local char = player.Character
		local combat = char and char:GetAttribute("CombatUntil")
		if combat and lastCombat and combat ~= lastCombat then
			if autoDown and lockOn and target and targetRoot and not downBusy then
				local _, myRoot = myParts()
				local dist = myRoot and (targetRoot.Position - myRoot.Position).Magnitude or 99
				if dist < 16 then
					if tick() - lastHitAt > 2.2 then hits = 0 end
					hits = hits + 1
					lastHitAt = tick()
					statusLabel.Text = "Downslam: " .. hits .. "/3 acertos"
					if hits >= 3 then
						hits = 0
						doDownslam()
					end
				end
			end
		end
		lastCombat = combat
	end
end)

print("[SPIDER] lock-on pronto")

-- ===== ASSISTENTE DENTRO DO HUB =====
local chatBtn = Instance.new("TextButton", frame)
chatBtn.Size = UDim2.fromOffset(86, 30)
chatBtn.Position = UDim2.new(1, -98, 0, 44)
chatBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 160)
chatBtn.Text = "MUSE"
chatBtn.Font = Enum.Font.GothamBold
chatBtn.TextSize = 13
chatBtn.TextColor3 = TEXT
chatBtn.ZIndex = 15
corner(chatBtn, 9)
addClickAnim(chatBtn)

local chatFrame = Instance.new("Frame", gui)
chatFrame.Size = UDim2.fromOffset(340, 400)
chatFrame.Position = UDim2.new(0.5, -170, 0.5, -200)
chatFrame.BackgroundColor3 = Color3.fromRGB(10, 18, 14)
chatFrame.BackgroundTransparency = 0.06
chatFrame.Visible = false
chatFrame.ZIndex = 40
corner(chatFrame, 16)
local chatStroke = Instance.new("UIStroke", chatFrame)
chatStroke.Color = ACCENT
chatStroke.Thickness = 2
local chatScale = Instance.new("UIScale", chatFrame)
chatScale.Scale = uiScale.Scale

label(chatFrame, "MUSE - assistente do hub", UDim2.fromOffset(300, 26), UDim2.fromOffset(14, 8), Enum.Font.GothamBold, 16, TEXT).ZIndex = 41
local chatClose = Instance.new("TextButton", chatFrame)
chatClose.Size = UDim2.fromOffset(34, 30)
chatClose.Position = UDim2.new(1, -44, 0, 6)
chatClose.BackgroundColor3 = RED
chatClose.Text = "X"
chatClose.Font = Enum.Font.GothamBold
chatClose.TextSize = 14
chatClose.TextColor3 = TEXT
chatClose.ZIndex = 42
corner(chatClose, 9)

local chatLog = Instance.new("ScrollingFrame", chatFrame)
chatLog.Size = UDim2.new(1, -20, 1, -110)
chatLog.Position = UDim2.fromOffset(10, 42)
chatLog.BackgroundColor3 = Color3.fromRGB(16, 26, 20)
chatLog.BackgroundTransparency = 0.2
chatLog.BorderSizePixel = 0
chatLog.ScrollBarThickness = 4
chatLog.ZIndex = 41
corner(chatLog, 10)
local chatLayout = Instance.new("UIListLayout", chatLog)
chatLayout.Padding = UDim.new(0, 6)
chatLayout.SortOrder = Enum.SortOrder.LayoutOrder

local chatInput = Instance.new("TextBox", chatFrame)
chatInput.Size = UDim2.new(1, -96, 0, 44)
chatInput.Position = UDim2.new(0, 10, 1, -56)
chatInput.BackgroundColor3 = Color3.fromRGB(24, 38, 30)
chatInput.Text = ""
chatInput.PlaceholderText = "Pergunta ou manda comando..."
chatInput.Font = Enum.Font.Gotham
chatInput.TextSize = 14
chatInput.TextColor3 = TEXT
chatInput.PlaceholderColor3 = MUTED
chatInput.ClearTextOnFocus = false
chatInput.ZIndex = 42
corner(chatInput, 10)

local chatSend = Instance.new("TextButton", chatFrame)
chatSend.Size = UDim2.fromOffset(72, 44)
chatSend.Position = UDim2.new(1, -82, 1, -56)
chatSend.BackgroundColor3 = ACCENT
chatSend.Text = "Enviar"
chatSend.Font = Enum.Font.GothamBold
chatSend.TextSize = 14
chatSend.TextColor3 = Color3.fromRGB(5, 20, 12)
chatSend.ZIndex = 42
corner(chatSend, 10)
addClickAnim(chatSend)

local chatOrder = 0
local function chatSay(who, text)
	chatOrder = chatOrder + 1
	local bubble = Instance.new("TextLabel", chatLog)
	bubble.Size = UDim2.new(1, -12, 0, 0)
	bubble.AutomaticSize = Enum.AutomaticSize.Y
	bubble.BackgroundColor3 = who == "Voce" and Color3.fromRGB(20, 60, 40) or Color3.fromRGB(30, 30, 52)
	bubble.BackgroundTransparency = 0.1
	bubble.Text = who .. ": " .. text
	bubble.Font = Enum.Font.Gotham
	bubble.TextSize = 13
	bubble.TextColor3 = TEXT
	bubble.TextWrapped = true
	bubble.TextXAlignment = Enum.TextXAlignment.Left
	bubble.LayoutOrder = chatOrder
	bubble.ZIndex = 42
	corner(bubble, 9)
	local pad = Instance.new("UIPadding", bubble)
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 6)
	pad.PaddingBottom = UDim.new(0, 6)
	task.wait()
	chatLog.CanvasSize = UDim2.new(0, 0, 0, chatLayout.AbsoluteContentSize.Y + 10)
	chatLog.CanvasPosition = Vector2.new(0, 99999)
end

local function norm(t)
	t = string.lower(t)
	t = t:gsub("[áàâã]", "a"):gsub("[éê]", "e"):gsub("[í]", "i"):gsub("[óôõ]", "o"):gsub("[ú]", "u"):gsub("ç", "c")
	return t
end

local KNOW = {
	{keys = {"combo bishop", "combo do bishop", "bishop combo"}, ans = "Bishop: 3 socos > downslam > Diagonal (1) > Light Lance (2), que teleporta atras > Fianchetto (3) > Bishop Pair (4)."},
	{keys = {"combo pawn", "combo do pawn"}, ans = "Pawn: 3 socos > Advance (1, quebra block) > Diagonal Strike (2) > Alien Gambit (3). En Passant (4) e counter, guarda pra quando atacarem."},
	{keys = {"combo knight", "combo do knight"}, ans = "Knight: 3 socos > Outpost (1) > Hoof Strike (2) > Fork (4) > Knight's Leap (3)."},
	{keys = {"combo rook", "combo do rook"}, ans = "Rook: 3 socos > Battering Ram (1) > Wall (2) > Tower Drop (3) > Open File (4)."},
	{keys = {"combo queen", "combo do queen", "combo da queen"}, ans = "Queen: 3 socos > Queen's Move (1) > Eightfold Star (2, atravessa block) > Queen's Gambit (3) > Gilded Cage (4)."},
	{keys = {"downslam", "derrubar"}, ans = "Downslam: 3 socos que acertam, pula e soca no ar 0,28s depois. Liga o AUTO DOWNSLAM que eu faco sozinha."},
	{keys = {"block", "bloquear", "defesa"}, ans = "Block so protege de frente. Quebra de lado/costas e com block breaker: Advance do Pawn e Eightfold Star da Queen atravessam. Stomp tambem atravessa."},
	{keys = {"counter"}, ans = "Counters: En Passant do Pawn (janela 0,6s) e Illusion do Stockfish. Nao ataca de frente quem ta esperando counter, finge que vai bater e espera."},
	{keys = {"ult", "ultimate"}, ans = "Ult enche batendo. Bishop True Sniper, Pawn Promotion, Knight K-Nightmare, Rook THE ROOOOOK, Queen Empress. Alvo de ult vermelha no lock-on: corre ou dash."},
	{keys = {"ping", "lag"}, ans = "Seu ping fica em torno de 250ms. O lock-on ja compensa mirando na frente do alvo. Evita trocar soco de frente, usa dash pra sair."},
	{keys = {"oi", "ola", "eae"}, ans = "Oi, Ana. Pergunta de combo/counter ou manda comando: 'trava no dummy', 'liga downslam', 'desliga lock'."},
	{keys = {"ajuda", "comandos", "o que voce faz"}, ans = "Comandos: trava no dummy / trava no (nome) / desliga lock / liga downslam / desliga downslam. Perguntas: combo bishop, counter, block, ult, downslam."},
}

local function museReply(raw)
	local t = norm(raw)
	if t:find("trava") and t:find("dummy") then
		local dummies = workspace:FindFirstChild("Dummies")
		local dummy = dummies and dummies:FindFirstChild("Dummy")
		if dummy then
			local r, h = dummy:FindFirstChild("HumanoidRootPart"), dummy:FindFirstChildOfClass("Humanoid")
			if r and h then
				setLock(true, {model = dummy, root = r, hum = h, dist = 0, aim = 1})
				refreshList()
				return "Travado no Dummy. So nele, nao troco sozinha."
			end
		end
		return "Nao achei o Dummy aqui perto."
	end
	if t:find("trava") then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and (t:find(norm(p.Name), 1, true) or t:find(norm(p.DisplayName), 1, true)) then
				local e = entryForPlayer(p)
				if e then
					setLock(true, e)
					refreshList()
					return "Travado em " .. p.DisplayName .. " (@" .. p.Name .. "). So nele."
				end
				return p.DisplayName .. " ta sem personagem agora."
			end
		end
		return "Trava em quem? Fala o nome ou 'trava no dummy'."
	end
	if t:find("desliga") and (t:find("lock") or t:find("trava")) then
		setLock(false)
		return "Lock-on desligado."
	end
	if t:find("downslam") and t:find("liga") then
		if not autoDown then autoDown = true downTitle.Text = "AUTO DOWNSLAM: ON" downBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 95) end
		return "AUTO DOWNSLAM ligado. Bate 3x que eu derrubo."
	end
	if t:find("downslam") and t:find("desliga") then
		if autoDown then autoDown = false downTitle.Text = "AUTO DOWNSLAM: OFF" downBtn.BackgroundColor3 = RED end
		return "AUTO DOWNSLAM desligado."
	end
	for _, item in ipairs(KNOW) do
		for _, k in ipairs(item.keys) do
			if t:find(k, 1, true) then return item.ans end
		end
	end
	return "Nao sei isso ainda. Tenta: combo bishop, counter, block, ult, ou comando tipo 'trava no dummy'."
end

local function sendChat()
	local text = chatInput.Text
	if text == "" then return end
	chatInput.Text = ""
	chatSay("Voce", text)
	task.wait(0.25)
	chatSay("Muse", museReply(text))
end
chatSend.MouseButton1Click:Connect(sendChat)
chatInput.FocusLost:Connect(function(enter)
	if enter then sendChat() end
end)
chatBtn.MouseButton1Click:Connect(function()
	chatFrame.Visible = not chatFrame.Visible
	if chatFrame.Visible and chatOrder == 0 then
		chatSay("Muse", "Oi, Ana. Sou a assistente do hub. Pergunta de combo ou manda comando: 'trava no dummy', 'liga downslam'.")
	end
end)
chatClose.MouseButton1Click:Connect(function()
	chatFrame.Visible = false
end)

-- ===== IA CRIADORA DE SCRIPTS (analisa o jogo ao vivo) =====
local lastGenerated = nil
local copyBtn = Instance.new("TextButton", chatFrame)
copyBtn.Size = UDim2.new(1, -20, 0, 40)
copyBtn.Position = UDim2.new(0, 10, 1, -104)
copyBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
copyBtn.Text = "COPIAR SCRIPT GERADO"
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 14
copyBtn.TextColor3 = TEXT
copyBtn.Visible = false
copyBtn.ZIndex = 42
corner(copyBtn, 10)
addClickAnim(copyBtn)
copyBtn.MouseButton1Click:Connect(function()
	if lastGenerated and setclipboard then
		pcall(setclipboard, lastGenerated)
		copyBtn.Text = "COPIADO!"
		task.wait(1.5)
		copyBtn.Text = "COPIAR SCRIPT GERADO"
	end
end)
chatLog.Size = UDim2.new(1, -20, 1, -158)

local function scanGame()
	local info = {remotes = {}, buttons = {}, attrs = {}, npcs = {}, place = game.PlaceId}
	local rs = game:GetService("ReplicatedStorage")
	for _, obj in ipairs(rs:GetDescendants()) do
		if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
			table.insert(info.remotes, obj:GetFullName())
			if #info.remotes >= 40 then break end
		end
	end
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, obj in ipairs(pg:GetDescendants()) do
			if obj:IsA("TextButton") or obj:IsA("ImageButton") then
				table.insert(info.buttons, obj:GetFullName())
				if #info.buttons >= 40 then break end
			end
		end
	end
	local char = player.Character
	if char then
		for name, value in pairs(char:GetAttributes()) do
			table.insert(info.attrs, name .. "=" .. tostring(value))
		end
	end
	for _, obj in ipairs(workspace:GetChildren()) do
		if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(obj) then
			table.insert(info.npcs, obj.Name)
		end
	end
	local dummies = workspace:FindFirstChild("Dummies")
	if dummies then
		for _, m in ipairs(dummies:GetChildren()) do
			table.insert(info.npcs, "Dummies." .. m.Name)
		end
	end
	return info
end

local function genScript(kind, info)
	local head = "-- Script gerado pela Muse do Spider Hub\n-- Jogo PlaceId: " .. tostring(info.place)
		.. "\n-- Remotes achados: " .. #info.remotes .. " | Botoes: " .. #info.buttons
		.. " | NPCs: " .. table.concat(info.npcs, ", ") .. "\n"
		.. "local Players = game:GetService('Players')\nlocal player = Players.LocalPlayer\n"
	if kind == "esp" then
		return head .. [[
local function esp(model, cor)
	if model:FindFirstChild("MuseESP") then return end
	local h = Instance.new("Highlight")
	h.Name = "MuseESP"
	h.FillColor = cor
	h.FillTransparency = 0.5
	h.OutlineColor = Color3.fromRGB(255,255,255)
	h.Parent = model
end
while true do
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then esp(p.Character, Color3.fromRGB(255,60,60)) end
	end
	task.wait(1)
end]]
	elseif kind == "fly" then
		return head .. [[
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local ligado, vel = true, 50
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(110, 44)
btn.Position = UDim2.new(1, -130, 0.5, 0)
btn.Text = "FLY: ON"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.BackgroundColor3 = Color3.fromRGB(0,170,95)
btn.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", btn)
btn.MouseButton1Click:Connect(function()
	ligado = not ligado
	btn.Text = ligado and "FLY: ON" or "FLY: OFF"
end)
RunService.RenderStepped:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	if ligado then
		hum.PlatformStand = true
		local cam = workspace.CurrentCamera
		local dir = hum.MoveDirection
		local subir = UIS:IsKeyDown(Enum.KeyCode.Space) and 1 or 0
		root.AssemblyLinearVelocity = cam.CFrame:VectorToWorldSpace(Vector3.new(dir.X, subir, dir.Z)) * vel
	else
		hum.PlatformStand = false
	end
end)]]
	elseif kind == "velocidade" then
		return head .. [[
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(130, 44)
btn.Position = UDim2.new(1, -150, 0.5, 0)
btn.Text = "SPEED: OFF"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.BackgroundColor3 = Color3.fromRGB(200,30,45)
btn.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", btn)
local ligado = false
btn.MouseButton1Click:Connect(function()
	ligado = not ligado
	btn.Text = ligado and "SPEED: ON" or "SPEED: OFF"
	btn.BackgroundColor3 = ligado and Color3.fromRGB(0,170,95) or Color3.fromRGB(200,30,45)
end)
while true do
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = ligado and 50 or 16 end
	task.wait(0.2)
end]]
	elseif kind == "lockon" then
		return head .. [[
local RunService = game:GetService("RunService")
local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(130, 44)
btn.Position = UDim2.new(1, -150, 0.5, 0)
btn.Text = "LOCK: OFF"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.BackgroundColor3 = Color3.fromRGB(200,30,45)
btn.TextColor3 = Color3.fromRGB(255,255,255)
Instance.new("UICorner", btn)
local ligado, alvo = false, nil
btn.MouseButton1Click:Connect(function()
	ligado = not ligado
	alvo = nil
	btn.Text = ligado and "LOCK: ON" or "LOCK: OFF"
	btn.BackgroundColor3 = ligado and Color3.fromRGB(0,170,95) or Color3.fromRGB(200,30,45)
	if not ligado then workspace.CurrentCamera.CameraType = Enum.CameraType.Custom end
end)
RunService.RenderStepped:Connect(function()
	if not ligado then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	if not alvo or not alvo.Parent then
		local melhor, dist = nil, 150
		for _, p in ipairs(Players:GetPlayers()) do
			local r = p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r then
				local d = (r.Position - root.Position).Magnitude
				if d < dist then melhor, dist = r, d end
			end
		end
		alvo = melhor
	end
	if alvo then
		local cam = workspace.CurrentCamera
		cam.CameraType = Enum.CameraType.Scriptable
		local pos = root.Position - (alvo.Position - root.Position).Unit * 12 + Vector3.new(0, 5, 0)
		cam.CFrame = CFrame.lookAt(pos, alvo.Position)
		root.CFrame = CFrame.lookAt(root.Position, Vector3.new(alvo.Position.X, root.Position.Y, alvo.Position.Z))
	end
end)]]
	else
		local lines = {head, "-- ANALISE DO JOGO", "print('PlaceId', game.PlaceId)"}
		for _, r in ipairs(info.remotes) do table.insert(lines, "print('Remote:', '" .. r .. "')") end
		for _, b in ipairs(info.buttons) do table.insert(lines, "print('Botao:', '" .. b .. "')") end
		for _, a in ipairs(info.attrs) do table.insert(lines, "print('Atributo:', '" .. a .. "')") end
		return table.concat(lines, "\n")
	end
end

local oldReply = museReply
museReply = function(raw)
	local t = norm(raw)
	if t:find("cri") or t:find("gera") or t:find("faz") or t:find("monta") or t:find("analisa") or t:find("script") then
		local kind = nil
		if t:find("esp") or t:find("ver jogador") or t:find("highlight") then kind = "esp"
		elseif t:find("fly") or t:find("voar") then kind = "fly"
		elseif t:find("velocidade") or t:find("speed") or t:find("correr") then kind = "velocidade"
		elseif t:find("lock") or t:find("trava") or t:find("mira") then kind = "lockon"
		elseif t:find("analisa") or t:find("analise") then kind = "analise" end
		if kind then
			local info = scanGame()
			lastGenerated = genScript(kind, info)
			copyBtn.Visible = true
			return "Analisei o jogo: " .. #info.remotes .. " remotes, " .. #info.buttons
				.. " botoes, NPCs: " .. (#info.npcs > 0 and table.concat(info.npcs, ", ") or "nenhum")
				.. ". Script de " .. kind .. " pronto com " .. #lastGenerated
				.. " caracteres. Toca COPIAR SCRIPT GERADO e cola no executor."
		end
		return "Crio script de: esp, fly, velocidade, lockon ou analise do jogo. Fala tipo 'cria script de esp'."
	end
	return oldReply(raw)
end

-- ===== IA v2: monta script combinando modulos + responde mais =====
local MODULES = {
	esp = {keys = {"esp", "highlight", "ver jogador", "atravessa parede"}, code = [[
-- MODULO ESP
task.spawn(function()
	while true do
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character and not p.Character:FindFirstChild("MuseESP") then
				local h = Instance.new("Highlight")
				h.Name = "MuseESP"
				h.FillColor = Color3.fromRGB(255,60,60)
				h.FillTransparency = 0.5
				h.Parent = p.Character
			end
		end
		task.wait(1)
	end
end)]]},
	fly = {keys = {"fly", "voar", "voo"}, code = [[
-- MODULO FLY (botao na tela)
task.spawn(function()
	local RunService = game:GetService("RunService")
	local ligado = true
	local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
	local btn = Instance.new("TextButton", gui)
	btn.Size = UDim2.fromOffset(110, 44)
	btn.Position = UDim2.new(1, -130, 0.4, 0)
	btn.Text = "FLY: ON"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 15
	btn.BackgroundColor3 = Color3.fromRGB(0,170,95)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btn)
	btn.MouseButton1Click:Connect(function()
		ligado = not ligado
		btn.Text = ligado and "FLY: ON" or "FLY: OFF"
	end)
	RunService.RenderStepped:Connect(function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if root and hum then
			hum.PlatformStand = ligado
			if ligado then
				root.AssemblyLinearVelocity = workspace.CurrentCamera.CFrame:VectorToWorldSpace(Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)) * 50
			end
		end
	end)
end)]]},
	velocidade = {keys = {"velocidade", "speed", "correr rapido", "rapido"}, code = [[
-- MODULO VELOCIDADE
task.spawn(function()
	while true do
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 50 end
		task.wait(0.2)
	end
end)]]},
	pulo = {keys = {"pulo", "jump", "pular alto"}, code = [[
-- MODULO PULO ALTO
task.spawn(function()
	while true do
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.JumpPower = 120 hum.UseJumpPower = true end
		task.wait(0.2)
	end
end)]]},
	noclip = {keys = {"noclip", "atravessar", "passar parede"}, code = [[
-- MODULO NOCLIP
task.spawn(function()
	local RunService = game:GetService("RunService")
	RunService.Stepped:Connect(function()
		if player.Character then
			for _, parte in ipairs(player.Character:GetDescendants()) do
				if parte:IsA("BasePart") then parte.CanCollide = false end
			end
		end
	end)
end)]]},
	hitbox = {keys = {"hitbox", "caixa"}, code = [[
-- MODULO HITBOX (visual, so no seu cliente)
task.spawn(function()
	while true do
		for _, p in ipairs(Players:GetPlayers()) do
			local root = p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if root then
				root.Size = Vector3.new(8, 8, 8)
				root.Transparency = 0.7
				root.CanCollide = false
			end
		end
		task.wait(1)
	end
end)]]},
	teleport = {keys = {"teleport", "tp ", "ir ate"}, code = [[
-- MODULO TELEPORT pro jogador mais perto (botao)
task.spawn(function()
	local gui = Instance.new("ScreenGui", player:WaitForChild("PlayerGui"))
	local btn = Instance.new("TextButton", gui)
	btn.Size = UDim2.fromOffset(110, 44)
	btn.Position = UDim2.new(1, -130, 0.55, 0)
	btn.Text = "TELEPORT"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 14
	btn.BackgroundColor3 = Color3.fromRGB(90,40,160)
	btn.TextColor3 = Color3.fromRGB(255,255,255)
	Instance.new("UICorner", btn)
	btn.MouseButton1Click:Connect(function()
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root then return end
		local melhor, dist = nil, 1e9
		for _, p in ipairs(Players:GetPlayers()) do
			local r = p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if r and (r.Position - root.Position).Magnitude < dist then
				melhor, dist = r, (r.Position - root.Position).Magnitude
			end
		end
		if melhor then root.CFrame = melhor.CFrame * CFrame.new(0, 0, 4) end
	end)
end)]]},
	autoclick = {keys = {"auto click", "autoclick", "clicar sozinho", "bater sozinho"}, code = [[
-- MODULO AUTO CLICK no botao PUNCH do jogo
task.spawn(function()
	local VIM = game:GetService("VirtualInputManager")
	while true do
		local pg = player:FindFirstChild("PlayerGui")
		local touch = pg and pg:FindFirstChild("CBG_Touch")
		local punch = touch and touch:FindFirstChild("PUNCH")
		if punch then
			local pos, size = punch.AbsolutePosition, punch.AbsoluteSize
			pcall(function()
				VIM:SendMouseButtonEvent(pos.X + size.X/2, pos.Y + size.Y/2, 0, true, game, 0)
				task.wait(0.05)
				VIM:SendMouseButtonEvent(pos.X + size.X/2, pos.Y + size.Y/2, 0, false, game, 0)
			end)
		end
		task.wait(0.4)
	end
end)]]},
}

local replyV1 = museReply
museReply = function(raw)
	local t = norm(raw)
	local querScript = t:find("cri") or t:find("gera") or t:find("faz") or t:find("monta") or t:find("script") or t:find("quero")
	if querScript then
		local escolhidos = {}
		for nome, mod in pairs(MODULES) do
			for _, k in ipairs(mod.keys) do
				if t:find(k, 1, true) then
					table.insert(escolhidos, nome)
					break
				end
			end
		end
		if #escolhidos > 0 then
			local info = scanGame()
			local partes = {
				"-- Script gerado pela Muse do Spider Hub",
				"-- Jogo PlaceId: " .. tostring(info.place) .. " | Remotes: " .. #info.remotes .. " | Botoes: " .. #info.buttons,
				"-- Modulos: " .. table.concat(escolhidos, ", "),
				"local Players = game:GetService('Players')",
				"local player = Players.LocalPlayer",
			}
			for _, nome in ipairs(escolhidos) do
				table.insert(partes, MODULES[nome].code)
			end
			lastGenerated = table.concat(partes, "\n")
			copyBtn.Visible = true
			return "Analisei o jogo e montei script com: " .. table.concat(escolhidos, " + ")
				.. " (" .. #lastGenerated .. " caracteres). Toca COPIAR SCRIPT GERADO e cola no executor. Da pra pedir varios juntos, tipo 'cria script de fly e esp'."
		end
	end
	-- perguntas gerais novas
	if t:find("quem") and (t:find("voce") or t:find("vc")) then
		return "Sou a Muse embutida no Spider Hub da Ana. Respondo sobre o jogo, controlo o hub e crio scripts analisando os arquivos do jogo."
	end
	if t:find("melhor") and (t:find("peca") or t:find("estilo") or t:find("personagem")) then
		return "Pra voce, Bishop: Light Lance teleporta atras e ignora block de frente. Queen e forte mas lenta. Pawn e o mais facil de comboar."
	end
	if t:find("ganhar") or t:find("vencer") then
		return "Pra ganhar: nao troca soco de frente com ping alto, usa dash pra sair, guarda counter pra quem spamma, e ult so quando o alvo tiver sem dash."
	end
	return replyV1(raw)
end

-- ===== AIMLOCK discreto (sem controlar camera) =====
local aimBtn = Instance.new("TextButton", frame)
aimBtn.Size = UDim2.new(1, -24, 0, 44)
aimBtn.Position = UDim2.fromOffset(12, 124)
aimBtn.BackgroundColor3 = Color3.fromRGB(160, 90, 20)
aimBtn.Text = "AIMBOT: OFF"
aimBtn.Font = Enum.Font.GothamBold
aimBtn.TextSize = 12
aimBtn.TextColor3 = TEXT
aimBtn.ZIndex = 15
corner(aimBtn, 9)
addClickAnim(aimBtn)
local aimOn = false
aimBtn.MouseButton1Click:Connect(function()
	aimOn = not aimOn
	aimBtn.BackgroundColor3 = aimOn and Color3.fromRGB(0, 170, 95) or Color3.fromRGB(160, 90, 20)
	aimBtn.Text = aimOn and "AIMBOT: ON" or "AIMBOT: OFF"
	if aimOn and not lockOn then setLock(true) end
end)
-- mira suave: gira o boneco pro alvo com forca extra, camera livre
RunService.RenderStepped:Connect(function(dt)
	if not aimOn or not lockOn or not targetRoot then return end
	local char, myRoot, myHum = myParts()
	if not myRoot or not myHum then return end
	local speed = Vector3.new(myRoot.AssemblyLinearVelocity.X, 0, myRoot.AssemblyLinearVelocity.Z).Magnitude
	if speed > 42 then return end -- dash livre
	local d = targetRoot.Position - myRoot.Position
	local desired = math.atan2(-d.X, -d.Z)
	local look = myRoot.CFrame.LookVector
	local current = math.atan2(-look.X, -look.Z)
	local diff = (desired - current + math.pi) % (math.pi * 2) - math.pi
	-- suave e limitado: parece mira manual, nao trava de uma vez
	local step = math.clamp(diff, -2.8 * dt, 2.8 * dt)
	local savedVel = myRoot.AssemblyLinearVelocity
	myRoot.CFrame = CFrame.new(myRoot.Position) * CFrame.Angles(0, current + step, 0)
	myRoot.AssemblyLinearVelocity = savedVel
end)


-- aimlock sem alvo: trava sozinho no mais perto
task.spawn(function()
	while true do
		task.wait(0.3)
		if aimOn and (not lockOn or not target) then
			setLock(true)
			refreshList()
		end
	end
end)

-- AIMBOT forte de camera
task.spawn(function()
	while true do
		if aimOn and lockOn and targetRoot then
			local cam = workspace.CurrentCamera
			cam.CameraType = Enum.CameraType.Scriptable
			local _, myRoot = myParts()
			if myRoot then
				local pos = myRoot.Position - (targetRoot.Position - myRoot.Position).Unit * 12 + Vector3.new(0, 5, 0)
				cam.CFrame = CFrame.lookAt(pos, targetRoot.Position + Vector3.new(0, 1.5, 0))
			end
		elseif workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable then
			workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		end
		task.wait()
	end
end)
chatBtn.Visible = false
chatFrame.Visible = false
