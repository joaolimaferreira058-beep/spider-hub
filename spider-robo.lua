-- SPIDER ROBO v2 (universal)
-- Robozinho com comandos prontos. Digite no chat do jogo: ajuda
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local estado = {voar = false, atravessar = false, esp = false}
local velocidadeOriginal, puloOriginal = 16, 50

-- aviso proprio, sem a GUI dos scripts
local gui = Instance.new("ScreenGui")
gui.Name = "SpiderRoboAviso"
gui.ResetOnSpawn = false
local aviso = Instance.new("TextLabel")
aviso.Size = UDim2.new(0, 260, 0, 34)
aviso.Position = UDim2.new(0.5, -130, 0, 8)
aviso.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
aviso.BackgroundTransparency = 0.25
aviso.TextColor3 = Color3.fromRGB(255, 255, 255)
aviso.Font = Enum.Font.Arimo
aviso.TextSize = 13
aviso.TextWrapped = true
aviso.Text = "Robo: digite ajuda no chat"
aviso.Parent = gui
local canto = Instance.new("UICorner") canto.CornerRadius = UDim.new(0, 8) canto.Parent = aviso
gui.Parent = player:WaitForChild("PlayerGui")
local function dizer(t) aviso.Text = tostring(t) end

local function humanoid()
	local c = player.Character
	return c and c:FindFirstChildOfClass("Humanoid")
end
local function raiz()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function normal()
	estado.voar, estado.atravessar, estado.esp = false, false, false
	local h = humanoid()
	if h then h.WalkSpeed, h.JumpPower = velocidadeOriginal, puloOriginal end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Character then
			local hl = p.Character:FindFirstChild("SpiderRoboESP")
			if hl then hl:Destroy() end
		end
	end
	dizer("Voltei tudo ao normal.")
end

local respostas = {
	ajuda = "Comandos: velocidade NUM, pulo NUM, voar, parar voar, atravessar, esp, ir NOME, normal, status, combo bishop, lockon",
	["combo bishop"] = "Bishop: Diagonal, Light Lance, Fianchetto, Bishop Pair. Downslam: 3 socos, pula e soca no ar.",
	lockon = "Lock-on fica no Spider Hub. Esse robo e universal, sem mira.",
	status = "Estou rodando. Voar/atravessar/esp conforme voce ligou.",
}

local function comando(texto)
	local t = string.lower(texto)
	local num = tonumber(string.match(t, "%d+"))
	if respostas[t] then dizer(respostas[t]) return end
	if string.find(t, "velocidade") and num then
		local h = humanoid() if h then h.WalkSpeed = num end
		dizer("Velocidade " .. num)
	elseif string.find(t, "pulo") and num then
		local h = humanoid() if h then h.JumpPower = num h.UseJumpPower = true end
		dizer("Pulo " .. num)
	elseif t == "voar" then estado.voar = true dizer("Voando. Anda pra frente pra subir.")
	elseif t == "parar voar" then estado.voar = false dizer("Parei de voar.")
	elseif t == "atravessar" then
		estado.atravessar = not estado.atravessar
		dizer(estado.atravessar and "Atravessando parede." or "Parede normal.")
	elseif t == "esp" then
		estado.esp = not estado.esp
		if not estado.esp then normal() else dizer("ESP ligado: jogadores marcados.") end
	elseif string.sub(t, 1, 3) == "ir " then
		local alvo = string.sub(t, 4)
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and (string.find(string.lower(p.Name), alvo, 1, true)
				or string.find(string.lower(p.DisplayName), alvo, 1, true)) then
				local r, outro = raiz(), p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r and outro then r.CFrame = outro.CFrame + Vector3.new(0, 3, 0) end
				dizer("Fui ate " .. p.DisplayName)
				return
			end
		end
		dizer("Nao achei esse jogador.")
	elseif t == "normal" then normal()
	end
end

player.Chatted:Connect(comando)

RunService.RenderStepped:Connect(function()
	local r, h = raiz(), humanoid()
	if estado.voar and r and h then
		local camera = workspace.CurrentCamera
		r.Velocity = camera.CFrame.LookVector * 50 + Vector3.new(0, 8, 0)
	end
	if estado.atravessar and player.Character then
		for _, parte in ipairs(player.Character:GetDescendants()) do
			if parte:IsA("BasePart") then parte.CanCollide = false end
		end
	end
	if estado.esp then
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character and not p.Character:FindFirstChild("SpiderRoboESP") then
				local hl = Instance.new("Highlight")
				hl.Name = "SpiderRoboESP"
				hl.FillColor = Color3.fromRGB(255, 40, 40)
				hl.Parent = p.Character
			end
		end
	end
end)
