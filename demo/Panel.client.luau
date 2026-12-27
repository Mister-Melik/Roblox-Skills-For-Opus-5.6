--!strict
local player = game:GetService("Players").LocalPlayer
local shared = game:GetService("ReplicatedStorage")
local pulse = shared:WaitForChild("Pulse") :: RemoteEvent
local grant = require(shared.Burst).new(36, 1)
local gui = Instance.new("ScreenGui")
gui.Name = "RelayPanel"
gui.ResetOnSpawn = false
gui.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
gui.Parent = player:WaitForChild("PlayerGui")
local bg = Color3.fromRGB(15, 28, 46)
local mint = Color3.fromRGB(95, 255, 206)
local function round(target: GuiObject)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = target
end
local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0)
panel.Position = UDim2.new(0.5, 0, 0, 8)
panel.Size = UDim2.new(1, -24, 0, 124)
panel.BackgroundColor3 = bg
panel.Parent = gui
round(panel)
local limit = Instance.new("UISizeConstraint")
limit.MaxSize = Vector2.new(410, 124)
limit.Parent = panel
local function layout()
	local compact = gui.AbsoluteSize.Y < 440 and gui.AbsoluteSize.X >= 540
	local anchor = if compact then 0 else 0.5
	panel.AnchorPoint = Vector2.new(anchor, 0)
	panel.Position = UDim2.new(anchor, if compact then 8 else 0, 0, 8)
	limit.MaxSize = Vector2.new(if compact then 234 else 410, 124)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local function label(y: number, size: number)
	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, -16, 0, 24)
	t.Position = UDim2.fromOffset(8, y)
	t.BackgroundTransparency = 1
	t.TextColor3 = Color3.fromRGB(223, 235, 248)
	t.Font = Enum.Font.GothamMedium
	t.TextSize = size
	t.Parent = panel
	return t
end
local balance = label(7, 17)
balance.Name = "Balance"
balance.Text = "0 charge    /    0 beacons"
local status = label(32, 14)
status.Name = "Status"
status.Text = "Pulse 3 times by the crystal"
local emit = Instance.new("ParticleEmitter")
emit.Enabled = false
emit.Color = ColorSequence.new(mint)
emit.Speed = NumberRange.new(4, 8)
emit.Lifetime = NumberRange.new(0.3, 0.65)
emit.SpreadAngle = Vector2.new(80, 80)
emit.Parent = workspace:WaitForChild("Signal")
local seq, pending = 0, false
local function button(id: string, text: string, x: number, tint: Color3)
	local b = Instance.new("TextButton")
	b.Name = id
	b.Text = text
	b.TextColor3 = bg
	b.Font = Enum.Font.GothamBold
	b.TextSize = 15
	b.Size = UDim2.new(0.5, -15, 0, 48)
	b.Position = UDim2.new(x, if x == 0 then 10 else 5, 0, 65)
	b.BackgroundColor3 = tint
	b.Parent = panel
	round(b)
	b.Activated:Connect(function()
		if pending then
			return
		end
		seq += 1
		pending = true
		local sent = seq
		status.Text = "Waiting for the relay…"
		pulse:FireServer(seq, id)
		task.delay(3, function()
			if pending and seq == sent then
				status.Text = "No reply. Check connection."
				pending = false
			end
		end)
	end)
end
button("pulse", "Pulse +6", 0, mint)
button("buy", "Beacon · 18", 0.5, Color3.fromRGB(255, 207, 118))
local messages: { [string]: string } = {
	ok = "Beacon secured",
	charged = "Pulse received",
	cooldown = "Wait a moment",
	capacity = "Beacon stack full",
	funds = "Need 18 charge",
	state = "Move closer to the crystal",
}
pulse.OnClientEvent:Connect(function(last: number, code: string, charge: number, count: number)
	if last < seq and code ~= "resync" then
		return
	end
	seq = last
	pending = false
	balance.Text = string.format("%d charge    /    %d %s", charge, count, if count == 1 then "beacon" else "beacons")
	status.Text = messages[code] or "Synced with relay"
	if code == "charged" or code == "ok" then
		emit:Emit(grant(os.clock(), if code == "ok" then 18 else 8))
	end
end)
