--!strict
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local playerGui = player:WaitForChild("PlayerGui")

-- destroy any previous small GUI so we recreate the full one
local old = playerGui:FindFirstChild("CustomGUI")
if old then
	old:Destroy()
end

local GC = getconnections or get_signal_cons
if GC then
	for i,v in pairs(GC(Players.LocalPlayer.Idled)) do
		if v["Disable"] then
			v["Disable"](v)
		elseif v["Disconnect"] then
			v["Disconnect"](v)
		end
	end
else
	local VirtualUser = cloneref(game:GetService("VirtualUser"))
	Players.LocalPlayer.Idled:Connect(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end


-- === persistent settings stored globally for re-exec persistence in-session ===
_G.PlayerSettings = _G.PlayerSettings or {
	walkEnabled = false,
	walkSpeed = 300,

	flyjumpActionsEnabled = false,
	AimbotActionsEnabled = false,

	noclipEnabled = false
}

-- === cleanup for re-execution ===
if _G.PlayerLoops then
	if _G.PlayerLoops.RenderConn then _G.PlayerLoops.RenderConn:Disconnect() end
	if _G.PlayerLoops.NoclipConn then _G.PlayerLoops.NoclipConn:Disconnect() end
end
_G.PlayerLoops = {}

-- === GUI creation ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CustomGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = playerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 0, 300)
MainFrame.Position = UDim2.new(0.68, 0, 0.45, 0)
MainFrame.AnchorPoint = Vector2.new(0, 0.5)
MainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

-- Add UICorner for rounded corners
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10) -- Adjust the second value (pixel offset) to change the roundness
Corner.Parent = MainFrame

-- Title bar (Keeping your custom size: 60px tall)
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 60)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(40,40,40)
TitleBar.Parent = MainFrame

local TitleText = Instance.new("TextLabel")
TitleText.Text = "Tomatoes"
TitleText.Size = UDim2.new(0, 0, -1, 0)
TitleText.BackgroundTransparency = 1
TitleText.TextColor3 = Color3.fromRGB(255,255,255)
TitleText.Font = Enum.Font.SourceSansBold
TitleText.TextSize = 18
TitleText.Position = UDim2.new(0.5, 0, 0, 40)
TitleText.Parent = TitleBar
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = TitleBar

-- Close button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0,25,0,25)
CloseBtn.Position = UDim2.new(1, -30, 0, 3)
CloseBtn.Text = "X"
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 16
CloseBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
CloseBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
CloseBtn.Parent = TitleBar
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 100)
Corner.Parent = CloseBtn
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

---- Minimize button
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0,25,0,25)
MinBtn.Position = UDim2.new(1, -60, 0, 3)
MinBtn.Text = "-"
MinBtn.Font = Enum.Font.SourceSansBold
MinBtn.TextSize = 30
MinBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 0)
MinBtn.Parent = TitleBar
local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 100)
Corner.Parent = MinBtn

-- Minimize logic
MinBtn.MouseButton1Click:Connect(function()
    -- FIX: Toggles the visibility of the entire MainFrame (Minimize/Restore).
    MainFrame.Visible = not MainFrame.Visible
end)
-- === Keybind Logic (Control Key to Toggle GUI) ===
UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    -- Ignore input if it was processed by Roblox (like typing in a chat box)
    if gameProcessedEvent then return end

    -- Check if the pressed key is the Left Control or Right Control key
    if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
        -- Toggle the visibility of the MainFrame
        MainFrame.Visible = not MainFrame.Visible
    end
end)

-- Tabs
local TabFrame = Instance.new("Frame")
TabFrame.Size = UDim2.new(0.75, 0, 0, 25)
TabFrame.Position = UDim2.new(0, 3, 0, 30)
TabFrame.BackgroundTransparency = 1
TabFrame.Parent = MainFrame

-- *** THE FIX ***
local TabListLayout = Instance.new("UIListLayout")
TabListLayout.FillDirection = Enum.FillDirection.Horizontal
TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
TabListLayout.Parent = TabFrame
-- ***************

local ButtonWidth = 0.33 -- 1 / 3 = 0.3333...

