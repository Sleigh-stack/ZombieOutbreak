--!strict
-- Builds the entire in-game UI from Lua (no .rbxmx assets).
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local UIBuilder = {}

local colors = {
	bg = Color3.fromRGB(15, 17, 18), panel = Color3.fromRGB(28, 31, 32), text = Color3.fromRGB(235, 232, 222),
	muted = Color3.fromRGB(150, 148, 140), red = Color3.fromRGB(173, 48, 43), gold = Color3.fromRGB(222, 169, 65),
}
UIBuilder.Colors = colors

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
UIBuilder.Frame = frame
UIBuilder.Label = label

function UIBuilder.Build()
	local player = Players.LocalPlayer
	local playerGui = player:WaitForChild("PlayerGui")
	local existing = playerGui:FindFirstChild("MainUI")
	if existing then existing:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "MainUI"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
	gui.Parent = playerGui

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

	local ui = {
		Gui = gui, WaveLabel = waveLabel, RemainingLabel = remainingLabel, TimerLabel = timerLabel,
		HealthLabel = healthLabel, HealthFill = healthFill, CoinsLabel = coinsLabel, KillsLabel = killsLabel,
		WeaponLabel = weaponLabel, AmmoLabel = ammoLabel, Feed = feed, Overlay = overlay, Shop = shop, CloseButton = close,
	}

	function ui.PushNotification(text: string)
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

	return ui
end

return UIBuilder
