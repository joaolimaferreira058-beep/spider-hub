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
local autoDown = false
local lockToggle, syncingToggle, aimOn = nil, false, false
local aimToggle = nil
local function setAim(v)
	aimOn = v
	if aimToggle then pcall(function() aimToggle:Set(v) end) end
end
local setStatus = function() end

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
	if lockToggle and not syncingToggle then syncingToggle = true pcall(function() lockToggle:Set(lockOn) end) syncingToggle = false end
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
end

local function entryForPlayer(plr)
	local char = plr.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not root or not hum or hum.Health <= 0 then return nil end
	local _, myRoot = myParts()
	local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 999
	return {model = char, root = root, hum = hum, dist = dist, aim = 1}
end

local function watchHealth(char)
	local hum = char:WaitForChild("Humanoid", 5)
	if not hum then return end
	lastHealth = hum.Health
	-- so conta como ataque se o LastHitBy MUDAU agora (golpe em voce),
	-- nao um atacante velho guardado nem briga de outras pessoas perto
	local ultimoAtacanteId, ultimoGolpeEm = char:GetAttribute("LastHitBy"), 0
	char:GetAttributeChangedSignal("LastHitBy"):Connect(function()
		ultimoAtacanteId = char:GetAttribute("LastHitBy")
		ultimoGolpeEm = tick()
	end)
	hum.HealthChanged:Connect(function(hp)
		if hp < lastHealth and hp > 0 then
			local golpeRecente = tick() - ultimoGolpeEm < 1.5
			local atacante = golpeRecente and ultimoAtacanteId
				and Players:GetPlayerByUserId(ultimoAtacanteId)
			if atacante and atacante ~= player then
				local e = entryForPlayer(atacante)
				if e and e.dist < 80 then
					setLock(true, e)
					setAim(true)
				end
			end
		end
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
		-- alvo morreu: desliga lock e aimbot (so desliga aqui)
		setAim(false)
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
		if lockOn and target and targetRoot then
			local _, myRoot = myParts()
			local dist = myRoot and math.floor((targetRoot.Position - myRoot.Position).Magnitude) or 0
			local piece = PIECE_NAME[target:GetAttribute("Piece")] or ""
			setStatus("Alvo: " .. target.Name .. (piece ~= "" and (" (" .. piece .. ")") or "") .. " - " .. dist .. " studs")
			local states = {}
			if target:GetAttribute("Blocking") then table.insert(states, "BLOQUEANDO") end
			if (target:GetAttribute("StunUntil") or 0) > os.time() or target:GetAttribute("Dizzy") then table.insert(states, "ATORDOADO") end
			if target:GetAttribute("UltOn") then table.insert(states, "ULTIMATE") end
			local ult = target:GetAttribute("Ult")
			setStatus((ult and ("Ult dele: " .. math.floor(ult) .. "%  ") or "") .. table.concat(states, "  "))
			if highlight then
				local c = rgb
				if target:GetAttribute("UltOn") then c = Color3.fromRGB(255, 40, 40)
				elseif target:GetAttribute("Blocking") then c = Color3.fromRGB(60, 140, 255)
				elseif (target:GetAttribute("StunUntil") or 0) > os.time() or target:GetAttribute("Dizzy") then c = Color3.fromRGB(255, 210, 40) end
				highlight.OutlineColor, highlight.FillColor = c, c
			end
		else
			setStatus("Alvo: nenhum")
			setStatus("Ping: " .. currentPing() .. "ms (compensado na mira)")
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
local downBusy = false
autoDown = false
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
					setStatus("Downslam: " .. hits .. "/3 acertos")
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

-- GUI: Rayfield normal (padrao da Ana em todos os scripts)
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/joaolimaferreira058-beep/spider-hub/main/spider-gui.lua"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER HUB",
	LoadingTitle = "SPIDER HUB",
	LoadingSubtitle = "Lock-on + Aimbot + Downslam",
	ConfigurationSaving = {Enabled = false},
	KeySystem = false,
})
local Tab = Window:CreateTab("Main")
local statusLabel = Tab:CreateLabel("Pronto.")
setStatus = function(texto)
	pcall(function() statusLabel:Set(tostring(texto)) end)
end
local function toggleRay(texto, chave, estado)
	Tab:CreateToggle({
		Name = texto,
		CurrentValue = false,
		Flag = chave,
		Callback = function(v) estado[chave] = v end,
	})
end

Tab:CreateSection("Combate")
lockToggle = Tab:CreateToggle({
	Name = "LOCK-ON",
	CurrentValue = false,
	Flag = "lockon",
	Callback = function(v) if not syncingToggle then setLock(v) end end,
})
aimToggle = Tab:CreateToggle({
	Name = "AIMBOT (liga sozinho ao ser atacada)",
	CurrentValue = false,
	Flag = "aimbot",
	Callback = function(v)
		aimOn = v
		if aimOn and not lockOn then setLock(true) end
	end,
})
Tab:CreateToggle({
	Name = "AUTO DOWNSLAM",
	CurrentValue = false,
	Flag = "downslam",
	Callback = function(v) autoDown = v end,
})
Tab:CreateSection("Alvo fixo")
local alvoMap = {}
local function opcoesAlvo()
	alvoMap = {}
	local nomes = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local nome = plr.DisplayName .. " (@" .. plr.Name .. ")"
			alvoMap[nome] = function() return entryForPlayer(plr) end
			table.insert(nomes, nome)
		end
	end
	local total = 0
	for _, model in ipairs(workspace:GetDescendants()) do
		if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid")
			and not Players:GetPlayerFromCharacter(model) and model ~= player.Character then
			total = total + 1
			if total > 12 then break end
			local nome = model.Name .. " (dummy " .. total .. ")"
			local m = model
			alvoMap[nome] = function()
				local r = m:FindFirstChild("HumanoidRootPart")
				local h = m:FindFirstChildOfClass("Humanoid")
				if r and h then return {model = m, root = r, hum = h, dist = 0, aim = 1} end
			end
			table.insert(nomes, nome)
		end
	end
	if #nomes == 0 then nomes = {"Nenhum alvo"} end
	return nomes
end
local dropdown = Tab:CreateDropdown({
	Name = "Travar em",
	Options = opcoesAlvo(),
	CurrentOption = {},
	MultipleOptions = false,
	Flag = "alvo",
	Callback = function(opcao)
		local nome = type(opcao) == "table" and opcao[1] or opcao
		local fn = nome and alvoMap[nome]
		local e = fn and fn()
		if e then setLock(true, e) end
	end,
})
Tab:CreateButton({
	Name = "Atualizar lista de alvos",
	Callback = function() pcall(function() dropdown:Refresh(opcoesAlvo()) end) end,
})
setStatus("Alvo: nenhum")
