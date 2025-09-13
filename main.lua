local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Fungsi untuk update karakter saat respawn
local function onCharacterAdded(newCharacter)
    character = newCharacter
    humanoidRootPart = character:WaitForChild("HumanoidRootPart")
    print("Character respawned, GUI updated")
    
    -- Handle death
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        print("Character died, waiting for respawn...")
        humanoidRootPart = nil
    end)
end

player.CharacterAdded:Connect(onCharacterAdded)

-- Jika karakter sudah ada, setup
if character then
    onCharacterAdded(character)
end
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Variable untuk loop dan auto summit
local loopCount = 1
local isAutoSummit = false
local stopAuto = false

-- Fungsi untuk safe teleport dengan raycast check
local function safeTeleport(targetPosition)
    if not humanoidRootPart then
        print("Character not ready, please wait...")
        return false
    end
    
    -- Raycast ke bawah untuk cek ground
    local rayOrigin = targetPosition + Vector3.new(0, 10, 0)  -- Start dari atas
    local rayDirection = Vector3.new(0, -20, 0)  -- Ray ke bawah
    local raycastParams = RaycastParams.new()
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    raycastParams.FilterDescendantsInstances = {character}  -- Exclude karakter sendiri
    
    local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
    
    local safePosition
    if raycastResult then
        -- Ada ground, teleport sedikit di atas
        safePosition = raycastResult.Position + Vector3.new(0, 3, 0)  -- 3 studs di atas ground
    else
        -- Tidak ada ground, teleport dengan offset Y
        safePosition = targetPosition + Vector3.new(0, 5, 0)  -- Naik 5 studs
    end
    
    -- Langsung teleport tanpa tween
    humanoidRootPart.CFrame = CFrame.new(safePosition)
    
    -- Tunggu sampai karakter menginjak ground
    while true do
        RunService.RenderStepped:Wait()
        local groundRay = workspace:Raycast(humanoidRootPart.Position, Vector3.new(0, -5, 0), raycastParams)
        if groundRay then
            break  -- Sudah menginjak ground
        end
    end
    
    return true
end

-- Membuat GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Parent = game:GetService("CoreGui")  -- Lebih stabil daripada PlayerGui

-- Frame utama
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 500)
mainFrame.Position = UDim2.new(0.5, -175, 0.5, -250)
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Corner radius untuk modern look
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- Title
local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -40, 0, 40)
titleLabel.Position = UDim2.new(0, 0, 0, 0)
titleLabel.Text = "Create Teleport ARTILE"
titleLabel.BackgroundTransparency = 1
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextSize = 18
titleLabel.Parent = mainFrame

-- Tombol Minimize
local minimizeButton = Instance.new("TextButton")
minimizeButton.Size = UDim2.new(0, 40, 0, 40)
minimizeButton.Position = UDim2.new(1, -40, 0, 0)
minimizeButton.Text = "-"
minimizeButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
minimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeButton.Font = Enum.Font.SourceSansBold
minimizeButton.TextSize = 20
minimizeButton.Parent = mainFrame

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 8)
minimizeCorner.Parent = minimizeButton

-- Tombol Save Location
local saveButton = Instance.new("TextButton")
saveButton.Size = UDim2.new(1, -60, 0, 40)
saveButton.Position = UDim2.new(0, 10, 0, 50)
saveButton.Text = "Save Location"
saveButton.BackgroundColor3 = Color3.fromRGB(70, 130, 180)
saveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
saveButton.Font = Enum.Font.SourceSansSemibold
saveButton.TextSize = 16
saveButton.Parent = mainFrame

local saveCorner = Instance.new("UICorner")
saveCorner.CornerRadius = UDim.new(0, 8)
saveCorner.Parent = saveButton

-- TextBox untuk nama file
local fileNameBox = Instance.new("TextBox")
fileNameBox.Size = UDim2.new(1, -60, 0, 30)
fileNameBox.Position = UDim2.new(0, 10, 0, 95)
fileNameBox.Text = "teleport_locations.json"
fileNameBox.PlaceholderText = "Nama file (contoh: my_locations.json)"
fileNameBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
fileNameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
fileNameBox.Font = Enum.Font.SourceSans
fileNameBox.TextSize = 14
fileNameBox.Parent = mainFrame

