-- For your own Roblox experience

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local farming = false
local autoFarmSafety = false
local espEnabled = false
local aimEnabled = false
local aimTeamCheck = true
local aimWallCheck = false

local highlights = {}
local savedCollision = {}
local character, humanoid, root
local farmToken = 0

local walkSpeed = 16
local flySpeed = 50
local flyEnabled = false
local noclipEnabled = false

local aimFov = 160
local aimSmoothness = 8
local aimParts = {"UpperTorso", "LowerTorso", "HumanoidRootPart"}
local aimPartIndex = 3

local COINS_PER_ROUND = 40
local LOBBY_CFRAME = CFrame.new(20.2088, 503.9833, -11.6424)
local LOBBY_WAIT = 1

local flyVelocity
local flyGyro

local function setupCharacter(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    root = char:WaitForChild("HumanoidRootPart")
    humanoid.WalkSpeed = walkSpeed
end

if player.Character then
    task.spawn(setupCharacter, player.Character)
end

player.CharacterAdded:Connect(function(char)
    autoFarmSafety = false
    farming = false
    farmToken += 1
    setupCharacter(char)
end)

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = "void.cc"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(340, 420)
main.Position = UDim2.new(0.5, -170, 0.5, -210)
main.BackgroundColor3 = Color3.fromRGB(43, 8, 22)
main.BorderSizePixel = 0
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(255, 55, 110)
outline.Thickness = 2
outline.Parent = main

local logo = Instance.new("TextLabel")
logo.Size = UDim2.new(1, -50, 0, 30)
logo.Position = UDim2.fromOffset(12, 2)
logo.BackgroundTransparency = 1
logo.RichText = true
logo.Text = '<font color="#FF477D">void</font><font color="#FFFFFF">.cc</font>'
logo.Font = Enum.Font.GothamBlack
logo.TextSize = 23
logo.TextXAlignment = Enum.TextXAlignment.Left
logo.Parent = main

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -50, 0, 16)
subtitle.Position = UDim2.fromOffset(13, 29)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Murder Mystery 2"
subtitle.TextColor3 = Color3.fromRGB(220, 220, 220)
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = main

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30)
close.Position = UDim2.new(1, -37, 0, 6)
close.BackgroundColor3 = Color3.fromRGB(100, 15, 40)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.TextSize = 15
close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)

-- Dragging
local dragging = false
local dragStart
local startPos

local function beginDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end

logo.InputBegan:Connect(beginDrag)
subtitle.InputBegan:Connect(beginDrag)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

-- Pages and tabs
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -20, 0, 30)
tabBar.Position = UDim2.fromOffset(10, 49)
tabBar.BackgroundTransparency = 1
tabBar.Parent = main

local pageHolder = Instance.new("Frame")
pageHolder.Size = UDim2.new(1, -20, 1, -91)
pageHolder.Position = UDim2.fromOffset(10, 85)
pageHolder.BackgroundTransparency = 1
pageHolder.Parent = main

local pages = {}

local function makePage(name)
    local page = Instance.new("Frame")
    page.Name = name .. "Page"
    page.Size = UDim2.fromScale(1, 1)
    page.BackgroundTransparency = 1
    page.Visible = false
    page.Parent = pageHolder
    pages[name] = page
    return page
end

local espPage = makePage("ESP")
local farmPage = makePage("Auto Farm")
local movementPage = makePage("Movement")
local aimbotPage = makePage("Aimbot")

local function makeTab(name, x, width)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, width, 1, 0)
    button.Position = UDim2.fromOffset(x, 0)
    button.BackgroundColor3 = Color3.fromRGB(90, 17, 43)
    button.TextColor3 = Color3.fromRGB(255, 225, 235)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 11
    button.Text = name
    button.Parent = tabBar
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

    button.MouseButton1Click:Connect(function()
        for pageName, page in pairs(pages) do
            page.Visible = pageName == name
        end

        for _, tab in ipairs(tabBar:GetChildren()) do
            if tab:IsA("TextButton") then
                tab.BackgroundColor3 = tab == button
                    and Color3.fromRGB(175, 30, 75)
                    or Color3.fromRGB(90, 17, 43)
            end
        end
    end)

    return button
