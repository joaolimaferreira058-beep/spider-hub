-- SPIDER RECORDER: grava seus golpes com tempo, ja vem ligado
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local log = {}
local t0 = tick()
local function stamp()
	return string.format("[%6.3fs]", tick() - t0)
end
local function add(msg)
	table.insert(log, stamp() .. " " .. msg)
end

add("RECORDER LIGADO - jogador " .. player.Name .. " (" .. player.UserId .. ")")

local gui = Instance.new("ScreenGui")
gui.Name = "SpiderRecorder"
gui.ResetOnSpawn = false
gui.Parent = (gethui and gethui()) or player:WaitForChild("PlayerGui")

local btn = Instance.new("TextButton", gui)
btn.Size = UDim2.fromOffset(220, 54)
btn.Position = UDim2.new(0.5, -110, 0, 70)
btn.BackgroundColor3 = Color3.fromRGB(200, 30, 45)
btn.Text = "GRAVANDO... toca pra parar"
btn.Font = Enum.Font.GothamBold
btn.TextSize = 15
btn.TextColor3 = Color3.fromRGB(255, 255, 255)
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)

local recording = true
local lastAttrs, lastAnims, lastState, lastHp = {}, {}, nil, nil
local hooked = {}

local function watchButtons()
	local pg = player:FindFirstChild("PlayerGui")
	local touch = pg and pg:FindFirstChild("CBG_Touch")
	if not touch then return end
	for _, name in ipairs({"PUNCH", "BLOCK", "DASH", "Move1", "Move2", "Move3", "Move4", "Ult"}) do
		local b = touch:FindFirstChild(name)
		if b and not hooked[b] then
			hooked[b] = true
			b.MouseButton1Down:Connect(function()
				if recording then add("TOQUE botao " .. name) end
			end)
		end
	end
end

local conn
conn = RunService.Heartbeat:Connect(function()
	if not recording then return end
	watchButtons()
	local char = player.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")

	for _, attr in ipairs({"LastMove", "LastMoveAt", "Blocking", "Down", "Dizzy", "Slammed", "StunUntil", "CombatUntil", "Piece", "UltOn"}) do
		local v = char:GetAttribute(attr)
		if lastAttrs[attr] ~= v then
			if lastAttrs[attr] ~= nil then
				add("ATRIBUTO " .. attr .. ": " .. tostring(lastAttrs[attr]) .. " -> " .. tostring(v))
			end
			lastAttrs[attr] = v
		end
	end

	if hum then
		local state = tostring(hum:GetState())
		if lastState and state ~= lastState then
			add("ESTADO " .. lastState .. " -> " .. state .. " | chao=" .. tostring(hum.FloorMaterial) .. " velY=" .. string.format("%.1f", root and root.AssemblyLinearVelocity.Y or 0))
		end
		lastState = state

		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			local now = {}
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				local id = track.Animation and track.Animation.AnimationId or "?"
				now[id] = track
				if not lastAnims[id] then
					add("ANIM comecou " .. id .. " nome=" .. track.Name .. " prioridade=" .. tostring(track.Priority))
				end
			end
			for id, track in pairs(lastAnims) do
				if not now[id] then
					add("ANIM parou " .. id .. " nome=" .. track.Name)
				end
			end
			lastAnims = now
		end
	end

	local dummies = workspace:FindFirstChild("Dummies")
	if dummies and root then
		local best, bestDist
		for _, m in ipairs(dummies:GetChildren()) do
			local r = m:FindFirstChild("HumanoidRootPart")
			if r then
				local d = (r.Position - root.Position).Magnitude
				if not bestDist or d < bestDist then best, bestDist = m, d end
			end
		end
		if best then
			local dh = best:FindFirstChildOfClass("Humanoid")
			if dh and lastHp and dh.Health ~= lastHp then
				add("DUMMY " .. best.Name .. " vida " .. lastHp .. " -> " .. dh.Health
					.. " dist=" .. string.format("%.1f", bestDist)
					.. " Down=" .. tostring(best:GetAttribute("Down"))
					.. " Slammed=" .. tostring(best:GetAttribute("Slammed"))
					.. " StunUntil=" .. tostring(best:GetAttribute("StunUntil"))
					.. " LastHitBy=" .. tostring(best:GetAttribute("LastHitBy")))
			end
			if dh then lastHp = dh.Health end
		end
	end
end)

btn.MouseButton1Click:Connect(function()
	if not recording then return end
	recording = false
	add("RECORDER PARADO")
	local text = table.concat(log, "\n")
	pcall(function() writefile("spider-gravacao.txt", text) end)
	if setclipboard then pcall(setclipboard, text) end
	btn.Text = "COPIADO! cola no chat"
	btn.BackgroundColor3 = Color3.fromRGB(0, 170, 95)
	task.wait(2)
	gui:Destroy()
	if conn then conn:Disconnect() end
end)

print("[SPIDER] recorder ligado")
