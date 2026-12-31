-- SPIDER CLICKER v1: feito da analise real do jogo (PlaceId 140462976762221)
-- Remotes em ReplicatedStorage.Game.Events. Os argumentos nao foram
-- observados: as opcoes chamam sem argumentos. Se alguma nao fizer nada,
-- use GRAVAR ACAO, faca a acao na mao e cole o relatorio copiado no chat.
-- Sem auto upgrade/pocao/loja: gastam gems e precisam da sua escolha.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local Events = game:GetService("ReplicatedStorage"):WaitForChild("Game"):WaitForChild("Events")
local function remote(nome) return Events:FindFirstChild(nome) end

local pg = player:WaitForChild("PlayerGui")
if pg:FindFirstChild("SpiderClicker") then pg.SpiderClicker:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SpiderClicker"
gui.ResetOnSpawn = false
gui.Parent = pg

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(300, 440)
frame.Position = UDim2.new(0.5, -150, 0.5, -220)
frame.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
frame.BackgroundTransparency = 0.08
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2.5

local titulo = Instance.new("TextLabel", frame)
titulo.Size = UDim2.new(1, 0, 0, 36)
titulo.BackgroundTransparency = 1
titulo.Text = "SPIDER CLICKER v1"
titulo.Font = Enum.Font.GothamBlack
titulo.TextSize = 18
titulo.TextColor3 = Color3.new(1, 1, 1)

local status = Instance.new("TextLabel", frame)
status.Size = UDim2.new(1, -24, 0, 32)
status.Position = UDim2.fromOffset(12, 38)
status.BackgroundTransparency = 1
status.Text = "Liga o que quiser. Rebirth reseta os taps."
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(180, 190, 200)
status.TextWrapped = true

local lista = Instance.new("ScrollingFrame", frame)
lista.Size = UDim2.new(1, -24, 0, 300)
lista.Position = UDim2.fromOffset(12, 74)
lista.BackgroundTransparency = 1
lista.BorderSizePixel = 0
lista.ScrollBarThickness = 4
lista.CanvasSize = UDim2.fromOffset(0, 0)
local layout = Instance.new("UIListLayout", lista)
layout.Padding = UDim.new(0, 6)
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	lista.CanvasSize = UDim2.fromOffset(0, layout.AbsoluteContentSize.Y)
end)

local estado = {}
local function animarClique(b)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.08), {Size = UDim2.new(1, -12, 0, 34)}):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Back), {Size = UDim2.new(1, 0, 0, 40)}):Play()
	end)
end

local function toggle(texto, chave)
	estado[chave] = false
	local b = Instance.new("TextButton", lista)
	b.Size = UDim2.new(1, 0, 0, 40)
	b.BackgroundColor3 = Color3.fromRGB(160, 40, 50)
	b.Text = texto .. ": OFF"
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	animarClique(b)
	b.MouseButton1Click:Connect(function()
		estado[chave] = not estado[chave]
		b.Text = texto .. (estado[chave] and ": ON" or ": OFF")
		b.BackgroundColor3 = estado[chave] and Color3.fromRGB(0, 150, 90) or Color3.fromRGB(160, 40, 50)
	end)
	return b
end

toggle("AUTO CLICK", "click")
toggle("AUTO REBIRTH", "rebirth")
toggle("AUTO GIFTS", "gifts")
toggle("AUTO DAILY", "daily")
toggle("AUTO CONQUISTAS", "achievements")
toggle("AUTO BAU", "chests")
toggle("AUTO RODA", "spin")
toggle("AUTO OVO", "egg")
toggle("AUTO EQUIP BEST", "equipbest")

local gravando = false
local gravar = Instance.new("TextButton", frame)
gravar.Size = UDim2.new(1, -24, 0, 40)
gravar.Position = UDim2.fromOffset(12, 380)
gravar.BackgroundColor3 = Color3.fromRGB(90, 60, 160)
gravar.Text = "GRAVAR ACAO"
gravar.Font = Enum.Font.GothamBold
gravar.TextSize = 15
gravar.TextColor3 = Color3.new(1, 1, 1)
gravar.AutoButtonColor = false
Instance.new("UICorner", gravar).CornerRadius = UDim.new(0, 12)
gravar.MouseButton1Click:Connect(function()
	gravando = not gravando
	gravar.Text = gravando and "GRAVANDO... faz a acao na mao" or "GRAVAR ACAO"
	gravar.BackgroundColor3 = gravando and Color3.fromRGB(200, 120, 0) or Color3.fromRGB(90, 60, 160)
	if gravando then status.Text = "Faz a acao que nao funcionou. Eu copio o comando real." end
end)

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
					gravar.Text = "GRAVAR ACAO"
					gravar.BackgroundColor3 = Color3.fromRGB(90, 60, 160)
					local relatorio = "SPIDER GRAVAR ACAO\nRemote: " .. self:GetFullName()
						.. "\nMetodo: " .. metodo .. "\nArgs: " .. descrever(args)
					if setclipboard then pcall(setclipboard, relatorio) end
					status.Text = "Acao gravada e copiada. Cola no chat pra eu corrigir."
				end)
			end
			return antigo(self, ...)
		end)
	else
		status.Text = "Executor sem hook: gravador nao funciona aqui."
	end
end)

local function disparar(nome)
	local r = remote(nome)
	if r then pcall(function() r:FireServer() end) end
end

local function loop(chave, espera, acao)
	task.spawn(function()
		while gui.Parent do
			if estado[chave] then
				acao()
				task.wait(espera)
			else
				task.wait(0.4)
			end
		end
	end)
end

loop("click", 0.15, function() disparar("Click") end)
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
			status.Text = "Executor sem firesignal: equip best nao funciona."
		end
	end)
end)

-- status com os numeros reais do leaderstats
task.spawn(function()
	while gui.Parent do
		if not gravando then
			local ls = player:FindFirstChild("leaderstats")
			if ls then
				local taps = ls:FindFirstChild("Taps")
				local gems = ls:FindFirstChild("Gems")
				local reb = ls:FindFirstChild("Rebirths")
				status.Text = "Taps: " .. tostring(taps and taps.Value or "?")
					.. " | Gems: " .. tostring(gems and gems.Value or "?")
					.. " | Rebirths: " .. tostring(reb and reb.Value or "?")
			end
		end
		task.wait(2)
	end
end)

task.spawn(function()
	while gui.Parent do
		stroke.Color = Color3.fromHSV((tick() * 0.15) % 1, 1, 1)
		task.wait()
	end
end)

frame.Position = UDim2.new(0.5, -150, 0.5, -175)
TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -150, 0.5, -220)}):Play()