end

makeTab("ESP", 0, 65)
makeTab("Auto Farm", 67, 85)
makeTab("Movement", 154, 80)
makeTab("Aimbot", 236, 80)

espPage.Visible = true
tabBar:FindFirstChildOfClass("TextButton").BackgroundColor3 =
    Color3.fromRGB(175, 30, 75)

-- Toggle builder
local function makeToggle(parent, label, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 36)
    button.Position = UDim2.fromOffset(0, y)
    button.BackgroundColor3 = Color3.fromRGB(90, 17, 43)
    button.TextColor3 = Color3.fromRGB(255, 225, 235)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 13
    button.Text = label .. ": OFF"
    button.Parent = parent
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

    local enabled = false

    button.MouseButton1Click:Connect(function()
        enabled = not enabled
        button.Text = label .. (enabled and ": ON" or ": OFF")
        button.BackgroundColor3 = enabled
            and Color3.fromRGB(175, 30, 75)
            or Color3.fromRGB(90, 17, 43)
        callback(enabled)
    end)

    return button
end

-- Slider builder
local function makeSlider(parent, label, y, minValue, maxValue, defaultValue, callback)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 58)
    holder.Position = UDim2.fromOffset(0, y)
    holder.BackgroundTransparency = 1
    holder.Parent = parent

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(1, 0, 0, 20)
    valueLabel.BackgroundTransparency = 1
    valueLabel.TextColor3 = Color3.fromRGB(255, 225, 235)
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextSize = 12
    valueLabel.TextXAlignment = Enum.TextXAlignment.Left
    valueLabel.Parent = holder

    local track = Instance.new("TextButton")
    track.Name = "SliderTrack"
    track.Size = UDim2.new(1, -4, 0, 12)
    track.Position = UDim2.fromOffset(2, 29)
    track.BackgroundColor3 = Color3.fromRGB(75, 25, 43)
    track.BorderSizePixel = 0
    track.Text = ""
    track.AutoButtonColor = false
    track.Active = true
    track.Parent = holder
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(255, 55, 110)
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new(0, 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 225, 235)
    knob.BorderSizePixel = 0
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

    local sliderDragging = false
    local currentValue = defaultValue

    local function applyValue(value)
        currentValue = math.clamp(math.floor(value + 0.5), minValue, maxValue)
        local alpha = (currentValue - minValue) / (maxValue - minValue)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = label .. ": " .. currentValue
        callback(currentValue)
    end

    local function setValue(x)
        local width = math.max(track.AbsoluteSize.X, 1)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
        applyValue(minValue + (maxValue - minValue) * alpha)
    end

    valueLabel.Text = label .. ": " .. tostring(defaultValue)
    task.defer(function()
        task.wait()
        applyValue(defaultValue)
    end)

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliderDragging = true
            setValue(input.Position.X)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if sliderDragging and (
            input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            setValue(input.Position.X)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            sliderDragging = false
        end
    end)

    return holder
end

-- ESP role detection
local function getRole(target)
    local role = target:GetAttribute("Role")
    if typeof(role) == "string" and role ~= "" then
        return role
    end

    local roleValue = target:FindFirstChild("Role")
    if roleValue and roleValue:IsA("StringValue") then
        return roleValue.Value
    end

    local data = target:FindFirstChild("Data")
    if data then
        local dataRole = data:FindFirstChild("Role")
        if dataRole and dataRole:IsA("StringValue") then
            return dataRole.Value
        end
    end

    return nil
end

