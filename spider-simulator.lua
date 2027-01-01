-- SPIDER SIMULATOR v1 (PlaceId 111711091790469)
-- Autos a partir dos remotes reais da analise dela.
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local Remotes = game:GetService("ReplicatedStorage"):WaitForChild("Remotes")
local Funcs = Remotes:WaitForChild("Funcs")
local Events = Remotes:WaitForChild("Events")
local estado = {}

local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/joaolimaferreira058-beep/spider-hub/main/spider-gui.lua"))()
local Window = Rayfield:CreateWindow({Name = "SPIDER SIMULATOR v1", LoadingTitle = "SPIDER SIMULATOR v1",
	LoadingSubtitle = "autos", ConfigurationSaving = {Enabled = false}, KeySystem = false})
local Tab = Window:CreateTab("Main")
local statusLabel = Tab:CreateLabel("Liga o que quiser. Status aparece aqui.")
local function setStatus(t) pcall(function() statusLabel:Set(tostring(t)) end) end
local function toggleRay(texto, chave)
	Tab:CreateToggle({Name = texto, CurrentValue = false, Flag = chave,
		Callback = function(v) estado[chave] = v end})
end
Tab:CreateSection("Autos")
toggleRay("AUTO CLICK", "click")
toggleRay("AUTO HATCH (ovo que voce ta perto)", "hatch")
toggleRay("AUTO REBIRTH (do jogo)", "rebirth")
toggleRay("AUTO DIG (escavar)", "dig")
toggleRay("AUTO EQUIP BEST PETS", "equip")
toggleRay("AUTO COLETAR ORBS", "orbs")
toggleRay("AUTO DAILY + CONQUISTAS", "daily")

local function invocar(nome, ...)
	local r = Funcs:FindFirstChild(nome)
	if not r then return false end
	local ok = pcall(function() r:InvokeServer(...) end)
	return ok
end

-- autos que o proprio jogo tem (liga uma vez, desliga ao desligar)
local autosDoJogo = {rebirth = "ToggleAutoRebirth", dig = "ToggleAutoDig"}
local ligados = {}
task.spawn(function()
	while true do
		for chave, remote in pairs(autosDoJogo) do
			if estado[chave] and not ligados[chave] then
				ligados[chave] = invocar(remote)
				setStatus(remote .. (ligados[chave] and " ligado" or " nao respondeu"))
			elseif not estado[chave] and ligados[chave] then
				invocar(remote)
				ligados[chave] = false
			end
		end
		task.wait(1)
	end
end)

task.spawn(function()
	while true do
		if estado.click then invocar("Click") end
		task.wait(0.15)
	end
end)

task.spawn(function()
	while true do
		if estado.hatch then
			-- clica no botao Hatch do ovo aberto na tela (EggBills)
			local pg = player:FindFirstChild("PlayerGui")
			local bills = pg and pg:FindFirstChild("EggBills")
			local clicou = false
			if bills and firesignal then
				for _, ovo in ipairs(bills:GetChildren()) do
					local lista = ovo:FindFirstChild("ButtonList")
					local botao = lista and lista:FindFirstChild("Hatch")
					if botao then
						clicou = pcall(function() firesignal(botao.MouseButton1Click) end)
					end
				end
			end
			setStatus(clicou and "Hatch clicado" or "Hatch: fica perto de um ovo")
			task.wait(2)
		end
		task.wait(0.5)
	end
end)

task.spawn(function()
	while true do
		if estado.equip then invocar("EquipBestPets") task.wait(15) end
		if estado.orbs then
			local r = Events:FindFirstChild("CollectOrbs")
			if r then pcall(function() r:FireServer() end) end
			task.wait(1)
		end
		if estado.daily then
			invocar("ClaimDailyGift")
			invocar("ClaimAchievement")
			invocar("ClaimChest")
			task.wait(30)
		end
		task.wait(0.5)
	end
end)
