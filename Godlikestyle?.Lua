-- PULSE CAT UI [GODCANDY STYLE] + MM2 CHEAT LOGIC
-- Инжектор: Delta / Fluxus / Wave
-- Клавиша открытия: Right Shift

local player = game:GetService("Players").LocalPlayer
local uis = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local plr = player
local RunService = runService

-- Настройки UI
local ToggleKey = Enum.KeyCode.RightShift
local IsOpen = true

-- Цвета
local Colors = {
    Background = Color3.fromRGB(25, 25, 25),
    Sidebar = Color3.fromRGB(35, 35, 35),
    TabActive = Color3.fromRGB(255, 0, 255),
    TabInactive = Color3.fromRGB(50, 50, 50),
    Text = Color3.fromRGB(255, 255, 255),
    TextActive = Color3.fromRGB(0, 0, 0),
    Accent = Color3.fromRGB(0, 255, 255),
    Green = Color3.fromRGB(0, 150, 0)
}

-- ==========================================
-- CHEAT MODULES (ЛОГИКА)
-- ==========================================
local AutoFarm = {Enabled=false, Range=500}
function AutoFarm:GetMurderer()
    for _,p in pairs(game.Players:GetPlayers()) do
        if p~=plr and p.Backpack:FindFirstChild("Knife") then return p end
    end
end
function AutoFarm:GetGun()
    if not plr.Character then return end
    for _,t in pairs(plr.Character:GetChildren()) do if t.Name=="Gun" then return t end end
end
function AutoFarm:GetKnife()
    if not plr.Character then return end
    for _,t in pairs(plr.Character:GetChildren()) do if t.Name=="Knife" then return t end end
end
function AutoFarm:Shoot()
    local m = self:GetMurderer()
    local g = self:GetGun()
    if m and g and m.Character and m.Character:FindFirstChild("Head") then
        local remote = g:FindFirstChild("Fire")
        if remote then remote:FireServer(m.Character.Head.Position) end
    end
end
function AutoFarm:Stab()
    local m = self:GetMurderer()
    local k = self:GetKnife()
    if m and k and m.Character and plr.Character then
        local root = m.Character:FindFirstChild("HumanoidRootPart")
        if root and (root.Position - plr.Character.HumanoidRootPart.Position).Magnitude < self.Range then
            plr.Character.HumanoidRootPart.CFrame = root.CFrame * CFrame.new(0,0,2)
            k:Activate()
        end
    end
end
RunService.RenderStepped:Connect(function()
    if AutoFarm.Enabled then AutoFarm:Shoot() AutoFarm:Stab() end
end)

local ESP = {Enabled=false, Drawings={}}
function ESP:Create(p, color)
    if self.Drawings[p] then return end
    local head = p.Character and p.Character:FindFirstChild("Head")
    if not head then return end
    local box = Drawing.new("Square")
    box.Visible=false box.Color=color box.Thickness=2 box.Filled=false
    local name = Drawing.new("Text")
    name.Visible=false name.Color=color name.Size=16 name.Center=true name.Outline=true name.Text=p.Name
    self.Drawings[p] = {box=box, name=name}
end
function ESP:Update()
    for p,d in pairs(self.Drawings) do
        if not p.Character or not p.Character:FindFirstChild("Head") then
            d.box.Visible=false d.name.Visible=false continue
        end
        local head = p.Character.Head
        local pos, on = workspace.CurrentCamera:WorldToViewportPoint(head.Position)
        if on then
            local dist = (workspace.CurrentCamera.CFrame.Position - head.Position).Magnitude
            d.name.Position = Vector2.new(pos.X, pos.Y-20)
            d.name.Visible = true
            d.name.Text = p.Name.." ["..math.floor(dist).."m]"
            d.box.Size = Vector2.new(math.clamp(1000/dist,20,100), math.clamp(1500/dist,40,200))
            d.box.Position = Vector2.new(pos.X-d.box.Size.X/2, pos.Y-d.box.Size.Y/2)
            d.box.Visible = true
        else
            d.box.Visible=false d.name.Visible=false
        end
    end
end
RunService.RenderStepped:Connect(function()
    if ESP.Enabled then ESP:Update() end
end)