local function getWeaponColor(target)
    local containers = {}

    if target.Character then
        table.insert(containers, target.Character)
    end

    local backpack = target:FindFirstChildOfClass("Backpack")
    if backpack then
        table.insert(containers, backpack)
    end

    for _, container in ipairs(containers) do
        for _, item in ipairs(container:GetChildren()) do
            if item:IsA("Tool") then
                local name = item.Name:lower()

                if name:find("gun") or name:find("pistol")
                    or name:find("revolver") then
                    return Color3.fromRGB(60, 150, 255)
                elseif name:find("knife") or name:find("blade") then
                    return Color3.fromRGB(255, 55, 70)
                end
            end
        end
    end

    return nil
end

local function updateESP()
    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local role = getRole(target)
            local color

            if typeof(role) == "string" then
                local lowerRole = role:lower()
                if lowerRole:find("sheriff") then
                    color = Color3.fromRGB(60, 150, 255)
                elseif lowerRole:find("murderer") then
                    color = Color3.fromRGB(255, 55, 70)
                end
            end

            color = color or getWeaponColor(target)

            if color then
                if not highlights[target]
                    or highlights[target].Parent ~= target.Character then

                    if highlights[target] then
                        highlights[target]:Destroy()
                    end

                    local highlight = Instance.new("Highlight")
                    highlight.Name = "void.cc ESP"
                    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    highlight.Parent = target.Character
                    highlights[target] = highlight
                end

                highlights[target].Adornee = target.Character
                highlights[target].FillColor = color
                highlights[target].OutlineColor = color
                highlights[target].FillTransparency = 0.55
            elseif highlights[target] then
                highlights[target]:Destroy()
                highlights[target] = nil
            end
        end
    end
end

makeToggle(espPage, "ESP", 0, function(value)
    espEnabled = value

    if not value then
        for _, highlight in pairs(highlights) do
            highlight:Destroy()
        end
        table.clear(highlights)
    end
end)

-- AUTO FARM
local function getVisibleCoins()
    local coins = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("BasePart")
            and obj.Name == "MainCoin"
            and obj.Transparency < 1 then
            table.insert(coins, obj)
        end
    end

    return coins
end

local function coinWasCollected(coin)
    local deadline = os.clock() + 0.30

    repeat
        if not coin.Parent or coin.Transparency >= 1 then
            return true
        end
        task.wait(0.03)
    until os.clock() >= deadline

    return false
end

makeToggle(farmPage, "Auto Farm", 0, function(value)
    farming = value
    if value then
            autoFarmSafety = false
    end
    farmToken += 1

    if not value then
        return
    end

    local myToken = farmToken

    task.spawn(function()
        local coinsCollectedThisRound = 0

        while farming and farmToken == myToken do
            if not root or not root.Parent
                or not humanoid or humanoid.Health <= 0 then
                task.wait(0.2)
                continue
            end

            if coinsCollectedThisRound >= COINS_PER_ROUND then
                while farming and farmToken == myToken
                    and #getVisibleCoins() > 0 do
                    task.wait(0.5)
                end

                if not farming or farmToken ~= myToken then
                    break
                end

                local newRoundStarted = false

                while farming and farmToken == myToken do
                    if #getVisibleCoins() > 0 then
                        newRoundStarted = true
                        break
                    end
                    task.wait(0.5)
                end

                if newRoundStarted then
                    coinsCollectedThisRound = 0
                end

                continue
            end

            local nearest
            local nearestDistance = math.huge

            for _, coin in ipairs(getVisibleCoins()) do
                local distance = (root.Position - coin.Position).Magnitude
                if distance < nearestDistance then
                    nearest = coin
                    nearestDistance = distance
                end
            end

            if nearest then
                -- Teleport half a stud above the coin
                root.CFrame = nearest.CFrame + Vector3.new(0, 0.5, 0)

                task.wait(0.12)

                if coinWasCollected(nearest) then
                    coinsCollectedThisRound += 1
                end

                if not farming or farmToken ~= myToken then
                    break
                end

                if root and root.Parent then
                    root.CFrame = LOBBY_CFRAME
                end

                task.wait(LOBBY_WAIT)
            else
                task.wait(0.5)
            end
        end
    end)
end)