local fileNameCorner = Instance.new("UICorner")
fileNameCorner.CornerRadius = UDim.new(0, 8)
fileNameCorner.Parent = fileNameBox

-- Tombol Save File
local saveFileButton = Instance.new("TextButton")
saveFileButton.Size = UDim2.new(0.45, -10, 0, 40)
saveFileButton.Position = UDim2.new(0, 10, 0, 130)
saveFileButton.Text = "Save File"
saveFileButton.BackgroundColor3 = Color3.fromRGB(100, 180, 100)
saveFileButton.TextColor3 = Color3.fromRGB(255, 255, 255)
saveFileButton.Font = Enum.Font.SourceSansSemibold
saveFileButton.TextSize = 16
saveFileButton.Parent = mainFrame

local saveFileCorner = Instance.new("UICorner")
saveFileCorner.CornerRadius = UDim.new(0, 8)
saveFileCorner.Parent = saveFileButton

-- Tombol Load File
local loadFileButton = Instance.new("TextButton")
loadFileButton.Size = UDim2.new(0.3, -10, 0, 40)
loadFileButton.Position = UDim2.new(0.55, 0, 0, 130)
loadFileButton.Text = "Load File"
loadFileButton.BackgroundColor3 = Color3.fromRGB(180, 100, 100)
loadFileButton.TextColor3 = Color3.fromRGB(255, 255, 255)
loadFileButton.Font = Enum.Font.SourceSansSemibold
loadFileButton.TextSize = 16
loadFileButton.Parent = mainFrame

local loadFileCorner = Instance.new("UICorner")
loadFileCorner.CornerRadius = UDim.new(0, 8)
loadFileCorner.Parent = loadFileButton

-- Tombol Load Default
local loadDefaultButton = Instance.new("TextButton")
loadDefaultButton.Size = UDim2.new(0.15, -5, 0, 40)
loadDefaultButton.Position = UDim2.new(0.85, 0, 0, 130)
loadDefaultButton.Text = "Default"
loadDefaultButton.BackgroundColor3 = Color3.fromRGB(100, 100, 180)
loadDefaultButton.TextColor3 = Color3.fromRGB(255, 255, 255)
loadDefaultButton.Font = Enum.Font.SourceSansSemibold
loadDefaultButton.TextSize = 14
loadDefaultButton.Parent = mainFrame

local loadDefaultCorner = Instance.new("UICorner")
loadDefaultCorner.CornerRadius = UDim.new(0, 8)
loadDefaultCorner.Parent = loadDefaultButton

-- Tombol Start
local startButton = Instance.new("TextButton")
startButton.Size = UDim2.new(1, -60, 0, 40)
startButton.Position = UDim2.new(0, 10, 0, 175)
startButton.Text = "Start Sequence"
startButton.BackgroundColor3 = Color3.fromRGB(180, 180, 100)
startButton.TextColor3 = Color3.fromRGB(255, 255, 255)
startButton.Font = Enum.Font.SourceSansSemibold
startButton.TextSize = 16
startButton.Parent = mainFrame

local startCorner = Instance.new("UICorner")
startCorner.CornerRadius = UDim.new(0, 8)
startCorner.Parent = startButton

-- TextBox untuk jumlah loop
local loopBox = Instance.new("TextBox")
loopBox.Size = UDim2.new(0.3, -10, 0, 30)
loopBox.Position = UDim2.new(0, 10, 0, 220)
loopBox.Text = "1"
loopBox.PlaceholderText = "Jumlah loop"
loopBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
loopBox.TextColor3 = Color3.fromRGB(255, 255, 255)
loopBox.Font = Enum.Font.SourceSans
loopBox.TextSize = 14
loopBox.Parent = mainFrame

local loopCorner = Instance.new("UICorner")
loopCorner.CornerRadius = UDim.new(0, 8)
loopCorner.Parent = loopBox

-- Tombol Auto Summit
local autoSummitButton = Instance.new("TextButton")
autoSummitButton.Size = UDim2.new(0.35, -10, 0, 40)
autoSummitButton.Position = UDim2.new(0.35, 0, 0, 220)
autoSummitButton.Text = "AUTO SUMMIT"
autoSummitButton.BackgroundColor3 = Color3.fromRGB(100, 180, 100)
autoSummitButton.TextColor3 = Color3.fromRGB(255, 255, 255)
autoSummitButton.Font = Enum.Font.SourceSansSemibold
autoSummitButton.TextSize = 14
autoSummitButton.Parent = mainFrame

