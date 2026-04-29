local HolographicEffect = {}
HolographicEffect.__index = HolographicEffect

--DEFAULTS--
local DEFAULTS = {
	textureId = "rbxassetid://130622521972130",
	color = Color3.fromRGB(100, 200, 255),
	scrollSpeed  = 0.8,
	glowMultiplier = 2,
	transparency = 0.85,
	texTransp = 0.25,
	tileU = 30,
	tileV = 30,
}

local FACES = {
	Enum.NormalId.Front,
	Enum.NormalId.Back,
	Enum.NormalId.Left,
	Enum.NormalId.Right,
	Enum.NormalId.Top,
	Enum.NormalId.Bottom,
}

function HolographicEffect.new(targetPart, config)
	assert(targetPart and targetPart:IsA("BasePart"), "HolographicEffect: targetPart deve ser uma BasePart")

	config = config or {}
	local self = setmetatable({}, HolographicEffect)

	self._part = targetPart
	self._textureId = config.textureId or DEFAULTS.textureId
	self._color = config.color or DEFAULTS.color
	self._scrollSpeed = config.scrollSpeed or DEFAULTS.scrollSpeed
	self._glowMult = config.glowMultiplier or DEFAULTS.glowMultiplier
	self._transp = config.transparency or DEFAULTS.transparency
	self._texTransp = config.texTransp or DEFAULTS.texTransp
	self._tileU = config.tileU or DEFAULTS.tileU
	self._tileV = config.tileV or DEFAULTS.tileV

	self._textures = {}
	self._thread = nil
	self._active = false

	self._originalTransp = targetPart.Transparency
	self._originalMaterial = targetPart.Material
	self._originalShadow = targetPart.CastShadow

	return self
end

function HolographicEffect:Play()
	if self._active then return end
	self._active = true

	local part = self._part

	part.Transparency = self._transp
	part.CastShadow = false

	local glowColor = Color3.new(
		self._color.R * self._glowMult,
		self._color.G * self._glowMult,
		self._color.B * self._glowMult
	)

	for _, face in FACES do
		local tex = Instance.new("Texture")
		tex.Face = face
		tex.Texture = self._textureId
		tex.StudsPerTileU = self._tileU
		tex.StudsPerTileV = self._tileV
		tex.Color3 = glowColor
		tex.Transparency = self._texTransp
		tex.OffsetStudsV = 0
		tex.Parent = part
		table.insert(self._textures, tex)
	end

	self._thread = task.spawn(function()
		while self._active do
			local dt = task.wait(0.016)
			for _, tex in self._textures do
				if tex and tex.Parent then
					tex.OffsetStudsV = tex.OffsetStudsV + self._scrollSpeed * dt
				end
			end
		end
	end)
end

function HolographicEffect:Stop()
	if not self._active then return end
	self._active = false

	for _, tex in self._textures do
		if tex and tex.Parent then
			tex:Destroy()
		end
	end
	self._textures = {}

	if self._part and self._part.Parent then
		self._part.Transparency = self._originalTransp
		self._part.Material = self._originalMaterial
		self._part.CastShadow = self._originalShadow
	end
end

function HolographicEffect:Destroy()
	self:Stop()
end

function HolographicEffect.applyToModel(model, config)
	local effects = {}
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local effect = HolographicEffect.new(part, config)
			effect:Play()
			table.insert(effects, effect)
		end
	end
	return effects
end

return HolographicEffect