-- AUTO FARM (LAY): flat flight to each coin at 22 studs/second.
local function flyToCoin(coin, token, safetyMode)
    local currentRoot = root
    if not currentRoot or not currentRoot.Parent or not coin or not coin.Parent then
        return false
    end

    local attachment = Instance.new("Attachment")
    attachment.Name = "VoidCCFarmFlyAttachment"
    attachment.Parent = currentRoot

    local velocity = Instance.new("LinearVelocity")
    velocity.Name = "VoidCCFarmFlyVelocity"
    velocity.Attachment0 = attachment
    velocity.RelativeTo = Enum.ActuatorRelativeTo.World
    velocity.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
    velocity.MaxForce = 1000000
    velocity.VectorVelocity = Vector3.zero
    velocity.Parent = currentRoot

    -- Temporary noclip for Auto Farm (Lay): remember each part's original
    -- collision setting, disable collisions during travel, then restore them.
    local collisionSnapshot = {}
    local function applyFarmNoclip()
        if not character or not character.Parent then return end
        for _, part in ipairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                if collisionSnapshot[part] == nil then
                    collisionSnapshot[part] = part.CanCollide
                end
                part.CanCollide = false
            end
        end
    end
    local function restoreFarmNoclip()
        for part, oldValue in pairs(collisionSnapshot) do
            if part and part.Parent then
                part.CanCollide = oldValue
            end
        end
        table.clear(collisionSnapshot)
    end

    local oldAutoRotate = humanoid and humanoid.AutoRotate
    local alignAttachment, alignOrientation
    if safetyMode then
        -- Keep the avatar horizontal while it travels at coin height.
        humanoid.AutoRotate = false
        alignAttachment = Instance.new("Attachment")
        alignAttachment.Name = "VoidCCLayOrientationAttachment"
        alignAttachment.Parent = currentRoot
        alignOrientation = Instance.new("AlignOrientation")
        alignOrientation.Name = "VoidCCLayOrientation"
        alignOrientation.Mode = Enum.OrientationAlignmentMode.OneAttachment
        alignOrientation.Attachment0 = alignAttachment
        alignOrientation.RigidityEnabled = false
        alignOrientation.Responsiveness = 35
        alignOrientation.MaxTorque = 1000000
        alignOrientation.Parent = currentRoot
    end

    local reached = false
    local startTime = os.clock()
    applyFarmNoclip()
    while autoFarmSafety and farmToken == token and coin.Parent
        and currentRoot.Parent and humanoid and humanoid.Health > 0 do
        applyFarmNoclip()
        -- Lay mode travels directly to the coin height; regular Fly keeps its
        -- underground approach. Noclip remains active during either flight.
        local destination = safetyMode
            and coin.Position
            or (coin.Position + Vector3.new(0, -2.5, 0))
        local offset = destination - currentRoot.Position
        if safetyMode and alignOrientation then
            local flatDirection = Vector3.new(offset.X, 0, offset.Z)
            if flatDirection.Magnitude < 0.05 then
                flatDirection = Vector3.new(1, 0, 0)
            end
            alignOrientation.CFrame = CFrame.lookAt(Vector3.zero, flatDirection.Unit)
                * CFrame.Angles(math.rad(90), 0, 0)
        end
        local distance = offset.Magnitude
        if distance <= 2.25 then
            reached = true
            break
        end
        velocity.VectorVelocity = offset.Unit * 22
        RunService.Heartbeat:Wait()
        if os.clock() - startTime > 20 then break end
    end

    -- In Safety mode, hold the character at the coin for the pickup window.
    -- Keeping the LinearVelocity alive prevents gravity from pulling the avatar
    -- through the map while the coin's touch/collection event registers.
    local collectedDuringHold = false
    if safetyMode and reached and currentRoot.Parent then
        velocity.VectorVelocity = Vector3.zero
        local collectDeadline = os.clock() + 0.30
        repeat
            if not coin.Parent or coin.Transparency >= 1 then
                collectedDuringHold = true
                break
            end
            RunService.Heartbeat:Wait()
        until os.clock() >= collectDeadline
    end

    velocity.VectorVelocity = Vector3.zero
    velocity:Destroy()
    attachment:Destroy()
    restoreFarmNoclip()
    if alignOrientation then alignOrientation:Destroy() end
    if alignAttachment then alignAttachment:Destroy() end
    if safetyMode and humanoid and humanoid.Parent then
        humanoid.AutoRotate = oldAutoRotate
    end
    if currentRoot and currentRoot.Parent then
        currentRoot.AssemblyLinearVelocity = Vector3.zero
    end
    return reached, collectedDuringHold
