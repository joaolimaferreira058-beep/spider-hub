-- SPIDER HUB | Chess Battlegrounds: HITBOX + LOCK-ON
print("[CB] carregando...")
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local VIM = game:GetService("VirtualInputManager")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local hitboxOn, lockOn, antiLag, autoCombo = false, false, false, false
local autoDefense, defenseMode = false, "AUTO"
local hitboxSize, lockRange = 10, 80
local original, applied = {}, {}
local target, targetRoot, targetHum, highlight
local camYaw = 0

local BG = Color3.fromRGB(8, 18, 14)
local PANEL = Color3.fromRGB(13, 30, 22)
local PANEL2 = Color3.fromRGB(18, 42, 30)
local ACCENT = Color3.fromRGB(0, 255, 150)
local RED = Color3.fromRGB(225, 35, 55)
local TEXT = Color3.fromRGB(235, 245, 240)
local MUTED = Color3.fromRGB(140, 175, 158)

local gui = Instance.new("ScreenGui")
gui.Name = "CB_GUI"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local parentOk = false
if gethui then
	parentOk = pcall(function() gui.Parent = gethui() end)
end
if not parentOk then
	parentOk = pcall(function() gui.Parent = game:GetService("CoreGui") end)
end
if not parentOk then
	gui.Parent = player:WaitForChild("PlayerGui")
end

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
local function panel(parent, size, pos, bg)
	local f = Instance.new("Frame", parent)
	f.Size, f.Position = size, pos
	f.BackgroundColor3 = bg or PANEL
	f.BackgroundTransparency = 0.18
	f.BorderSizePixel = 0
	f.ZIndex = 11
	corner(f, 10)
	local st = Instance.new("UIStroke", f)
	st.Color = Color3.fromRGB(30, 70, 50)
	st.Thickness = 1
	return f
end

-- Animacao de clique em qualquer botao
local function addClickAnim(btn)
	local sc = Instance.new("UIScale", btn)
	local function tweenTo(v)
		TweenService:Create(sc, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = v}):Play()
	end
	btn.MouseButton1Down:Connect(function() tweenTo(0.9) end)
	btn.MouseButton1Up:Connect(function() tweenTo(1) end)
	btn.MouseLeave:Connect(function() tweenTo(1) end)
end

-- Aranha desenhada com frames ao redor da letra A
local function drawSpider(parent, cx, cy, legLen, color)
	local body = Instance.new("Frame", parent)
	body.Size = UDim2.fromOffset(legLen * 0.62, legLen * 0.72)
	body.AnchorPoint = Vector2.new(0.5, 0.5)
	body.Position = UDim2.fromOffset(cx, cy)
	body.BackgroundColor3 = color
	body.BorderSizePixel = 0
	body.ZIndex = 11
	corner(body, 99)
	for side = -1, 1, 2 do
		for i = 0, 3 do
			local leg = Instance.new("Frame", parent)
			leg.Size = UDim2.fromOffset(legLen, 2.5)
			leg.AnchorPoint = Vector2.new(side == 1 and 0 or 1, 0.5)
			leg.Position = UDim2.fromOffset(cx + side * legLen * 0.22, cy - legLen * 0.3 + i * legLen * 0.2)
			leg.Rotation = side * (-42 + i * 28)
			leg.BackgroundColor3 = color
			leg.BorderSizePixel = 0
			leg.ZIndex = 11
			corner(leg, 2)
		end
	end
end

-- Foto do logo: baixa do Pinterest e salva no executor na 1a vez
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
local spinningImages = {}
local function addLogoImage(parent, size)
	local img = Instance.new("ImageLabel", parent)
	img.Size = UDim2.fromOffset(size, size)
	img.AnchorPoint = Vector2.new(0.5, 0.5)
	img.Position = UDim2.fromScale(0.5, 0.5)
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.ZIndex = 14
	corner(img, 99)
	if logoImageId then img.Image = logoImageId end
	-- Gorro de Natal
	local hatCone = Instance.new("Frame", img)
	hatCone.Size = UDim2.fromScale(0.62, 0.5)
	hatCone.AnchorPoint = Vector2.new(0.5, 1)
	hatCone.Position = UDim2.fromScale(0.58, 0.16)
	hatCone.Rotation = 24
	hatCone.BackgroundColor3 = Color3.fromRGB(220, 30, 45)
	hatCone.BorderSizePixel = 0
	hatCone.ZIndex = 15
	corner(hatCone, 99)
	local hatBrim = Instance.new("Frame", img)
	hatBrim.Size = UDim2.fromScale(0.78, 0.2)
	hatBrim.AnchorPoint = Vector2.new(0.5, 0.5)
	hatBrim.Position = UDim2.fromScale(0.5, 0.14)
	hatBrim.Rotation = -6
	hatBrim.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
	hatBrim.BorderSizePixel = 0
	hatBrim.ZIndex = 16
	corner(hatBrim, 99)
	local pompom = Instance.new("Frame", img)
	pompom.Size = UDim2.fromScale(0.3, 0.3)
	pompom.AnchorPoint = Vector2.new(0.5, 0.5)
	pompom.Position = UDim2.fromScale(0.86, -0.08)
	pompom.BackgroundColor3 = Color3.fromRGB(250, 250, 250)
	pompom.BorderSizePixel = 0
	pompom.ZIndex = 16
	corner(pompom, 99)
	table.insert(spinningImages, img)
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
-- Giro infinito
RunService.RenderStepped:Connect(function(dt)
	for _, img in ipairs(spinningImages) do
		img.Rotation = (img.Rotation + dt * 180) % 360
	end
end)

-- Janela principal
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(540, 392)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.BackgroundColor3 = BG
frame.BackgroundTransparency = 0.28
frame.BorderSizePixel = 0
frame.ZIndex = 10
corner(frame, 14)
local frameGrad = Instance.new("UIGradient", frame)
frameGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 38, 24)),
	ColorSequenceKeypoint.new(0.55, Color3.fromRGB(8, 20, 15)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(34, 10, 14)),
})
frameGrad.Rotation = 35
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2.5
stroke.Color = ACCENT

-- Neve de Natal caindo dentro da janela
local snowflakes = {}
for i = 1, 26 do
	local flake = Instance.new("Frame", frame)
	local sz = math.random(2, 5)
	flake.Size = UDim2.fromOffset(sz, sz)
	flake.Position = UDim2.fromOffset(math.random(6, 528), math.random(0, 386))
	flake.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	flake.BackgroundTransparency = math.random(25, 65) / 100
	flake.BorderSizePixel = 0
	flake.ZIndex = 10
	corner(flake, 99)
	table.insert(snowflakes, {obj = flake, speed = math.random(18, 46), sway = math.random(6, 18), phase = math.random() * 6.28})
end
RunService.RenderStepped:Connect(function(dt)
	if not frame.Visible or antiLag then return end
	local t = tick()
	for _, f in ipairs(snowflakes) do
		local pos = f.obj.Position
		local y = pos.Y.Offset + f.speed * dt
		if y > 392 then y = -6 end
		local x = pos.X.Offset + math.sin(t * 1.6 + f.phase) * f.sway * dt
		if x < 2 then x = 2 elseif x > 532 then x = 532 end
		f.obj.Position = UDim2.fromOffset(x, y)
	end
end)

local uiScale = Instance.new("UIScale", frame)
local function fitScale()
	local vp = camera.ViewportSize
	uiScale.Scale = math.min(0.82, (vp.X - 16) / 540, (vp.Y - 16) / 392)
end
fitScale()
camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale)

