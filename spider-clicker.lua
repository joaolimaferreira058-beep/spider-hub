-- SPIDER CLICKER v4: so AUTO PESCA, AUTO REBIRTH e AUTO HATCH
-- Comandos reais da gravacao dela: FishingRod Cast/Bite/Catch/Reel.
-- Rebirth/Hatch: le os botoes e custos reais da tela a cada ciclo (acompanha
-- upgrade de mais rebirth) e tenta remote + clique no botao do jogo.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Events = game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("Events")
local function remote(nome) return Events:FindFirstChild(nome) end
local estado = {pesca = false, rebirth = false, hatch = false}

-- GUI: Rayfield normal (padrao da Ana em todos os scripts)
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/joaolimaferreira058-beep/spider-hub/main/spider-gui.lua"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER CLICKER v4",
	LoadingTitle = "SPIDER CLICKER v4",
	LoadingSubtitle = "Pesca + Rebirth + Hatch",
	ConfigurationSaving = {Enabled = false},
	KeySystem = false,
})
local Tab = Window:CreateTab("Main")
local statusLabel = Tab:CreateLabel("Pronto.")
local function setStatus(texto)
	pcall(function() statusLabel:Set(tostring(texto)) end)
end
local function toggleRay(texto, chave)
	Tab:CreateToggle({
		Name = texto,
		CurrentValue = false,
		Flag = chave,
		Callback = function(v) estado[chave] = v end,
	})
end
Tab:CreateSection("Autos")
toggleRay("AUTO PESCA", "pesca")
toggleRay("AUTO REBIRTH", "rebirth")
toggleRay("AUTO HATCH 3 EGGS (todas areas/eventos)", "hatch")
setStatus("Liga o que quiser. Rebirth le os tiers da tela toda vez.")

local function clicarBotao(botao)
	if not botao then return false end
	if firesignal then
		local ok = pcall(function() firesignal(botao.MouseButton1Click) end)
		if ok then return true end
	end
	return false
end

local function numeroDoTexto(s)
	if not s then return nil end
	s = tostring(s):gsub(",", ""):gsub("%s", "")
	local mult = 1
	local ultimo = s:sub(-1)
	if ultimo == "K" then mult, s = 1e3, s:sub(1, -2)
	elseif ultimo == "M" then mult, s = 1e6, s:sub(1, -2)
	elseif ultimo == "B" then mult, s = 1e9, s:sub(1, -2)
	elseif ultimo == "T" then mult, s = 1e12, s:sub(1, -2) end
	local n = tonumber(s)
	return n and n * mult or nil
end

-- ===== AUTO REBIRTH: le tiers/custos da tela a cada ciclo =====
local function tiersRebirth()
	local lista = {}
	local pg = player:FindFirstChild("PlayerGui")
	local frame = pg and pg:FindFirstChild("MainUI")
	frame = frame and frame:FindFirstChild("Frames")
	frame = frame and frame:FindFirstChild("Rebirth")
	local scroll = frame and frame:FindFirstChild("Main")
	scroll = scroll and scroll:FindFirstChild("ScrollingFrame")
	if not scroll then return lista end
	for _, filho in ipairs(scroll:GetChildren()) do
		local main = filho:FindFirstChild("Main")
		local botao = main and main:FindFirstChild("Rebirth")
		local preco = main and main:FindFirstChild("Price")
		local custo = preco and preco:FindFirstChild("Cost")
		if botao and custo then
			table.insert(lista, {
				nome = filho.Name,
				botao = botao,
				custo = numeroDoTexto(custo.Text) or math.huge,
			})
		end
	end
	table.sort(lista, function(a, b) return a.custo < b.custo end)
	return lista
end

task.spawn(function()
	while true do
		if estado.rebirth then
			local ls = player:FindFirstChild("leaderstats")
			local taps = ls and ls:FindFirstChild("Taps")
			local meusTaps = taps and taps.Value or 0
			local tiers = tiersRebirth()
			local escolhido = nil
			for _, tier in ipairs(tiers) do
				if meusTaps >= tier.custo then escolhido = tier end
			end
			if escolhido then
				local clicou = clicarBotao(escolhido.botao)
				local r = remote("Rebirth")
				if r then
					local num = tonumber(escolhido.nome)
					pcall(function() r:FireServer(num or escolhido.nome) end)
				end
				setStatus("Rebirth tier " .. escolhido.nome .. " (custo " .. escolhido.custo .. ")"
					.. (clicou and " - botao clicado" or " - sem firesignal, so remote"))
			else
				local proximo = tiers[1]
				setStatus("Rebirth: faltam taps. Proximo custo: "
					.. (proximo and tostring(proximo.custo) or "?") .. " | voce tem " .. meusTaps)
			end
			task.wait(3)
		end
		task.wait(0.5)
	end
end)

