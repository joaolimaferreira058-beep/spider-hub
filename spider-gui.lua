-- SPIDER GUI v3: visual estilo Kamui Client (preto, lateral, vermelho)
-- API compativel com o uso atual: CreateWindow/CreateTab/CreateSection/
-- CreateLabel:Set/CreateToggle:Set/CreateButton/CreateDropdown:Refresh/Notify
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local VERMELHO = Color3.fromRGB(230, 30, 40)
local FUNDO = Color3.fromRGB(12, 12, 14)
local LATERAL = Color3.fromRGB(16, 16, 19)
local CARTAO = Color3.fromRGB(22, 22, 26)
local BORDA = Color3.fromRGB(42, 42, 48)
local TEXTO = Color3.fromRGB(240, 240, 242)
local CINZA = Color3.fromRGB(150, 150, 158)
local DESLIGADO = Color3.fromRGB(58, 58, 64)

local SpiderGUI = {}

local function criar(classe, props, pai)
	local obj = Instance.new(classe)
	for k, v in pairs(props or {}) do obj[k] = v end
	if pai then obj.Parent = pai end
	return obj
end
local function arredondar(obj, raio)
	criar("UICorner", {CornerRadius = UDim.new(0, raio or 10)}, obj)
end
local function borda(obj)
	criar("UIStroke", {Color = BORDA, Thickness = 1}, obj)
end

function SpiderGUI:Notify(opts)
	local gui = player:WaitForChild("PlayerGui")
	local aviso = criar("TextLabel", {
		Size = UDim2.new(0, 300, 0, 54),
		Position = UDim2.new(1, -312, 1, -66),
		BackgroundColor3 = CARTAO, TextColor3 = TEXTO,
		Font = Enum.Font.GothamBold, TextSize = 13, TextWrapped = true,
		Text = (opts.Title or "") .. "\n" .. (opts.Content or ""),
	}, gui)
	arredondar(aviso, 10) borda(aviso)
	task.delay(opts.Duration or 4, function() aviso:Destroy() end)
end