local PlayerTab = Instance.new("TextButton")
PlayerTab.Size = UDim2.new(ButtonWidth, 0, 1, 0)
PlayerTab.Text = "Player"
PlayerTab.BackgroundColor3 = Color3.fromRGB(70,70,70)
PlayerTab.AutoButtonColor = false
PlayerTab.TextColor3 = Color3.new(1,1,1)
PlayerTab.Parent = TabFrame
local Corner1 = Instance.new("UICorner")
Corner1.CornerRadius = UDim.new(0, 5) -- Reduced radius for better fit
Corner1.Parent = PlayerTab

local TargetTab = Instance.new("TextButton")
TargetTab.Size = UDim2.new(ButtonWidth, 0, 1, 0)
TargetTab.Text = "Target"
TargetTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
TargetTab.AutoButtonColor = false
TargetTab.BackgroundTransparency = 1
TargetTab.TextColor3 = Color3.new(1,1,1)
TargetTab.Parent = TabFrame
local Corner2 = Instance.new("UICorner")
Corner2.CornerRadius = UDim.new(0, 5)
Corner2.Parent = TargetTab

local CombatTab = Instance.new("TextButton")
CombatTab.Size = UDim2.new(ButtonWidth, 0, 1, 0)
CombatTab.Text = "Combat"
CombatTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
CombatTab.AutoButtonColor = false
CombatTab.BackgroundTransparency = 1
CombatTab.TextColor3 = Color3.new(1,1,1)
CombatTab.Parent = TabFrame
local Corner3 = Instance.new("UICorner")
Corner3.CornerRadius = UDim.new(0, 5)
Corner3.Parent = CombatTab

-- Frames (These positions look correct, assuming TitleBar is 60px)
local PlayerFrame = Instance.new("ScrollingFrame")
PlayerFrame.Size = UDim2.new(1, 0, 1, -85)
PlayerFrame.Position = UDim2.new(0, 0, 0, 60)
PlayerFrame.BackgroundTransparency = 1
PlayerFrame.Parent = MainFrame
PlayerFrame.CanvasSize = UDim2.new( 0, 0, 0, 310)

local TargetFrame = Instance.new("ScrollingFrame")
TargetFrame.Size = PlayerFrame.Size
TargetFrame.Position = PlayerFrame.Position
TargetFrame.BackgroundTransparency = 1
TargetFrame.Visible = false
TargetFrame.Parent = MainFrame
TargetFrame.CanvasSize = UDim2.new( 0, 0, 0, 10)

local CombatFrame = Instance.new("ScrollingFrame")
CombatFrame.Size = TargetFrame.Size
CombatFrame.Position = TargetFrame.Position
CombatFrame.BackgroundTransparency = 1
CombatFrame.Visible = false
CombatFrame.Parent = MainFrame
CombatFrame.CanvasSize = UDim2.new( 0, 0, 0, 50)

-- Tab logic
PlayerTab.MouseButton1Click:Connect(function()
    PlayerFrame.Visible = true
    TargetFrame.Visible = false
    CombatFrame.Visible = false
    PlayerTab.BackgroundColor3 = Color3.fromRGB(70,70,70)
    PlayerTab.BackgroundTransparency = 0
    TargetTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
    TargetTab.BackgroundTransparency = 1
    CombatTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
    CombatTab.BackgroundTransparency = 1
end)
TargetTab.MouseButton1Click:Connect(function()
    PlayerFrame.Visible = false
    TargetFrame.Visible = true
    CombatFrame.Visible = false
    PlayerTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
    PlayerTab.BackgroundTransparency = 1
    TargetTab.BackgroundColor3 = Color3.fromRGB(70,70,70)
    TargetTab.BackgroundTransparency = 0
    CombatTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
    CombatTab.BackgroundTransparency = 1
end)
CombatTab.MouseButton1Click:Connect(function()
    PlayerFrame.Visible = false
    TargetFrame.Visible = false
    CombatFrame.Visible = true
    PlayerTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
    PlayerTab.BackgroundTransparency = 1
    TargetTab.BackgroundColor3 = Color3.fromRGB(40,40,40)
    TargetTab.BackgroundTransparency = 1
    CombatTab.BackgroundColor3 = Color3.fromRGB(70,70,70)
    CombatTab.BackgroundTransparency = 0
end)

