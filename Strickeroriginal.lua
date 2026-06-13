local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("StrikerHubV5") then
    PlayerGui:FindFirstChild("StrikerHubV5"):Destroy()
end

-- Cấu hình trạng thái
local AutoBasicChest = false
local AutoDivineChest = false
local KillAuraEnabled = false

local AttackRange = 100 
local CustomDamage = 999999999999

----------------------------------------------------------------
-- CHỨC NĂNG LOGIC TỐC ĐỘ CAO
----------------------------------------------------------------

-- Vòng lặp mở rương giữ nguyên để tránh crash game
task.spawn(function()
    while task.wait(0.3) do
        if AutoBasicChest then
            pcall(function() ReplicatedStorage.Events.GameRemoteFunction:InvokeServer("AttemptRollGachaChest", "Basic") end)
        end
        if AutoDivineChest then
            pcall(function() ReplicatedStorage.Events.GameRemoteFunction:InvokeServer("AttemptRollGachaChest", "Divine") end)
        end
    end
end)

local function getWeapon()
    local character = LocalPlayer.Character
    if not character then return nil end
    local steelTool = character:FindFirstChild("Steel")
    if steelTool and steelTool:IsA("Tool") then return steelTool end
    local tool = character:FindFirstChildOfClass("Tool")
    if tool then return tool end
    return nil
end

-- Hàm thực thi đòn đánh spam liên hồi không delay
local function attackAllEnemies()
    local character = LocalPlayer.Character
    local tool = getWeapon()
    if not character or not tool or not character:FindFirstChild("HumanoidRootPart") then return end
    local myHrp = character.HumanoidRootPart

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid") then
            local enemyModel = player.Character
            local enemyHrp = enemyModel.HumanoidRootPart
            local enemyHum = enemyModel:FindFirstChildOfClass("Humanoid")
            
            if enemyHum.Health > 0 then
                local distance = (myHrp.Position - enemyHrp.Position).Magnitude
                if distance <= AttackRange then
                    local direction = (enemyHrp.Position - myHrp.Position).Unit
                    
                    local args = {
                        [1] = "AttemptWeaponHit",
                        [2] = {
                            ["hitboxOffset"] = Vector3.new(0, 0, -1.5),
                            ["knockback"] = 50,
                            ["shouldLock"] = true,
                            ["shouldSlow"] = true,
                            ["attackCycleData"] = {["knockbackMul"] = 1, ["slowMult"] = 0.2, ["slowTime"] = 1.5, ["lungeMul"] = 1, ["attackTime"] = 0.65},
                            ["isCritical"] = true,
                            ["weaponDefinition"] = {
                                ["attackCycle"] = {
                                    ["1"] = {["knockbackMul"] = 1, ["slowMult"] = 0.2, ["slowTime"] = 1.5, ["lungeMul"] = 1, ["attackTime"] = 0.65},
                                    ["2"] = {["lungeMult"] = 1, ["slowMult"] = 0.2, ["slowTime"] = 1.5, ["knockbackMult"] = 1, ["attackTime"] = 0.65},
                                    ["3"] = {["lungeMult"] = 0.75, ["slowMult"] = 0.2, ["slowTime"] = 1.5, ["knockbackMult"] = 1.5, ["attackTime"] = 0.7166666666666667},
                                    ["4"] = {["lungeMult"] = 2.25, ["hitboxOffsetAdd"] = Vector3.new(0, 0, -1.5), ["slowMult"] = 0.2, ["slowTime"] = 1.5, ["hitboxSizeAdd"] = Vector3.new(0, 0, 3), ["knockbackMult"] = 2.25, ["attackTime"] = 0.9833333333333333}
                                },
                                ["attackOrder"] = {[1] = "1", [2] = "2", [3] = "3", [4] = "4"}
                            },
                            ["attackCooldown"] = 0,
                            ["hitboxSize"] = Vector3.new(9, 14, 8),
                            ["lungeKnockback"] = 55,
                            ["slowTime"] = 1.5,
                            ["slowMult"] = 0.2,
                            ["cycleIndex"] = 1,
                            ["damage"] = 1e30,
                            ["tool"] = tool,
                            ["shouldLunge"] = true
                        },
                        [3] = {
                            [1] = {
                                ["knockback"] = 50,
                                ["isClosestEnemy"] = true,
                                ["origin"] = myHrp.Position,
                                ["enemyModel"] = enemyModel,
                                ["distance"] = distance,
                                ["direction"] = direction
                            }
                        }
                    }
                    
                    -- Thực thi bất đồng bộ siêu tốc
                    task.spawn(function()
                        pcall(function() ReplicatedStorage.Events.GameRemoteFunction:InvokeServer(unpack(args)) end)
                    end)
                end
            end
        end
    end