end

-- AUTO FARM (LAY): flat flight at 22 studs/second, at coin height.
-- Manual one-time teleport to the lobby safety location.
local teleportSafetyButton = Instance.new("TextButton")
teleportSafetyButton.Size = UDim2.new(1, 0, 0, 36)
teleportSafetyButton.Position = UDim2.fromOffset(0, 88)
teleportSafetyButton.BackgroundColor3 = Color3.fromRGB(90, 17, 43)
teleportSafetyButton.TextColor3 = Color3.fromRGB(255, 225, 235)
teleportSafetyButton.Font = Enum.Font.GothamBold
teleportSafetyButton.TextSize = 13
teleportSafetyButton.Text = "Teleport to Safety"
teleportSafetyButton.Parent = farmPage
Instance.new("UICorner", teleportSafetyButton).CornerRadius = UDim.new(0, 6)

teleportSafetyButton.MouseButton1Click:Connect(function()
    local currentCharacter = player.Character
    local currentRoot = currentCharacter and currentCharacter:FindFirstChild("HumanoidRootPart")
    if currentRoot then
        currentRoot.CFrame = LOBBY_CFRAME
        currentRoot.AssemblyLinearVelocity = Vector3.zero
        currentRoot.AssemblyAngularVelocity = Vector3.zero
    end
end)