local Movement = {SpeedEnabled=false, FlyEnabled=false, NoClipEnabled=false, Speed=50, FlySpeed=100}
local flyPart
function Movement:ApplySpeed()
    if self.SpeedEnabled and plr.Character and plr.Character:FindFirstChild("Humanoid") then
        plr.Character.Humanoid.WalkSpeed = self.Speed
    end
end
function Movement:ApplyFly()
    if not self.FlyEnabled then return end
    local char = plr.Character
    if not char then return end
    local root = char.HumanoidRootPart
    if not flyPart then
        flyPart = Instance.new("BodyVelocity")
        flyPart.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        flyPart.Velocity = Vector3.new(0,0,0)
        flyPart.Parent = root
    end
    local cam = workspace.CurrentCamera
    local dir = Vector3.new(0,0,0)
    if uis:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
    if uis:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
    if uis:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
    if uis:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
    if uis:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
    if uis:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
    flyPart.Velocity = dir * self.FlySpeed
end
function Movement:ApplyNoClip()
    if self.NoClipEnabled and plr.Character then
        for _,v in pairs(plr.Character:GetDescendants()) do
            if v:IsA("BasePart") and v.CanCollide then v.CanCollide=false end
        end
    end
end
RunService.Stepped:Connect(function()
    Movement:ApplySpeed()
    Movement:ApplyFly()
    Movement:ApplyNoClip()
end)

local KillAura = {Enabled=false, Range=20}
RunService.RenderStepped:Connect(function()
    if not KillAura.Enabled then return end
    local char = plr.Character
    if not char then return end
    for _,p in pairs(game.Players:GetPlayers()) do
        if p~=plr and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local root = p.Character.HumanoidRootPart
            if (root.Position - char.HumanoidRootPart.Position).Magnitude < KillAura.Range then
                local knife = char:FindFirstChild("Knife")
                if knife then
                    char.HumanoidRootPart.CFrame = root.CFrame * CFrame.new(0,0,1)
                    knife:Activate()
                end
            end
        end
    end
end)

local GodMode = {Enabled=false}
RunService.Stepped:Connect(function()
    if GodMode.Enabled and plr.Character then
        local hum = plr.Character:FindFirstChild("Humanoid")
        if hum then hum.Health = hum.MaxHealth end
    end
end)

-- ==========================================
-- UI (ТВОЯ БАЗА)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = player:WaitForChild("PlayerGui")
ScreenGui.Name = "PulseCatUI"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Parent = ScreenGui
MainFrame.Size = UDim2.new(0, 550, 0, 350)
MainFrame.Position = UDim2.new(0.5, -275, 0.5, -175)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = IsOpen
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local TopBar = Instance.new("Frame")
TopBar.Parent = MainFrame
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Colors.Sidebar
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Parent = TopBar
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "godcandy 🌲 ❄️"
Title.TextColor3 = Color3.fromRGB(0, 150, 255)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 18
Title.TextXAlignment = Enum.TextXAlignment.Left

local CloseBtn = Instance.new("TextButton")
CloseBtn.Parent = TopBar
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 2.5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 14
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 6)
CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    IsOpen = false
end)

local Sidebar = Instance.new("Frame")
Sidebar.Parent = MainFrame
Sidebar.Size = UDim2.new(0, 120, 1, -35)
Sidebar.Position = UDim2.new(0, 0, 0, 35)
Sidebar.BackgroundColor3 = Colors.Sidebar
Sidebar.BorderSizePixel = 0
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local Content = Instance.new("Frame")
Content.Parent = MainFrame
Content.Size = UDim2.new(1, -120, 1, -35)
Content.Position = UDim2.new(0, 120, 0, 35)
Content.BackgroundColor3 = Colors.Background
Content.BorderSizePixel = 0
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 10)

local Tabs = {"Main", "PvP", "Visual", "Misc", "Config"}
local TabButtons = {}

-- Хелпер: кнопка-тумблер
local function CreateToggle(parent, text, callback, yPos)
    local btn = Instance.new("TextButton")
    btn.Parent = parent
    btn.Size = UDim2.new(0, 250, 0, 35)
    btn.Position = UDim2.new(0, 20, 0, yPos)
    btn.BackgroundColor3 = Colors.TabInactive
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Colors.Text
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    local state = false
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.BackgroundColor3 = state and Colors.Green or Colors.TabInactive
        btn.Text = text .. ": " .. (state and "ON" or "OFF")
        callback(state)
    end)
    return btn
