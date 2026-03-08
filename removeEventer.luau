-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local ServerStorage = game:GetService("ServerStorage")
local StarterPack = game:GetService("StarterPack")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- GUI 생성
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RemoteEventsGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- 중앙 프레임
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0.6, 0, 0.4, 0)
frame.Position = UDim2.new(0.5, 0, 0.5, 0)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
frame.BorderSizePixel = 0
frame.Visible = true
frame.Parent = screenGui

-- X 버튼
local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.new(0.1, 0, 0.1, 0)
closeButton.Position = UDim2.new(0.9, 0, 0, 0)
closeButton.AnchorPoint = Vector2.new(0, 0)
closeButton.Text = "X"
closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.Parent = frame

closeButton.MouseButton1Click:Connect(function()
	frame.Visible = false
end)

-- ScrollFrame
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -10, 1, -40)
scrollFrame.Position = UDim2.new(0, 5, 0, 35)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness = 8
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.Parent = frame

local uiListLayout = Instance.new("UIListLayout")
uiListLayout.Padding = UDim.new(0, 5)
uiListLayout.SortOrder = Enum.SortOrder.LayoutOrder
uiListLayout.Parent = scrollFrame

-- 재귀적으로 RemoteEvent 찾기
local function findRemoteEvents(parent, results)
	for _, obj in ipairs(parent:GetChildren()) do
		if obj:IsA("RemoteEvent") then
			table.insert(results, obj)
		end
		if #obj:GetChildren() > 0 then
			findRemoteEvents(obj, results)
		end
	end
end

local remoteEvents = {}
local servicesToCheck = {ReplicatedStorage, Workspace, ServerStorage, StarterPack}
for _, service in ipairs(servicesToCheck) do
	findRemoteEvents(service, remoteEvents)
end

-- 경로 줄임 함수
local function shortenPath(obj)
	local path = {}
	local current = obj
	while current and current.Parent and current.Parent:IsA("Instance") do
		table.insert(path, 1, current.Name)
		current = current.Parent
	end
	-- path 첫번째부터 마지막 RemoteEvent까지
	if #path > 3 then
		local shortened = {}
		for i = 1, #path-1 do
			table.insert(shortened, path[i]:sub(1,1))
		end
		table.insert(shortened, path[#path]) -- 마지막 이름은 전체
		return table.concat(shortened, ".")
	else
		return table.concat(path, ".")
	end
end

-- RemoteEvent 나열
for _, event in ipairs(remoteEvents) do
	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1, -10, 0, 40)
	textLabel.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
	textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	textLabel.TextScaled = true
	textLabel.Text = shortenPath(event)
	textLabel.Parent = scrollFrame
end

-- CanvasSize 자동 조정
uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, uiListLayout.AbsoluteContentSize.Y + 5)
end)