local autoCorner = Instance.new("UICorner")
autoCorner.CornerRadius = UDim.new(0, 8)
autoCorner.Parent = autoSummitButton

-- Tombol Stop
local stopButton = Instance.new("TextButton")
stopButton.Size = UDim2.new(0.3, -10, 0, 40)
stopButton.Position = UDim2.new(0.7, 0, 0, 220)
stopButton.Text = "STOP"
stopButton.BackgroundColor3 = Color3.fromRGB(180, 100, 100)
stopButton.TextColor3 = Color3.fromRGB(255, 255, 255)
stopButton.Font = Enum.Font.SourceSansSemibold
stopButton.TextSize = 14
stopButton.Parent = mainFrame

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 8)
stopCorner.Parent = stopButton

-- Tombol Toggle Modern
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 40, 0, 40)
toggleButton.Position = UDim2.new(1, -50, 0, 175)
toggleButton.Text = "▼"
toggleButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
toggleButton.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleButton.Font = Enum.Font.SourceSansBold
toggleButton.TextSize = 20
toggleButton.Parent = mainFrame

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(0, 8)
toggleCorner.Parent = toggleButton

-- Scrolling Frame untuk daftar lokasi
local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -280)
scrollFrame.Position = UDim2.new(0, 10, 0, 270)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness = 8
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
scrollFrame.Parent = mainFrame
scrollFrame.Visible = false  -- Awalnya tersembunyi

local scrollCorner = Instance.new("UICorner")
scrollCorner.CornerRadius = UDim.new(0, 8)
scrollCorner.Parent = scrollFrame

-- Fungsi untuk membuat tombol lokasi
local function createLocationButton(index, data)
    local position = data.position
    local note = data.note or ""
    
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -20, 0, 80)
    container.Position = UDim2.new(0, 10, 0, (index - 1) * 85)
    container.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    container.BackgroundTransparency = 0.5
    container.Parent = scrollFrame
    
    local contCorner = Instance.new("UICorner")
    contCorner.CornerRadius = UDim.new(0, 8)
    contCorner.Parent = container
    
    -- TextBox untuk catatan
    local noteBox = Instance.new("TextBox")
    noteBox.Size = UDim2.new(1, -10, 0, 20)
    noteBox.Position = UDim2.new(0, 5, 0, 5)
    noteBox.Text = note
    noteBox.PlaceholderText = "Catatan..."
    noteBox.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    noteBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    noteBox.Font = Enum.Font.SourceSans
    noteBox.TextSize = 14
    noteBox.Parent = container
    
    noteBox.FocusLost:Connect(function()
        savedLocations[index].note = noteBox.Text
    end)

    -- Tombol lokasi
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -10, 0, 30)
    button.Position = UDim2.new(0, 5, 0, 30)
    button.Text = string.format("Location %d: (%.2f, %.2f, %.2f)", index, position.X, position.Y, position.Z)
    button.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.SourceSans
    button.TextSize = 14
    button.Parent = container
    
    -- Tombol Copy (ke clipboard)
    local copyButton = Instance.new("TextButton")
    copyButton.Size = UDim2.new(0, 40, 0, 20)
    copyButton.Position = UDim2.new(0, 5, 0, 65)
    copyButton.Text = "Copy"
    copyButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
    copyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    copyButton.Font = Enum.Font.SourceSans
    copyButton.TextSize = 12
    copyButton.Parent = container
    
    copyButton.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(tostring(position))
            print("Copied to clipboard: " .. tostring(position))
        else
            print("Clipboard not supported")
        end
    end)
    
    -- Tombol Delete
    local deleteButton = Instance.new("TextButton")
    deleteButton.Size = UDim2.new(0, 40, 0, 20)
    deleteButton.Position = UDim2.new(0, 50, 0, 65)
    deleteButton.Text = "Del"
    deleteButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
    deleteButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    deleteButton.Font = Enum.Font.SourceSans
    deleteButton.TextSize = 12
    deleteButton.Parent = container
    
    deleteButton.MouseButton1Click:Connect(function()
        table.remove(savedLocations, index)
        container:Destroy()
        for i = index, #savedLocations do
            local cont = scrollFrame:FindFirstChild("LocationContainer" .. i)
            if cont then
                cont.Position = UDim2.new(0, 10, 0, (i - 1) * 85)
                cont.Name = "LocationContainer" .. i
            end
        end
        scrollFrame.CanvasSize = UDim2.new(0, 0, 0, #savedLocations * 85)
        print("Location " .. index .. " deleted")
    end)
    
    -- Tombol Teleport
    local teleportButton = Instance.new("TextButton")
    teleportButton.Size = UDim2.new(0, 40, 0, 20)
    teleportButton.Position = UDim2.new(0, 95, 0, 65)
    teleportButton.Text = "TP"
    teleportButton.BackgroundColor3 = Color3.fromRGB(0, 0, 150)
    teleportButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    teleportButton.Font = Enum.Font.SourceSans
    teleportButton.TextSize = 12
    teleportButton.Parent = container
    
    teleportButton.MouseButton1Click:Connect(function()
        if safeTeleport(position) then
            print("Teleported to location " .. index)
        end
    end)
    
    container.Name = "LocationContainer" .. index
    
    -- Update ukuran scroll frame
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, index * 85)
end