end

local function SwitchTab(tabName)
    for name, btn in pairs(TabButtons) do
        if name == tabName then
            btn.BackgroundColor3 = Colors.TabActive
            btn.TextColor3 = Colors.TextActive
        else
            btn.BackgroundColor3 = Colors.TabInactive
            btn.TextColor3 = Colors.Text
        end
    end
    
    for _, child in pairs(Content:GetChildren()) do
        if child:IsA("TextButton") or child:IsA("TextLabel") then
            child:Destroy()
        end
    end
    
    if tabName == "Main" then
        local label = Instance.new("TextLabel")
        label.Parent = Content
        label.Size = UDim2.new(1, 0, 0, 50)
        label.Position = UDim2.new(0, 0, 0, 20)
        label.BackgroundTransparency = 1
        label.Text = "PULSE CAT | godcandy edition"
        label.TextColor3 = Colors.Accent
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 20
        local sub = Instance.new("TextLabel")
        sub.Parent = Content
        sub.Size = UDim2.new(1, 0, 0, 30)
        sub.Position = UDim2.new(0, 0, 0, 60)
        sub.BackgroundTransparency = 1
        sub.Text = "Либо так, либо никак."
        sub.TextColor3 = Color3.fromRGB(150,150,150)
        sub.Font = Enum.Font.SourceSans
        sub.TextSize = 14
    elseif tabName == "PvP" then
        CreateToggle(Content, "Auto Farm", function(v) AutoFarm.Enabled=v end, 20)
        CreateToggle(Content, "Kill Aura", function(v) KillAura.Enabled=v end, 65)
        CreateToggle(Content, "God Mode", function(v) GodMode.Enabled=v end, 110)
    elseif tabName == "Visual" then
        CreateToggle(Content, "ESP Players", function(v)
            ESP.Enabled=v
            if v then
                for _,p in pairs(game.Players:GetPlayers()) do
                    if p~=plr then ESP:Create(p, Color3.fromRGB(255,0,0)) end
                end
            else
                for _,d in pairs(ESP.Drawings) do d.box.Visible=false d.name.Visible=false end
            end
        end, 20)
    elseif tabName == "Misc" then
        CreateToggle(Content, "Speed Hack", function(v) Movement.SpeedEnabled=v end, 20)
        CreateToggle(Content, "Fly", function(v)
            Movement.FlyEnabled=v
            if not v and flyPart then flyPart:Destroy() flyPart=nil end
        end, 65)
        CreateToggle(Content, "NoClip", function(v) Movement.NoClipEnabled=v end, 110)
    elseif tabName == "Config" then
        local label = Instance.new("TextLabel")
        label.Parent = Content
        label.Size = UDim2.new(1, 0, 0, 30)
        label.Position = UDim2.new(0, 0, 0, 20)
        label.BackgroundTransparency = 1
        label.Text = "Config — в разработке"
        label.TextColor3 = Colors.Text
        label.Font = Enum.Font.SourceSansBold
        label.TextSize = 16
    end
end

for i, tabName in ipairs(Tabs) do
    local btn = Instance.new("TextButton")
    btn.Parent = Sidebar
    btn.Size = UDim2.new(1, -20, 0, 35)
    btn.Position = UDim2.new(0, 10, 0, 10 + (i-1)*45)
    btn.BackgroundColor3 = Colors.TabInactive
    btn.Text = tabName
    btn.TextColor3 = Colors.Text
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 14
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    btn.MouseButton1Click:Connect(function() SwitchTab(tabName) end)
    TabButtons[tabName] = btn
end

SwitchTab("Main")

uis.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == ToggleKey then
        IsOpen = not IsOpen
        MainFrame.Visible = IsOpen
    end
end)
-- LIMBO CAT: MEGA TABS + 20 FUNCS + CONFIG SYSTEM
-- Вставляй ПЕРЕД финальным print

local HttpService = game:GetService("HttpService")
local ConfigFile = "LimboCatConfig.json"