-- Topbar (arrastar)
local topbar = Instance.new("Frame", frame)
topbar.Size = UDim2.new(1, 0, 0, 46)
topbar.BackgroundTransparency = 1
topbar.ZIndex = 11
local logo = Instance.new("Frame", topbar)
logo.Size = UDim2.fromOffset(32, 32)
logo.Position = UDim2.fromOffset(12, 7)
logo.BackgroundColor3 = PANEL2
logo.BorderSizePixel = 0
logo.ZIndex = 12
corner(logo, 16)
local logoA = label(logo, "A", UDim2.new(1, 0, 1, 0), UDim2.fromOffset(0, 0), Enum.Font.GothamBold, 16, ACCENT, Enum.TextXAlignment.Center)
logoA.ZIndex = 13
addLogoImage(logo, 30)
label(topbar, "SPIDER HUB", UDim2.fromOffset(160, 20), UDim2.fromOffset(52, 5), Enum.Font.GothamBold, 15, TEXT)
label(topbar, "CHESS BATTLEGROUNDS - NATAL", UDim2.fromOffset(180, 16), UDim2.fromOffset(52, 25), Enum.Font.GothamBold, 9, MUTED)
local statusTop = label(topbar, "HITBOX: OFF   LOCK-ON: OFF", UDim2.fromOffset(250, 30), UDim2.new(1, -300, 0, 8), Enum.Font.GothamBold, 11, MUTED, Enum.TextXAlignment.Center)
local closeBtn = Instance.new("TextButton", topbar)
closeBtn.Size = UDim2.fromOffset(30, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 8)
closeBtn.BackgroundColor3 = RED
closeBtn.Text = "X"
closeBtn.TextColor3 = TEXT
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.AutoButtonColor = false
closeBtn.ZIndex = 12
corner(closeBtn, 7)
addClickAnim(closeBtn)

-- Fileira de pontinhos coloridos (referencia)
for i = 0, 27 do
	local dot = Instance.new("Frame", frame)
	dot.Size = UDim2.fromOffset(5, 5)
	dot.Position = UDim2.fromOffset(14 + i * 18.5, 50)
	dot.BackgroundColor3 = Color3.fromHSV(i / 28, 0.85, 1)
	dot.BorderSizePixel = 0
	dot.ZIndex = 11
	corner(dot, 3)
end

-- Sidebar com abas
local sidebar = panel(frame, UDim2.fromOffset(140, 318), UDim2.fromOffset(12, 62))
label(sidebar, "CORE", UDim2.fromOffset(110, 16), UDim2.fromOffset(12, 8), Enum.Font.GothamBold, 9, MUTED)
local function tabButton(text, y)
	local b = Instance.new("TextButton", sidebar)
	b.Size = UDim2.new(1, -16, 0, 38)
	b.Position = UDim2.fromOffset(8, y)
	b.BackgroundColor3 = PANEL
	b.Text = text
	b.TextColor3 = MUTED
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.AutoButtonColor = false
	b.ZIndex = 12
	corner(b, 8)
	addClickAnim(b)
	return b
end
local hitboxTab = tabButton("HITBOX", 30)
local lockTab = tabButton("LOCK-ON", 76)
local comboTab = tabButton("COMBO", 122)
local defenseTab = tabButton("DEFESA", 168)
local configTab = tabButton("CONFIG", 214)
label(sidebar, "SPIDER HUB", UDim2.new(1, -16, 0, 18), UDim2.fromOffset(8, 280), Enum.Font.GothamBold, 10, MUTED, Enum.TextXAlignment.Center)
label(sidebar, "hitbox + lock-on", UDim2.new(1, -16, 0, 16), UDim2.fromOffset(8, 296), Enum.Font.Gotham, 9, MUTED, Enum.TextXAlignment.Center)

-- Paginas
local function page()
	local p = Instance.new("Frame", frame)
	p.Size = UDim2.fromOffset(368, 318)
	p.Position = UDim2.fromOffset(160, 62)
	p.BackgroundTransparency = 1
	p.ZIndex = 11
	return p
end
local hitboxPage, lockPage, comboPage, defensePage, configPage = page(), page(), page(), page(), page()
lockPage.Visible = false
comboPage.Visible = false
defensePage.Visible = false
configPage.Visible = false

local function toggleRow(parent, title, desc, y)
	local box = panel(parent, UDim2.new(1, 0, 0, 74), UDim2.fromOffset(0, y))
	label(box, title, UDim2.fromOffset(220, 24), UDim2.fromOffset(14, 10), Enum.Font.GothamBold, 15, TEXT)
	local d = label(box, desc, UDim2.fromOffset(250, 36), UDim2.fromOffset(14, 36), Enum.Font.Gotham, 11, MUTED)
	d.TextWrapped = true
	d.TextYAlignment = Enum.TextYAlignment.Top
	local pill = Instance.new("TextButton", box)
	pill.Size = UDim2.fromOffset(64, 32)
	pill.Position = UDim2.new(1, -78, 0, 21)
	pill.BackgroundColor3 = Color3.fromRGB(45, 55, 50)
	pill.Text = "OFF"
	pill.TextColor3 = TEXT
	pill.Font = Enum.Font.GothamBold
	pill.TextSize = 13
	pill.AutoButtonColor = false
	pill.ZIndex = 13
	corner(pill, 16)
	addClickAnim(pill)
	return pill
end

local function adjustRow(parent, title, y)
	local box = panel(parent, UDim2.new(1, 0, 0, 66), UDim2.fromOffset(0, y))
	label(box, title, UDim2.fromOffset(220, 24), UDim2.fromOffset(14, 10), Enum.Font.GothamBold, 13, MUTED)
	local value = label(box, "0", UDim2.fromOffset(90, 34), UDim2.fromOffset(14, 34), Enum.Font.GothamBold, 22, ACCENT)
	local function adjBtn(text, x)
		local b = Instance.new("TextButton", box)
		b.Size = UDim2.fromOffset(46, 40)
		b.Position = UDim2.new(1, x, 0, 14)
		b.BackgroundColor3 = PANEL2
		b.Text = text
		b.TextColor3 = TEXT
		b.Font = Enum.Font.GothamBold
		b.TextSize = 20
		b.AutoButtonColor = false
		b.ZIndex = 13
		corner(b, 9)
		addClickAnim(b)
		return b
	end
	return value, adjBtn("-", -108), adjBtn("+", -54)
end

local hitboxBtn = toggleRow(hitboxPage, "HITBOX RGB", "Aumenta a hitbox dos jogadores com cor RGB. Teclas - e + ajustam.", 0)
local sizeValue, sizeMinus, sizePlus = adjustRow(hitboxPage, "TAMANHO DA HITBOX", 82)
local hitboxStatus = label(hitboxPage, "Status: desligado", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(4, 158), Enum.Font.GothamBold, 12, MUTED)
local antiLagBtn = toggleRow(hitboxPage, "ANTI LAG", "Graficos no minimo, sem sombras/efeitos e script mais leve.", 190)

