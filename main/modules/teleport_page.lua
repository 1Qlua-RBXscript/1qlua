-- teleport_page.lua — вкладка Teleport: игроки, настройки, NPC (плавная телепортация)
return function(S)
    local Config = S.Config
    local LocalPlayer = S.LocalPlayer
    local mk = S.mk
    local mkColor = S.mkColor
    local corner = S.corner
    local bind = S.bind
    local TweenService = S.TweenService
    local RunService = S.RunService

    local function settingBlock(parent, label, value, pos, size, z, getter)
        local frame = mk("Frame", parent, {
            Position=pos, Size=size,
            BackgroundColor3=Config.UI.BackgroundColor,
            BackgroundTransparency=0.15, BorderSizePixel=0, ZIndex=z or 3,
        })
        corner(frame, 6)
        mk("TextLabel", frame, {
            BackgroundTransparency=1, Position=UDim2.fromOffset(10,4),
            Size=UDim2.new(1,-20,0,14), Font=Enum.Font.Gotham,
            Text=label, TextColor3=mkColor(220,220,225), TextSize=11,
            TextXAlignment=Enum.TextXAlignment.Left, ZIndex=z or 3,
        })
        local box = mk("TextBox", frame, {
            Position=UDim2.fromOffset(10,22), Size=UDim2.new(1,-20,0,16),
            BackgroundTransparency=1, Font=Enum.Font.Gotham,
            Text=tostring(getter and getter() or value),
            TextColor3=mkColor(255,255,255), TextSize=12, TextXAlignment=Enum.TextXAlignment.Left,
            ClearTextOnFocus=false, ZIndex=z or 3,
        })
        return box
    end

    -- ========== ПЛАВНАЯ ТЕЛЕПОРТАЦИЯ (с настраиваемой скоростью) ==========
    local function smoothTP(myRoot, targetCFrame)
        if not myRoot then return false end
        if targetCFrame.Position.Y < Config.TP.MinHeight then return false end
        local speed = math.clamp(Config.TP.Speed or 50, 5, 1000)
        local distance = (myRoot.Position - targetCFrame.Position).Magnitude
        local duration = math.max(distance / speed, 0.05)
        TweenService:Create(
            myRoot,
            TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
            { CFrame = targetCFrame }
        ):Play()
        return true
    end

    local function tpToPlayer(player)
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local tChar = player.Character
        local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
        if not (myRoot and tRoot) then return false end
        local target = tRoot.CFrame * CFrame.new(Config.TP.OffX, Config.TP.OffY, Config.TP.OffZ)
        if Config.TP.LookAt then
            local cam = workspace.CurrentCamera
            if cam then cam.CFrame = CFrame.new(cam.CFrame.Position, tRoot.Position) end
        end
        return smoothTP(myRoot, target)
    end

    local function tpToNPC(npcModel)
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local npcRoot = npcModel and npcModel:FindFirstChild("HumanoidRootPart")
        if not (myRoot and npcRoot) then return false end
        local target = npcRoot.CFrame * CFrame.new(Config.TP.OffX, Config.TP.OffY, Config.TP.OffZ)
        return smoothTP(myRoot, target)
    end

    -- ========== ПУЛ NPC ==========
    local function getNPCs()
        local list = {}
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("Model") then
                local hum = obj:FindFirstChildOfClass("Humanoid")
                local root = obj:FindFirstChild("HumanoidRootPart")
                if hum and root and hum.Health > 0 then
                    -- отфильтровать реальных игроков
                    local isPlayer = false
                    for _, plr in ipairs(S.Players:GetPlayers()) do
                        if plr.Character == obj then isPlayer = true; break end
                    end
                    if not isPlayer then list[#list+1] = obj end
                end
            end
        end
        return list
    end

    local page = {}

    function page.build(P)
        if not P then return end

        -- === СЕКЦИЯ: ИГРОКИ ===
        mk("TextLabel", P, {
            BackgroundTransparency=1, Position=UDim2.fromOffset(20,20),
            Size=UDim2.new(1,-40,0,14), Font=Enum.Font.Gotham,
            Text="PLAYERS", TextColor3=mkColor(160,160,170),
            TextSize=10, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
        })

        local TPPlayerList = mk("ScrollingFrame", P, {
            BackgroundTransparency=1,
            Position=UDim2.fromOffset(20,38),
            Size=UDim2.new(0.55,-25,0,180),
            ScrollBarThickness=3, ScrollBarImageColor3=Config.UI.Accent,
            CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y,
            BorderSizePixel=0, ZIndex=3,
        })
        mk("UIListLayout", TPPlayerList, {Padding=UDim.new(0,4)})

        local function rebuildPlayerList()
            for _, c in ipairs(TPPlayerList:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            for _, plr in ipairs(S.Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    local btn = mk("TextButton", TPPlayerList, {
                        Size=UDim2.new(1,0,0,26),
                        BackgroundColor3=Config.UI.Button,
                        Text=plr.Name, TextColor3=mkColor(220,220,225),
                        Font=Enum.Font.Gotham, TextSize=12,
                        BorderSizePixel=0, AutoButtonColor=false, ZIndex=3,
                    })
                    corner(btn, 5)
                    S.addBtnFx(btn)
                    bind(btn.MouseButton1Click, function() tpToPlayer(plr) end)
                end
            end
        end
        rebuildPlayerList()
        bind(S.Players.PlayerAdded, function() task.defer(rebuildPlayerList) end)
        bind(S.Players.PlayerRemoving, function() task.defer(rebuildPlayerList) end)

        -- === НАСТРОЙКИ ===
        mk("TextLabel", P, {
            BackgroundTransparency=1, Position=UDim2.new(0.55,0,0,20),
            Size=UDim2.new(0.45,-20,0,14), Font=Enum.Font.Gotham,
            Text="SETTINGS", TextColor3=mkColor(160,160,170),
            TextSize=10, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
        })

        local TPRate = settingBlock(P, "Loop Rate (s)", Config.TP.Rate,
            UDim2.new(0.55,0,0,38), UDim2.new(0.45,-20,0,42), 10,
            function() return Config.TP.Rate end)
        bind(TPRate.FocusLost, function()
            Config.TP.Rate = math.clamp(tonumber(TPRate.Text) or 10, 0.1, 60)
            TPRate.Text = tostring(Config.TP.Rate)
            if S.saveSettingsFull then S.saveSettingsFull() end
        end)

        local TPSpeed = settingBlock(P, "TP Speed (studs/s)", Config.TP.Speed,
            UDim2.new(0.55,0,0,88), UDim2.new(0.45,-20,0,42), 10,
            function() return Config.TP.Speed end)
        bind(TPSpeed.FocusLost, function()
            Config.TP.Speed = math.clamp(tonumber(TPSpeed.Text) or 50, 5, 1000)
            TPSpeed.Text = tostring(Config.TP.Speed)
            if S.saveSettingsFull then S.saveSettingsFull() end
        end)

        -- === NPC TELEPORT ===
        mk("TextLabel", P, {
            BackgroundTransparency=1, Position=UDim2.fromOffset(20,230),
            Size=UDim2.new(1,-40,0,14), Font=Enum.Font.Gotham,
            Text="TELEPORT TO NPC", TextColor3=mkColor(160,160,170),
            TextSize=10, TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
        })

        local NPCList = mk("ScrollingFrame", P, {
            BackgroundTransparency=1,
            Position=UDim2.fromOffset(20,248),
            Size=UDim2.new(1,-40,0,140),
            ScrollBarThickness=3, ScrollBarImageColor3=Config.UI.Accent,
            CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y,
            BorderSizePixel=0, ZIndex=3,
        })
        mk("UIListLayout", NPCList, {Padding=UDim.new(0,4)})

        local function rebuildNPCList()
            for _, c in ipairs(NPCList:GetChildren()) do
                if c:IsA("TextButton") then c:Destroy() end
            end
            local npcs = getNPCs()
            if #npcs == 0 then
                mk("TextLabel", NPCList, {
                    Size=UDim2.new(1,0,0,24), BackgroundTransparency=1,
                    Text="No NPCs found", TextColor3=mkColor(140,140,150),
                    Font=Enum.Font.Gotham, TextSize=11, ZIndex=3,
                })
                return
            end
            for _, npc in ipairs(npcs) do
                local btn = mk("TextButton", NPCList, {
                    Size=UDim2.new(1,0,0,26),
                    BackgroundColor3=Config.UI.Button,
                    Text=npc.Name, TextColor3=mkColor(220,220,225),
                    Font=Enum.Font.Gotham, TextSize=12,
                    BorderSizePixel=0, AutoButtonColor=false, ZIndex=3,
                })
                corner(btn, 5)
                S.addBtnFx(btn)
                bind(btn.MouseButton1Click, function() tpToNPC(npc) end)
            end
        end
        rebuildNPCList()

        task.spawn(function()
            while S.Runtime and S.Runtime.Running do
                task.wait(2)
                pcall(rebuildNPCList)
            end
        end)
    end

    S.teleportPage = page
    return page
end