-- Drag
local dragging = false
local dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		dragging = true
		dragStart = input.Position
		startPos = MainFrame.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
		local delta = input.Position - dragStart
		MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- === PLAYER MENU ===
local function makeLabel(text, y)
	local l = Instance.new("TextLabel")
	l.Text = text
	l.Size = UDim2.new(0,120,0,30)
	l.Position = UDim2.new(0,10,0,y)
	l.BackgroundTransparency = 1
	l.TextColor3 = Color3.new(1,1,1)
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = PlayerFrame
	return l
end

-- WalkSpeed
local walkBox = Instance.new("TextBox")
walkBox.Size = UDim2.new(0,60,0,30)
walkBox.Position = UDim2.new(0,220,0,10)
walkBox.Text = tostring(_G.PlayerSettings.walkSpeed)
walkBox.ClearTextOnFocus = false
walkBox.BackgroundColor3 = Color3.fromRGB(60,60,60)
walkBox.TextColor3 = Color3.new(1,1,1)
walkBox.Parent = PlayerFrame

local walkToggle = Instance.new("TextButton")
walkToggle.Size = UDim2.new(0,100,0,30)
walkToggle.Position = UDim2.new(0,10,0,10)
walkToggle.Text = _G.PlayerSettings.walkEnabled and "WalkSpeed: ON" or "WalkSpeed: OFF"
walkToggle.BackgroundColor3 = _G.PlayerSettings.walkEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
walkToggle.TextColor3 = Color3.new(1,1,1)
walkToggle.Parent = PlayerFrame


-- === GUI Interactions ===
walkToggle.MouseButton1Click:Connect(function()
	_G.PlayerSettings.walkEnabled = not _G.PlayerSettings.walkEnabled
	walkToggle.Text = _G.PlayerSettings.walkEnabled and "WalkSpeed: ON" or "WalkSpeed: OFF"
	walkToggle.BackgroundColor3 = _G.PlayerSettings.walkEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
	if not _G.PlayerSettings.walkEnabled then
		player.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
	end

end)
walkBox.FocusLost:Connect(function()
	local v = tonumber(walkBox.Text) or 300
	_G.PlayerSettings.walkSpeed = v
end)


-- --- CORE VARIABLES ---
local grabLoopConnection = nil 
local SelectedTargets = {} -- Store multiple selected players

local BUTTONS_Y = 40 + 180 + 10 

-- --- TARGET MENU GUI ---
local TargetNameLabel = makeLabel("Targets: None", 10, TargetFrame)
TargetNameLabel.Parent = TargetFrame

-- Player List Scrolling Frame
local PlayerListFrame = Instance.new("Frame")
PlayerListFrame.Name = "PlayerListFrame"
PlayerListFrame.Size = UDim2.new(1, -20, 0, 180)
PlayerListFrame.Position = UDim2.new(0, 10, 0, 40)
PlayerListFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
PlayerListFrame.Parent = TargetFrame

-- List Layout for automatic positioning
local ListLayout = Instance.new("UIListLayout")
ListLayout.FillDirection = Enum.FillDirection.Vertical
ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
ListLayout.Padding = UDim.new(0, 2)
ListLayout.Parent = PlayerListFrame


-- ⭐ NEW SELECT ALL BUTTON UI ⭐
local SelectAllBtn = Instance.new("TextButton")
SelectAllBtn.Size = UDim2.new(1, -20, 0, 30)
SelectAllBtn.Position = UDim2.new(0, 10, 0, BUTTONS_Y + 30) 
SelectAllBtn.Text = "SELECT ALL"
SelectAllBtn.Font = Enum.Font.SourceSansBold
SelectAllBtn.TextSize = 16
SelectAllBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
SelectAllBtn.TextColor3 = Color3.new(1, 1, 1)
SelectAllBtn.Parent = TargetFrame

-- ⭐ NEW kill BUTTON UI ⭐
local KillTargetBtn = Instance.new("TextButton")
KillTargetBtn.Size = UDim2.new(1, -20, 0, 30)
KillTargetBtn.Position = UDim2.new(0, 10, 0, BUTTONS_Y + 60) 
KillTargetBtn.Text = "KILL (First) TARGET: OFF"
KillTargetBtn.Font = Enum.Font.SourceSansBold
KillTargetBtn.TextSize = 16
KillTargetBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
KillTargetBtn.TextColor3 = Color3.new(1, 1, 1)
KillTargetBtn.Parent = TargetFrame


