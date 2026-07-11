--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local UIBuilder = require(script.Parent:WaitForChild("UIBuilder"))

local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local FireWeapon = Remotes:WaitForChild("FireWeapon") :: RemoteFunction
local ReloadWeapon = Remotes:WaitForChild("ReloadWeapon") :: RemoteFunction
local PurchaseWeapon = Remotes:WaitForChild("PurchaseWeapon") :: RemoteFunction
local RequestState = Remotes:WaitForChild("RequestState") :: RemoteFunction
local StateChanged = Remotes:WaitForChild("StateChanged") :: RemoteEvent
local Notification = Remotes:WaitForChild("Notification") :: RemoteEvent

local ui = UIBuilder.Build()
local colors = UIBuilder.Colors

Notification.OnClientEvent:Connect(ui.PushNotification)

local currentPlayer: any = { Coins = 0, Weapon = "Pistol", Ammo = 12, Kills = 0, Deaths = 0, WaveSurvived = 0, Owned = {} }
local weapons: any = {}
local gameState: any = { State = "Waiting", Wave = 0, Remaining = 0, Timer = 0 }
local weaponButtons: {TextButton} = {}

local function applyPlayer(data: any)
	if not data then return end
	currentPlayer = data
	ui.CoinsLabel.Text = string.format("%d COINS", data.Coins)
	ui.KillsLabel.Text = string.format("%d KILLS", data.Kills)
	local config = weapons[data.Weapon]
	if config then
		ui.WeaponLabel.Text = string.upper(config.Name)
		ui.AmmoLabel.Text = string.format("%d / %d", data.Ammo, config.Magazine)
	end
end
local function applyGame(data: any)
	if not data then return end
	gameState = data
	ui.WaveLabel.Text = data.Wave > 0 and string.format("WAVE %02d  //  %s", data.Wave, string.upper(data.State)) or string.upper(data.State)
	ui.RemainingLabel.Text = string.format("%d INFECTED", data.Remaining)
	ui.TimerLabel.Text = data.Timer > 0 and string.format("00:%02d", data.Timer) or ""
	ui.Overlay.Visible = data.State == "Defeat"
end
local function rebuildShop()
	for _, button in weaponButtons do button:Destroy() end
	table.clear(weaponButtons)
	local keys = {}
	for key in weapons do table.insert(keys, key) end
	table.sort(keys, function(a, b) return weapons[a].Price < weapons[b].Price end)
	local reached = math.max(gameState.Wave, currentPlayer.WaveSurvived or 0)
	for _, key in keys do
		local config = weapons[key]
		local owned = currentPlayer.Owned and currentPlayer.Owned[key]
		local locked = not owned and reached < config.UnlockWave
		local status
		if currentPlayer.Weapon == key then status = "EQUIPPED"
		elseif owned then status = "OWNED — EQUIP"
		elseif locked then status = string.format("LOCKED — WAVE %d", config.UnlockWave)
		elseif config.Price == 0 then status = "ISSUED"
		else status = tostring(config.Price) .. " COINS" end
		local button = Instance.new("TextButton")
		button.Name = key; button.Size = UDim2.new(1, 0, 0, 76)
		button.BackgroundColor3 = colors.bg; button.TextColor3 = locked and colors.muted or colors.text
		button.Font = Enum.Font.GothamMedium; button.TextSize = 15; button.BorderSizePixel = 0
		button.Text = string.format("%s\nDMG %d%s  //  MAG %d  //  %s", string.upper(config.Name), config.Damage,
			config.Pellets > 1 and (" x" .. config.Pellets) or "", config.Magazine, status)
		local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 6); corner.Parent = button
		button.Parent = ui.Shop
		table.insert(weaponButtons, button)
		button.Activated:Connect(function()
			local result = PurchaseWeapon:InvokeServer(key)
			if result then
				if result.Message then ui.PushNotification(string.upper(result.Message)) end
				if result.Player then applyPlayer(result.Player) end
				rebuildShop()
			end
		end)
	end
end

local initial = RequestState:InvokeServer()
if initial then
	weapons = initial.Weapons
	applyPlayer(initial.Player); applyGame(initial.Game); rebuildShop()
end
StateChanged.OnClientEvent:Connect(function(payload)
	if payload.Player then applyPlayer(payload.Player) else applyGame(payload) end
end)
ui.CloseButton.Activated:Connect(function() ui.Shop.Visible = false end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.B then
		ui.Shop.Visible = not ui.Shop.Visible
		if ui.Shop.Visible then rebuildShop() end
	elseif input.KeyCode == Enum.KeyCode.R then
		ReloadWeapon:InvokeServer()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not ui.Shop.Visible then
		task.spawn(function()
			while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and not ui.Shop.Visible do
				local camera = workspace.CurrentCamera
				if not camera then break end
				local point = UserInputService:GetMouseLocation()
				local ray = camera:ViewportPointToRay(point.X, point.Y)
				local result = FireWeapon:InvokeServer(ray.Origin, ray.Direction)
				if result and result.Ammo then currentPlayer.Ammo = result.Ammo; applyPlayer(currentPlayer) end
				task.wait(0.04)
			end
		end)
	end
end)
RunService.RenderStepped:Connect(function()
	local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		local ratio = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
		ui.HealthFill.Size = UDim2.fromScale(ratio, 1)
		ui.HealthLabel.Text = string.format("HEALTH %d", math.ceil(humanoid.Health))
	end
end)