-- Event untuk Save Location
saveButton.MouseButton1Click:Connect(function()
    if not humanoidRootPart then
        print("Character not ready, please wait...")
        return
    end
    local position = humanoidRootPart.Position
    table.insert(savedLocations, {position = position, note = ""})
    createLocationButton(#savedLocations, savedLocations[#savedLocations])
    scrollFrame.Visible = true
    print("Location saved: " .. tostring(position))
end)

-- Event untuk Save File
saveFileButton.MouseButton1Click:Connect(function()
    if writefile then
        local fileName = fileNameBox.Text
        if fileName == "" then fileName = "teleport_locations.json" end
        local data = {}
        for i, loc in ipairs(savedLocations) do
            data[i] = {
                position = {loc.position.X, loc.position.Y, loc.position.Z},
                note = loc.note
            }
        end
        local jsonData = game:GetService("HttpService"):JSONEncode(data)
        writefile(fileName, jsonData)
        print("Locations saved to file: " .. fileName)
    else
        print("Writefile not supported")
    end
end)

-- Event untuk Load File
loadFileButton.MouseButton1Click:Connect(function()
    if readfile and isfile then
        local fileName = fileNameBox.Text
        if fileName == "" then fileName = "teleport_locations.json" end
        if isfile(fileName) then
            local jsonData = readfile(fileName)
            local data = game:GetService("HttpService"):JSONDecode(jsonData)
            savedLocations = {}
            for i, loc in ipairs(data) do
                savedLocations[i] = {
                    position = Vector3.new(loc.position[1], loc.position[2], loc.position[3]),
                    note = loc.note
                }
            end
            -- Clear existing containers
            for _, child in ipairs(scrollFrame:GetChildren()) do
                if child:IsA("Frame") then
                    child:Destroy()
                end
            end
            -- Recreate buttons
            for i, locData in ipairs(savedLocations) do
                createLocationButton(i, locData)
            end
            scrollFrame.Visible = #savedLocations > 0
            print("Locations loaded from file: " .. fileName)
        else
            print("File not found: " .. fileName)
        end
    else
        print("Readfile not supported")
    end
end)

loopBox.FocusLost:Connect(function()
    local num = tonumber(loopBox.Text)
    if num and num > 0 then
        loopCount = num
    else
        loopBox.Text = tostring(loopCount)
    end
end)
loadDefaultButton.MouseButton1Click:Connect(function()
    if readfile and isfile then
        local fileName = "teleport_locations.json"
        if isfile(fileName) then
            local jsonData = readfile(fileName)
            local data = game:GetService("HttpService"):JSONDecode(jsonData)
            savedLocations = {}
            for i, loc in ipairs(data) do
                savedLocations[i] = {
                    position = Vector3.new(loc.position[1], loc.position[2], loc.position[3]),
                    note = loc.note
                }
            end
            -- Clear existing containers
            for _, child in ipairs(scrollFrame:GetChildren()) do
                if child:IsA("Frame") then
                    child:Destroy()
                end
            end
            -- Recreate buttons
            for i, locData in ipairs(savedLocations) do
                createLocationButton(i, locData)
            end
            scrollFrame.Visible = #savedLocations > 0
            fileNameBox.Text = fileName  -- Update TextBox
            print("Locations loaded from default file: " .. fileName)
        else
            print("Default file not found: " .. fileName)
        end
    else
        print("Readfile not supported")
    end
end)

-- Event untuk Auto Summit
autoSummitButton.MouseButton1Click:Connect(function()
    if #savedLocations == 0 then
        print("No locations saved")
        return
    end
    isAutoSummit = true
    stopAuto = false
    print("Starting Auto Summit")
    while isAutoSummit and not stopAuto do
        for i, loc in ipairs(savedLocations) do
            if not humanoidRootPart or stopAuto then break end
            if safeTeleport(loc.position) then
                print("Teleported to location " .. i)
                wait(2)  -- Delay between teleports
            else
                print("Failed to teleport to location " .. i)
                break
            end
        end
        if not stopAuto then
            -- Bunuh diri setelah sequence
            if humanoidRootPart then
                local humanoid = character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.Health = 0
                    wait(2)  -- Delay sebelum respawn
                end
            end
        end
    end
    print("Auto Summit stopped")
end)

-- Event untuk Stop
stopButton.MouseButton1Click:Connect(function()
    stopAuto = true
    isAutoSummit = false
    print("Stopping Auto Summit")
end)

-- Event untuk Minimize
local isMinimized = false
local originalSize = UDim2.new(0, 350, 0, 500)
local minimizedSize = UDim2.new(0, 350, 0, 50)
minimizeButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        TweenService:Create(mainFrame, TweenInfo.new(0.3), {Size = minimizedSize}):Play()
        minimizeButton.Text = "+"
        -- Hide other elements
        saveButton.Visible = false
        saveFileButton.Visible = false
        loadFileButton.Visible = false
        loadDefaultButton.Visible = false
        startButton.Visible = false
        toggleButton.Visible = false
        scrollFrame.Visible = false
        fileNameBox.Visible = false
        loopBox.Visible = false
        autoSummitButton.Visible = false
        stopButton.Visible = false
    else
        TweenService:Create(mainFrame, TweenInfo.new(0.3), {Size = originalSize}):Play()
        minimizeButton.Text = "-"
        -- Show other elements
        saveButton.Visible = true
        saveFileButton.Visible = true
        loadFileButton.Visible = true
        loadDefaultButton.Visible = true
        startButton.Visible = true
        toggleButton.Visible = true
        scrollFrame.Visible = #savedLocations > 0
        fileNameBox.Visible = true
        loopBox.Visible = true
        autoSummitButton.Visible = true
        stopButton.Visible = true
    end
end)

