-- SPIDER BRAINROT AUTO v2: roll/daily/tacos + AUTO DELETE só de SECRET NORMAL
-- Feito da analise real do jogo (PlaceId 85165175402025).
-- O auto delete NAO chuta o comando de deletar: aperte GRAVAR VENDA e venda
-- 1 item manualmente; o script captura os argumentos reais do
-- RF_InventoryAction e so entao libera o AUTO SECRET NORMAL.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local Net = game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Net")
local function remote(nome) return Net:FindFirstChild(nome) end
local estado = {roll = false, daily = false, taco = false, secret = false}
local gravando = false
local template = nil -- {remote=..., method=..., args={... com "__ITEM_ID__"}}
local ARQUIVO = "spider-brainrot-delete.json"
local pg = player:WaitForChild("PlayerGui")

-- carrega comando de deletar ja gravado em outra sessao, se existir
pcall(function()
	if isfile and readfile and isfile(ARQUIVO) then
		local dados = HttpService:JSONDecode(readfile(ARQUIVO))
		if type(dados) == "table" and dados.remote and dados.args then
			template = dados
		end
	end
end)


local iniciarGravacao

-- GUI: Rayfield normal (padrao da Ana em todos os scripts)
local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/joaolimaferreira058-beep/spider-hub/main/spider-gui.lua"))()
local Window = Rayfield:CreateWindow({
	Name = "SPIDER BRAINROT v3",
	LoadingTitle = "SPIDER BRAINROT v3",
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
toggleRay("AUTO ROLL", "roll", estado)
toggleRay("AUTO DAILY", "daily", estado)
toggleRay("AUTO TACOS", "taco", estado)
Tab:CreateSection("Secret Normal")
toggleRay("AUTO SECRET NORMAL", "secret", estado)
Tab:CreateButton({
	Name = "GRAVAR VENDA",
	Callback = function() iniciarGravacao() end,
})
setStatus(template and "Comando de deletar ja gravado. AUTO SECRET NORMAL liberado." or "Aperte GRAVAR VENDA e venda 1 item qualquer.")

-- ===== AUTO DELETE SECRET NORMAL =====
-- Mutacoes conhecidas da analise. Item mutado mostra a mutacao antes do nome
-- (ex.: "Gold Chihuanini Taconini"). Sem prefixo de mutacao = Normal.
-- Na duvida o item e PRESERVADO (nunca deletado).
local MUTACOES = {
	"gold", "diamond", "rainbow", "candy", "lava", "yinyang", "yin yang",
	"galaxy", "bloodrot", "radioactive", "cursed", "cyber", "phantom",
	"divine", "eclipse", "hacker", "birthday",
}
local function semTags(s)
	return (s:gsub("<[^>]->", ""))
end
local function ehMutado(nomeLimpo)
	local n = nomeLimpo:lower()
	for _, m in ipairs(MUTACOES) do
		if n:sub(1, #m + 1) == m .. " " then return true end
	end
	return false
end
local function listaInventario()
	local inv = pg:FindFirstChild("Inventory")
	local lista = inv and inv:FindFirstChild("Inventory")
	lista = lista and lista:FindFirstChild("Content")
	lista = lista and lista:FindFirstChild("Holder")
	lista = lista and lista:FindFirstChild("List")
	return lista
end
-- Retorna so itens Secret + Normal + nao equipados.
local function secretsNormais()
	local achados = {}
	local lista = listaInventario()
	if not lista then return achados end
	for _, item in ipairs(lista:GetChildren()) do
		local nomeLabel = item:FindFirstChild("NameLabel")
		local rarLabel = item:FindFirstChild("RarityLabel")
		if nomeLabel and rarLabel and #item.Name == 36 then
			local raridade = semTags(rarLabel.Text)
			local nome = semTags(nomeLabel.Text)
			local equipado = item:FindFirstChild("Unequip")
			equipado = equipado and equipado.Visible
			if (raridade == "Secreto" or raridade == "Secret")
				and not ehMutado(nome) and not equipado then
				table.insert(achados, {id = item.Name, nome = nome})
			end
		end
	end
	return achados
end

-- gravacao do comando real de deletar/vender
local GUID = "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"
local function trocarGuid(valor)
	if type(valor) == "string" and valor:match(GUID) then
		return "__ITEM_ID__", true
	elseif type(valor) == "table" then
		local novo, achou = {}, false
		for k, v in pairs(valor) do
			local nv, a = trocarGuid(v)
			novo[k] = nv
			achou = achou or a
		end
		return novo, achou
	end
	return valor, false
end
local function preencher(valor, id)
	if valor == "__ITEM_ID__" then return id end
	if type(valor) == "table" then
		local novo = {}
		for k, v in pairs(valor) do novo[k] = preencher(v, id) end
		return novo
	end
	return valor
end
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

local hookOk = false
pcall(function()
	if hookmetamethod and getnamecallmethod then
		local antigo
		antigo = hookmetamethod(game, "__namecall", function(self, ...)
			local metodo = getnamecallmethod()
			if gravando and (metodo == "InvokeServer" or metodo == "FireServer")
				and typeof(self) == "Instance" and self.Name == "RF_InventoryAction" then
				local args = {...}
				gravando = false
				task.spawn(function()
					local argsTemplate, achouGuid = trocarGuid(args)
					local relatorio = "SPIDER GRAVAR VENDA\nRemote: " .. self:GetFullName()
						.. "\nMetodo: " .. metodo .. "\nArgs: " .. descrever(args)
					pcall(function() if setclipboard then setclipboard(relatorio) end end)
					if achouGuid then
						template = {remote = self.Name, method = metodo, args = argsTemplate}
						pcall(function()
							if writefile then writefile(ARQUIVO, HttpService:JSONEncode(template)) end
						end)
						setStatus("Comando gravado! Ja pode ligar o AUTO SECRET NORMAL.")
					else
						setStatus("Capturei a venda mas sem ID do item. Cola aqui o que foi copiado.")
					end
				end)
			end
			return antigo(self, ...)
		end)
		hookOk = true
	end
end)

iniciarGravacao = function()
	if not hookOk then
		setStatus("Executor sem hook: nao consigo gravar. Me avisa no chat.")
		return
	end
	gravando = true
	setStatus("Gravando: vende/deleta 1 item qualquer no inventario agora.")
end

local deletados = 0
local tentados = {}
task.spawn(function()
	while true do
		if estado.secret then
			local candidatos = secretsNormais()
			if not template then
				setStatus("Secret Normal no inventario: " .. #candidatos 					.. ". Grava uma venda primeiro pra liberar.")
				task.wait(3)
			elseif #candidatos == 0 then
				setStatus("Nenhum Secret Normal. Deletados: " .. deletados)
				task.wait(3)
			else
				local alvo = nil
				for _, c in ipairs(candidatos) do
					if not tentados[c.id] or tick() - tentados[c.id] > 30 then
						alvo = c
						break
					end
				end
				if not alvo then
					setStatus("Aguardando pra tentar de novo (" .. #candidatos .. " na fila).")
					task.wait(3)
				else
					tentados[alvo.id] = tick()
					local r = remote(template.remote)
					local ok = false
					if r then
						local args = preencher(template.args, alvo.id)
						ok = pcall(function()
							return r[template.method](r, table.unpack(args))
						end)
					end
					if ok then
						deletados = deletados + 1
						setStatus("Deletei Secret Normal: " .. alvo.nome 							.. " (total " .. deletados .. ")")
					else
						setStatus("Falhou deletar " .. alvo.nome .. ". Tento de novo em 30s.")
					end
					task.wait(2.5)
				end
			end
		else
			task.wait(0.4)
		end
	end
end)

-- loops antigos
task.spawn(function()
	local rolls = 0
	while true do
		if estado.roll then
			local r = remote("RF_RollAnimal")
			if r then
				local ok = pcall(function() return r:InvokeServer() end)
				if ok then rolls = rolls + 1 setStatus("Rolls feitos: " .. rolls) end
			end
			task.wait(1.2)
		else
			task.wait(0.4)
		end
	end
end)
task.spawn(function()
	while true do
		if estado.daily then
			for _, nome in ipairs({"RF_Daily/Claim", "RF_Advent/Claim"}) do
				local r = remote(nome)
				if r then pcall(function() return r:InvokeServer() end) end
			end
			setStatus("Daily/advent tentado. Proxima em 60s.")
			task.wait(60)
		else
			task.wait(0.4)
		end
	end
end)
task.spawn(function()
	while true do
		if estado.taco then
			local r = remote("RE_Taco/ClaimDrop")
			if r then pcall(function() r:FireServer() end) end
			task.wait(2)
		else
			task.wait(0.4)
		end
	end
end)
