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
local RunService = game:GetService("RunService")
local pg2 = player:WaitForChild("PlayerGui")
if pg2:FindFirstChild("SpiderAnalisador") then pg2.SpiderAnalisador:Destroy() end

-- GUI: Rayfield normal (padrao da Ana em todos os scripts)
getgenv().DISABLE_RAYFIELD_REQUESTS = true
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER ANALISADOR",
	LoadingTitle = "SPIDER ANALISADOR",
	LoadingSubtitle = "by Ana",
	ConfigurationSaving = {Enabled = false},
	KeySystem = false,
})
local Tab = Window:CreateTab("Main")
local statusLabel = Tab:CreateLabel("Pronto.")
local function setStatus(texto)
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

Tab:CreateSection("Analise")
Tab:CreateButton({
	Name = "ANALISAR TUDO",
	Callback = function()
		setStatus("Analisando...")
		task.spawn(function()
			local ok, texto = pcall(analisar)
			if ok then
				if writefile then pcall(writefile, "spider-analise.txt", texto) end
				if setclipboard then pcall(setclipboard, texto) end
				setStatus("Pronto! Analise copiada. Cola pra Muse.")
				Rayfield:Notify({Title = "SPIDER ANALISADOR", Content = "Analise copiada.", Duration = 4})
			else
				setStatus("Erro: " .. tostring(texto))
			end
		end)
	end,
})
setStatus("Analisa tudo do jogo: remotes, botoes, NPCs, jogadores e atributos.")