-- ⭐ NEW TELEPORT LOGIC ⭐
local function KillTarget()
    if #SelectedTargets == 0 then
        warn("No target selected to teleport to.")
        return
    end

    local targetPlayer = SelectedTargets[1] -- Teleport to the first player in the list
    local targetChar = targetPlayer.Character
    
    if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
        local myChar = player.Character
        local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")

        if myHRP then
            local targetHRP = targetChar.HumanoidRootPart
            local targetPosition = targetHRP.CFrame.Position
            myHRP.CFrame = CFrame.new(targetPosition) * CFrame.new(0, 3, 3)
        end
    end
end

KillTargetBtn.MouseButton1Click:Connect(function()
	killtargetEnabled = not killtargetEnabled
	KillTargetBtn.Text = killtargetEnabled and "KILL (First) TARGET: ON" or "KILL (First) TARGET: OFF"
	KillTargetBtn.BackgroundColor3 = killtargetEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)

    if killtargetEnabled then
        workspace.Gravity = 0
    else
        workspace.Gravity = 196.2
    end
	while killtargetEnabled do
        KillTarget()
        wait(0.01)
    end
end)


-- ⭐ CONNECT THE BUTTON ⭐
KillTargetBtn.MouseButton1Click:Connect(KillTarget)



-- ⭐ NEW TELEPORT BUTTON UI ⭐
local TeleportBtn = Instance.new("TextButton")
TeleportBtn.Size = UDim2.new(1, -20, 0, 30)
TeleportBtn.Position = UDim2.new(0, 10, 0, BUTTONS_Y) 
TeleportBtn.Text = "Teleport to (First) TARGET"
TeleportBtn.Font = Enum.Font.SourceSansBold
TeleportBtn.TextSize = 16
TeleportBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
TeleportBtn.TextColor3 = Color3.new(1, 1, 1)
TeleportBtn.Parent = TargetFrame

-- ⭐ NEW TELEPORT LOGIC ⭐
local function teleportToTargets()
    if #SelectedTargets == 0 then
        warn("No target selected to teleport to.")
        return
    end

    local targetPlayer = SelectedTargets[1] -- Teleport to the first player in the list
    local targetChar = targetPlayer.Character
    
    if targetChar and targetChar:FindFirstChild("HumanoidRootPart") then
        local myChar = player.Character
        local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
        
        if myHRP then
            local targetHRP = targetChar.HumanoidRootPart
            local targetPosition = targetHRP.CFrame.Position

            myHRP.CFrame = CFrame.new(targetPosition) * CFrame.new(0, 5, 0) 
        end
    end
end

-- ⭐ CONNECT THE BUTTON ⭐
TeleportBtn.MouseButton1Click:Connect(teleportToTargets)


-- --- TARGET SELECTION LOGIC (PLAYER BUTTONS) ---
local function isSelected(playerObject)
    return table.find(SelectedTargets, playerObject) ~= nil
end

local function toggleTarget(playerObject)
    local indexToRemove = table.find(SelectedTargets, playerObject)

    if indexToRemove then
        -- DESELECT: Remove from table
        table.remove(SelectedTargets, indexToRemove)
    else
        -- SELECT: Add to table
        table.insert(SelectedTargets, playerObject)
    end
    
    TargetNameLabel.Text = "Targets: " .. #SelectedTargets
    
end

