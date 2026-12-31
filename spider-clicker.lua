-- SPIDER CLICKER v1: feito da analise real do jogo (PlaceId 140462976762221)
-- Remotes em ReplicatedStorage.Game.Events. Os argumentos nao foram
-- observados: as opcoes chamam sem argumentos. Se alguma nao fizer nada,
-- use GRAVAR ACAO, faca a acao na mao e cole o relatorio copiado no chat.
-- Sem auto upgrade/pocao/loja: gastam gems e precisam da sua escolha.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Events = game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("Events")
local function remote(nome) return Events:FindFirstChild(nome) end

local pg = player:WaitForChild("PlayerGui")
local estado = {}
local gravando = false

-- GUI: Rayfield normal (padrao da Ana em todos os scripts)
getgenv().DISABLE_RAYFIELD_REQUESTS = true
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER CLICKER v3",
	LoadingTitle = "SPIDER CLICKER v3",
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

Tab:CreateSection("Autos")
toggleRay("AUTO CLICK", "click", estado)
toggleRay("AUTO REBIRTH", "rebirth", estado)
toggleRay("AUTO GIFTS", "gifts", estado)
toggleRay("AUTO DAILY", "daily", estado)
toggleRay("AUTO CONQUISTAS", "achievements", estado)
toggleRay("AUTO BAU", "chests", estado)
toggleRay("AUTO RODA", "spin", estado)
toggleRay("AUTO OVO", "egg", estado)
toggleRay("AUTO EQUIP BEST", "equipbest", estado)
toggleRay("AUTO PESCA", "pesca", estado)
toggleRay("AUTO UPGRADES (gasta gems)", "upgrades", estado)
Tab:CreateSection("Correcao")
Tab:CreateButton({
	Name = "GRAVAR ACAO",
	Callback = function()
		gravando = not gravando
		setStatus(gravando and "Gravando: faz a acao na mao agora." or "Gravacao cancelada.")
	end,
})
setStatus("Liga o que quiser. Rebirth reseta os taps.")

-- gravador: captura qualquer remote de Game.Events enquanto gravando
local function descrever(valor)
	if type(valor) == "table" then
		local partes = {}
		for k, v in pairs(valor) do
			table.insert(partes, tostring(k) .. "=" .. descrever(v))
		end
		return "{" .. table.concat(partes, ", ") .. "}"
	elseif type(valor) == "string" then
		return '"' .. valor .. '"'
	end
	return tostring(valor)
end
pcall(function()
	if hookmetamethod and getnamecallmethod then
		local antigo
		antigo = hookmetamethod(game, "__namecall", function(self, ...)
			local metodo = getnamecallmethod()
			if gravando and (metodo == "FireServer" or metodo == "InvokeServer")
				and typeof(self) == "Instance" and self.Parent == Events then
				local args = {...}
				gravando = false
				task.spawn(function()
					local relatorio = "SPIDER GRAVAR ACAO\nRemote: " .. self:GetFullName()
						.. "\nMetodo: " .. metodo .. "\nArgs: " .. descrever(args)
					if setclipboard then pcall(setclipboard, relatorio) end
					setStatus("Acao gravada e copiada. Cola no chat pra eu corrigir.")
				end)
			end
			return antigo(self, ...)
		end)
	else
		setStatus("Executor sem hook: gravador nao funciona aqui.")
	end
end)

local function disparar(nome)
	local r = remote(nome)
	if r then pcall(function() r:FireServer() end) end
end

local function loop(chave, espera, acao)
	task.spawn(function()
		while true do
			if estado[chave] then
				acao()
				task.wait(espera)
			else
				task.wait(0.4)
			end
		end
	end)
end

loop("click", 0.15, function() local r = remote("Click") if r then pcall(function() r:FireServer(true) end) end end)
loop("rebirth", 5, function() disparar("Rebirth") end)
loop("daily", 60, function() disparar("Daily") end)
loop("achievements", 30, function() disparar("Achievements") end)
loop("chests", 30, function() disparar("Chests") end)
loop("spin", 30, function() disparar("SpinWheel") end)
loop("egg", 3, function() disparar("Egg") end)

loop("gifts", 20, function()
	disparar("Gifts")
	-- tambem tenta clicar nos botoes de gift da tela
	pcall(function()
		if not firesignal then return end
		local playtime = pg.MainUI.Frames.Gifts.Playtime.Holder
		for _, grupo in ipairs({"Top", "Mid", "Bottom"}) do
			local pasta = playtime:FindFirstChild(grupo)
			if pasta then
				for _, gift in ipairs(pasta:GetChildren()) do
					if gift:IsA("GuiButton") then firesignal(gift.MouseButton1Click) end
				end
			end
		end
	end)
end)

loop("equipbest", 15, function()
	pcall(function()
		if firesignal then
			firesignal(pg.MainUI.Frames.Inventory.EquipBest.MouseButton1Click)
		else
			setStatus("Executor sem firesignal: equip best nao funciona.")
		end
	end)
end)


-- Comandos reais da gravacao dela (2026-12-31): Upgrade(nome), FishingRod Cast/Bite/Catch/Reel
local UPGRADES = {"MoreClicks", "MoreGems", "LuckMultiplier", "RebirthButtons",
	"PetStorage", "CriticalClickChance", "FasterEggHatch", "EggOpen", "PetEquip"}
task.spawn(function()
	while true do
		if estado.upgrades then
			for _, nome in ipairs(UPGRADES) do
				if not estado.upgrades then break end
				local r = remote("Upgrade")
				if r then pcall(function() r:FireServer(nome) end) end
				setStatus("Upgrade tentado: " .. nome)
				task.wait(1.5)
			end
		end
		task.wait(1)
	end
end)
task.spawn(function()
	while true do
		if estado.pesca then
			local r = remote("FishingRod")
			if r then
				pcall(function() r:FireServer("Cast", -116.06585693359375, -9.575423240661621, -127.0596923828125) end)
				setStatus("Pesca: lancou a isca")
				task.wait(4)
				if estado.pesca then pcall(function() r:FireServer("Bite") end) end
				task.wait(1)
				if estado.pesca then pcall(function() r:FireServer("Catch", 1.5) end) end
				task.wait(2)
				if estado.pesca then pcall(function() r:FireServer("Reel") end) end
				setStatus("Pesca: recolheu, lancando de novo")
				task.wait(1)
			end
		end
		task.wait(0.5)
	end
end)

-- status com os numeros reais do leaderstats
task.spawn(function()
	while true do
		if not gravando then
			local ls = player:FindFirstChild("leaderstats")
			if ls then
				local taps = ls:FindFirstChild("Taps")
				local gems = ls:FindFirstChild("Gems")
				local reb = ls:FindFirstChild("Rebirths")
				setStatus("Taps: " .. tostring(taps and taps.Value or "?") 					.. " | Gems: " .. tostring(gems and gems.Value or "?") 					.. " | Rebirths: " .. tostring(reb and reb.Value or "?"))
			end
		end
		task.wait(2)
	end
end)