local DefaultConfig = {
    AutoFarm = false,
    KillAura = false,
    GodMode = false,
    ESP = false,
    Speed = false,
    Fly = false,
    NoClip = false,
    SpeedValue = 50,
    FlySpeed = 100,
    KillAuraRange = 20,
    AutoFarmRange = 500
}

local Config = {}
for k, v in pairs(DefaultConfig) do Config[k] = v end

local function SaveConfig()
    if writefile then
        writefile(ConfigFile, HttpService:JSONEncode(Config))
        print("[LIMBO CAT] Config saved.")
    else
        print("[LIMBO CAT] writefile недоступен (не Delta/Fluxus?)")
    end
end

local function LoadConfig()
    if isfile and isfile(ConfigFile) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(ConfigFile)) end)
        if ok and data then
            for k, v in pairs(data) do Config[k] = v end
            print("[LIMBO CAT] Config loaded.")
        end
    else
        print("[LIMBO CAT] Config not found, using defaults.")
    end
end

local function BuildMegaTabs(ScreenGui, Colors)
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 750, 0, 480)
    Main.Position = UDim2.new(0.5, -375, 0.5, -240)
    Main.BackgroundColor3 = Colors.Background or Color3.fromRGB(25,25,25)
    Main.BorderSizePixel = 0
    Main.Parent = ScreenGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 10)

    local Scroll = Instance.new("ScrollingFrame")
    Scroll.Size = UDim2.new(0, 160, 1, -10)
    Scroll.Position = UDim2.new(0, 5, 0, 5)
    Scroll.BackgroundColor3 = Colors.Sidebar or Color3.fromRGB(35,35,35)
    Scroll.BorderSizePixel = 0
    Scroll.ScrollBarThickness = 4
    Scroll.Parent = Main
    Instance.new("UICorner", Scroll).CornerRadius = UDim.new(0, 8)

    local Content = Instance.new("Frame")
    Content.Size = UDim2.new(1, -175, 1, -10)
    Content.Position = UDim2.new(0, 170, 0, 5)
    Content.BackgroundColor3 = Colors.Background or Color3.fromRGB(25,25,25)
    Content.BorderSizePixel = 0
    Content.Parent = Main
    Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 8)

    local Tabs = {
        "Combat", "Movement", "Visual", "World", "Player", "Misc",
        "Exploits", "Fun", "Settings", "Config", "Scripts", "Debug"
    }

    local BtnY = 5
    local TabButtons = {}

    local function ClearContent()
        for _, c in ipairs(Content:GetChildren()) do
            if c:IsA("TextButton") or c:IsA("TextLabel") or c:IsA("ScrollingFrame") then
                c:Destroy()
            end
        end
    end

    local function AddToggle(parent, text, key, yPos)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 32)
        btn.Position = UDim2.new(0, 5, 0, yPos)
        btn.BackgroundColor3 = Config[key] and (Colors.Green or Color3.fromRGB(0,150,0))
                            or (Colors.TabInactive or Color3.fromRGB(50,50,50))
        btn.Text = text .. ": " .. (Config[key] and "ON" or "OFF")
        btn.TextColor3 = Colors.Text or Color3.fromRGB(255,255,255)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextSize = 13
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        btn.MouseButton1Click:Connect(function()
            Config[key] = not Config[key]
            btn.BackgroundColor3 = Config[key] and (Colors.Green or Color3.fromRGB(0,150,0))
                                or (Colors.TabInactive or Color3.fromRGB(50,50,50))
            btn.Text = text .. ": " .. (Config[key] and "ON" or "OFF")
            -- Привязка к твоим модулям:
            if key == "AutoFarm" and AutoFarm then AutoFarm.Enabled = Config[key] end
            if key == "KillAura" and KillAura then KillAura.Enabled = Config[key] end
            if key == "GodMode" and GodMode then GodMode.Enabled = Config[key] end
            if key == "ESP" and ESP then ESP.Enabled = Config[key] end
            if key == "Speed" and Movement then Movement.SpeedEnabled = Config[key] end
            if key == "Fly" and Movement then Movement.FlyEnabled = Config[key] end
            if key == "NoClip" and Movement then Movement.NoClipEnabled = Config[key] end
        end)
        return btn
    end

    local function Build20Functions(tabName)
        ClearContent()
        local ScrollList = Instance.new("ScrollingFrame")
        ScrollList.Size = UDim2.new(1, -10, 1, -10)
        ScrollList.Position = UDim2.new(0, 5, 0, 5)
        ScrollList.BackgroundTransparency = 1
        ScrollList.ScrollBarThickness = 4
        ScrollList.Parent = Content

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 5)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = ScrollList

        if tabName == "Config" then
            -- Спец-вкладка конфигов
            local save = Instance.new("TextButton")
            save.Size = UDim2.new(1, -10, 0, 35)
            save.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            save.Text = "SAVE CONFIG"
            save.TextColor3 = Color3.fromRGB(255,255,255)
            save.Font = Enum.Font.SourceSansBold
            save.Parent = ScrollList
            Instance.new("UICorner", save).CornerRadius = UDim.new(0, 6)
            save.MouseButton1Click:Connect(SaveConfig)

            local load = Instance.new("TextButton")
            load.Size = UDim2.new(1, -10, 0, 35)
            load.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            load.Text = "LOAD CONFIG"
            load.TextColor3 = Color3.fromRGB(255,255,255)
            load.Font = Enum.Font.SourceSansBold
            load.Parent = ScrollList
            Instance.new("UICorner", load).CornerRadius = UDim.new(0, 6)
            load.MouseButton1Click:Connect(LoadConfig)

            local reset = Instance.new("TextButton")
            reset.Size = UDim2.new(1, -10, 0, 35)
            reset.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
            reset.Text = "RESET CONFIG"
            reset.TextColor3 = Color3.fromRGB(255,255,255)
            reset.Font = Enum.Font.SourceSansBold
            reset.Parent = ScrollList
            Instance.new("UICorner", reset).CornerRadius = UDim.new(0, 6)
            reset.MouseButton1Click:Connect(function()
                for k, v in pairs(DefaultConfig) do Config[k] = v end
                print("[LIMBO CAT] Config reset.")
                Build20Functions("Config")
            end)
            return
        end

        -- Обычные вкладки: 20 кнопок-функций
        for i = 1, 20 do
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 32)
            btn.BackgroundColor3 = Colors.TabInactive or Color3.fromRGB(50,50,50)
            btn.Text = string.format("%s | Func %02d", tabName, i)
            btn.TextColor3 = Colors.Text or Color3.fromRGB(255,255,255)
            btn.Font = Enum.Font.SourceSansBold
            btn.TextSize = 13
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.Parent = ScrollList
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            btn.MouseButton1Click:Connect(function()
                btn.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                task.delay(0.2, function() btn.BackgroundColor3 = Colors.TabInactive or Color3.fromRGB(50,50,50) end)
                print(string.format("[LIMBO CAT] %s -> Func %02d", tabName, i))
                -- Сюда вешай 240 функций: Combat/1..20, Movement/1..20 и т.д.
            end)
        end

        ScrollList.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
        layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            ScrollList.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
        end)
    end

    local function SwitchTab(name)
        for n, b in pairs(TabButtons) do
            b.BackgroundColor3 = (n == name) and (Colors.TabActive or Color3.fromRGB(255,0,255))
                                or (Colors.TabInactive or Color3.fromRGB(50,50,50))
            b.TextColor3 = (n == name) and (Colors.TextActive or Color3.fromRGB(0,0,0))
                                or (Colors.Text or Color3.fromRGB(255,255,255))
        end
        Build20Functions(name)
    end

    for i, name in ipairs(Tabs) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, -10, 0, 30)
        b.Position = UDim2.new(0, 5, 0, BtnY)
        b.BackgroundColor3 = Colors.TabInactive or Color3.fromRGB(50,50,50)
        b.Text = name
        b.TextColor3 = Colors.Text or Color3.fromRGB(255,255,255)
        b.Font = Enum.Font.SourceSansBold
        b.TextSize = 13
        b.Parent = Scroll
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(function() SwitchTab(name) end)
        TabButtons[name] = b
        BtnY = BtnY + 35
    end

    Scroll.CanvasSize = UDim2.new(0, 0, 0, BtnY + 10)
    SwitchTab(Tabs[1])
    return Main
end

-- Инициализация
LoadConfig()
local Mega = BuildMegaTabs(ScreenGui, Colors)
print("PULSE CAT + MM2 CHEAT LOADED. Либо так, либо никак.")