local function createPlayerButton(targetPlayer, index)
    local btn = Instance.new("TextButton")
    btn.Name = targetPlayer.Name

    
    local plr = game.Players.LocalPlayer
    if plr:IsFriendsWith(targetPlayer.UserId) then
        btn.Text = "🚨 " .. targetPlayer.Name .. " 🚨"
    else
        btn.Text = targetPlayer.Name
    end

    
    btn.Size = UDim2.new(1, 0, 0, 20)
    btn.BackgroundTransparency = 0
    
    -- CRITICAL FIX: Ensure the button's initial color reflects the *current* table state
    local isCurrentlySelected = isSelected(targetPlayer)
    btn.BackgroundColor3 = isCurrentlySelected and Color3.fromRGB(0, 100, 200) or Color3.fromRGB(60, 60, 60)

    
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSans
    btn.TextSize = 14
    btn.Parent = PlayerListFrame

    btn.MouseButton1Click:Connect(function()
        toggleTarget(targetPlayer)
        local isNowSelected = isSelected(targetPlayer)
        btn.BackgroundColor3 = isNowSelected and Color3.fromRGB(0, 100, 200) or Color3.fromRGB(60, 60, 60)
    end)
end

local function refreshPlayerList()
    -- Clear old buttons
    for _, child in ipairs(PlayerListFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    local yOffset = 0
    for i, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            createPlayerButton(p, i)
            yOffset = yOffset + 22
        end
    end
    --PlayerListFrame.CanvasSize = UDim2.new(0, 0, 0, yOffset)
    PlayerListFrame.Size = UDim2.new(1, -20, 0, yOffset)
    TeleportBtn.Position = UDim2.new(0, 10, 0, yOffset + 50)
    SelectAllBtn.Position = UDim2.new(0, 10, 0, yOffset + 80)
	TargetFrame.CanvasSize = UDim2.new( 0, 0, 0, yOffset + 140)

    KillTargetBtn.Position = UDim2.new(0, 10, 0, yOffset + 110) 
end

refreshPlayerList()




-- --- SELECT ALL LOGIC ---
local function toggleSelectAll()
    isSelectAllActive = not isSelectAllActive

    if isSelectAllActive then
        -- SELECT ALL: Clear current list and add ALL players
        SelectedTargets = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                table.insert(SelectedTargets, p)
            end
        end
        
        SelectAllBtn.Text = "DESELECT ALL"
        SelectAllBtn.BackgroundColor3 = Color3.fromRGB(255, 0, 0) -- Red to show it's active

    else
        -- DESELECT ALL: Clear the list
        SelectedTargets = {}
        
        SelectAllBtn.Text = "SELECT ALL"
        SelectAllBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255) -- Back to blue
        
        if grabLoopConnection ~= nil then
            TargetNameLabel.Text = "Targets: 0"
        end
    end

    -- Refresh the list to update button colors
    refreshPlayerList()

end

-- ⭐ CONNECT THE SELECT ALL BUTTON ⭐
SelectAllBtn.MouseButton1Click:Connect(toggleSelectAll)

-- --- EVENT-BASED REFRESH LOGIC (THE FIX!) ---
local char = player.Character
function getRoot(char)
	local rootPart = char:FindFirstChild('HumanoidRootPart') or char:FindFirstChild('Torso') or char:FindFirstChild('UpperTorso')
	return rootPart
end
Players.PlayerAdded:Connect(function(newPlayer)
    if isSelectAllActive then
        repeat wait(1) until newPlayer.Character and getRoot(newPlayer.Character)
        if table.find(SelectedTargets, newPlayer) == nil then
            table.insert(SelectedTargets, newPlayer)
        end

        if grabLoopConnection == nil then
            startBodyGrab() -- Start the loop, now guaranteed to have character parts
        end
    end
    
    -- Rebuild the UI to display the new player and their selection status
    refreshPlayerList() 

    
end)


-- Refresh the list when a player leaves
Players.PlayerRemoving:Connect(function(targetPlayer)
    local indexToRemove = table.find(SelectedTargets, targetPlayer)
    if indexToRemove then
        table.remove(SelectedTargets, indexToRemove)
    end
    
    refreshPlayerList()
end)


-- Noclip
local noclipToggle = Instance.new("TextButton")
noclipToggle.Size = UDim2.new(0,100,0,30)
noclipToggle.Position = UDim2.new(0,10,0,124)
noclipToggle.Text = _G.PlayerSettings.noclipEnabled and "Noclip: ON" or "Noclip: OFF"
noclipToggle.BackgroundColor3 = _G.PlayerSettings.noclipEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
noclipToggle.TextColor3 = Color3.new(1,1,1)
noclipToggle.Parent = PlayerFrame

