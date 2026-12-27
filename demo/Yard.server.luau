--!strict
-- Disposable training island. One command stream per player, no DataStores.
local Players = game:GetService("Players")
local Pulse = game:GetService("ReplicatedStorage").Pulse
local Strike = require(script.Parent.Strike)
local Inventory = require(script.Parent.Inventory)

local function block(name: string, at: Vector3, size: Vector3, color: Color3, material: Enum.Material)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.Position = at
	part.Color = color
	part.Material = material
	part.Parent = workspace
	return part
end
local dark = Color3.fromRGB(27, 44, 63)
local glow = Color3.fromRGB(61, 255, 204)
block("Deck", Vector3.new(0, -1, 0), Vector3.new(34, 2, 34), dark, Enum.Material.Slate)
local stand = block("Relay", Vector3.new(0, 0.7, -2), Vector3.new(4, 1.4, 4), dark, Enum.Material.Metal)
local core = block("Signal", Vector3.new(0, 3.7, -2), Vector3.one * 2.1, glow, Enum.Material.Neon)
core.Orientation = Vector3.new(35, 45, 0)
for index = 1, 12 do
	local frame = CFrame.Angles(0, index * math.pi / 6, 0) * CFrame.new(0, 0.04, -13)
	local mark = block("Marker", frame.Position, Vector3.new(2, 0.08, 0.35), glow, Enum.Material.Neon)
	mark.CFrame = frame
	mark.CanCollide = false
end

type Session = { guard: Strike.State, profile: Inventory.Profile }
local sessions: { [Player]: Session } = {}
local function connect(player: Player)
	if sessions[player] then
		return
	end
	sessions[player] = { guard = Strike.new(os.clock()), profile = { coins = 0, last = 0, items = {}, version = 1 } }
	player:SetAttribute("Charge", 0)
	player:SetAttribute("Beacons", 0)
end
Players.PlayerAdded:Connect(connect)
Players.PlayerRemoving:Connect(function(player)
	sessions[player] = nil
end)
for _, player in Players:GetPlayers() do
	connect(player)
end

Pulse.OnServerEvent:Connect(function(player: Player, seq: unknown, action: unknown)
	local s = sessions[player]
	if not s then
		return
	end
	local rig = player.Character
	local root = if rig then rig:FindFirstChild("HumanoidRootPart") else nil
	local body = if rig then rig:FindFirstChildOfClass("Humanoid") else nil
	local nearby = body ~= nil
		and body.Health > 0
		and root ~= nil
		and root:IsA("BasePart")
		and (root.Position - stand.Position).Magnitude <= 13
	local code = Strike.begin(s.guard, os.clock(), seq, nearby and (action == "pulse" or action == "buy"))
	if code == "rate" then
		return
	end
	if code == "swing" then
		local p = s.profile
		if action == "pulse" then
			p.coins = math.min(99, p.coins + 6)
			code = "charged"
		else
			s.profile, code = Inventory.buy(p, { seq = p.last + 1, item = "beacon", amount = 1 })
		end
		player:SetAttribute("Charge", s.profile.coins)
		player:SetAttribute("Beacons", s.profile.items.beacon or 0)
	end
	Pulse:FireClient(player, s.guard.last, code, s.profile.coins, s.profile.items.beacon or 0)
end)
