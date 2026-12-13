# Roblox-SurfaceGui-Sliders
An easy to use, lightweight module for handling Surface GUI sliders in Roblox. <br />
This module works for any SurfaceGui at any surface orientation, and supports SurfaceGuis on any `Enum.NormalId`. <br />
This module works with `AbsoluteSize` and `AbsolutePosition` properties to calculate moving parts, but uses the `Scale` values of `UDim2` for positioning and sizing. Any `Offset` values used will be lost, so do not use them with moving parts.<br />
Because it uses `AbsoluteSize` and `AbsolutePosition`, it ignores `AnchorPoint` and will work with any `AnchorPoint` values.<br />
This also does not work on GuiObjects that have had their `Rotation` Property changed from 0.<br />
<br />
For any reasonable implementation of a SurfaceGui draggable object, you should instead use [UIDragDetectors](https://create.roblox.com/docs/reference/engine/classes/UIDragDetector). 


# Setup
## Setup a SurfaceGui Slider
```lua
-- Localscript
local surfaceGuiSlider = require(path.to.module)

local part = Instance.new("Part",workspace)
part.Anchored = true
part.Size = Vector3.new(12, 5, 0.01)
part.Position = Vector3.new(0,5,0)

local surfaceGui = Instance.new("SurfaceGui",part)
surfaceGui.Face = Enum.NormalId.Front
local holderFrame = Instance.new("Frame",surfaceGui)
holderFrame.Size = UDim2.new(1,0,1,0)

local sliderBackground = Instance.new("Frame",holderFrame)
sliderBackground.Size = UDim2.new(0.375, 0, 0.1, 0)
sliderBackground.BackgroundColor3 = Color3.new(0,0,0)
sliderBackground.BorderSizePixel = 0
sliderBackground.Position = UDim2.new(0.475,0,0.5,0)

local sliderBar = Instance.new("Frame",sliderBackground)
sliderBar.Name = "Resize"
sliderBar.Size = UDim2.new(0, 0,1, 0)
sliderBar.BackgroundColor3 = Color3.new(1,1,1)
sliderBar.BorderSizePixel = 0

local sliderButton = Instance.new("TextButton",sliderBackground)
sliderButton.Name = "Drag"
sliderButton.Size = UDim2.new(0.05, 0,1, 0)

local slider = surfaceGuiSlider.new(part, sliderBackground, surfaceGui, function(percent) print(`Slider Percent: {percent}`) end, function(percent) print(`Slider Final Percent: {percent}`)end)
```

# Methods/Functions <br />

## surfaceGuiSlider.GetAbsolute2DMousePosition(surfaceGui, surface, mouseHit) <br />
Converts a 3D Mouse.Hit CFrame value into a 2D Vector2 Absolute Position on a SurfaceGui.  <br />
Takes 3 required positional arguments: <br />
- `surfaceGui` - The SurfaceGui Object you want to get the mouse's position on. <br />
- `surface` - The part the SurfaceGui is being rendered on.  <br />
- `mouseHit` - The CFrame returned from `mouse.Hit`. <br />

## surfaceGuiSlider.new(parentPart: BasePart, parentFrame: GuiObject, surfaceGui: SurfaceGui, onChanged:(percent: number) -> nil, callback:(percent: number) -> nil)
Creates a new SurfaceGui dragging handler. <br />
Takes 3 required positional arguments and two optional: <br />
- `parentPart: BasePart` - The part the SurfaceGui is being rendered on. <br />
- `parentFrame: GuiObject` - The background GuiObject for the Draggable button and the resizable bar. (See example) <br />
- `surfaceGui: SurfaceGui ` - The SurfaceGui Object. <br />
- `onChanged: function` (Optional) - A function that will be called on RenderStepped while dragging. <br />
- `callback: function` (Optional) - A function that is called when dragging has ended. <br />

## surfaceGuiSlider:SetPercentage(percentage: number)
Set the Slider Percentage. <br />
Takes 1 required positional argument: <br />
- `percentage: number` - The percentage to set the slider to (0 to 1). <br />

## surfaceGuiSlider:OnDrag()
Used internally to begin dragging. <br />

## surfaceGuiSlider:StopDrag()
Stops dragging. Used internally, however can be used to force a player to stop dragging a slider.