noclipToggle.MouseButton1Click:Connect(function()
	_G.PlayerSettings.noclipEnabled = not _G.PlayerSettings.noclipEnabled
	noclipToggle.Text = _G.PlayerSettings.noclipEnabled and "Noclip: ON" or "Noclip: OFF"
	noclipToggle.BackgroundColor3 = _G.PlayerSettings.noclipEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
	setNoClip(_G.PlayerSettings.noclipEnabled)
end)

local originalCanCollide = {}
local function setNoClip(state)
	local char = player.Character
	if not char then return end
	if state then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				originalCanCollide[part] = part.CanCollide
				part.CanCollide = false
			end
		end
		if _G.PlayerLoops.NoclipConn then _G.PlayerLoops.NoclipConn:Disconnect() end
		_G.PlayerLoops.NoclipConn = RunService.Stepped:Connect(function()
			for part in pairs(originalCanCollide) do
				if part and part.Parent then part.CanCollide = false end
			end
		end)
	else
		if _G.PlayerLoops.NoclipConn then _G.PlayerLoops.NoclipConn:Disconnect() end
		for part, canCollide in pairs(originalCanCollide) do
			if part and part.Parent then part.CanCollide = canCollide end
		end
		originalCanCollide = {}
	end
end

-- Respawn persistence
player.CharacterAdded:Connect(function(char)
	char:WaitForChild("Humanoid")
	task.wait(0.2)
	if _G.PlayerSettings.noclipEnabled then setNoClip(true) end
end)

-- === Humanoid updater ===
local currentHumanoid
local function getHumanoid()
	local char = player.Character
	if not char then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	currentHumanoid = hum
	return hum
end

local function applyHumanoidValues(hum)
	if not hum then return end
	local ws = tonumber(walkBox.Text) or _G.PlayerSettings.walkSpeed
	if _G.PlayerSettings.walkEnabled then
		hum.WalkSpeed = ws
	end
end

_G.PlayerLoops.RenderConn = RunService.RenderStepped:Connect(function()
	local hum = getHumanoid()
	applyHumanoidValues(hum)
end)


-- flyjump toggle
local flyjumpToggle = Instance.new("TextButton")
flyjumpToggle.Size = UDim2.new(0,100,0,30)
flyjumpToggle.Position = UDim2.new(0,10,0,48)
flyjumpToggle.Text = _G.PlayerSettings.flyjumpActionsEnabled and "flyjump: ON" or "flyjump: OFF"
flyjumpToggle.BackgroundColor3 = _G.PlayerSettings.flyjumpActionsEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
flyjumpToggle.TextColor3 = Color3.new(1,1,1)
flyjumpToggle.Parent = PlayerFrame

flyjumpToggle.MouseButton1Click:Connect(function()
	if _G.PlayerSettings.flyjumpActionsEnabled then
		_G.PlayerSettings.flyjumpActionsEnabled:Disconnect()
		_G.PlayerSettings.flyjumpActionsEnabled = false
	else
		_G.PlayerSettings.flyjumpActionsEnabled = UserInputService.JumpRequest:Connect(function()
			Players.LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
		end)
	end

    flyjumpToggle.Text = _G.PlayerSettings.flyjumpActionsEnabled and "flyjump: ON" or "flyjump: OFF"
    flyjumpToggle.BackgroundColor3 = _G.PlayerSettings.flyjumpActionsEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)

end)

-- ##ESP toggle##
local espActionsEnabled = true -- controlled by GUI toggle

local cloneref = cloneref or function(o) return o end
COREGUI = cloneref(game:GetService("CoreGui"))

-- GUI Element setup
local espToggle = Instance.new("TextButton")
espToggle.Size = UDim2.new(0,100,0,30)
espToggle.Position = UDim2.new(0,10,0,86)
espToggle.Text = espActionsEnabled and "Esp: ON" or "Esp: OFF"
espToggle.BackgroundColor3 = espActionsEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
espToggle.TextColor3 = Color3.new(1,1,1)
-- Parent must exist when the script runs, assuming 'PlayerFrame' is defined elsewhere
espToggle.Parent = PlayerFrame 


