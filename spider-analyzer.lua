-- SPIDER ANALISADOR UNIVERSAL: varre tudo do jogo e copia relatorio
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local function analisar()
local out = {}
local function add(s) table.insert(out, s) end
local function attrs(inst)
	local a = inst:GetAttributes()
	local parts = {}
	for k, v in pairs(a) do table.insert(parts, k .. "=" .. tostring(v)) end
	table.sort(parts)
	return #parts > 0 and (" attrs[" .. table.concat(parts, ", ") .. "]") or ""
end
add("=== SPIDER ANALISE ===")
add("Jogo: " .. game.Name .. " PlaceId=" .. game.PlaceId .. " JobId=" .. tostring(game.JobId))
add("Jogador: " .. player.Name .. " (@" .. player.DisplayName .. ") UserId=" .. player.UserId)
local char = player.Character
if char then
	add("Personagem: " .. char.Name .. attrs(char))
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then add("Humanoid: vida=" .. hum.Health .. "/" .. hum.MaxHealth .. " velocidade=" .. hum.WalkSpeed .. " pulo=" .. hum.JumpPower) end
end
add("")
add("--- JOGADORES ---")
for _, p in ipairs(Players:GetPlayers()) do
	local c = p.Character
	local info = p.Name .. " (@" .. p.DisplayName .. ") id=" .. p.UserId
	if c then
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then info = info .. " vida=" .. math.floor(h.Health) end
		info = info .. attrs(c)
	end
	add(info)
end
add("")
add("--- REMOTES (ReplicatedStorage) ---")
local rs = game:GetService("ReplicatedStorage")
for _, d in ipairs(rs:GetDescendants()) do
	if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
		add(d.ClassName .. " " .. d:GetFullName() .. attrs(d))
	end
end
add("")
add("--- BOTOES E TEXTOS DA TELA (PlayerGui) ---")
local pg = player:FindFirstChildOfClass("PlayerGui")
if pg then
	local _pg = pg:GetDescendants()
