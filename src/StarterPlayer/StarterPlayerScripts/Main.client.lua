--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local FireWeapon = Remotes:WaitForChild("FireWeapon") :: RemoteFunction
local ReloadWeapon = Remotes:WaitForChild("ReloadWeapon") :: RemoteFunction
local PurchaseWeapon = Remotes:WaitForChild("PurchaseWeapon") :: RemoteFunction
local RequestState = Remotes:WaitForChild("RequestState") :: RemoteFunction
local StateChanged = Remotes:WaitForChild("StateChanged") :: RemoteEvent
local Notification = Remotes:WaitForChild("Notification") :: RemoteEvent

local colors = {
	bg = Color3.fromRGB(15, 17, 18), panel = Color3.fromRGB(28, 31, 32), text = Color3.fromRGB(235, 232, 222),
	muted = Color3.fromRGB(150, 148, 140), red = Color3.fromRGB(173, 48, 43), gold = Color3.fromRGB(222, 169, 65),
}
local gui = Instance.new("ScreenGui")
gui.Name = "MainUI"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function frame(name: string, size: UDim2, position: UDim2, parent: Instance): Frame
	local value = Instance.new("Frame")
	value.Name, value.Size, value.Position = name, size, position
	value.BackgroundColor3 = colors.panel; value.BackgroundTransparency = 0.08; value.BorderSizePixel = 0; value.Parent = parent
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 6); corner.Parent = value
	return value
end
local function label(name: string, text: string, size: UDim2, position: UDim2, parent: Instance, textSize: number): TextLabel
	local value = Instance.new("TextLabel")
	value.Name, value.Text, value.Size, value.Position = name, text, size, position
	value.BackgroundTransparency = 1; value.TextColor3 = colors.text
	value.Font = Enum.Font.GothamMedium; value.TextSize = textSize; value.TextXAlignment = Enum.TextXAlignment.Left; value.Parent = parent
	return value
end

-- Top bar
local top = frame("TopBar", UDim2.new(0, 560, 0, 58), UDim2.new(0.5, -280, 0, 18), gui)
local waveLabel = label("Wave", "WAITING", UDim2.new(0, 180, 1, 0), UDim2.new(0, 18, 0, 0), top, 20)
local remainingLabel = label("Remaining", "0 INFECTED", UDim2.new(0, 180, 1, 0), UDim2.new(0, 205, 0, 0), top, 15)
local timerLabel = label("Timer", "", UDim2.new(0, 140, 1, 0), UDim2.new(1, -158, 0, 0), top, 20)
timerLabel.TextXAlignment = Enum.TextXAlignment.Right

-- Stats panel
local stats = frame("Stats", UDim2.new(0, 280, 0, 94), UDim2.new(0, 22, 1, -116), gui)
local healthLabel = label("Health", "HEALTH 100", UDim2.new(1, -28, 0, 28), UDim2.new(0, 14, 0, 10), stats, 15)
local healthBack = frame("HealthBack", UDim2.new(1, -28, 0, 8), UDim2.new(0, 14, 0, 42), stats); healthBack.BackgroundColor3 = colors.bg
local healthFill = frame("HealthFill", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), healthBack); healthFill.BackgroundColor3 = colors.red
local coinsLabel = label("Coins", "0 COINS", UDim2.new(0.5, -14, 0, 26), UDim2.new(0, 14, 1, -32), stats, 14); coinsLabel.TextColor3 = colors.gold
local killsLabel = label("Kills", "0 KILLS", UDim2.new(0.5, -14, 0, 26), UDim2.new(0.5, 0, 1, -32), stats, 14)
killsLabel.TextXAlignment = Enum.TextXAlignment.Right

-- Weapon panel
local weapon = frame("Weapon", UDim2.new(0, 240, 0, 94), UDim2.new(1, -262, 1, -116), gui)
local weaponLabel = label("WeaponName", "RANGER", UDim2.new(1, -28, 0, 30), UDim2.new(0, 14, 0, 10), weapon, 15)
local ammoLabel = label("Ammo", "12 / 12", UDim2.new(1, -28, 0, 38), UDim2.new(0, 14, 0, 38), weapon, 28)
ammoLabel.TextXAlignment = Enum.TextXAlignment.Right
local hint = label("Hint", "[B] ARMORY   [R] RELOAD", UDim2.new(0, 310, 0, 30), UDim2.new(0.5, -155, 1, -44), gui, 13)
hint.TextXAlignment = Enum.TextXAlignment.Center; hint.TextColor3 = colors.muted
local crosshair = label("Crosshair", "+", UDim2.new(0, 30, 0, 30), UDim2.new(0.5, -15, 0.5, -15), gui, 24)
crosshair.TextXAlignment = Enum.TextXAlignment.Center