-- Event untuk Start
startButton.MouseButton1Click:Connect(function()
    if #savedLocations == 0 then
        print("No locations saved")
        return
    end
    print("Starting teleport sequence")
    for loop = 1, loopCount do
        if stopAuto then break end
        for i, loc in ipairs(savedLocations) do
            if not humanoidRootPart or stopAuto then break end
            if safeTeleport(loc.position) then
                print("Teleported to location " .. i .. " (loop " .. loop .. ")")
                wait(2)  -- Additional delay between teleports
            else
                print("Failed to teleport to location " .. i)
                break
            end
        end
        if loop < loopCount and not stopAuto then
            -- Bunuh diri setelah setiap loop kecuali yang terakhir
            if humanoidRootPart then
                local humanoid = character:FindFirstChild("Humanoid")
                if humanoid then
                    humanoid.Health = 0
                    wait(2)  -- Delay sebelum respawn
                end
            end
        end
    end
    print("Teleport sequence completed")
end)

-- Load lokasi yang sudah ada (jika ada)
for i, data in ipairs(savedLocations) do
    createLocationButton(i, data)
end
if #savedLocations > 0 then
    scrollFrame.Visible = true
end

-- Event untuk Toggle
local isVisible = false
toggleButton.MouseButton1Click:Connect(function()
    isVisible = not isVisible
    scrollFrame.Visible = isVisible
    toggleButton.Text = isVisible and "▲" or "▼"
end)

-- Draggable functionality
local dragging = false
local dragInput
local dragStart
local startPos

local function updateInput(input)
    local delta = input.Position - dragStart
    local newPos = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    TweenService:Create(mainFrame, TweenInfo.new(0.1), {Position = newPos}):Play()
end

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

mainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        updateInput(input)
    end
end)