end

-- Kích hoạt đòn đánh theo từng khung hình (Spam tối đa)
RunService.Heartbeat:Connect(function()
    if KillAuraEnabled then
        attackAllEnemies()
    end
end)

----------------------------------------------------------------
-- GIAO DIỆN HIỆN ĐẠI (MODERN SMOOTH UI)
----------------------------------------------------------------

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "StrikerHubV5"
ScreenGui.Parent = PlayerGui
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.35, 0, 0.35, 0)
MainFrame.Size = UDim2.new(0, 380, 0, 240)
MainFrame.Active = true
MainFrame.Draggable = true

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Thickness = 1.2
UIStroke.Color = Color3.fromRGB(45, 48, 65)
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke.Parent = MainFrame

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Parent = MainFrame
Sidebar.BackgroundColor3 = Color3.fromRGB(10, 11, 15)
Sidebar.BorderSizePixel = 0
Sidebar.Size = UDim2.new(0, 100, 1, 0)

local SidebarCorner = Instance.new("UICorner")
SidebarCorner.CornerRadius = UDim.new(0, 12)
SidebarCorner.Parent = Sidebar

local Logo = Instance.new("TextLabel")
Logo.Parent = Sidebar
Logo.BackgroundTransparency = 1
Logo.Position = UDim2.new(0, 0, 0, 15)
Logo.Size = UDim2.new(1, 0, 0, 25)
Logo.Font = Enum.Font.GothamBold
Logo.Text = "STRIKER"
Logo.TextColor3 = Color3.fromRGB(120, 130, 255)
Logo.TextSize = 14

local TabChestBtn = Instance.new("TextButton")
TabChestBtn.Name = "TabChestBtn"
TabChestBtn.Parent = Sidebar
TabChestBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 35)
TabChestBtn.Position = UDim2.new(0, 8, 0, 55)
TabChestBtn.Size = UDim2.new(0, 84, 0, 32)
TabChestBtn.Font = Enum.Font.GothamMedium
TabChestBtn.Text = "Chest"
TabChestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
TabChestBtn.TextSize = 13
Instance.new("UICorner", TabChestBtn).CornerRadius = UDim.new(0, 6)

local TabKillBtn = Instance.new("TextButton")
TabKillBtn.Name = "TabKillBtn"
TabKillBtn.Parent = Sidebar
TabKillBtn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
TabKillBtn.BackgroundTransparency = 1
TabKillBtn.Position = UDim2.new(0, 8, 0, 95)
TabKillBtn.Size = UDim2.new(0, 84, 0, 32)
TabKillBtn.Font = Enum.Font.GothamMedium
TabKillBtn.Text = "Kill Aura"
TabKillBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
TabKillBtn.TextSize = 13
Instance.new("UICorner", TabKillBtn).CornerRadius = UDim.new(0, 6)

local Container = Instance.new("Frame")
Container.Name = "Container"
Container.Parent = MainFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 115, 0, 0)
Container.Size = UDim2.new(1, -115, 1, 0)

local function createToggle(parent, text, pos)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.BackgroundColor3 = Color3.fromRGB(30, 32, 45)
    btn.Position = pos
    btn.Size = UDim2.new(0.9, 0, 0, 38)
    btn.Font = Enum.Font.GothamMedium
    btn.Text = text .. " : OFF"
    btn.TextColor3 = Color3.fromRGB(230, 230, 235)
    btn.TextSize = 12
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    
    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1
    stroke.Color = Color3.fromRGB(50, 53, 70)
    stroke.Parent = btn
    
    return btn, stroke
end

-- ==================== TAB 1: CHEST ====================
local TabChestFrame = Instance.new("Frame")
TabChestFrame.Name = "TabChestFrame"
TabChestFrame.Parent = Container
TabChestFrame.BackgroundTransparency = 1
TabChestFrame.Size = UDim2.new(1, 0, 1, 0)

local ChestTitle = Instance.new("TextLabel")
ChestTitle.Parent = TabChestFrame
ChestTitle.BackgroundTransparency = 1
ChestTitle.Position = UDim2.new(0, 0, 0, 15)
ChestTitle.Size = UDim2.new(1, 0, 0, 25)
ChestTitle.Font = Enum.Font.GothamBold
ChestTitle.Text = "Gacha Chest System"
ChestTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
ChestTitle.TextSize = 15
ChestTitle.TextXAlignment = Enum.TextXAlignment.Left

local BasicBtn, BasicStroke = createToggle(TabChestFrame, "Auto Basic Chest", UDim2.new(0, 0, 0, 55))
local DivineBtn, DivineStroke = createToggle(TabChestFrame, "Auto Divine Chest", UDim2.new(0, 0, 0, 105))