-- FIX 3: Corrected logic for starting/stopping ESP
espToggle.MouseButton1Click:Connect(function()
    espActionsEnabled = not espActionsEnabled
    espToggle.Text = espActionsEnabled and "Esp: ON" or "Esp: OFF"
    espToggle.BackgroundColor3 = espActionsEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
    
    if espActionsEnabled then
        for i,v in pairs(Players:GetPlayers()) do
            if v.Name ~= player.Name then
                ESP(v)
            end
        end
    else
        -- TURN OFF ESP: Destroy all visuals
        for i,c in pairs(COREGUI:GetChildren()) do
            if string.sub(c.Name, -4) == '_ESP' then
                c:Destroy()
            end
        end
    end
end)

function round(num, numDecimalPlaces)
    local mult = 10^(numDecimalPlaces or 0)
    return math.floor(num * mult + 0.5) / mult
end

function ESP(plr)
    local Playercheck = game.Players.LocalPlayer
	task.spawn(function()
		for i,v in pairs(COREGUI:GetChildren()) do
			if v.Name == plr.Name..'_ESP' then
				v:Destroy()
			end
		end
		wait()
		if plr.Character and plr.Name ~= Players.LocalPlayer.Name and not COREGUI:FindFirstChild(plr.Name..'_ESP') then
			local ESPholder = Instance.new("Folder")
			ESPholder.Name = plr.Name..'_ESP'
			ESPholder.Parent = COREGUI
			repeat wait(1) until plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
			if plr.Character and plr.Character:FindFirstChild('Head') then
				local BillboardGui = Instance.new("BillboardGui")
				local TextLabel = Instance.new("TextLabel")
				BillboardGui.Adornee = plr.Character.Head
				BillboardGui.Name = plr.Name
				BillboardGui.Parent = ESPholder
				BillboardGui.Size = UDim2.new(0, 100, 0, 150)
				BillboardGui.StudsOffset = Vector3.new(0, 1, 0)
				BillboardGui.AlwaysOnTop = true
				TextLabel.Parent = BillboardGui
				TextLabel.BackgroundTransparency = 1
				TextLabel.Position = UDim2.new(0, 0, 0, -50)
				TextLabel.Size = UDim2.new(0, 100, 0, 100)
				TextLabel.Font = Enum.Font.SourceSansSemibold
				TextLabel.TextSize = 25
                TextLabel.TextColor3 = Color3.new(1, 1, 1)
				TextLabel.TextStrokeTransparency = 0
				TextLabel.TextYAlignment = Enum.TextYAlignment.Bottom
				TextLabel.Text = 'Name: '..plr.Name
				TextLabel.ZIndex = 10
				local espLoopFunc
                local teamChange
				local addedFunc
				addedFunc = plr.CharacterAdded:Connect(function()
					if espActionsEnabled then
						espLoopFunc:Disconnect()
						ESPholder:Destroy()
                        teamChange:Disconnect()
						repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
						ESP(plr)
						addedFunc:Disconnect()
					else
                        teamChange:Disconnect()
						addedFunc:Disconnect()
					end
				end)


				teamChange = plr:GetPropertyChangedSignal("TeamColor"):Connect(function()
					if espActionsEnabled then
						espLoopFunc:Disconnect()
						addedFunc:Disconnect()
						ESPholder:Destroy()
						repeat wait(1) until getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid")
						ESP(plr)
						teamChange:Disconnect()
					else
                        teamChange:Disconnect()
					end
				end)

				local function espLoop()
					if COREGUI:FindFirstChild(plr.Name..'_ESP') then
						if plr.Character and getRoot(plr.Character) and plr.Character:FindFirstChildOfClass("Humanoid") and Players.LocalPlayer.Character and getRoot(Players.LocalPlayer.Character) and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
							local pos = math.floor((getRoot(Players.LocalPlayer.Character).Position - getRoot(plr.Character).Position).magnitude)
                            if plr:IsFriendsWith(Playercheck.UserId) then
							    TextLabel.Text = '🚨'..plr.Name..'🚨 | '..round(plr.Character:FindFirstChildOfClass('Humanoid').Health, 1)..'💗'
                            else
							    TextLabel.Text = ''..plr.Name..' | '..round(plr.Character:FindFirstChildOfClass('Humanoid').Health, 1)..'💗'
                            end
						end
					else
                        teamChange:Disconnect()
						addedFunc:Disconnect()
						espLoopFunc:Disconnect()
					end
				end
				espLoopFunc = RunService.RenderStepped:Connect(espLoop)
			end
		end
	end)