local lockBtn = toggleRow(lockPage, "LOCK-ON", "Mira e camera travam no alvo mais proximo da mira. Dummy e NPC tambem.", 0)
local rangeValue, rangeMinus, rangePlus = adjustRow(lockPage, "ALCANCE DO LOCK-ON", 82)
local lockStatus = label(lockPage, "Alvo: nenhum", UDim2.new(1, 0, 0, 20), UDim2.fromOffset(4, 152), Enum.Font.GothamBold, 12, MUTED)
local attackerBox = panel(lockPage, UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 176))
label(attackerBox, "LOCK AO SER ATACADO", UDim2.fromOffset(240, 20), UDim2.fromOffset(14, 4), Enum.Font.GothamBold, 12, TEXT)
label(attackerBox, "Trava em quem te acertar", UDim2.fromOffset(240, 16), UDim2.fromOffset(14, 24), Enum.Font.Gotham, 10, MUTED)
local attackerBtn = Instance.new("TextButton", attackerBox)
attackerBtn.Size = UDim2.fromOffset(56, 28)
attackerBtn.Position = UDim2.new(1, -68, 0, 8)
attackerBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 95)
attackerBtn.Text = "ON"
attackerBtn.TextColor3 = TEXT
attackerBtn.Font = Enum.Font.GothamBold
attackerBtn.TextSize = 12
attackerBtn.AutoButtonColor = false
attackerBtn.ZIndex = 13
corner(attackerBtn, 14)
addClickAnim(attackerBtn)
local lockAttacker = true
local listBox = panel(lockPage, UDim2.new(1, 0, 0, 92), UDim2.fromOffset(0, 226))
label(listBox, "JOGADORES - toca pra travar", UDim2.fromOffset(280, 18), UDim2.fromOffset(12, 6), Enum.Font.GothamBold, 10, MUTED)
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

-- Aba COMBO
local comboBtn = toggleRow(comboPage, "AUTO COMBO", "Detecta o estilo e executa a sequencia no alvo do lock-on.", 0)
local comboStyleBox = panel(comboPage, UDim2.new(1, 0, 0, 74), UDim2.fromOffset(0, 84))
label(comboStyleBox, "ESTILO DETECTADO", UDim2.fromOffset(220, 20), UDim2.fromOffset(14, 8), Enum.Font.GothamBold, 11, MUTED)
local comboStyleLabel = label(comboStyleBox, "detectando...", UDim2.fromOffset(300, 28), UDim2.fromOffset(14, 28), Enum.Font.GothamBold, 22, ACCENT)
local comboSeqBox = panel(comboPage, UDim2.new(1, 0, 0, 96), UDim2.fromOffset(0, 168))
label(comboSeqBox, "SEQUENCIA", UDim2.fromOffset(220, 20), UDim2.fromOffset(14, 8), Enum.Font.GothamBold, 11, MUTED)
local comboSeqLabel = label(comboSeqBox, "-", UDim2.new(1, -28, 0, 56), UDim2.fromOffset(14, 32), Enum.Font.Gotham, 13, TEXT)
comboSeqLabel.TextWrapped = true
comboSeqLabel.TextYAlignment = Enum.TextYAlignment.Top
local comboStatus = label(comboPage, "Status: desligado", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(4, 274), Enum.Font.GothamBold, 12, MUTED)

-- Aba DEFESA
local defenseBtn = toggleRow(defensePage, "DEFESA AUTO", "Analisa o alvo e reage ao ataque com block ou dash.", 0)
local defenseModeBox = panel(defensePage, UDim2.new(1, 0, 0, 84), UDim2.fromOffset(0, 84))
label(defenseModeBox, "MODO DE REACAO", UDim2.fromOffset(220, 20), UDim2.fromOffset(14, 8), Enum.Font.GothamBold, 11, MUTED)
local defenseModeBtns = {}
for i, mode in ipairs({"BLOCK", "DASH", "AUTO"}) do
	local b = Instance.new("TextButton", defenseModeBox)
	b.Size = UDim2.new(0.333, -14, 0, 40)
	b.Position = UDim2.new((i - 1) * 0.333, 10, 0, 34)
	b.BackgroundColor3 = mode == "AUTO" and RED or PANEL2
	b.Text = mode
	b.TextColor3 = TEXT
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.AutoButtonColor = false
	b.ZIndex = 13
	corner(b, 10)
	addClickAnim(b)
	defenseModeBtns[mode] = b
	b.MouseButton1Click:Connect(function()
		defenseMode = mode
		for m, btn in pairs(defenseModeBtns) do
			btn.BackgroundColor3 = m == mode and RED or PANEL2
		end
	end)
end
local defenseInfoBox = panel(defensePage, UDim2.new(1, 0, 0, 96), UDim2.fromOffset(0, 178))
label(defenseInfoBox, "COMO ELE LE O ALVO", UDim2.fromOffset(240, 20), UDim2.fromOffset(14, 8), Enum.Font.GothamBold, 11, MUTED)
local defenseInfo = label(defenseInfoBox, "Ultimo golpe usado, animacao de ataque, velocidade vindo na sua direcao e distancia. AUTO: block de perto, dash se o golpe for pesado ou de longe.", UDim2.new(1, -28, 0, 58), UDim2.fromOffset(14, 32), Enum.Font.Gotham, 12, TEXT)
defenseInfo.TextWrapped = true
defenseInfo.TextYAlignment = Enum.TextYAlignment.Top
local defenseStatus = label(defensePage, "Status: desligado", UDim2.new(1, 0, 0, 24), UDim2.fromOffset(4, 284), Enum.Font.GothamBold, 12, MUTED)

-- Aba CONFIG: presets nomeados + auto load
local configBox = panel(configPage, UDim2.new(1, 0, 0, 96), UDim2.fromOffset(0, 0))
label(configBox, "SALVAR CONFIGURACAO", UDim2.fromOffset(240, 20), UDim2.fromOffset(14, 8), Enum.Font.GothamBold, 13, TEXT)
label(configBox, "Salva hitbox, alcance e lock ao ser atacado", UDim2.fromOffset(280, 16), UDim2.fromOffset(14, 28), Enum.Font.Gotham, 10, MUTED)
local configNameBox = Instance.new("TextBox", configBox)
configNameBox.Size = UDim2.new(1, -128, 0, 38)
configNameBox.Position = UDim2.fromOffset(14, 48)
configNameBox.BackgroundColor3 = PANEL2
configNameBox.BackgroundTransparency = 0.1
configNameBox.Text = ""
configNameBox.PlaceholderText = "Nome da configuracao"
configNameBox.PlaceholderColor3 = MUTED
configNameBox.TextColor3 = TEXT
configNameBox.Font = Enum.Font.GothamBold
configNameBox.TextSize = 13
configNameBox.ClearTextOnFocus = false
configNameBox.ZIndex = 13
corner(configNameBox, 9)
local saveConfigBtn = Instance.new("TextButton", configBox)
saveConfigBtn.Size = UDim2.fromOffset(92, 38)
saveConfigBtn.Position = UDim2.new(1, -106, 0, 48)
saveConfigBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 95)
saveConfigBtn.Text = "SALVAR"
saveConfigBtn.TextColor3 = TEXT
saveConfigBtn.Font = Enum.Font.GothamBold
saveConfigBtn.TextSize = 13
saveConfigBtn.AutoButtonColor = false
saveConfigBtn.ZIndex = 13
corner(saveConfigBtn, 9)
addClickAnim(saveConfigBtn)
local autoLoadBox = panel(configPage, UDim2.new(1, 0, 0, 52), UDim2.fromOffset(0, 104))
label(autoLoadBox, "AUTO LOAD", UDim2.fromOffset(200, 20), UDim2.fromOffset(14, 6), Enum.Font.GothamBold, 13, TEXT)
local autoLoadStatus = label(autoLoadBox, "Nenhuma configuracao automatica", UDim2.fromOffset(270, 16), UDim2.fromOffset(14, 27), Enum.Font.Gotham, 10, MUTED)
local autoLoadBtn = Instance.new("TextButton", autoLoadBox)
autoLoadBtn.Size = UDim2.fromOffset(56, 28)
autoLoadBtn.Position = UDim2.new(1, -68, 0, 12)
autoLoadBtn.BackgroundColor3 = Color3.fromRGB(45, 55, 50)
autoLoadBtn.Text = "OFF"
autoLoadBtn.TextColor3 = TEXT
autoLoadBtn.Font = Enum.Font.GothamBold
autoLoadBtn.TextSize = 12
autoLoadBtn.AutoButtonColor = false
autoLoadBtn.ZIndex = 13
corner(autoLoadBtn, 14)
addClickAnim(autoLoadBtn)
local configListBox = panel(configPage, UDim2.new(1, 0, 0, 152), UDim2.fromOffset(0, 164))
label(configListBox, "CONFIGURACOES SALVAS - toca pra carregar", UDim2.fromOffset(320, 18), UDim2.fromOffset(12, 6), Enum.Font.GothamBold, 10, MUTED)
local configList = Instance.new("ScrollingFrame", configListBox)
configList.Size = UDim2.new(1, -16, 1, -34)
configList.Position = UDim2.fromOffset(8, 28)
configList.BackgroundTransparency = 1
configList.BorderSizePixel = 0
configList.ScrollBarThickness = 4
configList.ScrollBarImageColor3 = ACCENT
configList.CanvasSize = UDim2.new(0, 0, 0, 0)
configList.ZIndex = 12
local configLayout = Instance.new("UIListLayout", configList)
configLayout.Padding = UDim.new(0, 5)
configLayout.SortOrder = Enum.SortOrder.LayoutOrder
local configStatus = label(configPage, "", UDim2.new(1, 0, 0, 18), UDim2.fromOffset(4, 322 - 24), Enum.Font.GothamBold, 11, MUTED)