-- ==================== TAB 2: KILL ====================
local TabKillFrame = Instance.new("Frame")
TabKillFrame.Name = "TabKillFrame"
TabKillFrame.Parent = Container
TabKillFrame.BackgroundTransparency = 1
TabKillFrame.Size = UDim2.new(1, 0, 1, 0)
TabKillFrame.Visible = false

local KillTitle = Instance.new("TextLabel")
KillTitle.Parent = TabKillFrame
KillTitle.BackgroundTransparency = 1
KillTitle.Position = UDim2.new(0, 0, 0, 15)
KillTitle.Size = UDim2.new(1, 0, 0, 25)
KillTitle.Font = Enum.Font.GothamBold
KillTitle.Text = "Combat Settings"
KillTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
KillTitle.TextSize = 15
KillTitle.TextXAlignment = Enum.TextXAlignment.Left

local KillAuraBtn, KillStroke = createToggle(TabKillFrame, "Max Speed Aura", UDim2.new(0, 0, 0, 55))

local RangeLabel = Instance.new("TextLabel")
RangeLabel.Parent = TabKillFrame
RangeLabel.BackgroundTransparency = 1
RangeLabel.Position = UDim2.new(0, 0, 0, 110)
RangeLabel.Size = UDim2.new(0.4, 0, 0, 30)
RangeLabel.Font = Enum.Font.Gotham
RangeLabel.Text = "Attack Range:"
RangeLabel.TextColor3 = Color3.fromRGB(160, 160, 170)
RangeLabel.TextSize = 12
RangeLabel.TextXAlignment = Enum.TextXAlignment.Left

local RangeInput = Instance.new("TextBox")
RangeInput.Parent = TabKillFrame
RangeInput.BackgroundColor3 = Color3.fromRGB(25, 27, 38)
RangeInput.Position = UDim2.new(0.45, 0, 0, 110)
RangeInput.Size = UDim2.new(0.45, 0, 0, 30)
RangeInput.Font = Enum.Font.GothamBold
RangeInput.Text = tostring(AttackRange)
RangeInput.TextColor3 = Color3.fromRGB(120, 130, 255)
RangeInput.TextSize = 13
Instance.new("UICorner", RangeInput).CornerRadius = UDim.new(0, 6)
local InputStroke = Instance.new("UIStroke")
InputStroke.Thickness = 1
InputStroke.Color = Color3.fromRGB(45, 48, 65)
InputStroke.Parent = RangeInput

----------------------------------------------------------------
-- TƯƠNG TÁC GIAO DIỆN
----------------------------------------------------------------

local function updateToggleVisual(btn, stroke, state, text)
    if state then
        btn.Text = text .. " : ON"
        btn.BackgroundColor3 = Color3.fromRGB(35, 45, 40)
        stroke.Color = Color3.fromRGB(80, 200, 120)
        btn.TextColor3 = Color3.fromRGB(180, 255, 200)
    else
        btn.Text = text .. " : OFF"
        btn.BackgroundColor3 = Color3.fromRGB(30, 32, 45)
        stroke.Color = Color3.fromRGB(50, 53, 70)
        btn.TextColor3 = Color3.fromRGB(230, 230, 235)
    end
end

TabChestBtn.MouseButton1Click:Connect(function()
    TabChestFrame.Visible = true
    TabKillFrame.Visible = false
    TabChestBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 35)
    TabChestBtn.BackgroundTransparency = 0
    TabChestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    TabKillBtn.BackgroundTransparency = 1
    TabKillBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
end)

TabKillBtn.MouseButton1Click:Connect(function()
    TabChestFrame.Visible = false
    TabKillFrame.Visible = true
    TabKillBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 35)
    TabKillBtn.BackgroundTransparency = 0
    TabKillBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    TabChestBtn.BackgroundTransparency = 1
    TabChestBtn.TextColor3 = Color3.fromRGB(150, 150, 160)
end)

BasicBtn.MouseButton1Click:Connect(function()
    AutoBasicChest = not AutoBasicChest
    updateToggleVisual(BasicBtn, BasicStroke, AutoBasicChest, "Auto Basic Chest")
end)

DivineBtn.MouseButton1Click:Connect(function()
    AutoDivineChest = not AutoDivineChest
    updateToggleVisual(DivineBtn, DivineStroke, AutoDivineChest, "Auto Divine Chest")
end)

KillAuraBtn.MouseButton1Click:Connect(function()
    KillAuraEnabled = not KillAuraEnabled
    updateToggleVisual(KillAuraBtn, KillStroke, KillAuraEnabled, "Max Speed Aura")
end)

RangeInput.FocusLost:Connect(function()
    local num = tonumber(RangeInput.Text)
    if num then AttackRange = num else RangeInput.Text = tostring(AttackRange) end
end)
