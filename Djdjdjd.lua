-- ==========================================
-- [[ 🔑 ตั้งค่าระบบคีย์ BOSS PREMIUM ]]
-- ==========================================
local CorrectKey = "BOSS69_PRO" -- 📝 เปลี่ยนคีย์ที่ต้องการตรงนี้
local GetKeyLink = "https://discord.gg/yourserver" -- 🔗 ลิงก์สำหรับกดรับคีย์

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- ลบ UI เก่าทิ้งถ้ามีการรันซ้ำ
if CoreGui:FindFirstChild("BossPremiumKeyUI") then
    CoreGui.BossPremiumKeyUI:Destroy()
end

-- ==========================================
-- [[ 🚀 ฟังก์ชันรันเมนูหลัก (จะทำงานเมื่อคีย์ถูก) ]]
-- ==========================================
local function StartMainScript()
    -- ==========================================
    -- [[ ระบบตรวจจับอุปกรณ์ (Device Detection) ]]
    -- ==========================================
    local UserInputService = game:GetService("UserInputService")

    local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    local IsPC = UserInputService.KeyboardEnabled and UserInputService.MouseEnabled

    local DeviceType = IsPC and "PC" or "Mobile"

    -- ==========================================
    -- [[ ตัวแปรและฟังก์ชันระบบหลัก ]]
    -- ==========================================
    local CoreGui = game:GetService("CoreGui")
    local Lighting = game:GetService("Lighting")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")

    local SelectedPlayer = nil
    local NoclipLoop = nil

    -- State Variables สำหรับคีย์ลัดและ UI
    local States = {
        InstantTake = false,
        Noclip = false,
        ESP = false,
        Speed = false,
        Bright = false,
        TPLoop = false
    }

    local ESP_Storage = {}
    local ESP_AddConnection = nil
    local ESP_RemoveConnection = nil

    local SpeedValue = 16
    local BrightValue = 2

    local DefaultBrightness = Lighting.Brightness
    local DefaultClockTime = Lighting.ClockTime
    local DefaultGlobalShadows = Lighting.GlobalShadows

    -- ฟังก์ชันอัปเดตข้อความเป้าหมาย (จะถูกเขียนทับตอนสร้าง UI)
    local UpdateTargetLabel = function(text) end

    -- ฟังก์ชันแจ้งเตือนเวลาใช้คีย์ลัด
    local function Notify(title, text)
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 2
        })
    end

    -- ==========================================
    -- [[ ระบบหน้าต่างรายชื่อ Real-Time (สร้างแยกอิสระ) ]]
    -- ==========================================
    local function SetupPlayerListGUI()
        if CoreGui:FindFirstChild("RealTimePlayerListBOSS") then
            CoreGui.RealTimePlayerListBOSS:Destroy()
        end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "RealTimePlayerListBOSS"
        screenGui.ResetOnSpawn = false
        screenGui.Enabled = false
        screenGui.Parent = CoreGui
        screenGui.DisplayOrder = 2147483647

        local mainFrame = Instance.new("Frame")
        mainFrame.Size = UDim2.new(0, 220, 0, 300)
        mainFrame.Position = UDim2.new(1, -240, 0.5, -150)
        mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
        mainFrame.BorderSizePixel = 0
        mainFrame.Active = true
        mainFrame.Parent = screenGui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = mainFrame

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(60, 60, 70)
        stroke.Thickness = 1.5
        stroke.Parent = mainFrame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, 0, 0, 30)
        title.BackgroundTransparency = 1
        title.Text = " 👥 ผู้เล่นทั้งหมด (Real-Time)"
        title.TextColor3 = Color3.fromRGB(255, 255, 255)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 14
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = mainFrame

        local scrollFrame = Instance.new("ScrollingFrame")
        scrollFrame.Size = UDim2.new(1, -10, 1, -40)
        scrollFrame.Position = UDim2.new(0, 5, 0, 35)
        scrollFrame.BackgroundTransparency = 1
        scrollFrame.BorderSizePixel = 0
        scrollFrame.ScrollBarThickness = 4
        scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
        scrollFrame.Parent = mainFrame

        local listLayout = Instance.new("UIListLayout")
        listLayout.Padding = UDim.new(0, 5)
        listLayout.SortOrder = Enum.SortOrder.LayoutOrder
        listLayout.Parent = scrollFrame

        local dragging, dragInput, dragStart, startPos

        title.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = mainFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)

        title.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then
                local delta = input.Position - dragStart
                mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)

        local function RefreshPlayerList()
            for _, child in pairs(scrollFrame:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
            end

            local players = Players:GetPlayers()
            for _, plr in pairs(players) do
                if plr ~= Players.LocalPlayer then
                    local btn = Instance.new("TextButton")
                    btn.Size = UDim2.new(1, -8, 0, 25)
                    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
                    btn.BorderSizePixel = 0
                    btn.Text = " " .. plr.DisplayName
                    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
                    btn.Font = Enum.Font.GothamSemibold
                    btn.TextSize = 12
                    btn.TextXAlignment = Enum.TextXAlignment.Left
                    btn.Parent = scrollFrame

                    local btnCorner = Instance.new("UICorner")
                    btnCorner.CornerRadius = UDim.new(0, 4)
                    btnCorner.Parent = btn

                    btn.MouseButton1Click:Connect(function()
                        SelectedPlayer = plr
                        
                        for _, child in pairs(scrollFrame:GetChildren()) do
                            if child:IsA("TextButton") then
                                child.TextColor3 = Color3.fromRGB(200, 200, 200)
                                child.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
                            end
                        end
                        btn.TextColor3 = Color3.fromRGB(0, 255, 150)
                        btn.BackgroundColor3 = Color3.fromRGB(60, 60, 65)
                        
                        UpdateTargetLabel(plr.DisplayName)
                    end)
                end
            end
            scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
        end

        RefreshPlayerList()

        Players.PlayerAdded:Connect(function()
            task.wait(0.5)
            RefreshPlayerList()
        end)

        Players.PlayerRemoving:Connect(function(plr)
            task.wait(0.1)
            if SelectedPlayer == plr then 
                SelectedPlayer = nil 
                UpdateTargetLabel("ยังไม่ได้เลือก")
            end
            RefreshPlayerList()
        end)
    end

    SetupPlayerListGUI()

    -- ==========================================
    -- [[ ระบบหลัก (ESP, Fly ฯลฯ) ]]
    -- ==========================================
    local function CreateESP(plr)
        if ESP_Storage[plr] then return end 

        local Billboard = Instance.new("BillboardGui")
        local TextLabel = Instance.new("TextLabel")
        Billboard.Name = "BOSS69_ESP"
        Billboard.Size = UDim2.new(0, 100, 0, 30)
        Billboard.AlwaysOnTop = true
        Billboard.ExtentsOffset = Vector3.new(0, 3, 0)
        Billboard.Parent = CoreGui
        
        TextLabel.Parent = Billboard
        TextLabel.BackgroundTransparency = 1
        TextLabel.Size = UDim2.new(1, 0, 1, 0)
        TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel.TextSize = 10
        
        ESP_Storage[plr] = Billboard
        
        local Connection
        Connection = RunService.Heartbeat:Connect(function()
            if States.ESP and plr.Character and plr.Character:FindFirstChild("Head") and plr.Parent then
                local head = plr.Character.Head
                local hum = plr.Character:FindFirstChildOfClass("Humanoid")
                local lpChar = Players.LocalPlayer.Character
                local dist = 0
                if lpChar and lpChar:FindFirstChild("Head") then
                    dist = math.floor((head.Position - lpChar.Head.Position).Magnitude)
                end
                
                Billboard.Adornee = head
                Billboard.Enabled = true
                TextLabel.Text = string.format("%s\nHP: %d | Dist: %d", plr.DisplayName, (hum and hum.Health or 0), dist)
            else
                Billboard.Enabled = false
                if not plr.Parent then
                    if Billboard then Billboard:Destroy() end
                    if Connection then Connection:Disconnect() end
                    ESP_Storage[plr] = nil
                end
            end
        end)
    end

    local function LoadUltraFlyGUI()
        if CoreGui:FindFirstChild("UltraFlyCustomDrag") then
            CoreGui.UltraFlyCustomDrag.Enabled = true
            return
        end

        local lp = Players.LocalPlayer
        local flying = false
        local flySpeed = 50

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "UltraFlyCustomDrag"
        screenGui.ResetOnSpawn = false
        screenGui.Parent = CoreGui
        screenGui.DisplayOrder = 2147483647

        local mainFrame = Instance.new("Frame")
        mainFrame.Size = UDim2.new(0, 80, 0, 35)
        mainFrame.Position = UDim2.new(0.5, -40, 0.2, 0)
        mainFrame.BackgroundTransparency = 1
        mainFrame.Active = true
        mainFrame.Parent = screenGui

        local function applyStyle(obj, radius, strokeColor)
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(0, radius)
            corner.Parent = obj
            if strokeColor then
                local stroke = Instance.new("UIStroke")
                stroke.Color = strokeColor
                stroke.Thickness = 1.5
                stroke.Transparency = 0.5
                stroke.Parent = obj
            end
        end

        local flyBtn = Instance.new("TextButton")
        flyBtn.Size = UDim2.new(1, 0, 1, 0)
        flyBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
        flyBtn.BorderSizePixel = 0
        flyBtn.Text = IsPC and "FLY (F)" or "FLY"
        flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
        flyBtn.Font = Enum.Font.GothamBold
        flyBtn.TextSize = 14
        flyBtn.Parent = mainFrame
        applyStyle(flyBtn, 8, Color3.fromRGB(255, 60, 60))

        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Size = UDim2.new(0, 18, 0, 18)
        toggleBtn.Position = UDim2.new(1, 5, 0, 0)
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Text = "+"
        toggleBtn.TextColor3 = Color3.new(1, 1, 1)
        toggleBtn.Font = Enum.Font.GothamBold
        toggleBtn.Parent = mainFrame
        applyStyle(toggleBtn, 5, Color3.fromRGB(100, 100, 100))

        local speedInput = Instance.new("TextBox")
        speedInput.Size = UDim2.new(1, 0, 0, 25)
        speedInput.Position = UDim2.new(0, 0, 1, 8)
        speedInput.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
        speedInput.BorderSizePixel = 0
        speedInput.Text = "50"
        speedInput.PlaceholderText = "BOSS"
        speedInput.TextColor3 = Color3.new(1, 1, 1)
        speedInput.Font = Enum.Font.GothamSemibold
        speedInput.Visible = false
        speedInput.ClearTextOnFocus = false
        speedInput.Parent = mainFrame
        applyStyle(speedInput, 6, Color3.fromRGB(80, 80, 80))

        local dragging, dragInput, dragStart, startPos
        local function update(input)
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end

        flyBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = mainFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then dragging = false end
                end)
            end
        end)

        flyBtn.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
        end)

        UserInputService.InputChanged:Connect(function(input)
            if input == dragInput and dragging then update(input) end
        end)

        local function startFly()
            local char = lp.Character or lp.CharacterAdded:Wait()
            local hrp = char:WaitForChild("HumanoidRootPart")
            local hum = char:WaitForChild("Humanoid")
            local camera = workspace.CurrentCamera
            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bv.Velocity = Vector3.new(0,0,0)
            bv.Parent = hrp
            local bg = Instance.new("BodyGyro")
            bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bg.P = 15000
            bg.Parent = hrp
            hum.PlatformStand = true
            task.spawn(function()
                while flying and char.Parent and hrp.Parent do
                    local md = hum.MoveDirection
                    bg.CFrame = camera.CFrame
                    if md.Magnitude > 0 then
                        local direction = (camera.CFrame.LookVector * (camera.CFrame:VectorToObjectSpace(md).Z * -1)) + (camera.CFrame.RightVector * camera.CFrame:VectorToObjectSpace(md).X)
                        bv.Velocity = direction.Unit * flySpeed
                    else
                        bv.Velocity = Vector3.new(0, 0, 0)
                    end
                    RunService.RenderStepped:Wait()
                end
                if bv then bv:Destroy() end
                if bg then bg:Destroy() end
                if hum then hum.PlatformStand = false end
            end)
        end

        if IsPC then
            UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then return end
                if input.KeyCode == Enum.KeyCode.F then
                    flying = not flying
                    if flying then
                        flyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
                        flyBtn.UIStroke.Color = Color3.fromRGB(0, 255, 150)
                        startFly()
                    else
                        flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
                        flyBtn.UIStroke.Color = Color3.fromRGB(255, 60, 60)
                    end
                end
            end)
        end

        flyBtn.MouseButton1Click:Connect(function()
            flying = not flying
            if flying then
                flyBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
                flyBtn.UIStroke.Color = Color3.fromRGB(0, 255, 150)
                startFly()
            else
                flyBtn.TextColor3 = Color3.fromRGB(255, 60, 60)
                flyBtn.UIStroke.Color = Color3.fromRGB(255, 60, 60)
            end
        end)

        toggleBtn.MouseButton1Click:Connect(function()
            speedInput.Visible = not speedInput.Visible
            toggleBtn.Text = speedInput.Visible and "-" or "+"
            toggleBtn.TextColor3 = speedInput.Visible and Color3.fromRGB(255, 100, 100) or Color3.new(1,1,1)
        end)

        speedInput.FocusLost:Connect(function()
            local val = tonumber(speedInput.Text)
            if val then flySpeed = val else speedInput.Text = tostring(flySpeed) end
        end)
    end

    -- ==========================================
    -- [[ Core Functions (ทำเป็นฟังก์ชันเพื่อให้คีย์ลัดเรียกใช้ได้) ]]
    -- ==========================================
    local InstantTakeConnection = nil
    local function SetInstantTake(v)
        States.InstantTake = v
        if v then
            local function modifyPrompt(obj)
                if obj:IsA("ProximityPrompt") then obj.HoldDuration = 0 end
            end
            for _, obj in pairs(workspace:GetDescendants()) do modifyPrompt(obj) end
            InstantTakeConnection = workspace.DescendantAdded:Connect(modifyPrompt)
        else
            if InstantTakeConnection then 
                InstantTakeConnection:Disconnect() 
                InstantTakeConnection = nil
            end
            for _, obj in pairs(workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") then obj.HoldDuration = 1 end
            end
        end
    end

    local function SetNoclip(v)
        States.Noclip = v
        if v then
            NoclipLoop = RunService.Stepped:Connect(function()
                if Players.LocalPlayer.Character then
                    for _, part in pairs(Players.LocalPlayer.Character:GetDescendants()) do
                        if part:IsA("BasePart") then part.CanCollide = false end
                    end
                end
            end)
        else
            if NoclipLoop then NoclipLoop:Disconnect() NoclipLoop = nil end
            if Players.LocalPlayer.Character then
                for _, part in pairs(Players.LocalPlayer.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = true end
                end
            end
        end
    end

    local function SetESP(v)
        States.ESP = v
        if v then
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= Players.LocalPlayer then CreateESP(plr) end
            end
            ESP_AddConnection = Players.PlayerAdded:Connect(function(plr)
                if States.ESP then
                    plr.CharacterAdded:Wait()
                    task.wait(1) 
                    CreateESP(plr)
                end
            end)
            ESP_RemoveConnection = Players.PlayerRemoving:Connect(function(plr)
                if ESP_Storage[plr] then
                    ESP_Storage[plr]:Destroy()
                    ESP_Storage[plr] = nil
                end
            end)
        else
            for _, bbg in pairs(ESP_Storage) do bbg:Destroy() end
            ESP_Storage = {}
            if ESP_AddConnection then ESP_AddConnection:Disconnect() ESP_AddConnection = nil end
            if ESP_RemoveConnection then ESP_RemoveConnection:Disconnect() ESP_RemoveConnection = nil end
        end
    end

    local function SetSpeed(v)
        States.Speed = v
        if not v and Players.LocalPlayer.Character then
            Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = 16
        end
    end

    local function SetBright(v)
        States.Bright = v
        if not v then
            Lighting.Brightness = DefaultBrightness
            Lighting.ClockTime = DefaultClockTime
            Lighting.GlobalShadows = DefaultGlobalShadows
        else
            Lighting.GlobalShadows = false
        end
    end

    -- ==========================================
    -- [[ ระบบดักจับและโหลด UI Library ]]
    -- ==========================================
    local CoreGuiChildrenBefore = {}
    for _, child in pairs(CoreGui:GetChildren()) do
        CoreGuiChildrenBefore[child] = true
    end

    local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/x2zu/OPEN-SOURCE-UI-ROBLOX/refs/heads/main/X2ZU%20UI%20ROBLOX%20OPEN%20SOURCE/DummyUi-leak-by-x2zu/fetching-main/Tools/Framework.luau"))()

    local Window = Library:Window({
        Title = " [ BOSS69 ] - BOSS69 (" .. DeviceType .. ")",
        Desc = "เมนูเม็ดแตด โดย BOSS69",
        Icon = 105059922903197,
        Theme = "Dark",
        Config = {
            Keybind = Enum.KeyCode.LeftControl,
            Size = UDim2.new(0, 500, 0, 400)
        },
        CloseUIButton = {
            Enabled = true,
            Text = "BOSS69"
        }
    })

    local MainUI_ScreenGui = nil
    for _, child in pairs(CoreGui:GetChildren()) do
        if not CoreGuiChildrenBefore[child] and child:IsA("ScreenGui") then
            MainUI_ScreenGui = child
            break
        end
    end

    if MainUI_ScreenGui then
        MainUI_ScreenGui.DisplayOrder = 2147483647
        MainUI_ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    end

    -- ==========================================
    -- [[ แท็บหลัก (ฟังก์ชัน) ]]
    -- ==========================================
    local Tab = Window:Tab({Title = "ฟังก์ชันหลัก", Icon = "star"}) do
        
        Tab:Section({Title = "ระบบหลัก"})

        Tab:Toggle({
            Title = "Instant Take (เก็บของทันที)",
            Desc = IsPC and "[คีย์ลัด V] ทำให้ไม่ต้องกดค้าง" or "ทำให้ ProximityPrompt ทั้งหมดไม่ต้องกดค้าง",
            Value = false,
            Callback = SetInstantTake
        })

        Tab:Toggle({
            Title = "เปิดใช้งานเมนูบิน (Fly GUI)",
            Desc = IsPC and "[คีย์ลัด F] เปิดหน้าต่างควบคุมการบิน" or "เปิดหน้าต่างจิ๋วสำหรับควบคุมการบิน",
            Value = false,
            Callback = function(v)
                if v then LoadUltraFlyGUI() else
                    if CoreGui:FindFirstChild("UltraFlyCustomDrag") then
                        CoreGui.UltraFlyCustomDrag.Enabled = false
                    end
                end
            end
        })

        Tab:Toggle({
            Title = "เดินทะลุกำแพง (Noclip)",
            Desc = IsPC and "[คีย์ลัด N] ทำให้เดินผ่านสิ่งกีดขวางได้" or "ทำให้คุณสามารถเดินผ่านสิ่งกีดขวางได้",
            Value = false,
            Callback = SetNoclip
        })

        Tab:Toggle({
            Title = "มองผู้เล่น (ESP)",
            Desc = IsPC and "[คีย์ลัด E] แสดงชื่อ เลือด แบบ Real-time" or "แสดงชื่อ เลือด แบบ Real-time",
            Value = false,
            Callback = SetESP
        })

        Tab:Section({Title = "ความเร็วและการมองเห็น"})

        Tab:Toggle({
            Title = "เปิดใช้งาน วิ่งไว",
            Desc = IsPC and "[คีย์ลัด X] เปิดเพื่อให้ค่าสปีดทำงาน" or "เปิดเพื่อให้ค่าสปีดทำงาน",
            Value = false,
            Callback = SetSpeed
        })

        Tab:Slider({
            Title = "แถบปรับความเร็ว (16 - 500)",
            Min = 16, Max = 500, Rounding = 0, Value = 16,
            Callback = function(v) SpeedValue = v end
        })

        Tab:Textbox({
            Title = "พิมพ์ตัวเลขความเร็ว (ไม่จำกัด)",
            Desc = "ใส่ตัวเลขได้ตามใจชอบ...",
            Placeholder = "ใส่เลข...",
            Value = "16",
            ClearTextOnFocus = false,
            Callback = function(v)
                local num = tonumber(v)
                if num then SpeedValue = num end
            end
        })

        Tab:Toggle({
            Title = "เปิดใช้งาน แมพสว่าง (FullBright)",
            Desc = IsPC and "[คีย์ลัด B] ทำให้แมพสว่างและไม่มีเงา" or "ทำให้แมพสว่างและไม่มีเงา",
            Value = false,
            Callback = SetBright
        })

        Tab:Slider({
            Title = "แถบปรับความสว่าง (0 - 50)",
            Min = 0, Max = 50, Rounding = 0, Value = 2,
            Callback = function(v) BrightValue = v end
        })

        Tab:Textbox({
            Title = "พิมพ์ตัวเลขความสว่าง (ไม่จำกัด)",
            Desc = "ใส่ตัวเลขได้ตามใจชอบ...",
            Placeholder = "ใส่เลข...",
            Value = "2",
            ClearTextOnFocus = false,
            Callback = function(v)
                local num = tonumber(v)
                if num then BrightValue = num end
            end
        })

        Tab:Section({Title = "ระบบวาร์ป (Teleport) - อัปเกรดใหม่"})

        Tab:Toggle({
            Title = "เปิดหน้าต่างรายชื่อ Real-Time (ล็อคเป้า)",
            Desc = "เปิดหน้าต่างแสดงรายชื่อ กดที่ชื่อเพื่อล็อคเป้าทันที",
            Value = false,
            Callback = function(v)
                if CoreGui:FindFirstChild("RealTimePlayerListBOSS") then
                    CoreGui.RealTimePlayerListBOSS.Enabled = v
                end
            end
        })

        local TargetLabel = Tab:Label({
            Title = "🎯 เป้าหมายปัจจุบัน: ยังไม่ได้เลือก"
        })

        UpdateTargetLabel = function(text)
            if TargetLabel then
                pcall(function() TargetLabel:Set("🎯 เป้าหมายปัจจุบัน: " .. text) end)
                pcall(function() TargetLabel.Text = "🎯 เป้าหมายปัจจุบัน: " .. text end)
            end
        end

        local TPLoop
        Tab:Toggle({
            Title = "วาร์ปติดตัวผู้เล่น (TP Loop)",
            Desc = "วาร์ปไปติดหลังเป้าหมายที่เลือกไว้ในหน้าต่างรายชื่อ",
            Value = false,
            Callback = function(v)
                States.TPLoop = v
                if v then
                    TPLoop = RunService.Heartbeat:Connect(function()
                        if SelectedPlayer and SelectedPlayer.Character and SelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
                            Players.LocalPlayer.Character:SetPrimaryPartCFrame(SelectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3))
                        end
                    end)
                else
                    if TPLoop then TPLoop:Disconnect() TPLoop = nil end
                end
            end
        })

        Tab:Section({Title = "สคริปต์ภายนอก"})

        Tab:Button({
            Title = "รันสคริปต์บิน (Nameless Admin)",
            Desc = "เปิดใช้งาน Nameless Admin",
            Callback = function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-nameless-admin-15646"))() end
        })

        Tab:Button({
            Title = "ปลดล็อกมุมกล้อง",
            Desc = "ซูมออกได้ไม่จำกัดและปลดล็อกระยะกล้อง",
            Callback = function()
                local lp = Players.LocalPlayer
                lp.CameraMaxZoomDistance = 100000
                lp.CameraMinZoomDistance = 0.5
                lp.CameraMode = Enum.CameraMode.Classic
                workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
            end
        })

        Tab:Button({
            Title = "โหลดสคริปต์เสริม 1",
            Desc = "รันสคริปต์เสริม Yyyyyyyyyyyyyy.lua",
            Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sjejjwueuruurrururururruru/refs/heads/main/Yyyyyyyyyyyyyy.lua"))() end
        })

        Tab:Button({
            Title = "โหลดสคริปต์เสริม 2",
            Desc = "รันสคริปต์เสริม Djddifimssm.lua",
            Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sisdudududdu/refs/heads/main/Djddifimssm.lua"))() end
        })

        Tab:Button({
            Title = "โหลดตัวจัดการวาร์ป (GUI)",
            Desc = "เปิดใช้งานระบบจัดการวาร์ป",
            Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sususuddu/refs/heads/main/Sjsjdjdj.lua"))() end
        })

        Tab:Button({
            Title = "โหลดสคริปต์ภายนอก (Rdfffffr)",
            Desc = "โหลดสคริปต์เพิ่มเติมจากลิงก์ที่ระบุ",
            Callback = function() 
                loadstring(game:HttpGet("https://raw.githubusercontent.com/oopplprt041-crypto/Sddddf/refs/heads/main/Rdfffffr.lua"))() 
            end
        })

    end

    -- [[ แท็บใหม่สำหรับจัดการตัวละคร ]]
    local Tab2 = Window:Tab({Title = "จัดการตัวละคร", Icon = "settings"}) do
        Tab2:Section({Title = "แก้บัคตัวละคร"})
        
        Tab2:Button({
            Title = "💀 รีเซ็ตตัวละคร (ตาย)",
            Desc = "กดปุ่มนี้เพื่อรีเซ็ตตัวเองทันที (ใช้แก้บัค)",
            Callback = function()
                local lp = Players.LocalPlayer
                if lp.Character and lp.Character:FindFirstChild("Humanoid") then
                    lp.Character.Humanoid.Health = 0
                end
            end
        })
    end

    -- ==========================================
    -- [[ ระบบตรวจจับคีย์ลัดสำหรับคอมพิวเตอร์ (PC Hotkeys) ]]
    -- ==========================================
    if IsPC then
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            -- ถ้าพิมพ์แชทอยู่ จะไม่ทำงาน (กันปุ่มไปโดน)
            if gameProcessed then return end
            
            if input.KeyCode == Enum.KeyCode.N then
                SetNoclip(not States.Noclip)
                Notify("BOSS69 Hotkey", States.Noclip and "✅ เปิด Noclip" or "❌ ปิด Noclip")
            elseif input.KeyCode == Enum.KeyCode.E then
                SetESP(not States.ESP)
                Notify("BOSS69 Hotkey", States.ESP and "✅ เปิด ESP" or "❌ ปิด ESP")
            elseif input.KeyCode == Enum.KeyCode.X then
                SetSpeed(not States.Speed)
                Notify("BOSS69 Hotkey", States.Speed and "✅ เปิดวิ่งไว" or "❌ ปิดวิ่งไว")
            elseif input.KeyCode == Enum.KeyCode.B then
                SetBright(not States.Bright)
                Notify("BOSS69 Hotkey", States.Bright and "✅ เปิดแสงสว่าง" or "❌ ปิดแสงสว่าง")
            elseif input.KeyCode == Enum.KeyCode.V then
                SetInstantTake(not States.InstantTake)
                Notify("BOSS69 Hotkey", States.InstantTake and "✅ เปิด Instant Take" or "❌ ปิด Instant Take")
            end
        end)
    end

    -- [[ ลูปทำงานเบื้องหลัง (วิ่งไว/สว่าง) ]]
    RunService.Heartbeat:Connect(function()
        if States.Speed and Players.LocalPlayer.Character and Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid").WalkSpeed = SpeedValue
        end
        if States.Bright then 
            Lighting.Brightness = BrightValue 
            Lighting.ClockTime = 14 
        end
    end)

    Window:Notify({
        Title = "BOSS69",
        Desc = "ตรวจพบระบบ: " .. DeviceType .. " | โหลดเสร็จสิ้นพร้อมใช้งาน!",
        Time = 5
    })
