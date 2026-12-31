-- SPIDER BRAINROT AUTO: feito da analise real do jogo (PlaceId 85165175402025)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local Net = game:GetService("ReplicatedStorage"):WaitForChild("Packages"):WaitForChild("Net")
local function remote(nome) return Net:FindFirstChild(nome) end
local estado = {roll=false, daily=false, taco=false}
local pg = player:WaitForChild("PlayerGui")
if pg:FindFirstChild("SpiderBrainrot") then pg.SpiderBrainrot:Destroy() end
local gui = Instance.new("ScreenGui")
gui.Name = "SpiderBrainrot"
gui.ResetOnSpawn = false
gui.Parent = pg
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.fromOffset(300, 300)
frame.Position = UDim2.new(0.5, -150, 0.5, -150)
frame.BackgroundColor3 = Color3.fromRGB(12, 14, 18)
frame.BackgroundTransparency = 0.08
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)
local stroke = Instance.new("UIStroke", frame)
stroke.Thickness = 2.5
local titulo = Instance.new("TextLabel", frame)
titulo.Size = UDim2.new(1, 0, 0, 44)
titulo.BackgroundTransparency = 1
titulo.Text = "SPIDER BRAINROT"
titulo.Font = Enum.Font.GothamBlack
titulo.TextSize = 19
titulo.TextColor3 = Color3.new(1, 1, 1)
local status = Instance.new("TextLabel", frame)
status.Size = UDim2.new(1, -24, 0, 34)
status.Position = UDim2.fromOffset(12, 46)
status.BackgroundTransparency = 1
status.Text = "Auto roll, daily e tacos. Sorte atual no jogo."
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(180, 190, 200)
status.TextWrapped = true
local function toggle(texto, y, chave)
	local b = Instance.new("TextButton", frame)
	b.Size = UDim2.new(1, -24, 0, 48)
	b.Position = UDim2.fromOffset(12, y)
	b.BackgroundColor3 = Color3.fromRGB(160, 40, 50)
	b.Text = texto .. ": OFF"
	b.Font = Enum.Font.GothamBold
	b.TextSize = 16
	b.TextColor3 = Color3.new(1, 1, 1)
	b.AutoButtonColor = false
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
	b.MouseButton1Down:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.08), {Size = UDim2.new(1, -36, 0, 42), Position = UDim2.fromOffset(18, y + 3)}):Play()
	end)
	b.MouseButton1Up:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.15, Enum.EasingStyle.Back), {Size = UDim2.new(1, -24, 0, 48), Position = UDim2.fromOffset(12, y)}):Play()
	end)
	b.MouseButton1Click:Connect(function()
		estado[chave] = not estado[chave]
		b.Text = texto .. (estado[chave] and ": ON" or ": OFF")
		b.BackgroundColor3 = estado[chave] and Color3.fromRGB(0, 150, 90) or Color3.fromRGB(160, 40, 50)
	end)
	return b
end
toggle("AUTO ROLL", 88, "roll")
toggle("AUTO DAILY", 144, "daily")
toggle("AUTO TACOS", 200, "taco")
local fechar = Instance.new("TextButton", frame)
fechar.Size = UDim2.new(1, -24, 0, 40)
fechar.Position = UDim2.fromOffset(12, 252)
fechar.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
fechar.Text = "FECHAR"
fechar.Font = Enum.Font.GothamBold
fechar.TextSize = 14
fechar.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", fechar).CornerRadius = UDim.new(0, 12)
fechar.MouseButton1Click:Connect(function() gui:Destroy() end)
task.spawn(function()
	while gui.Parent do
		stroke.Color = Color3.fromHSV((tick() * 0.15) % 1, 1, 1)
		task.wait()
	end
end)
frame.Position = UDim2.new(0.5, -150, 0.5, -105)
TweenService:Create(frame, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Position = UDim2.new(0.5, -150, 0.5, -150)}):Play()
-- loops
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