function SpiderGUI:CreateWindow(opts)
	opts = opts or {}
	local gui = criar("ScreenGui", {
		Name = "SpiderGUI", ResetOnSpawn = false, DisplayOrder = 50,
	}, player:WaitForChild("PlayerGui"))

	local janela = criar("Frame", {
		Size = UDim2.new(0, 520, 0, 330),
		Position = UDim2.new(0.5, -260, 0.5, -165),
		BackgroundColor3 = FUNDO, BorderSizePixel = 0,
	}, gui)
	arredondar(janela, 14) borda(janela)
	local tela = workspace.CurrentCamera.ViewportSize
	criar("UIScale", {Scale = math.min(1, (tela.X - 24) / 520, (tela.Y - 24) / 330)}, janela)

	local lateral = criar("Frame", {
		Size = UDim2.new(0, 156, 1, 0), BackgroundColor3 = LATERAL, BorderSizePixel = 0,
	}, janela)
	arredondar(lateral, 14)
	criar("Frame", {Size = UDim2.new(0, 14, 1, 0), Position = UDim2.new(1, -14, 0, 0),
		BackgroundColor3 = LATERAL, BorderSizePixel = 0}, lateral)

	local logo = criar("Frame", {
		Size = UDim2.new(0, 26, 0, 26), Position = UDim2.new(0, 14, 0, 14),
		BackgroundColor3 = VERMELHO, BorderSizePixel = 0,
	}, lateral)
	arredondar(logo, 13)
	criar("TextLabel", {
		Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "S",
		TextColor3 = Color3.fromRGB(255, 255, 255),
		Font = Enum.Font.GothamBlack, TextSize = 15,
	}, logo)
	criar("TextLabel", {
		Size = UDim2.new(1, -54, 0, 30), Position = UDim2.new(0, 48, 0, 12),
		BackgroundTransparency = 1, Text = "Spider Client",
		TextColor3 = VERMELHO, Font = Enum.Font.GothamBlack, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, lateral)
	criar("TextLabel", {
		Size = UDim2.new(1, -28, 0, 24), Position = UDim2.new(0, 20, 0, 54),
		BackgroundTransparency = 1, Text = "Profiles",
		TextColor3 = CINZA, Font = Enum.Font.GothamBold, TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, lateral)
	criar("TextLabel", {
		Size = UDim2.new(1, -28, 0, 20), Position = UDim2.new(0, 20, 0, 86),
		BackgroundTransparency = 1, Text = "Scripts",
		TextColor3 = CINZA, Font = Enum.Font.Gotham, TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, lateral)

	local listaAbas = criar("ScrollingFrame", {
		Size = UDim2.new(1, -16, 1, -190), Position = UDim2.new(0, 8, 0, 110),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
	}, lateral)
	criar("UIListLayout", {Padding = UDim.new(0, 4)}, listaAbas)

	-- perfil embaixo, igual ao print
	local perfil = criar("Frame", {
		Size = UDim2.new(1, -16, 0, 52), Position = UDim2.new(0, 8, 1, -60),
		BackgroundTransparency = 1,
	}, lateral)
	local avatar = criar("ImageLabel", {
		Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0, 4, 0, 6),
		BackgroundColor3 = CARTAO,
	}, perfil)
	arredondar(avatar, 20)
	criar("UIStroke", {Color = VERMELHO, Thickness = 2}, avatar)
	task.spawn(function()
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId,
				Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then avatar.Image = url end
	end)
	criar("TextLabel", {
		Size = UDim2.new(1, -54, 0, 20), Position = UDim2.new(0, 52, 0, 6),
		BackgroundTransparency = 1, Text = player.DisplayName,
		TextColor3 = TEXTO, Font = Enum.Font.GothamBold, TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, perfil)
	criar("TextLabel", {
		Size = UDim2.new(1, -54, 0, 16), Position = UDim2.new(0, 52, 0, 27),
		BackgroundTransparency = 1, Text = "@" .. player.Name,
		TextColor3 = CINZA, Font = Enum.Font.Gotham, TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
	}, perfil)

	local titulo = criar("TextLabel", {
		Size = UDim2.new(1, -270, 0, 30), Position = UDim2.new(0, 172, 0, 12),
		BackgroundTransparency = 1, Text = "",
		TextColor3 = TEXTO, Font = Enum.Font.GothamBold, TextSize = 16,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, janela)

	local fechar = criar("TextButton", {
		Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -38, 0, 10),
		BackgroundTransparency = 1, Text = "x", TextColor3 = CINZA,
		Font = Enum.Font.GothamBold, TextSize = 16,
	}, janela)
	fechar.MouseButton1Click:Connect(function() gui:Destroy() end)
	local minimizar = criar("TextButton", {
		Size = UDim2.new(0, 30, 0, 30), Position = UDim2.new(1, -68, 0, 10),
		BackgroundTransparency = 1, Text = "-", TextColor3 = CINZA,
		Font = Enum.Font.GothamBold, TextSize = 18,
	}, janela)
	local conteudo = criar("Frame", {
		Size = UDim2.new(1, -156, 1, -52), Position = UDim2.new(0, 156, 0, 52),
		BackgroundTransparency = 1,
	}, janela)
	minimizar.MouseButton1Click:Connect(function()
		conteudo.Visible = not conteudo.Visible
		listaAbas.Visible = conteudo.Visible
		perfil.Visible = conteudo.Visible
		janela.Size = conteudo.Visible and UDim2.new(0, 520, 0, 330) or UDim2.new(0, 520, 0, 52)
	end)

	-- arrastar pela barra do titulo
	local arrastando, inicioArr, posInicial = false, nil, nil
	janela.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if input.Position.Y - janela.AbsolutePosition.Y < 52 then
				arrastando, inicioArr, posInicial = true, input.Position, janela.Position
			end
		end
	end)
	janela.InputChanged:Connect(function(input)
		if arrastando and (input.UserInputType == Enum.UserInputType.Touch
			or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = input.Position - inicioArr
			janela.Position = UDim2.new(posInicial.X.Scale, posInicial.X.Offset + d.X,
				posInicial.Y.Scale, posInicial.Y.Offset + d.Y)
		end
	end)
	janela.InputEnded:Connect(function() arrastando = false end)

	local Window = {abas = {}}
	local primeiraAba = true

	function Window:CreateTab(nome)
		local botaoAba = criar("TextButton", {
			Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = CARTAO,
			BackgroundTransparency = 1, Text = "   " .. nome,
			TextColor3 = CINZA, Font = Enum.Font.GothamBold, TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, listaAbas)
		arredondar(botaoAba, 8)
		local barra = criar("Frame", {
			Size = UDim2.new(0, 3, 0, 22), Position = UDim2.new(0, 4, 0.5, -11),
			BackgroundColor3 = VERMELHO, BorderSizePixel = 0, Visible = false,
		}, botaoAba)
		arredondar(barra, 2)

		local pagina = criar("ScrollingFrame", {
			Size = UDim2.new(1, -24, 1, -12), Position = UDim2.new(0, 12, 0, 0),
			BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = DESLIGADO,
			CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
			Visible = false,
		}, conteudo)
		criar("UIListLayout", {Padding = UDim.new(0, 8)}, pagina)

		local function selecionar()
			for _, aba in ipairs(Window.abas) do
				aba.pagina.Visible = false
				aba.botao.BackgroundTransparency = 1
				aba.botao.TextColor3 = CINZA
				aba.barra.Visible = false
			end
			pagina.Visible = true
			botaoAba.BackgroundTransparency = 0
			botaoAba.TextColor3 = TEXTO
			barra.Visible = true
			titulo.Text = nome
		end
		botaoAba.MouseButton1Click:Connect(selecionar)
		table.insert(Window.abas, {pagina = pagina, botao = botaoAba, barra = barra})
		if primeiraAba then primeiraAba = false selecionar() end

		local Tab = {}
		local grupoAtual = nil
		local function cartao(altura)
			if grupoAtual then
				local linha = criar("Frame", {
					Size = UDim2.new(1, 0, 0, altura), BackgroundTransparency = 1,
				}, grupoAtual)
				criar("Frame", {
					Size = UDim2.new(1, -28, 0, 1), Position = UDim2.new(0, 14, 1, 0),
					BackgroundColor3 = BORDA, BorderSizePixel = 0,
				}, linha)
				return linha
			end
			local c = criar("Frame", {
				Size = UDim2.new(1, -6, 0, altura), BackgroundColor3 = CARTAO, BorderSizePixel = 0,
			}, pagina)
			arredondar(c, 10) borda(c)
			return c
		end

		function Tab:CreateSection(texto)
			criar("TextLabel", {
				Size = UDim2.new(1, -6, 0, 22), BackgroundTransparency = 1,
				Text = string.upper(texto), TextColor3 = CINZA,
				Font = Enum.Font.GothamBold, TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, pagina)
			grupoAtual = criar("Frame", {
				Size = UDim2.new(1, -6, 0, 0), BackgroundColor3 = CARTAO, BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.Y,
			}, pagina)
			arredondar(grupoAtual, 12) borda(grupoAtual)
			criar("UIListLayout", {Padding = UDim.new(0, 0)}, grupoAtual)
		end

		function Tab:CreateLabel(texto)
			local c = cartao(40)
			local rotulo = criar("TextLabel", {
				Size = UDim2.new(1, -24, 1, -8), Position = UDim2.new(0, 12, 0, 4),
				BackgroundTransparency = 1, Text = texto, TextColor3 = TEXTO,
				Font = Enum.Font.Gotham, TextSize = 13, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, c)
			local objeto = {}
			function objeto:Set(novo) rotulo.Text = tostring(novo) end
			return objeto
		end

		function Tab:CreateToggle(opts)
			local c = cartao(46)
			criar("TextLabel", {
				Size = UDim2.new(1, -90, 1, 0), Position = UDim2.new(0, 14, 0, 0),
				BackgroundTransparency = 1, Text = opts.Name, TextColor3 = TEXTO,
				Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, c)
			local trilho = criar("TextButton", {
				Size = UDim2.new(0, 52, 0, 30), Position = UDim2.new(1, -66, 0.5, -15),
				BackgroundColor3 = DESLIGADO, Text = "", BorderSizePixel = 0,
			}, c)
			arredondar(trilho, 15)
			local bola = criar("Frame", {
				Size = UDim2.new(0, 24, 0, 24), Position = UDim2.new(0, 3, 0.5, -12),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0,
			}, trilho)
			arredondar(bola, 12)
			local ligado = opts.CurrentValue or false
			local function desenhar()
				TweenService:Create(trilho, TweenInfo.new(0.15),
					{BackgroundColor3 = ligado and VERMELHO or DESLIGADO}):Play()
				TweenService:Create(bola, TweenInfo.new(0.15),
					{Position = ligado and UDim2.new(1, -27, 0.5, -12) or UDim2.new(0, 3, 0.5, -12)}):Play()
			end
			local objeto = {}
			function objeto:Set(v)
				if ligado == v then desenhar() return end
				ligado = v desenhar()
				if opts.Callback then task.spawn(opts.Callback, ligado) end
			end
			trilho.MouseButton1Click:Connect(function() objeto:Set(not ligado) end)
			desenhar()
			return objeto
		end

		function Tab:CreateButton(opts)
			local c = cartao(44)
			local botao = criar("TextButton", {
				Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
				Text = opts.Name, TextColor3 = TEXTO,
				Font = Enum.Font.GothamBold, TextSize = 14,
			}, c)
			botao.MouseButton1Click:Connect(function()
				if opts.Callback then task.spawn(opts.Callback) end
			end)
			return botao
		end

		function Tab:CreateDropdown(opts)
			local c = cartao(52)
			criar("TextLabel", {
				Size = UDim2.new(0.45, 0, 1, 0), Position = UDim2.new(0, 14, 0, 0),
				BackgroundTransparency = 1, Text = opts.Name, TextColor3 = TEXTO,
				Font = Enum.Font.GothamBold, TextSize = 14, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
			}, c)
			local atual = criar("TextButton", {
				Size = UDim2.new(0.5, -12, 0, 36), Position = UDim2.new(0.5, 0, 0.5, -18),
				BackgroundColor3 = LATERAL, Text = "Escolher  v", TextColor3 = TEXTO,
				Font = Enum.Font.Gotham, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd,
			}, c)
			arredondar(atual, 8) borda(atual)
			local lista = criar("ScrollingFrame", {
				Size = UDim2.new(1, -6, 0, 0), BackgroundColor3 = CARTAO, BorderSizePixel = 0,
				ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
			}, pagina)
			arredondar(lista, 10) borda(lista)
			criar("UIListLayout", {Padding = UDim.new(0, 2)}, lista)
			local opcoes = opts.Options or {}
			local objeto = {}
			local function montar()
				for _, filho in ipairs(lista:GetChildren()) do
					if filho:IsA("TextButton") then filho:Destroy() end
				end
				for _, opcao in ipairs(opcoes) do
					local item = criar("TextButton", {
						Size = UDim2.new(1, -8, 0, 36), BackgroundTransparency = 1,
						Text = "  " .. tostring(opcao), TextColor3 = TEXTO,
						Font = Enum.Font.Gotham, TextSize = 13,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
					}, lista)
					item.MouseButton1Click:Connect(function()
						atual.Text = tostring(opcao)
						lista.Visible = false
						lista.Size = UDim2.new(1, -6, 0, 0)
						if opts.Callback then task.spawn(opts.Callback, {opcao}) end
					end)
				end
			end
			function objeto:Refresh(novas)
				opcoes = novas or {}
				montar()
			end
			atual.MouseButton1Click:Connect(function()
				lista.Visible = not lista.Visible
				lista.Size = UDim2.new(1, -6, 0, lista.Visible and math.min(#opcoes * 38, 190) or 0)
			end)
			montar()
			return objeto
		end

		return Tab
	end

	function Window:Destroy() gui:Destroy() end
	return Window
end

function SpiderGUI:Destroy()
	local gui = player.PlayerGui:FindFirstChild("SpiderGUI")
	if gui then gui:Destroy() end
end

return SpiderGUI