end

-- FIX 4: CRITICAL STARTUP LOGIC

Players.PlayerAdded:Connect(function(plr)
	if espActionsEnabled then
		repeat wait(1) until plr.Character and getRoot(plr.Character)
		ESP(plr)
	end
end)

Players.PlayerRemoving:Connect(function(player)
	if espActionsEnabled or COREGUI:FindFirstChild(player.Name..'_LC') then
		for i,v in pairs(COREGUI:GetChildren()) do
			if v.Name == player.Name..'_ESP' or v.Name == player.Name..'_LC' or v.Name == player.Name..'_CHMS' then
				v:Destroy()
			end
		end
	end
end)

task.spawn(function()
    if espActionsEnabled then
        for i,v in pairs(Players:GetPlayers()) do
            if v.Name ~= player.Name then
                ESP(v)
            end
        end
    end
end)



--##########
--  AIMBOT
--##########


-- Aimbot toggle
local AimbotToggle = Instance.new("TextButton")
AimbotToggle.Size = UDim2.new(0,100,0,30)
AimbotToggle.Position = UDim2.new(0,10,0,162)
AimbotToggle.Text = _G.PlayerSettings.AimbotActionsEnabled and "Aimbot: ON" or "Aimbot: OFF"
AimbotToggle.BackgroundColor3 = _G.PlayerSettings.AimbotActionsEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
AimbotToggle.TextColor3 = Color3.new(1,1,1)
AimbotToggle.Parent = PlayerFrame


AimbotToggle.MouseButton1Click:Connect(function()
	_G.PlayerSettings.AimbotActionsEnabled = not _G.PlayerSettings.AimbotActionsEnabled
    AimbotToggle.Text = _G.PlayerSettings.AimbotActionsEnabled and "Aimbot: ON" or "Aimbot: OFF"
    AimbotToggle.BackgroundColor3 = _G.PlayerSettings.AimbotActionsEnabled and Color3.fromRGB(0,170,0) or Color3.fromRGB(200,0,0)
end)

-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- Settings
local AimKey = Enum.UserInputType.MouseButton2
local AimSmoothing = 1
local FOVCircleRadius = 360

-- State
local isAiming = false
local lockedTarget = nil -- << NEW

-- Function to find initial target
local function FindTarget()
    local bestTarget = nil
    local smallestDistance = FOVCircleRadius
    local camera = Workspace.CurrentCamera
    local screenCenter = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y/2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local head = player.Character:FindFirstChild("Head")
            if head then
                local screenPoint, visible = camera:WorldToViewportPoint(head.Position)
                if visible and screenPoint.Z > 0 then
                    local dist = (Vector2.new(screenPoint.X, screenPoint.Y) - screenCenter).Magnitude
                    if dist <= FOVCircleRadius and dist < smallestDistance then
                        smallestDistance = dist
                        bestTarget = head
                    end
                end
            end
        end
    end

    return bestTarget
end

-- Input Handling
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == AimKey then
		if _G.PlayerSettings.AimbotActionsEnabled then
        	isAiming = true
        	lockedTarget = FindTarget() -- << LOCK when RMB is first pressed
		end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == AimKey then
        isAiming = false
        lockedTarget = nil -- << UNLOCK when RMB is released
    end
end)

-- Main loop
RunService.RenderStepped:Connect(function()
    if isAiming and lockedTarget then
        if not lockedTarget.Parent or not lockedTarget.Parent:FindFirstChild("Humanoid") or lockedTarget.Parent.Humanoid.Health <= 0 then
            lockedTarget = nil
            return
        end
        
        local camera = Workspace.CurrentCamera
        local targetPos = lockedTarget.Position - Vector3.new(0, 0.5, 0)
        
        local lookCFrame = CFrame.lookAt(camera.CFrame.Position, targetPos)
        camera.CFrame = camera.CFrame:Lerp(lookCFrame, AimSmoothing)
    end
end)

print("Aimbot with target lock loaded.")