sizeValue.Text = tostring(hitboxSize)
rangeValue.Text = tostring(lockRange)
sizeMinus.MouseButton1Click:Connect(function()
	hitboxSize = math.max(4, hitboxSize - 2)
	sizeValue.Text = tostring(hitboxSize)
end)
sizePlus.MouseButton1Click:Connect(function()
	hitboxSize = math.min(30, hitboxSize + 2)
	sizeValue.Text = tostring(hitboxSize)
end)
rangeMinus.MouseButton1Click:Connect(function()
	lockRange = math.max(30, lockRange - 10)
	rangeValue.Text = tostring(lockRange)
end)
rangePlus.MouseButton1Click:Connect(function()
	lockRange = math.min(200, lockRange + 10)
	rangeValue.Text = tostring(lockRange)
end)

local function refreshTopStatus()
	statusTop.Text = "HITBOX: " .. (hitboxOn and "ON" or "OFF") .. "   LOCK-ON: " .. (lockOn and "ON" or "OFF")
	hitboxStatus.Text = "Status: " .. (hitboxOn and "ativo, tamanho " .. hitboxSize or "desligado")
end

local function setPill(pill, state)
	pill.Text = state and "ON" or "OFF"
	pill.BackgroundColor3 = state and Color3.fromRGB(0, 170, 95) or Color3.fromRGB(45, 55, 50)
end

-- Troca de aba
local function showTab(which)
	local isHitbox = which == "hitbox"
	hitboxPage.Visible = which == "hitbox"
	lockPage.Visible = which == "lock"
	comboPage.Visible = which == "combo"
	defensePage.Visible = which == "defense"
	configPage.Visible = which == "config"
	for tab, name in pairs({[hitboxTab] = "hitbox", [lockTab] = "lock", [comboTab] = "combo", [defenseTab] = "defense", [configTab] = "config"}) do
		local active = which == name
		tab.BackgroundColor3 = active and RED or PANEL
		tab.TextColor3 = active and TEXT or MUTED
	end
end
hitboxTab.MouseButton1Click:Connect(function() showTab("hitbox") end)
lockTab.MouseButton1Click:Connect(function() showTab("lock") end)
comboTab.MouseButton1Click:Connect(function() showTab("combo") end)
defenseTab.MouseButton1Click:Connect(function() showTab("defense") end)
configTab.MouseButton1Click:Connect(function() showTab("config") end)
showTab("hitbox")

-- Minimizar / reabrir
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
addLogoImage(floatBtn, 46)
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

local function myParts()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	return char, root, hum
end

-- HITBOX
local hitboxHighlights = {}
local function restoreHitboxes()
	for hrp, d in pairs(original) do
		if hrp.Parent then
			hrp.Size, hrp.Transparency, hrp.CanCollide, hrp.Color = d.Size, d.Transparency, d.CanCollide, d.Color
		end
	end
	for char, hl in pairs(hitboxHighlights) do
		if hl.Parent then hl:Destroy() end
	end
	table.clear(hitboxHighlights)
	table.clear(original)
	table.clear(applied)
end

hitboxBtn.MouseButton1Click:Connect(function()
	hitboxOn = not hitboxOn
	setPill(hitboxBtn, hitboxOn)
	refreshTopStatus()
	if not hitboxOn then restoreHitboxes() end
end)

task.spawn(function()
	while true do
		task.wait(antiLag and 0.4 or 0.2)
		if hitboxOn then
			local chars = {}
			for _, other in ipairs(Players:GetPlayers()) do
				if other ~= player and other.Character then table.insert(chars, other.Character) end
			end
			local dummies = workspace:FindFirstChild("Dummies")
			if dummies then
				for _, model in ipairs(dummies:GetChildren()) do
					if model:IsA("Model") then table.insert(chars, model) end
				end
			end
			for _, char in ipairs(chars) do
				local hrp = char:FindFirstChild("HumanoidRootPart")
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hrp and hum and hum.Health > 0 and not char:GetAttribute("Down") and applied[hrp] ~= hitboxSize then
					if not original[hrp] then
						original[hrp] = {Size = hrp.Size, Transparency = hrp.Transparency, CanCollide = hrp.CanCollide, Color = hrp.Color}
					end
					hrp.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
					hrp.Transparency, hrp.CanCollide = 0.88, false
					hrp.Material = Enum.Material.Neon
					if not hitboxHighlights[char] then
						local hl = Instance.new("Highlight", char)
						hl.FillTransparency = 0.92
						hl.OutlineTransparency = 0
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hitboxHighlights[char] = hl
					end
					applied[hrp] = hitboxSize
				end
			end
		end
	end
end)

-- LOCK-ON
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
	for _, hum in ipairs(workspace:GetDescendants()) do
		if hum:IsA("Humanoid") and hum.Health > 0 then
			local model = hum.Parent
			local root = model and (model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model.PrimaryPart)
			if model and model ~= char and root then
				local dist = (root.Position - myRoot.Position).Magnitude
				if dist <= lockRange then
					local aim = camera.CFrame.LookVector:Dot((root.Position - camera.CFrame.Position).Unit)
					local entry = {model = model, root = root, hum = hum, dist = dist, aim = aim}
					if (aim > 0.3 or dist < 25) and hasLOS(camera.CFrame.Position, entry) then
						table.insert(list, entry)
					end
				end
			end
		end
	end
	local function score(e)
		local sc = e.aim * 60 - e.dist
		if (e.model:GetAttribute("StunUntil") or 0) > os.time() or e.model:GetAttribute("Dizzy") then sc = sc + 35 end
		if e.model:GetAttribute("UltOn") then sc = sc - 25 end
		if e.hum.Health < 30 then sc = sc + 15 end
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
			camera.CameraType = Enum.CameraType.Scriptable
		end
	else
		setTarget(nil)
		releaseCamera()
	end
	setPill(lockBtn, lockOn)
	refreshTopStatus()
