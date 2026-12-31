-- SPIDER BRAINROT AUTO v2: roll/daily/tacos + AUTO DELETE só de SECRET NORMAL
-- Feito da analise real do jogo (PlaceId 85165175402025).
-- O auto delete NAO chuta o comando de deletar: aperte GRAVAR VENDA e venda
-- 1 item manualmente; o script captura os argumentos reais do
-- RF_InventoryAction e so entao libera o AUTO SECRET NORMAL.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local Net = game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Net")
local function remote(nome) return Net:FindFirstChild(nome) end
local estado = {roll = false, daily = false, taco = false, secret = false}
local gravando = false
local template = nil -- {remote=..., method=..., args={... com "__ITEM_ID__"}}
local ARQUIVO = "spider-brainrot-delete.json"
local pg = player:WaitForChild("PlayerGui")
if pg:FindFirstChild("SpiderBrainrot") then pg.SpiderBrainrot:Destroy() end

-- carrega comando de deletar ja gravado em outra sessao, se existir
pcall(function()
	if isfile and readfile and isfile(ARQUIVO) then
		local dados = HttpService:JSONDecode(readfile(ARQUIVO))
		if type(dados) == "table" and dados.remote and dados.args then
			template = dados
		end
	end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "SpiderBrainrot"
gui.ResetOnSpawn = false
gui.Parent = pg
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(300, 362)
frame.Position = UDim2.new(0.5, -150, 0.5, -181)
frame.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
frame.BackgroundTransparency = 0.08
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2.5
local titulo = Instance.new("TextLabel", frame)
titulo.Size = UDim2.new(1, 0, 0, 36)
titulo.BackgroundTransparency = 1
titulo.Text = "SPIDER BRAINROT v2"
titulo.Font = Enum.Font.GothamBlack
titulo.TextSize = 18
titulo.TextColor3 = Color3.new(1, 1, 1)
local status = Instance.new("TextLabel", frame)
status.Size = UDim2.new(1, -24, 0, 32)
status.Position = UDim2.fromOffset(12, 38)
status.BackgroundTransparency = 1
status.Text = template and "Comando de deletar ja gravado. AUTO SECRET NORMAL liberado."
	or "Secret Normal: aperte GRAVAR VENDA e venda 1 item qualquer."
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(180, 190, 200)
status.TextWrapped = true

local function animarClique(b, y)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.08), {Size = UDim2.new(1, -36, 0, 36), Position = UDim2.fromOffset(18, y + 3)}):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Back), {Size = UDim2.new(1, -24, 0, 42), Position = UDim2.fromOffset(12, y)}):Play()
	end)
end

local function toggle(texto, y, chave)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.new(1, -24, 0, 42)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = Color3.fromRGB(160, 40, 50)
	b.Text = texto .. ": OFF"
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	animarClique(b, y)
	b.MouseButton1Click:Connect(function()
		estado[chave] = not estado[chave]
		b.Text = texto .. (estado[chave] and ": ON" or ": OFF")
		b.BackgroundColor3 = estado[chave] and Color3.fromRGB(0, 150, 90) or Color3.fromRGB(160, 40, 50)
	end)
	return b
end

toggle("AUTO ROLL", 74, "roll")
toggle("AUTO DAILY", 122, "daily")
toggle("AUTO TACOS", 170, "taco")
toggle("AUTO SECRET NORMAL", 218, "secret")

local gravar = Instance.new("TextButton", frame)
gravar.Size = UDim2.new(1, -24, 0, 42)
gravar.Position = UDim2.fromOffset(12, 266)
gravar.BackgroundColor3 = Color3.fromRGB(90, 60, 160)
gravar.Text = template and "GRAVAR VENDA (regravar)" or "GRAVAR VENDA"
gravar.Font = Enum.Font.GothamBold
gravar.TextSize = 15
gravar.TextColor3 = Color3.new(1, 1, 1)
gravar.AutoButtonColor = false
Instance.new("UICorner", gravar).CornerRadius = UDim.new(0, 12)
animarClique(gravar, 266)

local fechar = Instance.new("TextButton", frame)
fechar.Size = UDim2.new(1, -24, 0, 36)
fechar.Position = UDim2.fromOffset(12, 314)
fechar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
fechar.Text = "FECHAR"
fechar.Font = Enum.Font.GothamBold
fechar.TextSize = 14
fechar.TextColor3 = Color3.new(1, 1, 1)
fechar.AutoButtonColor = false
Instance.new("UICorner", fechar).CornerRadius = UDim.new(0, 12)
fechar.MouseButton1Click:Connect(function() gui:Destroy() end)

task.spawn(function()
	while gui.Parent do
		stroke.Color = Color3.fromHSV((tick() * 0.15) % 1, 1, 1)
		task.wait()
	end
end)
frame.Position = UDim2.new(0.5, -150, 0.5, -136)
TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -150, 0.5, -181)}):Play()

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
						gravar.Text = "GRAVAR VENDA (regravar)"
						status.Text = "Comando gravado! Ja pode ligar o AUTO SECRET NORMAL."
					else
						status.Text = "Capturei a venda mas sem ID do item. Cola aqui o que foi copiado."
					end
				end)
			end
			return antigo(self, ...)
		end)
		hookOk = true
	end
end)

gravar.MouseButton1Click:Connect(function()
	if not hookOk then
		status.Text = "Executor sem hook: nao consigo gravar. Me avisa no chat."
		return
	end
	gravando = true
	status.Text = "Gravando: vende/deleta 1 item qualquer no inventario agora."
end)

local deletados = 0
local tentados = {}
task.spawn(function()
	while gui.Parent do
		if estado.secret then
			local candidatos = secretsNormais()
			if not template then
				status.Text = "Secret Normal no inventario: " .. #candidatos
					.. ". Grava uma venda primeiro pra liberar."
				task.wait(3)
			elseif #candidatos == 0 then
				status.Text = "Nenhum Secret Normal. Deletados: " .. deletados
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
					status.Text = "Aguardando pra tentar de novo (" .. #candidatos .. " na fila)."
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
						status.Text = "Deletei Secret Normal: " .. alvo.nome
							.. " (total " .. deletados .. ")"
					else
						status.Text = "Falhou deletar " .. alvo.nome .. ". Tento de novo em 30s."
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
	while gui.Parent do
		if estado.roll then
			local r = remote("RF_RollAnimal")
			if r then
				local ok = pcall(function() return r:InvokeServer() end)
				if ok then rolls = rolls + 1 status.Text = "Rolls feitos: " .. rolls end
			end
			task.wait(1.2)
		else
			task.wait(0.4)
		end
	end
end)
task.spawn(function()
	while gui.Parent do
		if estado.daily then
			for _, nome in ipairs({"RF_Daily/Claim", "RF_Advent/Claim"}) do
				local r = remote(nome)
				if r then pcall(function() return r:InvokeServer() end) end
			end
			status.Text = "Daily/advent tentado. Proxima em 60s."
			task.wait(60)
		else
			task.wait(0.4)
		end
	end
end)
task.spawn(function()
	while gui.Parent do
		if estado.taco then
			local r = remote("RE_Taco/ClaimDrop")
			if r then pcall(function() r:FireServer() end) end
			task.wait(2)
		else
			task.wait(0.4)
		end
	end
end)
