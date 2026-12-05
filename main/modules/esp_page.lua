--[[ ESP PAGE v2.1 — Полностью стабильная версия ]]
return function(S)
    -- Защита от отсутствия конфига или ESP (чтобы не ломать загрузчик)
    if not S or not S.Config then return end
    
    local ESP = S.ESP
    local Config = S.Config

    local mk, corner, addBtnFx = S.mk, S.corner, S.addBtnFx
    local bind = S.bind
    local settingBlock = S.settingBlock
    local toggleButton = S.toggleButton
    local colorSwatch = S.colorSwatch
    local selectBtn = S.selectBtn
    local registerRefresh = S.registerRefresh
    local mkColor, COLOR_ON, COLOR_OFF = S.mkColor, S.COLOR_ON, S.COLOR_OFF
    local saveSettingsFull = S.saveSettingsFull

    -- Если ESP модуль не загрузился, рисуем заглушку
    if not ESP then
        local P = S.ESPPage or mk("Frame", S.PageContainer, {Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Visible=false})
        S.TabPages = S.TabPages or {}
        S.TabPages["ESP"] = P
        mk("TextLabel", P, {
            BackgroundTransparency=1, Size=UDim2.fromScale(1,1), Font=Enum.Font.Gotham,
            Text="ESP module failed to load.", TextColor3=COLOR_OFF, TextSize=16
        })
        return { Name = "ESP", Page = P }
    end

    local C = ESP.Config

    -- ============ СОЗДАНИЕ СТРАНИЦЫ ============
    local P = S.ESPPage
    if not P then
        P = mk("ScrollingFrame", S.PageContainer, {
            Name = "ESPPage",
            BackgroundTransparency = 1, BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3, ScrollBarImageColor3 = Config.UI.Accent,
            Visible = false, ZIndex = 2,
        })
        S.ESPPage = P
        S.TabPages = S.TabPages or {}
        S.TabPages["ESP"] = P
    end

    -- Заголовок
    mk("TextLabel", P, {
        BackgroundTransparency=1, Position=UDim2.fromOffset(20,46),
        Size=UDim2.new(1,-40,0,20), Font=Enum.Font.Code, Text="ESP",
        TextColor3=mkColor(210,210,215), TextSize=16,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
    })
    mk("Frame", P, {
        BackgroundColor3=mkColor(50,50,55), BackgroundTransparency=0.5,
        Position=UDim2.fromOffset(20,70), Size=UDim2.new(1,-40,0,2),
        BorderSizePixel=0, ZIndex=3,
    })

    -- Мастер-переключатель ESP
    local EspToggleBtn = selectBtn(P, "", UDim2.fromOffset(20,82), UDim2.fromOffset(488,30), function() end)
    local EspInd = mk("Frame", EspToggleBtn, {
        BackgroundColor3=COLOR_OFF, BorderSizePixel=0,
        Position=UDim2.new(0.97,-1,0.2,0), Size=UDim2.fromOffset(7,18), ZIndex=4,
    })
    corner(EspInd, 5)
    
    local function refreshEspToggle()
        EspToggleBtn.Text = "ESP: "..(C.Enabled and "ON" or "OFF")
        EspToggleBtn.TextColor3 = C.Enabled and mkColor(220,220,225) or COLOR_OFF
        EspInd.BackgroundColor3 = C.Enabled and COLOR_ON or COLOR_OFF
    end
    refreshEspToggle()
    
    bind(EspToggleBtn.MouseButton1Click, function()
        C.Enabled = not C.Enabled
        refreshEspToggle()
        if saveSettingsFull then saveSettingsFull() end
    end)

    -- ============ СЕКЦИЯ СКЕЛЕТА ============
    mk("TextLabel", P, {
        BackgroundTransparency=1, Position=UDim2.fromOffset(20,120),
        Size=UDim2.new(1,-40,0,14), Font=Enum.Font.Gotham, Text="SKELETON",
        TextColor3=mkColor(160,160,170), TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
    })

    -- 1. Фигура человека (слева)
    local fig = mk("Frame", P, {
        Position=UDim2.fromOffset(20,140), Size=UDim2.fromOffset(160,220),
        BackgroundColor3=mkColor(30,30,35), BorderSizePixel=0, ZIndex=3
    })
    corner(fig, 6)

    local partsData = {
        Head     = {X=60, Y=10,  W=40, H=40, Round=20, Label="Head"},
        Torso    = {X=50, Y=54,  W=60, H=76, Round=8,  Label="Torso"},
        LeftArm  = {X=8,  Y=58,  W=36, H=72, Round=8,  Label="Left Arm"},
        RightArm = {X=116,Y=58,  W=36, H=72, Round=8,  Label="Right Arm"},
        LeftLeg  = {X=46, Y=134, W=30, H=76, Round=8,  Label="Left Leg"},
        RightLeg = {X=84, Y=134, W=30, H=76, Round=8,  Label="Right Leg"},
    }

    local partButtons = {}
    for name, data in pairs(partsData) do
        local b = mk("TextButton", fig, {
            Position=UDim2.fromOffset(data.X, data.Y), Size=UDim2.fromOffset(data.W, data.H),
            BackgroundColor3=C.Parts[name].Color, BorderSizePixel=0,
            Text="", AutoButtonColor=false, ZIndex=4
        })
        corner(b, data.Round)
        local st = S.stroke(b, mkColor(0,0,0), 1.5)
        partButtons[name] = b
        
        local function applyVisual()
            local on = C.Parts[name].Enabled
            b.BackgroundTransparency = on and 0.15 or 0.85
            b.BackgroundColor3 = C.Parts[name].Color
            st.Transparency = on and 0 or 0.6
        end
        applyVisual()

        -- ЛКМ = открыть выбор цвета
        bind(b.MouseButton1Click, function()
            if S.openColorPicker then
                S.openColorPicker(C.Parts[name].Color, data.Label.." Color", function(c)
                    C.Parts[name].Color = c
                    applyVisual()
                    if S.ESP and S.ESP.applyStyles then S.ESP.applyStyles() end
                    if saveSettingsFull then saveSettingsFull() end
                end)
            end
        end)
        
        -- ПКМ = включить/выключить часть
        bind(b.MouseButton2Down, function()
            C.Parts[name].Enabled = not C.Parts[name].Enabled
            applyVisual()
            if S.ESP and S.ESP.applyStyles then S.ESP.applyStyles() end
            if saveSettingsFull then saveSettingsFull() end
        end)
    end
    
    mk("TextLabel", fig, {
        BackgroundTransparency=1, Position=UDim2.new(0,0,1,-20),
        Size=UDim2.new(1,0,0,20), Font=Enum.Font.Gotham, Text="ЛКМ - Цвет | ПКМ - Вкл/Выкл",
        TextColor3=mkColor(160,160,170), TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Center, ZIndex=4,
    })

    -- 2. Настройки скелета (справа)
    local RX = 190
    local RW = 318
    
    toggleButton(P, "Skeleton Enabled", C.Skeleton.Enabled,
        UDim2.fromOffset(RX,140), UDim2.fromOffset(RW,20),
        function(v) 
            C.Skeleton.Enabled = v
            if S.ESP and S.ESP.applyStyles then S.ESP.applyStyles() end
            if saveSettingsFull then saveSettingsFull() end 
        end, function() return C.Skeleton.Enabled end)
        
    local thickIn = settingBlock(P, "Thickness", C.Skeleton.Thickness,
        UDim2.fromOffset(RX,170), UDim2.fromOffset(RW,44), 11,
        function() return C.Skeleton.Thickness end)
    bind(thickIn.FocusLost, function()
        C.Skeleton.Thickness = math.clamp(tonumber(thickIn.Text) or 1.5, 0.5, 5)
        thickIn.Text = tostring(C.Skeleton.Thickness)
        if S.ESP and S.ESP.applySkeleton then S.ESP.applySkeleton() end
        if saveSettingsFull then saveSettingsFull() end
    end)

    local transpIn = settingBlock(P, "Transparency", C.Skeleton.Transparency,
        UDim2.fromOffset(RX,224), UDim2.fromOffset(RW,44), 11,
        function() return C.Skeleton.Transparency end)
    bind(transpIn.FocusLost, function()
        C.Skeleton.Transparency = math.clamp(tonumber(transpIn.Text) or 0.3, 0, 1)
        transpIn.Text = tostring(C.Skeleton.Transparency)
        if S.ESP and S.ESP.applySkeleton then S.ESP.applySkeleton() end
        if saveSettingsFull then saveSettingsFull() end
    end)

    toggleButton(P, "Head Dot", C.Skeleton.HeadDot,
        UDim2.fromOffset(RX,278), UDim2.fromOffset(RW/2-5,20),
        function(v) 
            C.Skeleton.HeadDot = v
            if S.ESP and S.ESP.applyStyles then S.ESP.applyStyles() end
            if saveSettingsFull then saveSettingsFull() end 
        end, function() return C.Skeleton.HeadDot end)
        
    toggleButton(P, "Head Outline", C.Skeleton.HeadOutline,
        UDim2.fromOffset(RX+RW/2+5,278), UDim2.fromOffset(RW/2-5,20),
        function(v) 
            C.Skeleton.HeadOutline = v
            if S.ESP and S.ESP.applyStyles then S.ESP.applyStyles() end
            if saveSettingsFull then saveSettingsFull() end 
        end, function() return C.Skeleton.HeadOutline end)

    colorSwatch(P, "GLOBAL SKELETON COLOR", UDim2.fromOffset(RX,310), UDim2.fromOffset(RW,42),
        function() return C.Parts.Head.Color end,
        function(c)
            for name, _ in pairs(partsData) do
                C.Parts[name].Color = c
                if partButtons[name] then partButtons[name].BackgroundColor3 = c end
            end
            if S.ESP and S.ESP.applyStyles then S.ESP.applyStyles() end
            if saveSettingsFull then saveSettingsFull() end
        end, "Global Skeleton Color")

    -- ============ СЕКЦИЯ БОКСОВ И ТЕКСТА ============
    mk("TextLabel", P, {
        BackgroundTransparency=1, Position=UDim2.fromOffset(20,380),
        Size=UDim2.new(1,-40,0,14), Font=Enum.Font.Gotham, Text="BOXES & TEXT",
        TextColor3=mkColor(160,160,170), TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
    })

    -- Левая колонка (Боксы)
    toggleButton(P, "Show Box", C.Box.Enabled,
        UDim2.fromOffset(20,400), UDim2.fromOffset(236,20),
        function(v) 
            C.Box.Enabled = v
            if saveSettingsFull then saveSettingsFull() end 
        end, function() return C.Box.Enabled end)
        
    colorSwatch(P, "BOX COLOR", UDim2.fromOffset(20,430), UDim2.fromOffset(236,42),
        function() return C.Box.Color end,
        function(c) 
            C.Box.Color = c
            if S.ESP and S.ESP.applyBox then S.ESP.applyBox() end
            if saveSettingsFull then saveSettingsFull() end 
        end, "Box Color")

    -- Правая колонка (Текст)
    toggleButton(P, "Show Health", C.Text.ShowHealth,
        UDim2.fromOffset(272,400), UDim2.fromOffset(236,20),
        function(v) 
            C.Text.ShowHealth = v
            if saveSettingsFull then saveSettingsFull() end 
        end, function() return C.Text.ShowHealth end)
        
    colorSwatch(P, "TEXT COLOR", UDim2.fromOffset(272,430), UDim2.fromOffset(236,42),
        function() return C.Text.Color end,
        function(c) 
            C.Text.Color = c
            if S.ESP and S.ESP.applyText then S.ESP.applyText() end
            if saveSettingsFull then saveSettingsFull() end 
        end, "Text Color")

    -- ============ СПИСОК ИСКЛЮЧЕНИЙ ============
    mk("TextLabel", P, {
        BackgroundTransparency=1, Position=UDim2.fromOffset(20,490),
        Size=UDim2.new(1,-40,0,14), Font=Enum.Font.Gotham,
        Text="PLAYER EXCLUDE LIST (click to toggle)",
        TextColor3=mkColor(160,160,170), TextSize=10,
        TextXAlignment=Enum.TextXAlignment.Left, ZIndex=3,
    })

    local PlayerList = mk("ScrollingFrame", P, {
        BackgroundTransparency=1,
        Position=UDim2.fromOffset(20,510), Size=UDim2.new(1,-40,0,220),
        ScrollBarThickness=3, ScrollBarImageColor3=Config.UI.Accent,
        CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y,
        BorderSizePixel=0, ZIndex=3,
    })
    mk("UIListLayout", PlayerList, {Padding=UDim.new(0,5)})
    
    local function refreshPlayerList()
        for _, c in ipairs(PlayerList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        
        local players = S.Players:GetPlayers()
        table.sort(players, function(a,b) return a.Name:lower() < b.Name:lower() end)
        
        for _, plr in ipairs(players) do
            if plr ~= S.LocalPlayer then
                local isExcluded = ESP.isExcluded and ESP.isExcluded(plr)
                
                local btn = selectBtn(PlayerList, plr.Name, UDim2.fromOffset(0,0), UDim2.new(1,0,0,28), function() 
                    if ESP.setExcluded then ESP.setExcluded(plr.UserId, not isExcluded) end
                    if saveSettingsFull then saveSettingsFull() end
                    refreshPlayerList()
                end)
                
                btn.TextColor3 = isExcluded and COLOR_OFF or mkColor(220,220,225)
                
                local ind = mk("Frame", btn, {
                    BackgroundColor3=isExcluded and COLOR_OFF or COLOR_ON, 
                    BorderSizePixel=0, Position=UDim2.new(0.97,-1,0.2,0), 
                    Size=UDim2.fromOffset(7,18), ZIndex=4
                })
                corner(ind, 5)
            end
        end
    end
    
    if S.Players then
        bind(S.Players.PlayerAdded, function() task.wait(1); refreshPlayerList() end)
        bind(S.Players.PlayerRemoving, function() task.wait(1); refreshPlayerList() end)
    end
    
    refreshPlayerList()
    registerRefresh(refreshPlayerList)

    print("[ESP Page] Страница успешно создана и зарегистрирована.")
    return { Name = "ESP", Page = P }
end