for _i = 1, math.min(#_pg, 8000) do local d = _pg[_i]
		if d:IsA("TextButton") then
			add("Botao " .. d:GetFullName() .. " texto='" .. d.Text .. "' visivel=" .. tostring(d.Visible))
		elseif d:IsA("ImageButton") then
			add("BotaoImagem " .. d:GetFullName() .. " visivel=" .. tostring(d.Visible))
		elseif d:IsA("TextLabel") and d.Text ~= "" then
			add("Texto " .. d:GetFullName() .. "='" .. d.Text .. "'")
		end
	end
end
add("")
add("--- MODELOS COM HUMANOID NO WORKSPACE (NPCs/dummies) ---")
local _ws = workspace:GetDescendants()
for _i = 1, math.min(#_ws, 20000) do local d = _ws[_i]
	if d:IsA("Humanoid") and d.Parent then
		local root = d.Parent:FindFirstChild("HumanoidRootPart")
		local pos = root and tostring(root.Position) or "?"
		add(d.Parent:GetFullName() .. " vida=" .. math.floor(d.Health) .. "/" .. d.MaxHealth .. " pos=" .. pos .. attrs(d.Parent))
	end
end
add("")
add("--- FERRAMENTAS/ITENS ---")
local bp = player:FindFirstChildOfClass("Backpack")
if bp then for _, t in ipairs(bp:GetChildren()) do add("Backpack: " .. t.ClassName .. " " .. t.Name .. attrs(t)) end end
if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then add("Na mao: " .. t.Name .. attrs(t)) end end end
add("")
add("--- LEADERSTATS ---")
local ls = player:FindFirstChild("leaderstats")
if ls then for _, v in ipairs(ls:GetDescendants()) do if v:IsA("ValueBase") then add(v:GetFullName() .. "=" .. tostring(v.Value)) end end
else add("sem leaderstats") end
add("")
add("--- SERVICOS: contagem de objetos ---")
for _, name in ipairs({"Workspace","ReplicatedStorage","StarterGui","StarterPack","Lighting","SoundService","Teams"}) do
	local ok, svc = pcall(function() return game:GetService(name) end)
	if ok and svc then add(name .. ": " .. #svc:GetDescendants() .. " objetos") end
end
add("")
add("--- ATRIBUTOS DO JOGO ---")
add("game" .. attrs(game))
add("workspace" .. attrs(workspace))

add("")
add("--- TODOS OS ARQUIVOS: contagem por tipo ---")
local tipos = {}
local scripts = {}
local valores = {}
local prompts = {}
for _, nomeSvc in ipairs({"Workspace","ReplicatedStorage","StarterGui","StarterPack","Lighting","SoundService"}) do
	local ok, svc = pcall(function() return game:GetService(nomeSvc) end)
	if ok and svc then
		local desc = svc:GetDescendants()
		for i = 1, math.min(#desc, 30000) do
			local d = desc[i]
			tipos[d.ClassName] = (tipos[d.ClassName] or 0) + 1
			if (d:IsA("LocalScript") or d:IsA("ModuleScript") or d:IsA("Script")) and #scripts < 200 then
				table.insert(scripts, d.ClassName .. " " .. d:GetFullName())
			elseif d:IsA("ValueBase") and #valores < 200 then
				table.insert(valores, d:GetFullName() .. "=" .. tostring(d.Value))
			elseif (d:IsA("ProximityPrompt") or d:IsA("ClickDetector")) and #prompts < 100 then
				table.insert(prompts, d.ClassName .. " " .. d:GetFullName())
			end
		end
	end
end
local listaTipos = {}
for k, v in pairs(tipos) do table.insert(listaTipos, {k, v}) end
table.sort(listaTipos, function(a, b) return a[2] > b[2] end)
for _, t in ipairs(listaTipos) do add(t[1] .. ": " .. t[2]) end
add("")
add("--- SCRIPTS DO JOGO (nomes e caminhos) ---")
for _, x in ipairs(scripts) do add(x) end
add("")
add("--- VALORES (dinheiro, nivel, etc) ---")
for _, x in ipairs(valores) do add(x) end
add("")
add("--- PROMPTS E CLICKS ---")
for _, x in ipairs(prompts) do add(x) end
add("")
add("--- ESTRUTURA DO WORKSPACE (pastas e modelos) ---")
for _, d in ipairs(workspace:GetChildren()) do
	add(d.ClassName .. " Workspace." .. d.Name .. " (" .. #d:GetDescendants() .. " objetos dentro)" .. attrs(d))
end
add("")
add("--- ESTRUTURA DO REPLICATEDSTORAGE ---")
for _, d in ipairs(rs:GetChildren()) do
	add(d.ClassName .. " ReplicatedStorage." .. d.Name .. " (" .. #d:GetDescendants() .. " objetos dentro)" .. attrs(d))
end

return table.concat(out, "\n")
end
-- GUI dark RGB com animacao de clique
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local pg2 = player:WaitForChild("PlayerGui")
if pg2:FindFirstChild("SpiderAnalisador") then pg2.SpiderAnalisador:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SpiderAnalisador"
gui.ResetOnSpawn = false
gui.Parent = pg2
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(300, 210)
frame.Position = UDim2.new(0.5, -150, 0.5, -105)
frame.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
frame.BackgroundTransparency = 0.08
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2.5
local titulo = Instance.new("TextLabel", frame)
titulo.Size = UDim2.new(1, 0, 0, 44)
titulo.BackgroundTransparency = 1
titulo.Text = "SPIDER ANALISADOR"
titulo.Font = Enum.Font.GothamBlack
titulo.TextSize = 19
titulo.TextColor3 = Color3.new(1, 1, 1)
local status = Instance.new("TextLabel", frame)
status.Size = UDim2.new(1, -24, 0, 40)
status.Position = UDim2.fromOffset(12, 48)
status.BackgroundTransparency = 1
status.Text = "Analisa tudo do jogo: remotes, botoes, NPCs, jogadores e atributos."
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(180, 190, 200)
status.TextWrapped = true
local function botao(texto, y, cor)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.new(1, -24, 0, 48)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = cor
	b.Text = texto
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.08), {Size = UDim2.new(1, -36, 0, 42), Position = UDim2.fromOffset(18, y + 3)}):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Back), {Size = UDim2.new(1, -24, 0, 48), Position = UDim2.fromOffset(12, y)}):Play()
	end)
	return b
end
local analisarBtn = botao("ANALISAR TUDO", 96, Color3.fromRGB(0, 150, 90))
local fecharBtn = botao("FECHAR", 152, Color3.fromRGB(150, 40, 50))
analisarBtn.MouseButton1Click:Connect(function()
	status.Text = "Analisando..."
	task.spawn(function()
		local ok, texto = pcall(analisar)
		if ok then
			if writefile then pcall(writefile, "spider-analise.txt", texto) end
			if setclipboard then pcall(setclipboard, texto) end
			status.Text = "Pronto! Analise copiada. Cola pra Muse."
			analisarBtn.Text = "ANALISAR DE NOVO"
		else
			status.Text = "Erro: " .. tostring(texto)
		end
	end)
end)
fecharBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
-- borda RGB girando
task.spawn(function()
	while gui.Parent do
		stroke.Color = Color3.fromHSV((tick() * 0.15) % 1, 1, 1)
		task.wait()
	end
end)
-- entrada animada
frame.Position = UDim2.new(0.5, -150, 0.5, -60)
TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -150, 0.5, -105)}):Play()