makeToggle(farmPage, "Auto Farm (Lay)", 44, function(value)
    autoFarmSafety = value
    farmToken += 1
    local myToken = farmToken
    if not value then return end

    -- Keep Auto Farm and Auto Farm (Lay) mutually exclusive.
    farming = false

    -- Keep noclip active for the entire Safety session, including pauses
    -- between coins and respawn/character part changes.
    task.spawn(function()
        local saved = {}
        while autoFarmSafety and farmToken == myToken do
            if character and character.Parent then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if saved[part] == nil then
                            saved[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
            RunService.Heartbeat:Wait()
        end
        for part, oldValue in pairs(saved) do
            if part and part.Parent then
                part.CanCollide = oldValue
            end
        end
    end)

    task.spawn(function()
        local coinsCollectedThisRound = 0
        while autoFarmSafety and farmToken == myToken do
            if not root or not root.Parent or not humanoid or humanoid.Health <= 0 then
                task.wait(0.2)
                continue
            end

            if coinsCollectedThisRound >= COINS_PER_ROUND then
                while autoFarmSafety and farmToken == myToken and #getVisibleCoins() > 0 do
                    task.wait(0.5)
                end
                if not autoFarmSafety or farmToken ~= myToken then break end
                while autoFarmSafety and farmToken == myToken and #getVisibleCoins() == 0 do
                    task.wait(0.5)
                end
                if autoFarmSafety and farmToken == myToken then coinsCollectedThisRound = 0 end
                continue
            end

            local nearest, nearestDistance
            nearestDistance = math.huge
            for _, coin in ipairs(getVisibleCoins()) do
                local distance = (root.Position - coin.Position).Magnitude
                if distance < nearestDistance then
                    nearest, nearestDistance = coin, distance
                end
            end

            if nearest then
                local reached, collected = flyToCoin(nearest, myToken, true)
                if not autoFarmSafety or farmToken ~= myToken then break end
                -- Lay flight holds steady at coin height during the pickup window.
                if reached and (collected or coinWasCollected(nearest)) then
                    coinsCollectedThisRound += 1
                end
                task.wait(0.02)
            else
                task.wait(0.12)
            end
        end
    end)
end)

-- MOVEMENT
makeToggle(movementPage, "Noclip", 0, function(value)
    noclipEnabled = value

    if not value then
        for part, canCollide in pairs(savedCollision) do
            if part and part.Parent then
                part.CanCollide = canCollide
            end
        end
        table.clear(savedCollision)
    end
end)

makeToggle(movementPage, "Fly", 44, function(value)
    flyEnabled = value

    if value and root then
        flyVelocity = Instance.new("BodyVelocity")
        flyVelocity.Name = "VoidCCFlyVelocity"
        flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        flyVelocity.Velocity = Vector3.zero
        flyVelocity.Parent = root

        flyGyro = Instance.new("BodyGyro")
        flyGyro.Name = "VoidCCFlyGyro"
        flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        flyGyro.P = 1e4
        flyGyro.CFrame = root.CFrame
        flyGyro.Parent = root
    elseif not value then
        if flyVelocity then
            flyVelocity:Destroy()
            flyVelocity = nil
        end
        if flyGyro then
            flyGyro:Destroy()
            flyGyro = nil
        end
    end
end)

makeSlider(movementPage, "Walkspeed", 88, 16, 100, 16, function(value)
    walkSpeed = value
    if humanoid and humanoid.Parent then
        humanoid.WalkSpeed = walkSpeed
    end
end)

makeSlider(movementPage, "Fly Speed", 150, 10, 150, 50, function(value)
    flySpeed = value
end)

-- AIMBOT
-- Automatic camera assist, no Aim Key button.
-- Intended for testing in your own experience.

makeToggle(aimbotPage, "Aimbot", 0, function(value)
    aimEnabled = value
end)

makeToggle(aimbotPage, "Team Check", 42, function(value)
    aimTeamCheck = value
end)

makeToggle(aimbotPage, "Wall Check", 84, function(value)
    aimWallCheck = value
end)

local function makeAimPartButton()
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 34)
    button.Position = UDim2.fromOffset(0, 126)
    button.BackgroundColor3 = Color3.fromRGB(90, 17, 43)
    button.TextColor3 = Color3.fromRGB(255, 225, 235)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.Text = "Target Part: " .. aimParts[aimPartIndex]
    button.Parent = aimbotPage
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

    button.MouseButton1Click:Connect(function()
        aimPartIndex = aimPartIndex % #aimParts + 1
        button.Text = "Target Part: " .. aimParts[aimPartIndex]
    end)
end

makeAimPartButton()

makeSlider(aimbotPage, "FOV", 170, 40, 400, aimFov, function(value)
    aimFov = value
end)

makeSlider(aimbotPage, "Smoothness", 230, 1, 20, aimSmoothness, function(value)
    aimSmoothness = value
end)

local function getAimPart(char)
    return char:FindFirstChild(aimParts[aimPartIndex])
        or char:FindFirstChild("HumanoidRootPart")
end

local function isVisible(char, part, camera)
    if not aimWallCheck then
        return true
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}

    local direction = part.Position - camera.CFrame.Position
    local result = workspace:Raycast(
        camera.CFrame.Position,
        direction,
        params
    )

    return result ~= nil and result.Instance:IsDescendantOf(char)
end

