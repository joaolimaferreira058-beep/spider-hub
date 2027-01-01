-- SPIDER TOP GLOBAL v2
-- Le leaderboard + suas stats no jogo, mede seu ritmo/hora e calcula
-- quantas horas faltam pro top 100 ate o top 1, com nota de dificuldade.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local inicio = tick()
local statsInicio = {}

local function numeroDoTexto(s)
	if not s then return nil end
	s = tostring(s):gsub(",", ""):gsub("%s", "")
	local mult = 1
	local ultimo = s:sub(-1)
	if ultimo == "K" then mult, s = 1e3, s:sub(1, -2)
	elseif ultimo == "M" then mult, s = 1e6, s:sub(1, -2)
	elseif ultimo == "B" then mult, s = 1e9, s:sub(1, -2)
	elseif ultimo == "T" then mult, s = 1e12, s:sub(1, -2)
	elseif ultimo == "Q" then mult, s = 1e15, s:sub(1, -2) end
	local n = tonumber(s)
	return n and n * mult or nil
end

local function minhasStats()
	local lista = {}
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		for _, v in ipairs(ls:GetChildren()) do
			if v:IsA("ValueBase") and type(v.Value) == "number" then
				table.insert(lista, {nome = v.Name, valor = v.Value})
				if statsInicio[v.Name] == nil then statsInicio[v.Name] = v.Value end
			end
		end
	end
	return lista
end

local function valoresDoLeaderboard()
	-- procura numeros em telas E placas do mapa (leaderboard fisico)
	local valores = {}
	local function varrer(raiz)
		for _, obj in ipairs(raiz:GetDescendants()) do
			if obj:IsA("TextLabel") then
				local caminho = obj:GetFullName():lower()
				if caminho:find("leader") or caminho:find("top") or caminho:find("rank")
					or caminho:find("global") or caminho:find("board") then
					for numero in tostring(obj.Text):gmatch("[%d%.]+[KMBTQ]?") do
						local n = numeroDoTexto(numero)
						if n and n > 100 then valores[n] = true end
					end
				end
			end
		end
	end
	local pg = player:FindFirstChild("PlayerGui")
	if pg then varrer(pg) end
	varrer(workspace)
	local lista = {}
	for n in pairs(valores) do table.insert(lista, n) end
	table.sort(lista, function(a, b) return a > b end)
	return lista
end

local function formatar(n)
	if n >= 1e12 then return string.format("%.2fT", n / 1e12)
	elseif n >= 1e9 then return string.format("%.2fB", n / 1e9)
	elseif n >= 1e6 then return string.format("%.2fM", n / 1e6)
	elseif n >= 1e3 then return string.format("%.1fK", n / 1e3)
	else return tostring(math.floor(n)) end
end

local function analisar()
	local linhas = {"SPIDER TOP GLOBAL", "Jogo: " .. game.Name .. " | PlaceId " .. game.PlaceId, ""}
	local stats = minhasStats()
	local tops = valoresDoLeaderboard()
	local segundosSessao = tick() - inicio
	local horasSessao = math.max(segundosSessao / 3600, 1 / 3600)
	if #stats == 0 then
		table.insert(linhas, "Nenhuma stat sua encontrada (sem leaderstats).")
	end
	for _, stat in ipairs(stats) do
		local ganho = stat.valor - (statsInicio[stat.nome] or stat.valor)
		local ritmoHora = segundosSessao >= 120 and (ganho / horasSessao) or 0
		table.insert(linhas, "== " .. stat.nome .. ": voce tem " .. formatar(stat.valor))
		if ritmoHora > 0 then
			table.insert(linhas, "Seu ritmo nessa sessao: " .. formatar(ritmoHora) .. "/hora")
		else
			table.insert(linhas, string.format("Ritmo: medindo... (%ds de sessao, precisa de 2min pra conta valer)", math.floor(segundosSessao)))
		end
		-- metas: valores do leaderboard maiores que o seu
		local metas = {}
		for _, v in ipairs(tops) do
			if v > stat.valor then table.insert(metas, v) end
		end
		table.sort(metas)
		if #metas == 0 then
			table.insert(linhas, "Leaderboard nao lido. Chega perto da placa do top global do mapa ou abre a tela dele e analisa de novo.")
		else
			local rotulos = {[1] = "menor valor do top lido", [#metas] = "TOP 1 (maior valor lido)"}
			for i, meta in ipairs(metas) do
				local falta = meta - stat.valor
				local textoHoras = ritmoHora > 0
					and string.format("%.1f horas no seu ritmo", falta / ritmoHora)
					or "sem ritmo medido"
				table.insert(linhas, string.format("- %s: %s | faltam %s | %s",
					rotulos[i] or ("posicao acima " .. i), formatar(meta), formatar(falta), textoHoras))
			end
			-- dificuldade: quantas vezes o top 1 e maior que voce
			local razao = metas[#metas] / math.max(stat.valor, 1)
			local nota
			if razao < 2 then nota = "FACIL: voce ja ta perto do topo"
			elseif razao < 10 then nota = "MEDIO: da pra chegar jogando todo dia"
			elseif razao < 100 then nota = "DIFICIL: top global e de quem joga ha muito tempo ou paga"
			elseif razao < 1000 then nota = "MUITO DIFICIL: sem boost/pagamento leva meses"
			else nota = "QUASE IMPOSSIVEL no ritmo normal: top e whale ou jogador antigo" end
			table.insert(linhas, "Dificuldade: " .. nota
				.. string.format(" (top 1 tem %.1fx o seu valor)", razao))
		end
		table.insert(linhas, "")
	end
	return table.concat(linhas, "\n")
end

-- GUI Rayfield normal
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/joaolimaferreira058-beep/spider-hub/main/spider-gui.lua"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER TOP GLOBAL v2",
	LoadingTitle = "SPIDER TOP GLOBAL",
	LoadingSubtitle = "quantas horas pro top 1?",
	ConfigurationSaving = {Enabled = false},
	KeySystem = false,
})
local Tab = Window:CreateTab("Main")
local statusLabel = Tab:CreateLabel("Abre a tela do top global do jogo, joga uns minutos e analisa.")
Tab:CreateButton({
	Name = "ANALISAR TOP GLOBAL (copia o relatorio)",
	Callback = function()
		local relatorio = analisar()
		if setclipboard then pcall(setclipboard, relatorio) end
		pcall(function() statusLabel:Set("Analise copiada. Cola no chat pra eu ler junto.") end)
		Rayfield:Notify({Title = "SPIDER TOP GLOBAL", Content = "Relatorio copiado.", Duration = 4})
	end,
})
minhasStats() -- marca o inicio pra medir o ritmo
