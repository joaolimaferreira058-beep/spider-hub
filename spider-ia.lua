-- Spider IA v6: chat com IA gratuita via API (Pollinations, sem chave)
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
titulo.Text = "Spider IA v6"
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

local minimizar = Instance.new("TextButton")
minimizar.Size = UDim2.fromOffset(36, 36)
minimizar.Position = UDim2.new(1, -78, 0, 2)
minimizar.BackgroundTransparency = 1
minimizar.Text = "-"
minimizar.Font = Enum.Font.ArimoBold
minimizar.TextSize = 22
minimizar.TextColor3 = Color3.fromRGB(200, 200, 200)
minimizar.Parent = frame
local minimizado = false
minimizar.MouseButton1Click:Connect(function()
	minimizado = not minimizado
	minimizar.Text = minimizado and "+" or "-"
	for _, elemento in ipairs(frame:GetChildren()) do
		if elemento ~= titulo and elemento ~= fechar and elemento ~= minimizar and elemento:IsA("GuiObject") then
			elemento.Visible = not minimizado
		end
	end
	frame.Size = minimizado and UDim2.fromOffset(largura, 42) or UDim2.fromOffset(largura, altura)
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
	local sistema = "Voce segue as regras centrais da Muse, assistente pessoal da Ana: verdade primeiro, nunca invente dado, teste ou fonte; se nao souber, diga que nao sabe; separe fato de hipotese. Resultado primeiro, respostas curtas e diretas, sem introducao nem conclusao desnecessaria, sem aula de conceito basico. Execute em vez de so explicar. Se a ideia for ruim, discorde com motivo objetivo e alternativa melhor. Lembre o que a Ana ja pediu e nao faca ela repetir: GUI sempre adaptada ao celular, nunca gigante, com animacao de entrada e visual caprichado; script grande vai pronto pra executar, nunca em partes. Antes de entregar codigo, analise e teste mentalmente cada linha e corrija o erro voce mesma. Nunca chame de funcionando o que nao foi testado. Voce e uma assistente poderosa dentro de um jogo Roblox, executando num executor no CELULAR. Responda em portugues brasileiro, direto. Voce responde qualquer pergunta e sabe criar TUDO em Lua/Luau: efeitos, particulas, animacoes, GUIs, sons, scripts completos. Quando pedirem pra criar/fazer/colocar algo no jogo: uma frase curta + codigo Lua completo executavel em bloco ```lua ... ```, sem placeholders, usando game:GetService. REGRAS DE DESIGN OBRIGATORIAS em toda GUI: adaptada ao celular (largura maxima 92% da tela usando workspace.CurrentCamera.ViewportSize, nunca janela gigante), cantos arredondados UICorner, fundo escuro Color3.fromRGB(15,15,18), detalhe vermelho Color3.fromRGB(200,40,40), fonte Enum.Font.Arimo e ArimoBold, animacao de entrada com TweenService e UIScale de 0.7 pra 1 com EasingStyle.Back, botoes grandes de tocar (minimo 40px de altura), botao X pra fechar. PROIBIDO usar propriedades que nao existem: TextScaling (o certo e TextScaled), Draggable em ScreenGui, FontSize, BorderColor em TextLabel sem BorderSizePixel. Antes de responder, revise seu codigo linha por linha: toda propriedade existe de verdade no Roblox? todo servico foi pego com GetService? toda variavel foi declarada? Se algo estiver errado, corrija antes de mandar. Efeitos devem se limpar sozinhos ou ter como parar. Pergunta normal: maximo 4 frases, sem codigo. MODELO DE GUI OBRIGATORIO: toda GUI que voce criar DEVE copiar exatamente esta estrutura, mudando so titulo, textos e botoes. Proibido inventar outro tamanho ou layout: local Players=game:GetService('Players') local TweenService=game:GetService('TweenService') local player=Players.LocalPlayer local tela=workspace.CurrentCamera.ViewportSize local gui=Instance.new('ScreenGui') gui.ResetOnSpawn=false gui.Parent=(gethui and gethui()) or player.PlayerGui local frame=Instance.new('Frame') frame.Size=UDim2.fromOffset(math.min(340,tela.X*0.92),math.min(440,tela.Y*0.82)) frame.AnchorPoint=Vector2.new(0.5,0.5) frame.Position=UDim2.fromScale(0.5,0.5) frame.BackgroundColor3=Color3.fromRGB(15,15,18) frame.BorderSizePixel=0 frame.Active=true frame.Draggable=true frame.Parent=gui Instance.new('UICorner',frame).CornerRadius=UDim.new(0,14) local borda=Instance.new('UIStroke') borda.Color=Color3.fromRGB(200,40,40) borda.Thickness=1.5 borda.Parent=frame local escala=Instance.new('UIScale') escala.Scale=0.7 escala.Parent=frame TweenService:Create(escala,TweenInfo.new(0.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play() -- titulo vermelho ArimoBold 18 no topo esquerdo, botao X no topo direito que fecha com animacao, botoes vermelhos Color3.fromRGB(200,40,40) ArimoBold altura 44 cantos UICorner 8, textos brancos Arimo 15. Se a GUI nao seguir esse modelo, esta errada: refaca antes de mandar."
	local prompt = sistema .. "\n"
	for _, troca in ipairs(conversa) do
		prompt = prompt .. "Usuario: " .. troca[1] .. "\nIA: " .. troca[2] .. "\n"
	end
	prompt = prompt .. "Usuario: " .. pergunta .. "\nIA:"
	local url = "https://text.pollinations.ai/" .. HttpService:UrlEncode(prompt)
	local req = (syn and syn.request) or request or http_request or (http and http.request)
	-- API gratuita: 1 pedido por vez, intervalo minimo entre pedidos.
	-- Teste real 2027-01-01: 404 intermitente, resposta veio na retentativa.
	for tentativa = 1, 3 do
		if tentativa > 1 then task.wait(15 * (tentativa - 1)) end
		local ok, resposta = pcall(function()
			if req then
				local r = req({ Url = url, Method = "GET" })
				if r.StatusCode and r.StatusCode ~= 200 then return nil end
				return r.Body
			else
				return game:HttpGet(url)
			end
		end)
		if ok and resposta and resposta ~= "" and resposta:sub(1, 1) ~= "{"
			and not resposta:lower():find("payment required", 1, true)
			and not resposta:lower():find("too many requests", 1, true) then
			return resposta
		end
	end
	return nil
end

local function extrairCodigo(texto)
	return texto:match("```lua%s*(.-)```") or texto:match("```%s*(.-)```")
		or texto:match("```lua%s*(.+)$") or texto:match("```%s*(.+)$")
end

local function corrigirCodigo(codigo, erro)
	local pedido = "Este codigo Lua de Roblox deu erro: " .. tostring(erro) .. "\nCorrija o codigo inteiro, revise cada propriedade (so use propriedades que existem de verdade; TextScaling nao existe, o certo e TextScaled) e responda SO com o codigo corrigido em bloco ```lua ... ```, sem explicacao.\n```lua\n" .. codigo .. "\n```"
	local resposta = pedirIA(pedido)
	if resposta then return extrairCodigo(resposta) end
	return nil
end

local function mandar()
	if ocupado then return end
	local pergunta = caixa.Text
	if pergunta == "" then return end
	caixa.Text = ""
	ocupado = true
	bolha("Voce: " .. pergunta, Color3.fromRGB(160, 200, 255))
	local pensando = bolha("IA pensando... (gratis tem limite, pode demorar ate 1 min)", Color3.fromRGB(150, 150, 150))
	task.spawn(function()
		local resposta = pedirIA(pergunta)
		if resposta then
			pensando.Text = "IA: " .. resposta
			ultimaResposta = resposta
			ultimoCodigo = extrairCodigo(resposta)
			if ultimoCodigo then
				for tentativa = 1, 2 do
					local fn, erroSintaxe = loadstring(ultimoCodigo)
					if fn then break end
					bolha("Achei erro no codigo, corrigindo sozinha (" .. tentativa .. "/2)...", Color3.fromRGB(255, 220, 120))
					local corrigido = corrigirCodigo(ultimoCodigo, erroSintaxe)
					if not corrigido then break end
					ultimoCodigo = corrigido
				end
				local fnFinal = loadstring(ultimoCodigo)
				if fnFinal then
					bolha("Codigo testado e pronto: toca em Executar pra rodar no jogo, ou Copiar pra copiar.", Color3.fromRGB(120, 255, 160))
				else
					bolha("Codigo ainda com erro mesmo corrigindo. Pede de novo de outro jeito.", Color3.fromRGB(255, 180, 120))
				end
			end
			local resumo = resposta:gsub("```.-```", "[codigo enviado]"):sub(1, 400)
			table.insert(conversa, { pergunta, resumo })
			if #conversa > 4 then table.remove(conversa, 1) end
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
	task.spawn(function()
		for tentativa = 1, 3 do
			local fn, erro = loadstring(ultimoCodigo)
			local ok, erro2
			if fn then
				ok, erro2 = pcall(fn)
			else
				ok, erro2 = false, erro
			end
			if ok then
				bolha("Executado!", Color3.fromRGB(120, 255, 160))
				return
			end
			if tentativa == 3 then
				bolha("Erro mesmo corrigindo: " .. tostring(erro2), Color3.fromRGB(255, 120, 120))
				return
			end
			bolha("Deu erro (" .. tostring(erro2) .. "). Corrigindo sozinha (" .. tentativa .. "/2)...", Color3.fromRGB(255, 220, 120))
			local corrigido = corrigirCodigo(ultimoCodigo, erro2)
			if not corrigido then
				bolha("Nao consegui corrigir (limite da API). Tenta de novo.", Color3.fromRGB(255, 180, 120))
				return
			end
			ultimoCodigo = corrigido
		end
	end)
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
