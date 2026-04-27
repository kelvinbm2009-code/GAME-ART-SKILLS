--!strict
--[[
	UIKit — Tiny shared helpers for procedurally-built UI panels.

	Building screen-sized panels by hand for Inventory / Shop / Rebirth / Codes /
	Leaderboard would otherwise be hundreds of repeated lines. This consolidates:
		- Modal panel scaffolding (background overlay + centered card)
		- Title bar with close button
		- Generic primary/secondary buttons
		- Scrollable list builder
		- Pill / chip widgets
]]

local TweenService = game:GetService("TweenService")

local UIKit = {}

UIKit.colors = {
	bg = Color3.fromRGB(15, 15, 25),
	bgAccent = Color3.fromRGB(25, 25, 40),
	stroke = Color3.fromRGB(80, 80, 120),
	primary = Color3.fromRGB(120, 255, 140),
	danger = Color3.fromRGB(255, 100, 100),
	warn = Color3.fromRGB(255, 200, 60),
	gold = Color3.fromRGB(255, 220, 100),
	text = Color3.fromRGB(245, 245, 250),
	subtle = Color3.fromRGB(180, 180, 200),
}

function UIKit.corner(parent: Instance, radius: number?): UICorner
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

function UIKit.stroke(parent: Instance, color: Color3?, thickness: number?): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color or UIKit.colors.stroke
	s.Thickness = thickness or 2
	s.Parent = parent
	return s
end

function UIKit.padding(parent: Instance, all: number): UIPadding
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, all)
	p.PaddingBottom = UDim.new(0, all)
	p.PaddingLeft = UDim.new(0, all)
	p.PaddingRight = UDim.new(0, all)
	p.Parent = parent
	return p
end

function UIKit.modal(parentGui: ScreenGui, name: string, size: UDim2): (Frame, Frame)
	local existing = parentGui:FindFirstChild(name)
	if existing then
		existing:Destroy()
	end
	local overlay = Instance.new("Frame")
	overlay.Name = name
	overlay.Size = UDim2.fromScale(1, 1)
	overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	overlay.BackgroundTransparency = 0.5
	overlay.BorderSizePixel = 0
	overlay.Visible = false
	overlay.Parent = parentGui

	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = size
	panel.BackgroundColor3 = UIKit.colors.bg
	panel.BorderSizePixel = 0
	UIKit.corner(panel, 16)
	UIKit.stroke(panel, UIKit.colors.stroke, 2)
	panel.Parent = overlay

	-- close on overlay click outside panel
	overlay.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			-- Only close if click outside the panel
			local mousePos = input.Position
			local pos = panel.AbsolutePosition
			local sz = panel.AbsoluteSize
			if mousePos.X < pos.X or mousePos.X > pos.X + sz.X or mousePos.Y < pos.Y or mousePos.Y > pos.Y + sz.Y then
				overlay.Visible = false
			end
		end
	end)

	return overlay, panel
end

function UIKit.titleBar(panel: Frame, title: string, onClose: () -> ()?): Frame
	local bar = Instance.new("Frame")
	bar.Name = "Title"
	bar.Size = UDim2.new(1, 0, 0, 48)
	bar.BackgroundTransparency = 1
	bar.Parent = panel
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -64, 1, 0)
	lbl.Position = UDim2.new(0, 16, 0, 0)
	lbl.Font = Enum.Font.GothamBlack
	lbl.Text = title
	lbl.TextColor3 = UIKit.colors.gold
	lbl.TextSize = 22
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = bar
	local close = Instance.new("TextButton")
	close.AnchorPoint = Vector2.new(1, 0.5)
	close.Position = UDim2.new(1, -12, 0.5, 0)
	close.Size = UDim2.fromOffset(36, 36)
	close.BackgroundColor3 = UIKit.colors.danger
	close.AutoButtonColor = false
	close.Text = "X"
	close.Font = Enum.Font.GothamBlack
	close.TextColor3 = Color3.fromRGB(255, 255, 255)
	close.TextSize = 18
	UIKit.corner(close, 8)
	close.Parent = bar
	close.MouseButton1Click:Connect(function()
		if onClose then
			onClose()
		end
		local overlay = panel.Parent :: Frame?
		if overlay then
			overlay.Visible = false
		end
	end)
	return bar
end

function UIKit.button(parent: Instance, text: string, color: Color3?): TextButton
	local b = Instance.new("TextButton")
	b.AutoButtonColor = false
	b.BackgroundColor3 = color or UIKit.colors.primary
	b.Size = UDim2.new(0, 140, 0, 38)
	b.Text = text
	b.Font = Enum.Font.GothamBlack
	b.TextColor3 = Color3.fromRGB(20, 20, 30)
	b.TextSize = 16
	UIKit.corner(b, 10)
	b.Parent = parent
	b.MouseEnter:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0.15 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(b, TweenInfo.new(0.1), { BackgroundTransparency = 0 }):Play()
	end)
	return b
end

function UIKit.scrollList(parent: Instance, name: string?): ScrollingFrame
	local sf = Instance.new("ScrollingFrame")
	sf.Name = name or "List"
	sf.Size = UDim2.new(1, -16, 1, -64)
	sf.Position = UDim2.new(0, 8, 0, 56)
	sf.BackgroundTransparency = 1
	sf.BorderSizePixel = 0
	sf.ScrollBarThickness = 6
	sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.Parent = parent
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.Padding = UDim.new(0, 8)
	layout.Parent = sf
	UIKit.padding(sf, 8)
	return sf
end

function UIKit.label(parent: Instance, text: string, size: UDim2?, color: Color3?, font: Enum.Font?): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = size or UDim2.new(1, 0, 0, 24)
	l.Text = text
	l.TextColor3 = color or UIKit.colors.text
	l.TextStrokeTransparency = 0.5
	l.Font = font or Enum.Font.Gotham
	l.TextSize = 16
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = parent
	return l
end

return UIKit