end

-- ==========================================
-- [[ 🎨 สร้าง UI หน้าต่างใส่คีย์ (Modern Style) ]]
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BossPremiumKeyUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 2147483647
ScreenGui.Parent = CoreGui

-- พื้นหลังเบลอๆ
local Background = Instance.new("Frame")
Background.Size = UDim2.new(1, 0, 1, 0)
Background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Background.BackgroundTransparency = 1 
Background.BorderSizePixel = 0
Background.Parent = ScreenGui

-- กรอบหลัก
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 400, 0, 220)
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -110)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.GroupTransparency = 1 
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(0, 255, 150)
Stroke.Thickness = 1.2
Stroke.Transparency = 0.5
Stroke.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Position = UDim2.new(0, 0, 0, 10)
Title.BackgroundTransparency = 1
Title.Text = "B O S S 6 9   P R E M I U M"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 18
Title.Parent = MainFrame

local SubTitle = Instance.new("TextLabel")
SubTitle.Size = UDim2.new(1, 0, 0, 20)
SubTitle.Position = UDim2.new(0, 0, 0, 45)
SubTitle.BackgroundTransparency = 1
SubTitle.Text = "Please enter your access key to continue"
SubTitle.TextColor3 = Color3.fromRGB(120, 120, 130)
SubTitle.Font = Enum.Font.GothamMedium
SubTitle.TextSize = 12
SubTitle.Parent = MainFrame

