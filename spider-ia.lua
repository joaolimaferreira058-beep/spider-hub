-- Spider IA v1: chat com IA gratuita via API (Pollinations, sem chave)
-- Nao e a Muse: e outro modelo respondendo pela internet.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local old = guiParent:FindFirstChild("SpiderIA")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SpiderIA"
gui.ResetOnSpawn = false
gui.Parent = guiParent

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 420)
frame.Position = UDim2.new(0.5, -170, 0.5, -210)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -50, 0, 40)
titulo.Position = UDim2.fromOffset(14, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "Spider IA v1"
titulo.Font = Enum.Font.ArimoBold
titulo.TextSize = 18
titulo.TextColor3 = Color3.fromRGB(255, 70, 70)
titulo.TextXAlignment = Enum.TextXAlignment.Left
titulo.Parent = frame

local fechar = Instance.new("TextButton")
fechar.Size = UDim2.fromOffset(36, 36)
fechar.Position = UDim2.new(1, -42, 0, 2)
fechar.BackgroundTransparency = 1
fechar.Text = "X"
fechar.Font = Enum.Font.ArimoBold
fechar.TextSize = 18
fechar.TextColor3 = Color3.fromRGB(200, 200, 200)
fechar.Parent = frame
fechar.MouseButton1Click:Connect(function() gui:Destroy() end)

local historico = Instance.new("ScrollingFrame")
historico.Size = UDim2.new(1, -20, 1, -110)
historico.Position = UDim2.fromOffset(10, 44)
historico.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
historico.BorderSizePixel = 0
historico.ScrollBarThickness = 4
historico.CanvasSize = UDim2.new(0, 0, 0, 0)
historico.AutomaticCanvasSize = Enum.AutomaticSize.Y
historico.Parent = frame
Instance.new("UICorner", historico).CornerRadius = UDim.new(0, 8)
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.Parent = historico
local pad = Instance.new("UIPadding")
pad.PaddingLeft = UDim.new(0, 8)
pad.PaddingRight = UDim.new(0, 8)
pad.PaddingTop = UDim.new(0, 8)
pad.Parent = historico

local caixa = Instance.new("TextBox")
caixa.Size = UDim2.new(1, -96, 0, 44)
caixa.Position = UDim2.new(0, 10, 1, -54)
caixa.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
caixa.BorderSizePixel = 0
caixa.PlaceholderText = "Pergunta qualquer coisa..."
caixa.Text = ""
caixa.Font = Enum.Font.Arimo
caixa.TextSize = 16
caixa.TextColor3 = Color3.fromRGB(255, 255, 255)
caixa.ClearTextOnFocus = false
caixa.Parent = frame
Instance.new("UICorner", caixa).CornerRadius = UDim.new(0, 8)

local enviar = Instance.new("TextButton")
enviar.Size = UDim2.fromOffset(76, 44)
enviar.Position = UDim2.new(1, -86, 1, -54)
enviar.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
enviar.BorderSizePixel = 0
enviar.Text = "Enviar"
enviar.Font = Enum.Font.ArimoBold
enviar.TextSize = 16
enviar.TextColor3 = Color3.fromRGB(255, 255, 255)
enviar.Parent = frame
Instance.new("UICorner", enviar).CornerRadius = UDim.new(0, 8)

local function bolha(texto, cor)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 0, 0)
	label.AutomaticSize = Enum.AutomaticSize.Y
	label.BackgroundTransparency = 1
	label.Text = texto
	label.Font = Enum.Font.Arimo
	label.TextSize = 15
	label.TextColor3 = cor
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = historico
	task.wait()
	historico.CanvasPosition = Vector2.new(0, 99999)
	return label
end

local conversa = {}
local ocupado = false

local function pedirIA(pergunta)
	local sistema = "Voce e uma assistente dentro de um jogo Roblox. Responda em portugues brasileiro, curto e direto, no maximo 3 frases."
	local prompt = sistema .. "\n"
	for _, troca in ipairs(conversa) do
		prompt = prompt .. "Usuario: " .. troca[1] .. "\nIA: " .. troca[2] .. "\n"
	end
	prompt = prompt .. "Usuario: " .. pergunta .. "\nIA:"
	local url = "https://text.pollinations.ai/" .. HttpService:UrlEncode(prompt)
	local req = (syn and syn.request) or request or http_request or (http and http.request)
	local ok, resposta = pcall(function()
		if req then
			local r = req({ Url = url, Method = "GET" })
			return r.Body
		else
			return game:HttpGet(url)
		end
	end)
	if not ok or not resposta or resposta == "" then
		return nil
	end
	if resposta:sub(1, 1) == "{" then
		return nil -- erro/limite da API
	end
	return resposta
end

local function mandar()
	if ocupado then return end
	local pergunta = caixa.Text
	if pergunta == "" then return end
	caixa.Text = ""
	ocupado = true
	bolha("Voce: " .. pergunta, Color3.fromRGB(160, 200, 255))
	local pensando = bolha("IA pensando...", Color3.fromRGB(150, 150, 150))
	task.spawn(function()
		local resposta = pedirIA(pergunta)
		if not resposta then
			task.wait(12) -- limite da API gratuita, tenta de novo
			resposta = pedirIA(pergunta)
		end
		if resposta then
			pensando.Text = "IA: " .. resposta
			table.insert(conversa, { pergunta, resposta })
			if #conversa > 6 then table.remove(conversa, 1) end
		else
			pensando.Text = "IA: nao respondeu (limite da API gratuita). Espera um pouco e tenta de novo."
		end
		ocupado = false
	end)
end

enviar.MouseButton1Click:Connect(mandar)
caixa.FocusLost:Connect(function(enter)
	if enter then mandar() end
end)

bolha("IA: Oi! Pergunta qualquer coisa. Sou uma IA gratuita via API, nao sou a Muse.", Color3.fromRGB(255, 220, 120))
