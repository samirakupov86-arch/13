-- ULTRA HUB | ULTIMATE SIMPLE | DELTA
local player = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "UltraHub"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

-- Кнопка FLING (левая)
local btnFling = Instance.new("TextButton")
btnFling.Size = UDim2.new(0, 120, 0, 50)
btnFling.Position = UDim2.new(0.05, 0, 0.85, 0)
btnFling.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
btnFling.BorderSizePixel = 0
btnFling.Text = "FLING"
btnFling.TextColor3 = Color3.new(1, 1, 1)
btnFling.TextSize = 16
btnFling.Font = Enum.Font.SourceSansBold
btnFling.Parent = gui

-- Кнопка ESP (правая)
local btnEsp = Instance.new("TextButton")
btnEsp.Size = UDim2.new(0, 120, 0, 50)
btnEsp.Position = UDim2.new(0.65, 0, 0.85, 0)
btnEsp.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
btnEsp.BorderSizePixel = 0
btnEsp.Text = "ESP: OFF"
btnEsp.TextColor3 = Color3.new(1, 1, 1)
btnEsp.TextSize = 16
btnEsp.Font = Enum.Font.SourceSansBold
btnEsp.Parent = gui

-- ====== ЛОГИКА ======
local espOn = false
local espConn = nil
local espBoxes = {}

local function getChar()
    local c = player.Character
    if not c or not c.Parent then return nil end
    local h = c:FindFirstChild("Humanoid")
    local r = c:FindFirstChild("HumanoidRootPart")
    if not h or not r or h.Health <= 0 then return nil end
    return c, h, r
end

-- FLING (разовый, по нажатию)
btnFling.Activated:Connect(function()
    local _, _, myRp = getChar()
    if not myRp then return end
    for _, p in pairs(game.Players:GetPlayers()) do
        if p ~= player then
            local c = p.Character
            if c and c.Parent then
                local rp = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso")
                if rp and (rp.Position - myRp.Position).Magnitude <= 40 then
                    pcall(function()
                        local bv = Instance.new("BodyVelocity")
                        bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                        bv.Velocity = (rp.Position - myRp.Position).Unit * 200 + Vector3.new(0, 80, 0)
                        bv.Parent = rp
                        task.delay(0.3, function() if bv and bv.Parent then bv:Destroy() end end)
                    end)
                end
            end
        end
    end
end)

-- ESP (вкл/выкл по нажатию)
btnEsp.Activated:Connect(function()
    espOn = not espOn
    if espOn then
        btnEsp.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        btnEsp.Text = "ESP: ON"
        -- запускаем ESP
        if espConn then espConn:Disconnect() end
        espConn = game:GetService("RunService").RenderStepped:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        local rp = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso")
                        if rp and not espBoxes[p] then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Size = Vector3.new(3, 4.5, 2)
                            box.Color3 = Color3.fromRGB(255, 0, 0)
                            box.Transparency = 0.35
                            box.AlwaysOnTop = true
                            box.Adornee = rp
                            box.Parent = gui
                            espBoxes[p] = box
                        end
                    end
                end
            end
        end)
    else
        btnEsp.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        btnEsp.Text = "ESP: OFF"
        -- выключаем ESP
        if espConn then espConn:Disconnect() end
        for _, box in pairs(espBoxes) do pcall(function() box:Destroy() end) end
        espBoxes = {}
    end
end)

-- респавн (восстановить ESP)
player.CharacterAdded:Connect(function()
    task.wait(0.5)
    if espOn then
        -- перезапуск
        if espConn then espConn:Disconnect() end
        espConn = game:GetService("RunService").RenderStepped:Connect(function()
            for _, p in pairs(game.Players:GetPlayers()) do
                if p ~= player then
                    local c = p.Character
                    if c and c.Parent then
                        local rp = c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("UpperTorso")
                        if rp and not espBoxes[p] then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Size = Vector3.new(3, 4.5, 2)
                            box.Color3 = Color3.fromRGB(255, 0, 0)
                            box.Transparency = 0.35
                            box.AlwaysOnTop = true
                            box.Adornee = rp
                            box.Parent = gui
                            espBoxes[p] = box
                        end
                    end
                end
            end
        end)
    end
end)

print("ULTRA HUB READY - FLING & ESP")