-- Notification feed
local feed = Instance.new("Frame")
feed.Name = "Feed"; feed.Size = UDim2.new(0, 420, 0, 200); feed.Position = UDim2.new(0.5, -210, 0, 88)
feed.BackgroundTransparency = 1; feed.Parent = gui
local feedLayout = Instance.new("UIListLayout")
feedLayout.Padding = UDim.new(0, 6); feedLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center; feedLayout.Parent = feed
local function pushNotification(text: string)
	local item = Instance.new("TextLabel")
	item.Size = UDim2.new(1, 0, 0, 30); item.BackgroundColor3 = colors.bg; item.BackgroundTransparency = 0.25
	item.Text = text; item.TextColor3 = colors.text; item.Font = Enum.Font.GothamBold; item.TextSize = 15; item.BorderSizePixel = 0
	local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 6); corner.Parent = item
	item.Parent = feed
	task.delay(3.5, function()
		if item.Parent then
			TweenService:Create(item, TweenInfo.new(0.4), { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
			task.delay(0.45, function() item:Destroy() end)
		end
	end)
end
Notification.OnClientEvent:Connect(pushNotification)

-- Defeat overlay
local overlay = frame("Defeat", UDim2.fromScale(1, 1), UDim2.fromScale(0, 0), gui)
overlay.BackgroundColor3 = colors.bg; overlay.BackgroundTransparency = 0.35; overlay.Visible = false
local overlayTitle = label("Title", "OVERRUN", UDim2.new(0, 400, 0, 70), UDim2.new(0.5, -200, 0.5, -70), overlay, 52)
overlayTitle.TextXAlignment = Enum.TextXAlignment.Center; overlayTitle.TextColor3 = colors.red; overlayTitle.Font = Enum.Font.GothamBlack
local overlaySub = label("Sub", "The town has fallen. Regrouping...", UDim2.new(0, 400, 0, 30), UDim2.new(0.5, -200, 0.5, 6), overlay, 17)
overlaySub.TextXAlignment = Enum.TextXAlignment.Center; overlaySub.TextColor3 = colors.muted

-- Armory
local shop = frame("Shop", UDim2.new(0, 560, 0, 520), UDim2.new(0.5, -280, 0.5, -260), gui); shop.Visible = false
label("Title", "ARMORY", UDim2.new(1, -40, 0, 46), UDim2.new(0, 20, 0, 10), shop, 26)
local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 40, 0, 40); close.Position = UDim2.new(1, -52, 0, 12)
close.Text = "X"; close.Font = Enum.Font.GothamBold; close.TextSize = 18
close.TextColor3 = colors.text; close.BackgroundColor3 = colors.red; close.Parent = shop
local list = Instance.new("UIListLayout"); list.Padding = UDim.new(0, 8); list.Parent = shop
local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 70); padding.PaddingLeft = UDim.new(0, 20); padding.PaddingRight = UDim.new(0, 20); padding.Parent = shop

local currentPlayer: any = { Coins = 0, Weapon = "Pistol", Ammo = 12, Kills = 0, Deaths = 0, WaveSurvived = 0, Owned = {} }
local weapons: any = {}
local gameState: any = { State = "Waiting", Wave = 0, Remaining = 0, Timer = 0 }
local weaponButtons: {TextButton} = {}

local function applyPlayer(data: any)
	if not data then return end
	currentPlayer = data
	coinsLabel.Text = string.format("%d COINS", data.Coins)
	killsLabel.Text = string.format("%d KILLS", data.Kills)
	local config = weapons[data.Weapon]
	if config then
		weaponLabel.Text = string.upper(config.Name)
		ammoLabel.Text = string.format("%d / %d", data.Ammo, config.Magazine)
	end
end
local function applyGame(data: any)
	if not data then return end
	gameState = data
	waveLabel.Text = data.Wave > 0 and string.format("WAVE %02d  //  %s", data.Wave, string.upper(data.State)) or string.upper(data.State)
	remainingLabel.Text = string.format("%d INFECTED", data.Remaining)
	timerLabel.Text = data.Timer > 0 and string.format("00:%02d", data.Timer) or ""
	overlay.Visible = data.State == "Defeat"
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
		button.Parent = shop
		table.insert(weaponButtons, button)
		button.Activated:Connect(function()
			local result = PurchaseWeapon:InvokeServer(key)
			if result then
				if result.Message then pushNotification(string.upper(result.Message)) end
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
close.Activated:Connect(function() shop.Visible = false end)

UserInputService.InputBegan:Connect(function(input, processed)
	if processed then return end
	if input.KeyCode == Enum.KeyCode.B then
		shop.Visible = not shop.Visible
		if shop.Visible then rebuildShop() end
	elseif input.KeyCode == Enum.KeyCode.R then
		ReloadWeapon:InvokeServer()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and not shop.Visible then
		task.spawn(function()
			while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) and not shop.Visible do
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
		healthFill.Size = UDim2.fromScale(ratio, 1)
		healthLabel.Text = string.format("HEALTH %d", math.ceil(humanoid.Health))
	end
end)
