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

-- ===== DEX: dump completo da arvore que o cliente enxerga =====
local function valorStr(v)
	local t = typeof(v)
	if t == "string" then return string.format("%q", v)
	elseif t == "Instance" then return "<" .. v.ClassName .. " " .. v:GetFullName() .. ">"
	elseif t == "table" then
		local partes = {}
		for k, val in pairs(v) do table.insert(partes, tostring(k) .. "=" .. valorStr(val)) end
		return "{" .. table.concat(partes, ", ") .. "}"
	else return tostring(v) end
end

local PROPS = {
	"Value", "Text", "Image", "Visible", "Enabled", "Health", "MaxHealth",
	"WalkSpeed", "JumpPower", "JumpHeight", "Position", "Size", "CFrame",
	"Anchored", "CanCollide", "Transparency", "Color", "Material",
	"SoundId", "Playing", "Volume", "AnimationId", "Texture", "MeshId",
	"Source", "Disabled", "Archivable", "Locked", "PrimaryPart",
	"DisplayName", "UserId", "AccountAge", "Team", "Neutral",
	"Brightness", "ClockTime", "Ambient", "Gravity", "FallenPartsDestroyHeight",
	"PlaceholderText", "MaxLength", "LayoutOrder", "ZIndex", "Active",
	"AutoButtonColor", "Selectable", "Draggable", "ResetOnSpawn",
	"HumanoidStateType", "RigType", "DisplayDistanceType", "HealthDisplayType",
}

local function dumpDex()
	local out = {}
	local function add(s) table.insert(out, s) end
	add("SPIDER DEX - dump completo")
	add("Jogo: " .. game.Name .. " | PlaceId: " .. game.PlaceId .. " | JobId: " .. tostring(game.JobId))
	add("Jogador: " .. player.DisplayName .. " (@" .. player.Name .. ", UserId " .. player.UserId .. ")")
	add("Data: " .. os.date("%Y-%m-%d %H:%M:%S"))
	local decompila = typeof(decompile) == "function"
	add("Executor decompila scripts: " .. (decompila and "SIM" or "NAO"))
	add("")
	local total, scriptsLidos = 0, 0
	local LIMITE = 80000
	local servicos = {}
	for _, s in ipairs(game:GetChildren()) do table.insert(servicos, s) end
	for _, servico in ipairs(servicos) do
		local ok, descendentes = pcall(function() return servico:GetDescendants() end)
		if ok then
			add("===== " .. servico.Name .. " (" .. servico.ClassName .. ") - " .. #descendentes .. " objetos =====")
			for _, obj in ipairs(descendentes) do
				total = total + 1
				if total > LIMITE then
					add("... LIMITE DE " .. LIMITE .. " OBJETOS ATINGIDO, resto cortado")
					break
				end
				local linha = obj:GetFullName() .. " [" .. obj.ClassName .. "]"
				local extras = {}
				for _, prop in ipairs(PROPS) do
					local okP, v = pcall(function() return obj[prop] end)
					if okP and v ~= nil and prop ~= "Source" then
						if typeof(v) ~= "boolean" or v == true then
							table.insert(extras, prop .. "=" .. valorStr(v))
						end
					end
				end
				local okA, attrs = pcall(function() return obj:GetAttributes() end)
				if okA and attrs then
					for k, v in pairs(attrs) do table.insert(extras, "@" .. k .. "=" .. valorStr(v)) end
				end
				if #extras > 0 then linha = linha .. " | " .. table.concat(extras, " | ") end
				add(linha)
				if obj:IsA("LuaSourceContainer") then
					scriptsLidos = scriptsLidos + 1
					if decompila and scriptsLidos <= 300 then
						local okD, codigo = pcall(decompile, obj)
						if okD and type(codigo) == "string" and #codigo > 0 then
							add("----- CODIGO DE " .. obj:GetFullName() .. " (" .. #codigo .. " chars) -----")
							add(codigo:sub(1, 20000))
							add("----- FIM DO CODIGO -----")
						else
							add("(sem codigo: decompile falhou ou script do servidor)")
						end
					elseif obj:IsA("Script") and not obj:IsA("LocalScript") then
						add("(script do servidor: codigo nao existe no celular)")
					end
				end
			end
			add("")
		end
	end
	add("TOTAL: " .. total .. " objetos, " .. scriptsLidos .. " scripts encontrados")
	return table.concat(out, "\n")
end

-- ===== GRAVADOR: registra remotes, cliques e atributos em tempo real =====
local gravandoTudo = false
local gravacao = {}
local inicioGravacao = 0
local function registrar(texto)
	if not gravandoTudo then return end
	if #gravacao >= 5000 then return end
	table.insert(gravacao, string.format("[%6.2fs] %s", tick() - inicioGravacao, texto))
end

local hookInstalado = false
local function instalarHook()
	if hookInstalado then return true end
	if not (hookmetamethod and getnamecallmethod) then return false end
	local antigo
	antigo = hookmetamethod(game, "__namecall", function(self, ...)
		local metodo = getnamecallmethod()
		if gravandoTudo and (metodo == "FireServer" or metodo == "InvokeServer"
			or metodo == "Fire" or metodo == "Invoke") then
			local args = {...}
			local partes = {}
			for i, a in ipairs(args) do partes[i] = valorStr(a) end
			local okNome, nome = pcall(function() return self:GetFullName() end)
			registrar(metodo .. " -> " .. (okNome and nome or tostring(self))
				.. " (" .. table.concat(partes, ", ") .. ")")
		end
		return antigo(self, ...)
	end)
	hookInstalado = true
	return true
end

local conexoesGravacao = {}
local function iniciarGravacaoTudo()
	gravacao = {}
	inicioGravacao = tick()
	gravandoTudo = true
	instalarHook()
	-- cliques em todos os botoes da tela
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, obj in ipairs(pg:GetDescendants()) do
			if obj:IsA("GuiButton") then
				table.insert(conexoesGravacao, obj.MouseButton1Click:Connect(function()
					registrar("CLIQUE -> " .. obj:GetFullName()
						.. (obj:IsA("TextButton") and (" texto=" .. string.format("%q", obj.Text)) or ""))
				end))
			end
		end
	end
	-- atributos do personagem mudando
	local char = player.Character
	if char then
		for nome in pairs(char:GetAttributes()) do
			table.insert(conexoesGravacao, char:GetAttributeChangedSignal(nome):Connect(function()
				registrar("ATRIBUTO " .. nome .. " = " .. valorStr(char:GetAttribute(nome)))
			end))
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then
			table.insert(conexoesGravacao, hum.HealthChanged:Connect(function(hp)
				registrar("VIDA = " .. math.floor(hp))
			end))
		end
	end
	registrar("GRAVACAO INICIADA em " .. game.Name .. " (PlaceId " .. game.PlaceId .. ")")
end

local function pararGravacaoTudo()
	registrar("GRAVACAO PARADA - " .. #gravacao .. " eventos")
	gravandoTudo = false
	for _, c in ipairs(conexoesGravacao) do pcall(function() c:Disconnect() end) end
	conexoesGravacao = {}
	return "SPIDER GRAVACAO - tudo que aconteceu\n" .. table.concat(gravacao, "\n")
end


-- GUI: Rayfield normal
local RunService = game:GetService("RunService")
local pg2 = player:WaitForChild("PlayerGui")
if pg2:FindFirstChild("SpiderAnalisador") then pg2.SpiderAnalisador:Destroy() end

-- GUI: Rayfield normal (padrao da Ana em todos os scripts)
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/joaolimaferreira058-beep/spider-hub/main/spider-gui.lua"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER ANALISADOR",
	LoadingTitle = "SPIDER ANALISADOR",
	LoadingSubtitle = "by Ana",
	ConfigurationSaving = {Enabled = false},
	KeySystem = false,
})
local Tab = Window:CreateTab("Main")
local ultimoTexto = nil
local function guardarECopiar(texto, arquivo)
	ultimoTexto = texto
	if writefile then pcall(writefile, arquivo, texto) end
	if setclipboard then pcall(setclipboard, texto) end
end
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
				guardarECopiar(texto, "spider-analise.txt")
				setStatus("Pronto! Analise copiada. Cola pra Muse.")
				Rayfield:Notify({Title = "SPIDER ANALISADOR", Content = "Analise copiada.", Duration = 4})
			else
				setStatus("Erro: " .. tostring(texto))
			end
		end)
	end,
})

