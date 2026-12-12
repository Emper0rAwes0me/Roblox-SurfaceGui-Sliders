local surfaceGuiSlider = {}
surfaceGuiSlider.__index = surfaceGuiSlider

local replicatedStorage = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local player = game:GetService("Players").LocalPlayer

local moduleStorage = replicatedStorage.Modules
local clientModules = moduleStorage.Client

local mouse = player:GetMouse()

function surfaceGuiSlider.GetAbsolute2DMousePosition(surfaceGui, surface, mouseHit)
	local surfaceSize = surface.Size
	local surfaceCFrame =surface.CFrame
	local guiSize = surfaceGui.AbsoluteSize
	local relativePosition = surfaceCFrame:PointToObjectSpace(mouseHit.Position)
	local relativeX, relativeY
	local face = surfaceGui.Face
	
	if face == Enum.NormalId.Front then
		relativeX, relativeY = relativePosition.X, relativePosition.Y
	elseif face == Enum.NormalId.Back then
		relativeX, relativeY = -relativePosition.X, relativePosition.Y
	elseif face == Enum.NormalId.Left then
		relativeX, relativeY = -relativePosition.Z, relativePosition.Y
	elseif face == Enum.NormalId.Right then
		relativeX, relativeY = relativePosition.Z, relativePosition.Y
	elseif face == Enum.NormalId.Top then
		relativeX, relativeY = relativePosition.Z, relativePosition.X
	elseif face == Enum.NormalId.Bottom then
		relativeX, relativeY = -relativePosition.Z, relativePosition.X
	end

	local scaleX = (((surfaceSize.X / 2) - relativeX) / surfaceSize.X)
	local scaleY = (((surfaceSize.Y / 2) - relativeY) / surfaceSize.Y)
	local absoluteX = scaleX * guiSize.X
	local absoluteY = scaleY * guiSize.Y

	return Vector2.new(absoluteX, absoluteY)
end

function surfaceGuiSlider:OnDrag()
	if not self.draggingConnection then
		self.draggingConnection = runService.RenderStepped:Connect(function()
			local mouseHit = mouse.Hit
			if mouse.Target == self.surface then
				local absolutePos = self.GetAbsolute2DMousePosition(self.gui, self.surface, mouseHit)
				local parentAbsolutePos = self.frame.AbsolutePosition
				local parentAbsoluteSize = self.frame.AbsoluteSize
				local dragUpperBound = (parentAbsolutePos.X + parentAbsoluteSize.X) + (self.dragButton.AbsoluteSize.X / 2)
				local dragLowerBound = parentAbsolutePos.X - parentAbsoluteSize.X
				local dragXPosition = math.clamp(absolutePos.X, dragLowerBound, dragUpperBound)
				local dragAbsolutePosition = Vector2.new(dragXPosition - self.dragButton.AbsoluteSize.X / 2, parentAbsolutePos.Y)
				local dragScalePosition = (dragAbsolutePosition - parentAbsolutePos) / parentAbsoluteSize
				local dragScalePositionX = math.clamp(dragScalePosition.X, 0, 1)
				self.dragButton.Position = UDim2.new(dragScalePositionX, 0, self.dragButton.Position.Y.Scale, 0)
				self.resizeFrame.Size = UDim2.new(dragScalePositionX, 0, self.frame.Size.Y.Scale, 0)
				if self.onChanged then
					self.onChanged(dragScalePositionX)
				end
			else
				self:StopDrag()
			end
		end)
	end
end

function surfaceGuiSlider:StopDrag()
	if self.draggingConnection then
		self.draggingConnection:Disconnect()
		self.draggingConnection = nil
		if self.callback then
			self.callback(self.resizeFrame.Size.X.Scale)
		end
	end
end

function surfaceGuiSlider:SetPercentage(percent: number)
	percent = math.clamp(percent, 0, 1)
	self.dragButton.Position = UDim2.new(percent, 0, self.dragButton.Position.Y.Scale, 0)
	self.resizeFrame.Size = UDim2.new(percent, 0, self.resizeFrame.Size.Y.Scale, 0)
end

function surfaceGuiSlider.new(parentPart: BasePart, parentFrame: GuiObject, surfaceGui: SurfaceGui, onChanged:(percent: number) -> nil, callback:(percent: number) -> nil)
	if not parentPart then
		warn("The adornee (parentPart) of the SurfaceGui is required.")
		return
	end
	
	if not parentFrame or not surfaceGui then
		warn("No GUI objects were given.")
	end
	
	local self = setmetatable({
		gui = surfaceGui,
		frame = parentFrame,
		surface = parentPart,
		dragButton = parentFrame.Drag,
		resizeFrame = parentFrame.Resize,
		callback = callback,
		onChanged = onChanged,
		dragging = false,
		draggingConnection = nil,
	}, surfaceGuiSlider)
	
	local connections = {}
	connections.c1 = self.dragButton.MouseButton1Down:Connect(function()
		self:OnDrag()
	end)
	
	connections.c2 = self.dragButton.MouseButton1Up:Connect(function()
		self:StopDrag()
	end)
	
	connections.c3 = mouse.Button1Up:Connect(function()
		self:StopDrag()
	end)
	
	connections.c4 = parentPart.Destroying:Connect(function()
		self.callback = nil
		self:StopDrag()
		for _,connection in connections do
			connection:Disconnect()
		end
	end)

	return self
end

return surfaceGuiSlider
