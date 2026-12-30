-- SPIDER ANALYZER | le a estrutura do jogo e gera relatorio p/ melhorar o Spider Hub
-- Uso: executa dentro da partida, toca ANALISAR, depois manda o arquivo spider-analise.txt
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local function safe(fn, fallback)
	local ok, res = pcall(fn)
	if ok then return res end
	return fallback
end
local function round(n) return math.floor(n * 10 + 0.5) / 10 end

local function analyze()
	local out = {}
	local function add(s) table.insert(out, s) end
	add("=== SPIDER ANALYZER ===")
	add("PlaceId: " .. game.PlaceId .. " | JobId: " .. tostring(game.JobId))
	add("Viewport: " .. tostring(camera.ViewportSize) .. " | Touch: " .. tostring(game:GetService("UserInputService").TouchEnabled))
	add("")

	-- GUI: botoes e textos (skills, ataque, block, dash, cooldowns)
	add("--- BOTOES E TEXTOS DA TELA ---")
	local guiRoot = player:FindFirstChild("PlayerGui")
	if guiRoot then
		for _, obj in ipairs(guiRoot:GetDescendants()) do
			if obj:IsA("GuiButton") and obj.Visible and obj.AbsoluteSize.X >= 24 then
				local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
				local texts = {}
				if obj:IsA("TextButton") and obj.Text ~= "" then table.insert(texts, obj.Text) end
				for _, d in ipairs(obj:GetDescendants()) do
					if d:IsA("TextLabel") and d.Text ~= "" then table.insert(texts, d.Text) end
				end
				add(string.format("[BOTAO] %s | %s | pos %d,%d tam %dx%d | textos: %s",
					obj.ClassName, obj:GetFullName(), pos.X, pos.Y, size.X, size.Y,
					#texts > 0 and table.concat(texts, " / ") or "-"))
			elseif obj:IsA("TextLabel") and obj.Visible and obj.Text ~= "" and obj.AbsoluteSize.X >= 24 then
				local parentBtn = obj:FindFirstAncestorOfClass("GuiButton")
				if not parentBtn then
					local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
					add(string.format("[TEXTO] %s | pos %d,%d tam %dx%d | %q",
						obj:GetFullName(), pos.X, pos.Y, size.X, size.Y, obj.Text))
				end
			end
		end
	end
	add("")

	-- Personagens: atributos, humanoid, animacoes tocando
	add("--- PERSONAGENS ---")
	local function dumpChar(name, char)
		if not char then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local root = char:FindFirstChild("HumanoidRootPart")
		add(string.format("[%s] vida %s/%s walkspeed %s pos %s",
			name,
			hum and round(hum.Health) or "?", hum and round(hum.MaxHealth) or "?",
			hum and round(hum.WalkSpeed) or "?",
			root and tostring(root.Position) or "?"))
		local attrs = safe(function() return char:GetAttributes() end, {})
		local keys = {}
		for k in pairs(attrs) do table.insert(keys, k) end
		table.sort(keys)
		for _, k in ipairs(keys) do
			add("  atributo " .. k .. " = " .. tostring(attrs[k]) .. " (" .. typeof(attrs[k]) .. ")")
		end
		if hum then
			local animator = hum:FindFirstChildOfClass("Animator")
			if animator then
				for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
					add(string.format("  animacao %s id %s dur %.2f pos %.2f vel %.2f loop %s",
						track.Name, track.Animation and track.Animation.AnimationId or "?",
						track.Length, track.TimePosition, track.Speed, tostring(track.Looped)))
				end
			end
		end
		for _, part in ipairs(char:GetChildren()) do
			if part:IsA("BasePart") then
				add(string.format("  parte %s tam %s transp %.2f collide %s", part.Name, tostring(part.Size), part.Transparency, tostring(part.CanCollide)))
			end
		end
	end
	dumpChar("VOCE: " .. player.Name, player.Character)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then dumpChar("JOGADOR: " .. plr.Name, plr.Character) end
	end
	add("")

	-- NPCs/dummies no mapa
	add("--- NPCS / DUMMIES ---")
	local npcCount = 0
	for _, hum in ipairs(workspace:GetDescendants()) do
		if hum:IsA("Humanoid") then
			local model = hum.Parent
			local isPlayer = model and Players:GetPlayerFromCharacter(model)
			if model and not isPlayer and npcCount < 15 then
				npcCount = npcCount + 1
				dumpChar("NPC: " .. model:GetFullName(), model)
			end
		end
	end
	if npcCount == 0 then add("(nenhum)") end
	add("")

	-- Remotes e objetos compartilhados
	add("--- REMOTES / REPLICATED ---")
	for _, svcName in ipairs({"ReplicatedStorage", "ReplicatedFirst"}) do
		local svc = game:GetService(svcName)
		for _, obj in ipairs(svc:GetDescendants()) do
			if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") or obj:IsA("BindableEvent") or obj:IsA("BindableFunction") then
				add(obj.ClassName .. " " .. obj:GetFullName())
			end
		end
	end
	add("")

	-- Pastas/valores no personagem e PlayerGui de primeiro nivel
	add("--- ESTRUTURA ---")
	local function dumpChildren(label, root)
		if not root then return end
		add(label .. ":")
		for _, obj in ipairs(root:GetChildren()) do
			add("  " .. obj.ClassName .. " " .. obj.Name)
		end
	end
	dumpChildren("PlayerGui", guiRoot)
	dumpChildren("Seu personagem", player.Character)
	dumpChildren("Workspace (topo)", workspace)
	add("")
	add("=== FIM ===")
	return table.concat(out, "\n")
end

-- GUI minima
local gui = Instance.new("ScreenGui")
gui.Name = "SPIDER_ANALYZER"
gui.ResetOnSpawn = false
gui.DisplayOrder = 1000
gui.IgnoreGuiInset = true
local okParent = false
if gethui then okParent = pcall(function() gui.Parent = gethui() end) end
if not okParent then gui.Parent = player:WaitForChild("PlayerGui") end

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(300, 170)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(10, 26, 18)
frame.BackgroundTransparency = 0.15
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(0, 255, 150)
stroke.Thickness = 2

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 34)
title.BackgroundTransparency = 1
title.Text = "SPIDER ANALYZER"
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextColor3 = Color3.fromRGB(235, 245, 240)

local status = Instance.new("TextLabel", frame)
status.Size = UDim2.new(1, -20, 0, 44)
status.Position = UDim2.fromOffset(10, 38)
status.BackgroundTransparency = 1
status.Text = "Entra na partida, deixa as skills na tela e toca ANALISAR."
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.TextColor3 = Color3.fromRGB(140, 175, 158)
status.TextWrapped = true

local function button(text, y, color)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.new(1, -24, 0, 38)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = color
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 14
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.AutoButtonColor = false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	return b
end
local analyzeBtn = button("ANALISAR", 88, Color3.fromRGB(0, 170, 95))
local closeBtn = button("FECHAR", 132, Color3.fromRGB(90, 30, 40))
closeBtn.Size = UDim2.new(1, -24, 0, 30)

local lastReport = nil
analyzeBtn.MouseButton1Click:Connect(function()
	status.Text = "Analisando..."
	task.wait(0.1)
	local ok, report = pcall(analyze)
	if not ok then
		status.Text = "Erro: " .. tostring(report)
		return
	end
	lastReport = report
	local saved, copied = false, false
	if writefile then saved = pcall(writefile, "spider-analise.txt", report) end
	if setclipboard then copied = pcall(setclipboard, report) end
	print(report)
	status.Text = string.format("Pronto! %d linhas. Arquivo: %s | Copiado: %s",
		select(2, report:gsub("\n", "\n")) + 1,
		saved and "spider-analise.txt" or "nao salvou",
		copied and "sim" or "nao")
end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
print("[ANALYZER] pronto")