end

lockBtn.MouseButton1Click:Connect(function() setLock(not lockOn) end)

-- Lista de jogadores da aba Lock-On
local function entryForPlayer(plr)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return nil end
	local _, myRoot = myParts()
	local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 999
	return {model = char, root = root, hum = hum, dist = dist, aim = 1}
end

local function refreshPlayerList()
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
			local nameLabel = label(b, (isTarget and "> " or "") .. plr.DisplayName, UDim2.fromOffset(190, 20), UDim2.fromOffset(48, 4), Enum.Font.GothamBold, 13, entry and TEXT or MUTED)
			nameLabel.ZIndex = 14
			local subLabel = label(b, "@" .. plr.Name, UDim2.fromOffset(190, 16), UDim2.fromOffset(48, 24), Enum.Font.Gotham, 10, MUTED)
			subLabel.ZIndex = 14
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
					refreshPlayerList()
				end
			end)
		end
	end
	playerList.CanvasSize = UDim2.new(0, 0, 0, order * 51)
end
Players.PlayerAdded:Connect(refreshPlayerList)
Players.PlayerRemoving:Connect(function() task.wait(0.2) refreshPlayerList() end)
task.spawn(function()
	while true do
		refreshPlayerList()
		task.wait(antiLag and 4 or 2)
	end
end)
player.CharacterAdded:Connect(function() if lockOn then setLock(false) end end)

-- Lock-on automatico em quem te atacar
attackerBtn.MouseButton1Click:Connect(function()
	lockAttacker = not lockAttacker
	setPill(attackerBtn, lockAttacker)
end)
local lastHealth = 100
local function watchHealth(char)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	lastHealth = hum.Health
	hum.HealthChanged:Connect(function(hp)
		local tookDamage = hp < lastHealth - 0.5
		lastHealth = hp
		if not tookDamage or not lockAttacker or hp <= 0 then return end
		-- quem bateu: atributo LastHitBy do jogo, senao jogador proximo com golpe fresco
		local attacker = nil
		local lastHitBy = char:GetAttribute("LastHitBy")
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= player and lastHitBy and (tostring(lastHitBy) == plr.Name or tostring(lastHitBy) == plr.DisplayName) then
				attacker = plr
				break
			end
		end
		if not attacker then
			local _, myRoot = myParts()
			local bestDist = 30
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= player and plr.Character then
					local e = entryForPlayer(plr)
					local lma = plr.Character:GetAttribute("LastMoveAt")
					local fresh = lma and math.abs(workspace:GetServerTimeNow() - lma) < 1
					if e and myRoot and e.dist < bestDist and (fresh or e.dist < 12) then
						bestDist = e.dist
						attacker = plr
					end
				end
			end
		end
		if attacker then
			local e = entryForPlayer(attacker)
			if e and target ~= e.model then
				setLock(true, e)
				refreshPlayerList()
			end
		end
	end)
end
if player.Character then task.spawn(watchHealth, player.Character) end
player.CharacterAdded:Connect(function(char) task.spawn(watchHealth, char) end)

UIS.InputBegan:Connect(function(i, processed)
	if processed then return end
	if i.KeyCode == Enum.KeyCode.Equals then hitboxSize = math.min(30, hitboxSize + 2) end
	if i.KeyCode == Enum.KeyCode.Minus then hitboxSize = math.max(4, hitboxSize - 2) end
	sizeValue.Text = tostring(hitboxSize)
	refreshTopStatus()
end)

local function angleLerp(a, b, t)
	local diff = (b - a + math.pi) % (math.pi * 2) - math.pi
	return a + diff * t
end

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
local function predictedTargetPos()
	local vel = targetRoot.AssemblyLinearVelocity
	local lead = math.clamp(currentPing() / 1000 * 0.6, 0.08, 0.35)
	local predict = Vector3.new(vel.X, 0, vel.Z) * lead
	if predict.Magnitude > 6 then predict = predict.Unit * 6 end
	return targetRoot.Position + predict
end

RunService:BindToRenderStep("LockOnCB", Enum.RenderPriority.Last.Value, function(dt)
	if not lockOn then return end
	local char, myRoot, myHum = myParts()
	if not myRoot or not myHum or myHum.Health <= 0 then setLock(false) return end
	if myRoot.Anchored then
		if camera.CameraType == Enum.CameraType.Scriptable then releaseCamera() end
		return
	end
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		camera.CameraType = Enum.CameraType.Scriptable
	end
	if not targetRoot or not targetRoot.Parent or not targetHum or targetHum.Health <= 0
		or (target and target:GetAttribute("Down"))
		or (targetRoot.Position - myRoot.Position).Magnitude > lockRange + 20 then
		setTarget(getTargets()[1])
		if not target then setLock(false) end
		return
	end
	local targetPos = predictedTargetPos()
	local flat = Vector3.new(targetPos.X - myRoot.Position.X, 0, targetPos.Z - myRoot.Position.Z)
	local dist = flat.Magnitude
	if dist < 0.5 then return end
	local dir = flat.Unit
	local desiredYaw = math.atan2(-dir.X, -dir.Z)
	camYaw = angleLerp(camYaw, desiredYaw, 1 - math.exp(-10 * dt))
	local back = Vector3.new(math.sin(camYaw), 0, math.cos(camYaw))
	local camDist = math.clamp(dist * 0.7, 11, 16)
	local headPos = myRoot.Position + Vector3.new(0, 2, 0)
	local camPos = headPos + back * camDist + Vector3.new(0, 4.5, 0)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {char, target}
	local hit = workspace:Raycast(headPos, camPos - headPos, params)
	if hit then camPos = hit.Position + hit.Normal * 0.5 end
	local aimY = math.clamp(targetPos.Y + 1.5, myRoot.Position.Y - 1, myRoot.Position.Y + 6)
	camera.CFrame = CFrame.lookAt(camPos, Vector3.new(targetPos.X, aimY, targetPos.Z))
	myHum.AutoRotate = false
	local myVel = myRoot.AssemblyLinearVelocity
	if Vector3.new(myVel.X, 0, myVel.Z).Magnitude < 35 and myHum.WalkSpeed > 0 then
		local look = myRoot.CFrame.LookVector
		local currentYaw = math.atan2(-look.X, -look.Z)
		local newYaw = angleLerp(currentYaw, desiredYaw, 1 - math.exp(-14 * dt))
		local savedVel, savedAng = myRoot.AssemblyLinearVelocity, myRoot.AssemblyAngularVelocity
		myRoot.CFrame = CFrame.new(myRoot.Position) * CFrame.Angles(0, newYaw, 0)
		myRoot.AssemblyLinearVelocity, myRoot.AssemblyAngularVelocity = savedVel, savedAng
	end
end)

task.spawn(function()
	while true do
		task.wait(antiLag and 0.3 or 0.1)
		local rgb = Color3.fromHSV((tick() % 4) / 4, 1, 1)
		stroke.Color = rgb
		floatStroke.Color = rgb
		if lockOn and target and targetRoot then
			local _, myRoot = myParts()
			local dist = myRoot and math.floor((targetRoot.Position - myRoot.Position).Magnitude) or 0
			lockStatus.Text = "Alvo: " .. target.Name .. " (" .. dist .. " studs)"
		else
			lockStatus.Text = "Alvo: nenhum"
		end
		if highlight then highlight.OutlineColor, highlight.FillColor = rgb, rgb end
		if hitboxOn then
			for hrp in pairs(original) do
				if hrp.Parent then hrp.Color = rgb end
			end
			for char, hl in pairs(hitboxHighlights) do
				if hl.Parent then
					local c = rgb
					if char:GetAttribute("UltOn") then c = Color3.fromRGB(255, 40, 40)
					elseif char:GetAttribute("Blocking") then c = Color3.fromRGB(60, 140, 255)
					elseif (char:GetAttribute("StunUntil") or 0) > os.time() or char:GetAttribute("Dizzy") then c = Color3.fromRGB(255, 210, 40) end
					hl.OutlineColor, hl.FillColor = c, c
				end
			end
		end
	end
end)