-- ===== AUTO PESCA: Cast -> espera Bite do servidor -> Catch -> Reel =====
local mordeu = false
local rodRemote = remote("FishingRod")
if rodRemote then
	rodRemote.OnClientEvent:Connect(function(...)
		local args = {...}
		for _, a in ipairs(args) do
			if type(a) == "string" and (a:lower():find("bite") or a:lower():find("mord")) then
				mordeu = true
			end
		end
	end)
end

task.spawn(function()
	while true do
		if estado.pesca and rodRemote then
			mordeu = false
			-- ponto gravado por ela; se nao morder, tenta na frente do boneco
			pcall(function()
				rodRemote:FireServer("Cast", -116.06585693359375, -9.575423240661621, -127.0596923828125)
			end)
			setStatus("Pesca: isca lancada, esperando morder...")
			local esperou = 0
			while estado.pesca and not mordeu and esperou < 8 do
				task.wait(0.25)
				esperou = esperou + 0.25
				-- o jogo pode esperar o cliente avisar o Bite (foi assim na gravacao)
				if esperou == 4 then
					pcall(function() rodRemote:FireServer("Bite") end)
				end
			end
			if estado.pesca then
				pcall(function() rodRemote:FireServer("Catch", 1.5) end)
				setStatus("Pesca: fisgou! Recolhendo...")
				task.wait(1.5)
				pcall(function() rodRemote:FireServer("Reel") end)
				task.wait(1)
			end
		end
		task.wait(0.5)
	end
end)

-- ===== AUTO HATCH: ovos de todas as areas e eventos =====
local function visivelNaTela(obj)
	local atual = obj
	while atual and atual:IsA("GuiObject") do
		if not atual.Visible then return false end
		atual = atual.Parent
	end
	return true
end

local function botoesDeOvo()
	local lista = {}
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, obj in ipairs(pg:GetDescendants()) do
			if obj:IsA("GuiButton") and visivelNaTela(obj) then
				local n = obj.Name:lower()
				if n == "open3" or n == "open1" then
					table.insert(lista, obj)
				end
			end
		end
	end
	return lista
end

local function promptsDeOvo()
	local lista = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") then
			local pai = obj.Parent
			local nome = (pai and pai.Name or ""):lower()
			local texto = (obj.ActionText .. " " .. obj.ObjectText):lower()
			if nome:find("egg") or texto:find("egg") or texto:find("hatch") or texto:find("ovo") then
				table.insert(lista, obj)
			end
		end
	end
	return lista
end

task.spawn(function()
	while true do
		if estado.hatch then
			local fezAlgo = false
			-- 1) botoes Open3/Open1 da tela (ovos exclusivos/eventos)
			for _, botao in ipairs(botoesDeOvo()) do
				if not estado.hatch then break end
				if clicarBotao(botao) then
					fezAlgo = true
					setStatus("Hatch: clicou " .. botao:GetFullName())
					task.wait(2)
				end
			end
			-- 2) prompts de ovo no mapa (todas as areas)
			if estado.hatch and fireproximityprompt then
				for _, prompt in ipairs(promptsDeOvo()) do
					if not estado.hatch then break end
					local ok = pcall(function() fireproximityprompt(prompt) end)
					if ok then
						fezAlgo = true
						setStatus("Hatch: prompt " .. prompt:GetFullName())
						task.wait(2)
					end
				end
			end
			-- 3) remote Egg com 3 ovos, jeitos mais comuns
			if estado.hatch then
				local r = remote("Egg")
				if r then
					pcall(function() r:FireServer("Hatch", 3) end)
					task.wait(1)
					pcall(function() r:FireServer(3) end)
					fezAlgo = true
				end
			end
			if not fezAlgo then
				setStatus("Hatch: nenhum ovo achado. Fica perto de um ovo e tenta de novo.")
			end
			task.wait(3)
		end
		task.wait(0.5)
	end
end)
