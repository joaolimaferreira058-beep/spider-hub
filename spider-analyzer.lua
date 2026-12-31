-- SPIDER ANALISADOR UNIVERSAL: varre tudo do jogo e copia relatorio
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local out = {}
local function add(s) table.insert(out, s) end
local function attrs(inst)
	local a = inst:GetAttributes()
	local parts = {}
	for k, v in pairs(a) do table.insert(parts, k .. "=" .. tostring(v)) end
	table.sort(parts)
	return #parts > 0 and (" attrs[" .. table.concat(parts, ", ") .. "]") or ""
end
add("=== SPIDER ANALISE ===")
add("Jogo: " .. game.Name .. " PlaceId=" .. game.PlaceId .. " JobId=" .. tostring(game.JobId))
add("Jogador: " .. player.Name .. " (@" .. player.DisplayName .. ") UserId=" .. player.UserId)
local char = player.Character
if char then
	add("Personagem: " .. char.Name .. attrs(char))
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then add("Humanoid: vida=" .. hum.Health .. "/" .. hum.MaxHealth .. " velocidade=" .. hum.WalkSpeed .. " pulo=" .. hum.JumpPower) end
end
add("")
add("--- JOGADORES ---")
for _, p in ipairs(Players:GetPlayers()) do
	local c = p.Character
	local info = p.Name .. " (@" .. p.DisplayName .. ") id=" .. p.UserId
	if c then
		local h = c:FindFirstChildOfClass("Humanoid")
		if h then info = info .. " vida=" .. math.floor(h.Health) end
		info = info .. attrs(c)
	end
	add(info)
end
add("")
add("--- REMOTES (ReplicatedStorage) ---")
local rs = game:GetService("ReplicatedStorage")
for _, d in ipairs(rs:GetDescendants()) do
	if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") then
		add(d.ClassName .. " " .. d:GetFullName() .. attrs(d))
	end
end
add("")
add("--- BOTOES E TEXTOS DA TELA (PlayerGui) ---")
local pg = player:FindFirstChildOfClass("PlayerGui")
if pg then
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("TextButton") or d:IsA("ImageButton") then
			add("Botao " .. d:GetFullName() .. " texto='" .. tostring(d.Text or "") .. "' visivel=" .. tostring(d.Visible))
		elseif d:IsA("TextLabel") and d.Text ~= "" then
			add("Texto " .. d:GetFullName() .. "='" .. d.Text .. "'")
		end
	end
end
add("")
add("--- MODELOS COM HUMANOID NO WORKSPACE (NPCs/dummies) ---")
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("Humanoid") and d.Parent then
		local root = d.Parent:FindFirstChild("HumanoidRootPart")
		local pos = root and tostring(root.Position) or "?"
		add(d.Parent:GetFullName() .. " vida=" .. math.floor(d.Health) .. "/" .. d.MaxHealth .. " pos=" .. pos .. attrs(d.Parent))
	end
end
add("")
add("--- FERRAMENTAS/ITENS ---")
local bp = player:FindFirstChildOfClass("Backpack")
if bp then for _, t in ipairs(bp:GetChildren()) do add("Backpack: " .. t.ClassName .. " " .. t.Name .. attrs(t)) end end
if char then for _, t in ipairs(char:GetChildren()) do if t:IsA("Tool") then add("Na mao: " .. t.Name .. attrs(t)) end end end
add("")
add("--- LEADERSTATS ---")
local ls = player:FindFirstChild("leaderstats")
if ls then for _, v in ipairs(ls:GetDescendants()) do if v:IsA("ValueBase") then add(v:GetFullName() .. "=" .. tostring(v.Value)) end end
else add("sem leaderstats") end
add("")
add("--- SERVICOS: contagem de objetos ---")
for _, name in ipairs({"Workspace","ReplicatedStorage","StarterGui","StarterPack","Lighting","SoundService","Teams"}) do
	local ok, svc = pcall(function() return game:GetService(name) end)
	if ok and svc then add(name .. ": " .. #svc:GetDescendants() .. " objetos") end
end
add("")
add("--- ATRIBUTOS DO JOGO ---")
add("game" .. attrs(game))
add("workspace" .. attrs(workspace))
local texto = table.concat(out, "\n")
if writefile then pcall(writefile, "spider-analise.txt", texto) end
if setclipboard then pcall(setclipboard, texto) end
local gui = Instance.new("ScreenGui")
gui.Name = "SpiderAnalise"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")
local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(320, 54)
btn.Position = UDim2.new(0.5, -160, 0, 60)
btn.BackgroundColor3 = Color3.fromRGB(0, 140, 80)
btn.Text = "ANALISE COPIADA! Cola pra Muse"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 16
btn.TextColor3 = Color3.new(1, 1, 1)
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
btn.MouseButton1Click:Connect(function() gui:Destroy() end)
task.delay(8, function() if gui.Parent then gui:Destroy() end end)
print(texto)