-- AUTO COMBO (estilos desbloqueados, sequencias do video de gameplay)
local COMBOS = {
	Pawn = {range = 8, seq = {1,"M1","M1",2,"M1","M1",3},
		desc = "Advance (quebra block) > M1 x2 > Diagonal Strike > M1 x2 > Alien Gambit. En Passant e counter, fora do combo"},
	Knight = {range = 9, seq = {1,"M1","M1","M1",2,"M1",3,4},
		desc = "Outpost > M1 x3 > Hoof Strike > M1 > Knight's Leap > Fork"},
	Bishop = {range = 13, seq = {2,3,4},
		desc = "Light Lance (ragdolla e teleporta atras) > Fianchetto > Bishop Pair"},
	Rook = {range = 9, seq = {1,"M1","M1","M1",3,4},
		desc = "Battering Ram > M1 x3 > Tower Drop > Open File (Wall fora, e defensiva)"},
	Queen = {range = 10, seq = {2,"M1","M1","M1",4,1,3},
		desc = "Eightfold Star (atravessa block) > M1 x3 > Gilded Cage > Queen's Move > Queen's Gambit"},
}
local STYLE_MARKERS = {
	Pawn = {"Advance", "Diagonal Strike", "Alien Gambit", "En Passant"},
	Knight = {"Outpost", "Hoof Strike", "Fork"},
	Bishop = {"Light Lance", "Fianchetto", "Bishop Pair"},
	Rook = {"Battering Ram", "Tower Drop", "Open File"},
	Queen = {"Gilded Cage", "Queen's Gambit"},
}
local PIECE_STYLE = {Bauer = "Pawn", Pferd = "Knight", Laeufer = "Bishop", Turm = "Rook", Dame = "Queen"}
local function detectStyle()
	local char = player.Character
	local piece = char and char:GetAttribute("Piece")
	if piece and PIECE_STYLE[piece] then return PIECE_STYLE[piece] end
	local guiRoot = player:FindFirstChild("PlayerGui")
	if not guiRoot then return nil end
	local found = {}
	for _, obj in ipairs(guiRoot:GetDescendants()) do
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then
			local t = obj.Text
			if t and t ~= "" then
				for style, markers in pairs(STYLE_MARKERS) do
					for _, m in ipairs(markers) do
						if t:find(m, 1, true) then found[style] = (found[style] or 0) + 1 end
					end
				end
			end
		end
	end
	local best, bestN = nil, 0
	for style, n in pairs(found) do
		if n > bestN then best, bestN = style, n end
	end
	return best
end
local KEY = {[1] = Enum.KeyCode.One, [2] = Enum.KeyCode.Two, [3] = Enum.KeyCode.Three, [4] = Enum.KeyCode.Four}
local SKILL_NAMES = {
	Pawn = {"Advance", "Diagonal Strike", "Alien Gambit", "En Passant"},
	Knight = {"Outpost", "Hoof Strike", "Knight's Leap", "Fork"},
	Bishop = {"Diagonal", "Light Lance", "Fianchetto", "Bishop Pair"},
	Rook = {"Battering Ram", "Wall", "Tower Drop", "Open File"},
	Queen = {"Queen's Move", "Eightfold Star", "Queen's Gambit", "Gilded Cage"},
}
local function tapAt(x, y)
	pcall(function()
		VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
		task.wait(0.05)
		VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
	end)
end
local function pressKey(code)
	pcall(function()
		VIM:SendKeyEvent(true, code, false, game)
		task.wait(0.05)
		VIM:SendKeyEvent(false, code, false, game)
	end)
end
-- Acha o botao de uma skill pelo nome escrito nele (mobile)
local function touchButton(name)
	local guiRoot = player:FindFirstChild("PlayerGui")
	local touch = guiRoot and guiRoot:FindFirstChild("CBG_Touch")
	local btn = touch and touch:FindFirstChild(name)
	if btn and btn.Visible then return btn end
	return nil
end
local function findSkillButton(style, slot)
	local exact = touchButton("Move" .. slot)
	if exact then return exact end
	local name = SKILL_NAMES[style] and SKILL_NAMES[style][slot]
	local guiRoot = player:FindFirstChild("PlayerGui")
	if not name or not guiRoot then return nil end
	for _, obj in ipairs(guiRoot:GetDescendants()) do
		if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text and obj.Text:find(name, 1, true) then
			local btn = obj:IsA("TextButton") and obj or obj:FindFirstAncestorOfClass("GuiButton")
			if btn and btn.Visible and btn.AbsoluteSize.X > 20 then return btn end
			if obj.Visible and obj.AbsoluteSize.X > 20 then return obj end
		end
	end
	return nil
end
local function pressSkill(style, slot)
	local btn = findSkillButton(style, slot)
	if btn then
		local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
		tapAt(pos.X + size.X / 2, pos.Y + size.Y / 2)
	else
		pressKey(KEY[slot])
	end
end
-- Botao de ataque (M1): maior botao no canto inferior direito, fora das skills
local function findAttackButton(style)
	local exact = touchButton("PUNCH")
	if exact then return exact end
	local guiRoot = player:FindFirstChild("PlayerGui")
	if not guiRoot then return nil end
	local vp = camera.ViewportSize
	local skillBtns = {}
	for slot = 1, 4 do
		local b = findSkillButton(style, slot)
		if b then skillBtns[b] = true end
	end
	local best, bestScore = nil, -1
	for _, obj in ipairs(guiRoot:GetDescendants()) do
		if obj:IsA("GuiButton") and obj.Visible and not skillBtns[obj] then
			local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
			local cx, cy = pos.X + size.X / 2, pos.Y + size.Y / 2
			-- canto inferior direito, tamanho de botao de acao
			if cx > vp.X * 0.55 and cy > vp.Y * 0.45 and size.X >= 44 and size.X <= 170 then
				local score = size.X + (cx / vp.X) * 40 + (cy / vp.Y) * 40
				if score > bestScore then best, bestScore = obj, score end
			end
		end
	end
	return best
end
local function clickM1(style)
	local btn = findAttackButton(style)
	if btn then
		local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
		tapAt(pos.X + size.X / 2, pos.Y + size.Y / 2)
	else
		local vp = camera.ViewportSize
		tapAt(vp.X / 2, vp.Y / 2)
	end
end
local function targetDown()
	if not target then return true end
	if target:GetAttribute("Slammed") or target:GetAttribute("Dizzy") then return true end
	return not targetHum or targetHum.Health <= 0
end
local function approach(range)
	local char, myRoot, myHum = myParts()
	if not myRoot or not targetRoot or not myHum then return false end
	local dist = (targetRoot.Position - myRoot.Position).Magnitude
	if dist <= range then return true end
	if dist > range + 14 then pressKey(Enum.KeyCode.Q) task.wait(0.35) end
	local t0 = tick()
	while autoCombo and targetRoot and tick() - t0 < 2.5 do
		local _, root2, hum2 = myParts()
		if not root2 or not hum2 then return false end
		if (targetRoot.Position - root2.Position).Magnitude <= range then return true end
		hum2:MoveTo(targetRoot.Position)
		task.wait(0.15)
	end
	local _, root3 = myParts()
	return root3 and targetRoot and (targetRoot.Position - root3.Position).Magnitude <= range + 4