Tab:CreateSection("DEX completo")
Tab:CreateButton({
	Name = "DUMP DEX COMPLETO (todos os arquivos)",
	Callback = function()
		setStatus("Gerando dump de tudo... pode demorar e travar um pouco.")
		task.spawn(function()
			local ok, texto = pcall(dumpDex)
			if ok then
				guardarECopiar(texto, "spider-dex.txt")
				setStatus("Dump pronto e copiado (" .. #texto .. " caracteres). Cola pra Muse.")
				Rayfield:Notify({Title = "SPIDER DEX", Content = "Dump completo copiado.", Duration = 4})
			else
				setStatus("Erro no dump: " .. tostring(texto))
			end
		end)
	end,
})
Tab:CreateSection("Gravador")
Tab:CreateToggle({
	Name = "GRAVAR TUDO (remotes, cliques, atributos)",
	CurrentValue = false,
	Flag = "gravar",
	Callback = function(v)
		if v then
			iniciarGravacaoTudo()
			setStatus("Gravando tudo... joga normal e desliga pra parar.")
		else
			local texto = pararGravacaoTudo()
			guardarECopiar(texto, "spider-gravacao.txt")
			setStatus("Gravacao parada e copiada (" .. #texto .. " caracteres). Cola pra Muse.")
			Rayfield:Notify({Title = "SPIDER GRAVADOR", Content = "Gravacao copiada.", Duration = 4})
		end
	end,
})
Tab:CreateSection("Copiar")
Tab:CreateButton({
	Name = "COPIAR DE NOVO (ultimo resultado)",
	Callback = function()
		if ultimoTexto and setclipboard then
			pcall(setclipboard, ultimoTexto)
			setStatus("Copiado de novo (" .. #ultimoTexto .. " caracteres).")
		else
			setStatus("Nada gerado ainda. Analisa, faz o dump ou grava primeiro.")
		end
	end,
})
setStatus("Analisa, faz dump DEX completo ou grava tudo. Resultado copia sozinho e tem botao COPIAR. remotes, botoes, NPCs, jogadores e atributos.")