local KeyInputFrame = Instance.new("Frame")
KeyInputFrame.Size = UDim2.new(0.8, 0, 0, 45)
KeyInputFrame.Position = UDim2.new(0.1, 0, 0.4, 0)
KeyInputFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
KeyInputFrame.Parent = MainFrame

local InputCorner = Instance.new("UICorner")
InputCorner.CornerRadius = UDim.new(0, 6)
InputCorner.Parent = KeyInputFrame

local InputStroke = Instance.new("UIStroke")
InputStroke.Color = Color3.fromRGB(50, 50, 60)
InputStroke.Thickness = 1
InputStroke.Parent = KeyInputFrame

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(1, -20, 1, 0)
KeyInput.Position = UDim2.new(0, 10, 0, 0)
KeyInput.BackgroundTransparency = 1
KeyInput.PlaceholderText = "Paste your key here..."
KeyInput.Text = ""
KeyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
KeyInput.Font = Enum.Font.GothamSemibold
KeyInput.TextSize = 14
KeyInput.ClearTextOnFocus = false
KeyInput.Parent = KeyInputFrame

local ButtonContainer = Instance.new("Frame")
ButtonContainer.Size = UDim2.new(0.8, 0, 0, 45)
ButtonContainer.Position = UDim2.new(0.1, 0, 0.7, 0)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Parent = MainFrame