end
comboBtn.MouseButton1Click:Connect(function()
	autoCombo = not autoCombo
	setPill(comboBtn, autoCombo)
	comboStatus.Text = autoCombo and "Status: ligado" or "Status: desligado"
end)
task.spawn(function()
	while true do
		task.wait(0.25)
		local style = detectStyle()
		comboStyleLabel.Text = style or "nenhum"
		comboSeqLabel.Text = style and COMBOS[style].desc or "Entra numa partida com Pawn, Knight, Bishop, Rook ou Queen."
		if autoCombo and style then
			if not lockOn or not target then
				local entry = getTargets()[1]
				if entry then setLock(true, entry) end
			end
			if lockOn and target and targetRoot and not targetDown() then
				local combo = COMBOS[style]
				comboStatus.Text = "Status: combo em " .. target.Name
				for _, step in ipairs(combo.seq) do
					if not autoCombo or not target or targetDown() then break end
					-- alvo no chao: nao gasta skill, espera levantar
					if target:GetAttribute("Slammed") or target:GetAttribute("Down") then task.wait(0.6) end
					-- alvo bloqueando: M1 de frente nao entra, espera ou usa quebra-block da sequencia
					if step == "M1" and target:GetAttribute("Blocking") then
						comboStatus.Text = "Status: alvo bloqueando, aguardando"
						task.wait(0.5)
					end
					if step == "M1" then
						if approach(combo.range) then clickM1(style) end
						task.wait(0.42)
					else
						if approach(combo.range + 6) then pressSkill(style, step) end
						task.wait(0.85)
					end
				end
				comboStatus.Text = "Status: aguardando cooldown"
				task.wait(1.6)
			else
				comboStatus.Text = "Status: sem alvo no alcance"
				task.wait(0.6)
			end
		end
	end
end)

-- DEFESA AUTOMATICA: le o ataque do alvo e reage
local function findNamedButton(words)
	local guiRoot = player:FindFirstChild("PlayerGui")
	if not guiRoot then return nil end
	for _, obj in ipairs(guiRoot:GetDescendants()) do
		if obj:IsA("GuiButton") and obj.Visible and obj.AbsoluteSize.X >= 36 then
			local nm = obj.Name:lower()
			for _, w in ipairs(words) do
				if nm:find(w, 1, true) then return obj end
			end
		end
	end
	return nil
end
local function tapButton(btn)
	local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
	tapAt(pos.X + size.X / 2, pos.Y + size.Y / 2)
end
local defending = false
local function doBlock()
	if defending then return end
	defending = true
	local btn = touchButton("BLOCK") or findNamedButton({"block", "guard", "defend", "shield"})
	if btn then
		local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
		pcall(function()
			VIM:SendMouseButtonEvent(pos.X + size.X / 2, pos.Y + size.Y / 2, 0, true, game, 0)
			task.wait(0.38)
			VIM:SendMouseButtonEvent(pos.X + size.X / 2, pos.Y + size.Y / 2, 0, false, game, 0)
		end)
	else
		pcall(function()
			VIM:SendKeyEvent(true, Enum.KeyCode.F, false, game)
			task.wait(0.38)
			VIM:SendKeyEvent(false, Enum.KeyCode.F, false, game)
		end)
	end
	defending = false
end
local function doDash()
	if defending then return end
	defending = true
	-- dash pra tras/lado: segura S um instante e aperta dash
	pcall(function()
		VIM:SendKeyEvent(true, Enum.KeyCode.S, false, game)
		task.wait(0.06)
		local btn = touchButton("DASH") or findNamedButton({"dash", "evade", "evasive", "dodge"})
		if btn then tapButton(btn) else pressKey(Enum.KeyCode.Q) end
		task.wait(0.18)
		VIM:SendKeyEvent(false, Enum.KeyCode.S, false, game)
	end)
	defending = false
end
defenseBtn.MouseButton1Click:Connect(function()
	autoDefense = not autoDefense
	setPill(defenseBtn, autoDefense)
	defenseStatus.Text = autoDefense and "Status: vigiando alvo" or "Status: desligado"
end)
task.spawn(function()
	local lastSeenMoveAt, lastReact = 0, 0
	while true do
		task.wait(0.05)
		if autoDefense and target and targetRoot and targetHum and targetHum.Health > 0 then
			local _, myRoot = myParts()
			if myRoot then
				local dist = (targetRoot.Position - myRoot.Position).Magnitude
				local threat, heavy = false, false
				-- sinal 1: atributo de ultimo golpe mudou agora
				local moveAt = target:GetAttribute("LastMoveAt")
				if type(moveAt) == "number" and moveAt ~= lastSeenMoveAt then
					local fresh = math.abs(workspace:GetServerTimeNow() - moveAt) < 0.7 or (tick() - moveAt) < 0.7
					lastSeenMoveAt = moveAt
					if fresh and dist < 26 then threat = true end
					local lm = tostring(target:GetAttribute("LastMove") or ""):lower()
					if lm:find("ult") or lm:find("gambit") or lm:find("legacy") or lm:find("cage") or lm:find("drop")
						or lm:find("blackflash") or lm:find("deadlock") or lm:find("advance") or lm:find("vormarsch")
						or lm:find("eightfold") or lm:find("acht") or lm:find("stomp") then
						heavy = true
					end
				end
				-- sinal 2: alvo vindo rapido na sua direcao (investida)
				local toMe = (myRoot.Position - targetRoot.Position)
				if dist > 4 and dist < 30 then
					local vel = targetRoot.AssemblyLinearVelocity
					local closing = vel:Dot(toMe.Unit)
					if closing > 32 then threat, heavy = true, true end
				end
				-- sinal 3: animacao tocando com alvo colado e virado pra voce
				if not threat and dist < 11 then
					local look = targetRoot.CFrame.LookVector
					if look:Dot(toMe.Unit) > 0.75 then
						local animator = targetHum:FindFirstChildOfClass("Animator")
						if animator then
							for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
								if track.Speed > 0.6 and track.TimePosition < 0.35 and track.Length > 0.25 and track.Length < 2.5 then
									threat = true
									break
								end
							end
						end
					end
				end
				if threat and tick() - lastReact > 0.55 then
					lastReact = tick()
					local mode = defenseMode
					if mode == "AUTO" then
						mode = (heavy or dist > 16) and "DASH" or "BLOCK"
					end
					defenseStatus.Text = "Status: " .. mode .. " contra " .. target.Name
					task.spawn(mode == "DASH" and doDash or doBlock)
				end
			end
		end
	end
end)

