-- Spider IA v2: chat com IA gratuita via API (Pollinations, sem chave)
-- Responde tudo, cria efeitos/animacoes/scripts em Lua e executa no jogo.
-- GUI adaptada pro celular, com animacao de entrada e botao de copiar.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local guiParent = (gethui and gethui()) or player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

local old = guiParent:FindFirstChild("SpiderIA")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SpiderIA"
gui.ResetOnSpawn = false
gui.Parent = guiParent

-- tamanho adaptado a tela (celular primeiro)
local tela = camera.ViewportSize
local largura = math.min(340, tela.X * 0.92)
local altura = math.min(440, tela.Y * 0.82)

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(largura, altura)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 14)
local borda = Instance.new("UIStroke")
borda.Color = Color3.fromRGB(200, 40, 40)
borda.Thickness = 1.5
borda.Parent = frame

-- animacao de entrada: cresce e aparece
local escala = Instance.new("UIScale")
escala.Scale = 0.7
escala.Parent = frame
frame.BackgroundTransparency = 1
TweenService:Create(escala, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
TweenService:Create(frame, TweenInfo.new(0.25), { BackgroundTransparency = 0 }):Play()

local titulo = Instance.new("TextLabel")
titulo.Size = UDim2.new(1, -50, 0, 38)
titulo.Position = UDim2.fromOffset(14, 0)
titulo.BackgroundTransparency = 1
titulo.Text = "Spider IA v2"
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
fechar.MouseButton1Click:Connect(function()
	TweenService:Create(escala, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.7 }):Play()
	task.wait(0.2)
	gui:Destroy()
end)

local historico = Instance.new("ScrollingFrame")
historico.Size = UDim2.new(1, -20, 1, -156)
historico.Position = UDim2.fromOffset(10, 42)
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

local function botao(texto, x, larguraBotao, cor)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(larguraBotao, 38)
	b.Position = UDim2.new(0, x, 1, -104)
	b.BackgroundColor3 = cor
	b.BorderSizePixel = 0
	b.Text = texto
	b.Font = Enum.Font.ArimoBold
	b.TextSize = 14
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	return b
end

local terco = (largura - 32) / 3
local btnCopiar = botao("Copiar", 10, terco, Color3.fromRGB(55, 55, 70))
local btnExecutar = botao("Executar", 16 + terco, terco, Color3.fromRGB(40, 140, 70))
local btnLimpar = botao("Limpar", 22 + terco * 2, terco, Color3.fromRGB(90, 60, 60))

local caixa = Instance.new("TextBox")
caixa.Size = UDim2.new(1, -96, 0, 44)
caixa.Position = UDim2.new(0, 10, 1, -54)
caixa.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
caixa.BorderSizePixel = 0
caixa.PlaceholderText = "Pergunta ou pede um efeito..."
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
	label.TextTransparency = 1
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = historico
	TweenService:Create(label, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
	task.wait()
	historico.CanvasPosition = Vector2.new(0, 99999)
	return label
end

local conversa = {}
local ocupado = false
local ultimaResposta = ""
local ultimoCodigo = nil

local function pedirIA(pergunta)
	local sistema = "Voce e uma assistente poderosa dentro de um jogo Roblox, executando num executor no celular. Responda em portugues brasileiro, direto. Voce responde qualquer pergunta e sabe criar TUDO em Lua/Luau: efeitos visuais, particulas, animacoes, GUIs, sons, teleporte, velocidade, voo, ESP, scripts completos. Quando o usuario pedir pra criar/fazer/colocar algo no jogo, responda com uma frase curta e depois o codigo Lua completo e executavel dentro de um bloco ```lua ... ```. O codigo roda no cliente, deve ser completo, sem placeholders, usar game:GetService, e efeitos devem se limpar sozinhos ou ter como parar. Para perguntas normais, responda em no maximo 4 frases, sem codigo."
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
	if not ok or not resposta or resposta == "" then return nil end
	if resposta:sub(1, 1) == "{" then return nil end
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
			task.wait(12)
			resposta = pedirIA(pergunta)
		end
		if resposta then
			pensando.Text = "IA: " .. resposta
			ultimaResposta = resposta
			ultimoCodigo = resposta:match("```lua%s*(.-)```") or resposta:match("```%s*(.-)```")
			if ultimoCodigo then
				bolha("Codigo pronto: toca em Executar pra rodar no jogo, ou Copiar pra copiar.", Color3.fromRGB(120, 255, 160))
			end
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

btnCopiar.MouseButton1Click:Connect(function()
	if ultimaResposta == "" then
		bolha("Nada pra copiar ainda.", Color3.fromRGB(255, 180, 120))
		return
	end
	local texto = ultimoCodigo or ultimaResposta
	if setclipboard then
		setclipboard(texto)
		bolha("Copiado!", Color3.fromRGB(120, 255, 160))
	else
		bolha("Seu executor nao tem setclipboard.", Color3.fromRGB(255, 180, 120))
	end
end)

btnExecutar.MouseButton1Click:Connect(function()
	if not ultimoCodigo then
		bolha("Nenhum codigo ainda. Pede pra IA criar um efeito ou script primeiro.", Color3.fromRGB(255, 180, 120))
		return
	end
	local fn, erro = loadstring(ultimoCodigo)
	if not fn then
		bolha("Codigo com erro: " .. tostring(erro), Color3.fromRGB(255, 120, 120))
		return
	end
	local ok, erro2 = pcall(fn)
	if ok then
		bolha("Executado!", Color3.fromRGB(120, 255, 160))
	else
		bolha("Erro ao executar: " .. tostring(erro2), Color3.fromRGB(255, 120, 120))
	end
end)

btnLimpar.MouseButton1Click:Connect(function()
	for _, filho in ipairs(historico:GetChildren()) do
		if filho:IsA("TextLabel") then filho:Destroy() end
	end
	conversa = {}
	ultimaResposta = ""
	ultimoCodigo = nil
	bolha("IA: Conversa limpa. Pergunta ou pede qualquer coisa.", Color3.fromRGB(255, 220, 120))
end)

bolha("IA: Oi! Respondo tudo e crio qualquer coisa no jogo: pede um efeito, uma animacao, um script, o que quiser. Depois toca em Executar.", Color3.fromRGB(255, 220, 120))
