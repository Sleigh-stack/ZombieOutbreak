--!strict
local PathfindingService = game:GetService("PathfindingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Config = require(ReplicatedStorage.Shared.GameConfig)

local ZombieAI = {}
local running: {[Model]: boolean} = {}

local function nearest(position: Vector3): (Humanoid?, BasePart?)
	local bestHumanoid, bestRoot, bestDistance = nil, nil, math.huge
	for _, player in Players:GetPlayers() do
		local character = player.Character; local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and root:IsA("BasePart") and humanoid.Health > 0 then
			local distance = (root.Position - position).Magnitude
			if distance < bestDistance then bestHumanoid, bestRoot, bestDistance = humanoid, root, distance end
		end
	end
	return bestHumanoid, bestRoot
end
function ZombieAI.Start(model: Model)
	if running[model] then return end; running[model] = true
	task.spawn(function()
		local humanoid = model:FindFirstChildOfClass("Humanoid"); local root = model.PrimaryPart; local lastAttack = 0
		while running[model] and model.Parent and humanoid and humanoid.Health > 0 and root do
			local targetHumanoid, targetRoot = nearest(root.Position)
			if targetHumanoid and targetRoot then
				local distance = (targetRoot.Position - root.Position).Magnitude
				if distance <= Config.AttackRange then
					humanoid:MoveTo(root.Position)
					if os.clock() - lastAttack >= Config.AttackCooldown then lastAttack = os.clock(); targetHumanoid:TakeDamage(model:GetAttribute("Damage") or 5) end
				else
					local path = PathfindingService:CreatePath({ AgentCanJump = true })
					local ok = pcall(function() path:ComputeAsync(root.Position, targetRoot.Position) end)
					if ok and path.Status == Enum.PathStatus.Success then
						local points = path:GetWaypoints(); local point = points[math.min(2, #points)]
						if point then if point.Action == Enum.PathWaypointAction.Jump then humanoid.Jump = true end; humanoid:MoveTo(point.Position) end
					else humanoid:MoveTo(targetRoot.Position) end
				end
			end
			task.wait(Config.PathRefresh)
		end
		running[model] = nil
	end)
end
function ZombieAI.Stop(model: Model) running[model] = nil end
return ZombieAI