local CheckBtn = Instance.new("TextButton")
CheckBtn.Size = UDim2.new(0.48, 0, 1, 0)
CheckBtn.Position = UDim2.new(0.52, 0, 0, 0)
CheckBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 120)
CheckBtn.Text = "Verify Key"
CheckBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
CheckBtn.Font = Enum.Font.GothamBold
CheckBtn.TextSize = 14
CheckBtn.AutoButtonColor = false 
CheckBtn.Parent = ButtonContainer

local CheckCorner = Instance.new("UICorner")
CheckCorner.CornerRadius = UDim.new(0, 6)
CheckCorner.Parent = CheckBtn

local GetBtn = Instance.new("TextButton")
GetBtn.Size = UDim2.new(0.48, 0, 1, 0)
GetBtn.Position = UDim2.new(0, 0, 0, 0)
GetBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
GetBtn.Text = "Get Key"
GetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
GetBtn.Font = Enum.Font.GothamBold
GetBtn.TextSize = 14
GetBtn.AutoButtonColor = false
GetBtn.Parent = ButtonContainer

local GetCorner = Instance.new("UICorner")
GetCorner.CornerRadius = UDim.new(0, 6)
GetCorner.Parent = GetBtn

local GetStroke = Instance.new("UIStroke")
GetStroke.Color = Color3.fromRGB(60, 60, 75)
GetStroke.Thickness = 1
GetStroke.Parent = GetBtn

