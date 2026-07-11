--!strict
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Config = require(ReplicatedStorage.Shared.GameConfig)

local Spawner = {}
local rng = Random.new()

local function createPart(name: string, size: Vector3, color: Color3, position: Vector3): Part
	local part = Instance.new("Part")
	part.Name, part.Size, part.Color, part.Position = name, size, color, position
	part.Material = Enum.Material.Slate; part.TopSurface = Enum.SurfaceType.Smooth; part.BottomSurface = Enum.SurfaceType.Smooth
	return part
end
function Spawner.Spawn(kind: string, wave: number): Model?
	local definition = Config.Zombies[kind]; if not definition then return nil end
	local spawns = CollectionService:GetTagged("ZombieSpawn"); if #spawns == 0 then return nil end
	local spawnPart = spawns[rng:NextInteger(1, #spawns)] :: BasePart
	local scale = 1 + ((wave - 1) * Config.HealthScalePerWave)
	local model = Instance.new("Model"); model.Name = definition.Name
	local root = createPart("HumanoidRootPart", definition.Size, definition.Color, spawnPart.Position + Vector3.new(0, 3, 0))
	root.Parent = model
	local head = createPart("Head", Vector3.new(2, 2, 2), definition.Color, root.Position + Vector3.new(0, definition.Size.Y / 2 + 0.8, 0))
	head.CanCollide = false; head.Parent = model
	local weld = Instance.new("WeldConstraint"); weld.Part0, weld.Part1, weld.Parent = root, head, head
	local humanoid = Instance.new("Humanoid"); humanoid.MaxHealth = math.floor(definition.Health * scale); humanoid.Health = humanoid.MaxHealth
	humanoid.WalkSpeed = definition.Speed; humanoid.DisplayName = definition.Name; humanoid.Parent = model
	model.PrimaryPart = root; model:SetAttribute("ZombieType", kind); model:SetAttribute("Reward", definition.Reward)
	model:SetAttribute("Damage", math.floor(definition.Damage * (1 + ((wave - 1) * Config.DamageScalePerWave))))
	CollectionService:AddTag(model, "Zombie"); model.Parent = Workspace:WaitForChild("Zombies")
	root:SetNetworkOwner(nil)
	return model
end
return Spawner