-- ANTI LAG
local savedGraphics = nil
local function applyAntiLag(on)
	antiLag = on
	setPill(antiLagBtn, on)
	for _, f in ipairs(snowflakes) do f.obj.Visible = not on end
	if on then
		if not savedGraphics then
			savedGraphics = {shadows = Lighting.GlobalShadows, effects = {}}
			for _, fx in ipairs(Lighting:GetChildren()) do
				if fx:IsA("PostEffect") then
					savedGraphics.effects[fx] = fx.Enabled
				end
			end
		end
		Lighting.GlobalShadows = false
		for fx in pairs(savedGraphics.effects) do
			if fx.Parent then fx.Enabled = false end
		end
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
		pcall(function() UserSettings():GetService("UserGameSettings").SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1 end)
		-- Desliga particulas do mapa (nao as dos personagens)
		for _, obj in ipairs(workspace:GetDescendants()) do
			if (obj:IsA("ParticleEmitter") or obj:IsA("Trail")) and not obj:IsDescendantOf(player.Character or workspace) then
				local char = obj:FindFirstAncestorOfClass("Model")
				if not (char and char:FindFirstChildOfClass("Humanoid")) then
					obj.Enabled = false
				end
			end
		end
	else
		if savedGraphics then
			Lighting.GlobalShadows = savedGraphics.shadows
			for fx, was in pairs(savedGraphics.effects) do
				if fx.Parent then fx.Enabled = was end
			end
		end
		pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic end)
	end
end
antiLagBtn.MouseButton1Click:Connect(function() applyAntiLag(not antiLag) end)

-- CONFIGURACOES: salvar / carregar / auto load
local CONFIG_FILE = "spider-hub-configs.json"
local configData = {presets = {}, autoload = nil}
local function saveConfigData()
	if writefile then
		pcall(writefile, CONFIG_FILE, HttpService:JSONEncode(configData))
	end
end
local function loadConfigData()
	if readfile and isfile and isfile(CONFIG_FILE) then
		local ok, decoded = pcall(function()
			return HttpService:JSONDecode(readfile(CONFIG_FILE))
		end)
		if ok and type(decoded) == "table" then
			configData.presets = decoded.presets or {}
			configData.autoload = decoded.autoload
		end
	end
end
local function currentSettings()
	return {
		hitboxOn = hitboxOn,
		hitboxSize = hitboxSize,
		lockRange = lockRange,
		lockAttacker = lockAttacker,
		antiLag = antiLag,
		autoCombo = autoCombo,
		autoDefense = autoDefense,
		defenseMode = defenseMode,
	}
end
local function applySettings(cfg)
	if type(cfg) ~= "table" then return end
	if cfg.hitboxSize then
		hitboxSize = math.clamp(cfg.hitboxSize, 4, 30)
		sizeValue.Text = tostring(hitboxSize)
	end
	if cfg.lockRange then
		lockRange = math.clamp(cfg.lockRange, 30, 200)
		rangeValue.Text = tostring(lockRange)
	end
	if cfg.lockAttacker ~= nil then
		lockAttacker = cfg.lockAttacker
		setPill(attackerBtn, lockAttacker)
	end
	if cfg.antiLag ~= nil and cfg.antiLag ~= antiLag then
		applyAntiLag(cfg.antiLag)
	end
	if cfg.autoCombo ~= nil and cfg.autoCombo ~= autoCombo then
		autoCombo = cfg.autoCombo
		setPill(comboBtn, autoCombo)
	end
	if cfg.defenseMode and defenseModeBtns[cfg.defenseMode] then
		defenseMode = cfg.defenseMode
		for m, btn in pairs(defenseModeBtns) do
			btn.BackgroundColor3 = m == defenseMode and RED or PANEL2
		end
	end
	if cfg.autoDefense ~= nil and cfg.autoDefense ~= autoDefense then
		autoDefense = cfg.autoDefense
		setPill(defenseBtn, autoDefense)
	end
	if cfg.hitboxOn ~= nil and cfg.hitboxOn ~= hitboxOn then
		hitboxOn = cfg.hitboxOn
		setPill(hitboxBtn, hitboxOn)
		if not hitboxOn then restoreHitboxes() end
	end
	refreshTopStatus()
end
local refreshConfigList
refreshConfigList = function()
	for _, child in ipairs(configList:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
	local names = {}
	for name in pairs(configData.presets) do table.insert(names, name) end
	table.sort(names)
	for i, name in ipairs(names) do
		local row = Instance.new("Frame", configList)
		row.Size = UDim2.new(1, -6, 0, 42)
		row.BackgroundColor3 = PANEL2
		row.BackgroundTransparency = 0.1
		row.BorderSizePixel = 0
		row.LayoutOrder = i
		row.ZIndex = 13
		corner(row, 10)
		local isAuto = configData.autoload == name
		local nameLabel = label(row, (isAuto and "* " or "") .. name, UDim2.fromOffset(190, 20), UDim2.fromOffset(12, 4), Enum.Font.GothamBold, 13, TEXT)
		nameLabel.ZIndex = 14
		local cfg = configData.presets[name]
		local sub = label(row, "hitbox " .. tostring(cfg.hitboxSize or "-") .. " | alcance " .. tostring(cfg.lockRange or "-"), UDim2.fromOffset(210, 16), UDim2.fromOffset(12, 23), Enum.Font.Gotham, 10, MUTED)
		sub.ZIndex = 14
		local loadBtn = Instance.new("TextButton", row)
		loadBtn.Size = UDim2.fromOffset(76, 30)
		loadBtn.Position = UDim2.new(1, -124, 0, 6)
		loadBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 105)
		loadBtn.Text = "CARREGAR"
		loadBtn.TextColor3 = TEXT
		loadBtn.Font = Enum.Font.GothamBold
		loadBtn.TextSize = 11
		loadBtn.AutoButtonColor = false
		loadBtn.ZIndex = 14
		corner(loadBtn, 8)
		addClickAnim(loadBtn)
		loadBtn.MouseButton1Click:Connect(function()
			applySettings(configData.presets[name])
			configStatus.Text = "Carregada: " .. name
		end)
		local delBtn = Instance.new("TextButton", row)
		delBtn.Size = UDim2.fromOffset(36, 30)
		delBtn.Position = UDim2.new(1, -42, 0, 6)
		delBtn.BackgroundColor3 = RED
		delBtn.Text = "X"
		delBtn.TextColor3 = TEXT
		delBtn.Font = Enum.Font.GothamBold
		delBtn.TextSize = 12
		delBtn.AutoButtonColor = false
		delBtn.ZIndex = 14
		corner(delBtn, 8)
		addClickAnim(delBtn)
		delBtn.MouseButton1Click:Connect(function()
			configData.presets[name] = nil
			if configData.autoload == name then configData.autoload = nil end
			saveConfigData()
			refreshConfigList()
			configStatus.Text = "Apagada: " .. name
		end)
	end
	configList.CanvasSize = UDim2.new(0, 0, 0, #names * 47)
	local auto = configData.autoload
	setPill(autoLoadBtn, auto ~= nil)
	autoLoadStatus.Text = auto and ("Carrega sozinha ao abrir: " .. auto) or "Nenhuma configuracao automatica"
end
saveConfigBtn.MouseButton1Click:Connect(function()
	local name = configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
	if name == "" then
		configStatus.Text = "Escreve um nome primeiro"
		return
	end
	configData.presets[name] = currentSettings()
	saveConfigData()
	refreshConfigList()
	configStatus.Text = "Salva: " .. name
end)
autoLoadBtn.MouseButton1Click:Connect(function()
	if configData.autoload then
		configData.autoload = nil
	else
		local name = configNameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if name ~= "" and configData.presets[name] then
			configData.autoload = name
		else
			configStatus.Text = "Escreve o nome de uma config salva"
			return
		end
	end
	saveConfigData()
	refreshConfigList()
end)
loadConfigData()
refreshConfigList()
if configData.autoload and configData.presets[configData.autoload] then
	applySettings(configData.presets[configData.autoload])
	configStatus.Text = "Auto load: " .. configData.autoload
end

print("[CB] GUI criada, script ativo")