-- ==========================================
-- [[ 🪄 ระบบแอนิเมชัน (Smooth Tweens) ]]
-- ==========================================
local function Tween(obj, goal, duration)
    local t = TweenService:Create(obj, TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), goal)
    t:Play()
    return t
end

-- เอฟเฟกต์ Fade-in ตอนเริ่มทำงาน
Tween(Background, {BackgroundTransparency = 0.6}, 1)
Tween(MainFrame, {GroupTransparency = 0}, 0.8)

-- ระบบลากหน้าต่าง (Smooth Dragging)
local dragging, dragInput, dragStart, startPos
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

MainFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        Tween(MainFrame, {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)}, 0.1)
    end
end)

local function AddHoverEffect(button, defaultColor, hoverColor)
    button.MouseEnter:Connect(function()
        Tween(button, {BackgroundColor3 = hoverColor}, 0.2)
    end)
    button.MouseLeave:Connect(function()
        Tween(button, {BackgroundColor3 = defaultColor}, 0.2)
    end)
end

AddHoverEffect(CheckBtn, Color3.fromRGB(0, 200, 120), Color3.fromRGB(0, 255, 150))
AddHoverEffect(GetBtn, Color3.fromRGB(35, 35, 45), Color3.fromRGB(50, 50, 65))

-- ==========================================
-- [[ ⚙️ ระบบการทำงานของปุ่ม ]]
-- ==========================================
-- ปุ่มรับคีย์
GetBtn.MouseButton1Click:Connect(function()
    Tween(GetBtn, {Size = UDim2.new(0.45, 0, 0.9, 0)}, 0.1).Completed:Wait()
    Tween(GetBtn, {Size = UDim2.new(0.48, 0, 1, 0)}, 0.1)
    
    if setclipboard then
        setclipboard(GetKeyLink)
        GetBtn.Text = "Copied!"
        GetBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
        task.wait(2)
        GetBtn.Text = "Get Key"
        GetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    else
        GetBtn.Text = "Error"
        task.wait(1)
        GetBtn.Text = "Get Key"
    end
end)