local function findClosestPlayer(camera)
    local center = camera.ViewportSize / 2
    local closestPart
    local closestDistance = aimFov

    for _, target in ipairs(Players:GetPlayers()) do
        if target ~= player and target.Character then
            local char = target.Character
            local targetHumanoid = char:FindFirstChildOfClass("Humanoid")
            local part = getAimPart(char)

            local sameTeam = player.Team ~= nil
                and target.Team ~= nil
                and player.Team == target.Team

            if targetHumanoid and targetHumanoid.Health > 0
                and part and not (aimTeamCheck and sameTeam) then

                local screenPosition, onScreen =
                    camera:WorldToViewportPoint(part.Position)

                if onScreen and screenPosition.Z > 0 then
                    local distance = (
                        Vector2.new(screenPosition.X, screenPosition.Y)
                        - center
                    ).Magnitude

                    if distance < closestDistance
                        and isVisible(char, part, camera) then
                        closestDistance = distance
                        closestPart = part
                    end
                end
            end
        end
    end

    return closestPart
end

RunService:BindToRenderStep(
    "VoidCC_AutoAim",
    Enum.RenderPriority.Camera.Value + 1,
    function()
        if not aimEnabled then
            return
        end

        local camera = workspace.CurrentCamera
        if not camera then
            return
        end

        local target = findClosestPlayer(camera)
        if not target then
            return
        end

        local goal = CFrame.lookAt(
            camera.CFrame.Position,
            target.Position
        )

        camera.CFrame = camera.CFrame:Lerp(
            goal,
            math.clamp(1 / math.max(aimSmoothness, 1), 0.02, 1)
        )
    end
)

-- Main update loop
RunService.Heartbeat:Connect(function()
    if espEnabled then
        updateESP()
    end

    if character and humanoid and root then
        if math.abs(humanoid.WalkSpeed - walkSpeed) > 0.01 then
            humanoid.WalkSpeed = walkSpeed
        end

        if noclipEnabled then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if savedCollision[part] == nil then
                        savedCollision[part] = part.CanCollide
                    end
                    part.CanCollide = false
                end
            end
        end

        if flyEnabled then
            if not flyVelocity or not flyVelocity.Parent then
                flyVelocity = Instance.new("BodyVelocity")
                flyVelocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                flyVelocity.Parent = root
            end

            if not flyGyro or not flyGyro.Parent then
                flyGyro = Instance.new("BodyGyro")
                flyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
                flyGyro.P = 1e4
                flyGyro.Parent = root
            end

            local camera = workspace.CurrentCamera
            local move = Vector3.zero

            if camera then
                local forward = camera.CFrame.LookVector
                local right = camera.CFrame.RightVector

                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    move += forward
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    move -= forward
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    move += right
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    move -= right
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    move += Vector3.yAxis
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
                    move -= Vector3.yAxis
                end

                flyGyro.CFrame = CFrame.lookAt(
                    root.Position,
                    root.Position + forward
                )
            end

            flyVelocity.Velocity =
                move.Magnitude > 0 and move.Unit * flySpeed
                or Vector3.zero
        end
    end
end)

Players.PlayerRemoving:Connect(function(target)
    if highlights[target] then
        highlights[target]:Destroy()
        highlights[target] = nil
    end
end)

-- Cleanup
close.MouseButton1Click:Connect(function()
    farming = false
    autoFarmSafety = false
    farmToken += 1
    espEnabled = false
    aimEnabled = false
    noclipEnabled = false
    flyEnabled = false

    pcall(function()
        RunService:UnbindFromRenderStep("VoidCC_AutoAim")
    end)

    if flyVelocity then
        flyVelocity:Destroy()
        flyVelocity = nil
    end

    if flyGyro then
        flyGyro:Destroy()
        flyGyro = nil
    end

    for part, canCollide in pairs(savedCollision) do
        if part and part.Parent then
            part.CanCollide = canCollide
        end
    end
    table.clear(savedCollision)

    for _, highlight in pairs(highlights) do
        highlight:Destroy()
    end
    table.clear(highlights)

    gui:Destroy()
end)