-- ปุ่มเช็คคีย์
CheckBtn.MouseButton1Click:Connect(function()
    Tween(CheckBtn, {Size = UDim2.new(0.45, 0, 0.9, 0)}, 0.1).Completed:Wait()
    Tween(CheckBtn, {Size = UDim2.new(0.48, 0, 1, 0)}, 0.1)

    if KeyInput.Text == CorrectKey then
        CheckBtn.Text = "Success!"
        Tween(CheckBtn, {BackgroundColor3 = Color3.fromRGB(255, 255, 255)}, 0.2)
        Tween(Stroke, {Color = Color3.fromRGB(255, 255, 255), Thickness = 2}, 0.3)
        
        task.wait(0.5)
        
        -- เฟดออกอย่างสวยงาม
        Tween(Background, {BackgroundTransparency = 1}, 0.5)
        Tween(MainFrame, {GroupTransparency = 1, Size = UDim2.new(0, 380, 0, 200)}, 0.5).Completed:Wait()
        
        ScreenGui:Destroy()
        StartMainScript() -- 🔥 โหลดเมนูหลักของคุณตรงนี้
    else
        CheckBtn.Text = "Invalid Key"
        Tween(CheckBtn, {BackgroundColor3 = Color3.fromRGB(255, 50, 50)}, 0.2)
        Tween(Stroke, {Color = Color3.fromRGB(255, 50, 50)}, 0.2)
        
        -- เอฟเฟกต์สั่น (Error Shake) แบบสมูท
        local origX = MainFrame.Position.X.Offset
        local origY = MainFrame.Position.Y.Offset
        for i = 1, 4 do
            MainFrame.Position = UDim2.new(0.5, origX + math.random(-8, 8), 0.5, origY)
            task.wait(0.04)
        end
        Tween(MainFrame, {Position = UDim2.new(0.5, origX, 0.5, origY)}, 0.1)
        
        task.wait(1)
        CheckBtn.Text = "Verify Key"
        Tween(CheckBtn, {BackgroundColor3 = Color3.fromRGB(0, 200, 120)}, 0.3)
        Tween(Stroke, {Color = Color3.fromRGB(0, 255, 150)}, 0.3)
    end
end)
