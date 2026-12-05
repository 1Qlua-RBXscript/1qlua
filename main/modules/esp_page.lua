--[[ ESP PAGE v1.0 — фигура человека, настройки, exclude-list ]]
return function(S)
    local ESP = S.ESP
    if not ESP then return { Name = "ESP" } end
    local C = ESP.Config

    local mk, corner, stroke = S.mk, S.corner, S.stroke
    local ACCENT  = (S.Config and S.Config.UI and S.Config.UI.Accent) or S.ACCENT
    local COLOR_ON, COLOR_OFF = S.COLOR_ON, S.COLOR_OFF

    -- секционная панель
    local function section(parent, title, order)
        local wrap = mk("Frame", parent, {
            BackgroundColor3=S.mkColor(28,28,34), BackgroundTransparency=0.15,
            BorderSizePixel=0, Size=UDim2.new(1,-8,0,0),
            AutomaticSize=Enum.AutomaticSize.Y, LayoutOrder=order,
        })
        corner(wrap, 8); stroke(wrap, S.mkColor(60,60,80), 1)
        local head = mk("Frame", wrap, {
            BackgroundTransparency=1, Size=UDim2.new(1,0,0,26), BorderSizePixel=0,
        })
        mk("TextLabel", head, {
            BackgroundTransparency=1, Size=UDim2.fromScale(1,1),
            Position=UDim2.new(0,10,0,0), Font=Enum.Font.GothamBold,
            Text=title, TextSize=13, TextXAlignment=Enum.TextXAlignment.Left,
            TextColor3=S.mkColor(220,220,240),
        })
        local body = mk("Frame", wrap, {
            BackgroundTransparency=1, Size=UDim2.new(1,-16,0,0),
            Position=UDim2.new(0,8,0,28),
            AutomaticSize=Enum.AutomaticSize.Y, BorderSizePixel=0,
        })
        mk("UIListLayout", body, {Padding=UDim.new(0,6), SortOrder=Enum.SortOrder.LayoutOrder})
        mk("UIPadding", body, {PaddingBottom=UDim.new(0,8)})
        return body
    end

    -- базовые контролы (минималистично, но в стиле)
    local function row(parent, order, h)
        local r = mk("Frame", parent, {BackgroundTransparency=1,
            Size=UDim2.new(1,0,0,h or 26), LayoutOrder=order})
        return r
    end
    local function toggle(parent, text, value, cb, order)
        local r = row(parent, order, 26)
        mk("TextLabel", r, {BackgroundTransparency=1, Size=UDim2.new(1,-56,1,0),
            Font=Enum.Font.Gotham, Text=text, TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Left, TextColor3=S.mkColor(220,220,240)})
        local b = mk("TextButton", r, {BackgroundColor3 = value and COLOR_ON or S.mkColor(60,60,70),
            BorderSizePixel=0, Size=UDim2.fromOffset(50,22), Position=UDim2.new(1,-50,0.5,-11),
            Font=Enum.Font.GothamBold, Text = value and "ON" or "OFF", TextSize=11,
            TextColor3=S.mkColor(255,255,255), AutoButtonColor=false})
        corner(b, 4); S.addBtnFx(b, 0.03)
        local st = value
        S.bind(b.MouseButton1Click, function()
            st = not st
            b.BackgroundColor3 = st and COLOR_ON or S.mkColor(60,60,70)
            b.Text = st and "ON" or "OFF"
            cb(st)
        end)
        return r
    end
    local function slider(parent, text, mn, mx, def, cb, order)
        local r = row(parent, order, 40)
        mk("TextLabel", r, {BackgroundTransparency=1, Size=UDim2.new(1,-64,0,16),
            Font=Enum.Font.Gotham, Text=text, TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Left, TextColor3=S.mkColor(220,220,240)})
        local vl = mk("TextLabel", r, {BackgroundTransparency=1, Size=UDim2.fromOffset(60,16),
            Position=UDim2.new(1,-60,0,0), Font=Enum.Font.Gotham, Text=tostring(def),
            TextSize=12, TextXAlignment=Enum.TextXAlignment.Right, TextColor3=S.mkColor(180,180,200)})
        local bar = mk("Frame", r, {BackgroundColor3=S.mkColor(50,50,60), BorderSizePixel=0,
            Size=UDim2.new(1,0,0,6), Position=UDim2.new(0,0,0,22)})
        corner(bar, 3)
        local fill = mk("Frame", bar, {BackgroundColor3=ACCENT, BorderSizePixel=0,
            Size=UDim2.new((def-mn)/(mx-mn),0,1,0)})
        corner(fill, 3)
        local hit = mk("TextButton", bar, {BackgroundTransparency=1, Text="",
            Size=UDim2.new(1,0,1,14), Position=UDim2.new(0,0,0,-4)})
        local state, drag = def, false
        local function upd(x)
            local ap = bar.AbsolutePosition.X
            local aw = bar.AbsoluteSize.X
            local rel = math.clamp((x-ap)/aw, 0, 1)
            state = mn + (mx-mn)*rel
            if mx-mn <= 10 then state = math.round(state*100)/100 else state = math.floor(state) end
            fill.Size = UDim2.new(rel,0,1,0)
            vl.Text = tostring(state)
            cb(state)
        end
        hit.InputBegan:Connect(function(i)
            if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
                drag = true; upd(i.Position.X)
            end
        end)
        S.bind(S.UserInputService.InputChanged, function(i)
            if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
                upd(i.Position.X)
            end
        end)
        S.bind(S.UserInputService.InputEnded, function(i)
            if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag = false end
        end)
        return r
    end
    local function colorPick(parent, text, def, cb, order)
        -- мини-пикер R/G/B
        local r = row(parent, order, 92)
        mk("TextLabel", r, {BackgroundTransparency=1, Size=UDim2.new(1,-32,0,16),
            Font=Enum.Font.Gotham, Text=text, TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Left, TextColor3=S.mkColor(220,220,240)})
        local prev = mk("Frame", r, {BackgroundColor3=def, BorderSizePixel=0,
            Size=UDim2.fromOffset(24,16), Position=UDim2.new(1,-24,0,0)})
        corner(prev, 3); stroke(prev, S.mkColor(0,0,0), 1)
        local rr,gg,bb = math.floor(def.R*255),math.floor(def.G*255),math.floor(def.B*255)
        local function upd()
            local c = Color3.fromRGB(rr,gg,bb)
            prev.BackgroundColor3 = c
            cb(c)
        end
        slider(r, "R", 0,255,rr, function(v) rr=v; upd() end, 2).Position = UDim2.new(0,0,0,20)
        slider(r, "G", 0,255,gg, function(v) gg=v; upd() end, 3).Position = UDim2.new(0,0,0,44)
        slider(r, "B", 0,255,bb, function(v) bb=v; upd() end, 4).Position = UDim2.new(0,0,0,68)
        return r
    end
    local function dropdown(parent, text, opts, def, cb, order)
        local r = row(parent, order, 26)
        mk("TextLabel", r, {BackgroundTransparency=1, Size=UDim2.new(0,90,1,0),
            Font=Enum.Font.Gotham, Text=text, TextSize=12,
            TextXAlignment=Enum.TextXAlignment.Left, TextColor3=S.mkColor(220,220,240)})
        local b = mk("TextButton", r, {BackgroundColor3=S.mkColor(50,50,60),
            BorderSizePixel=0, Size=UDim2.new(1,-95,1,0), Position=UDim2.new(0,95,0,0),
            Font=Enum.Font.Gotham, Text=def, TextSize=12, TextColor3=S.mkColor(255,255,255)})
        corner(b, 4); S.addBtnFx(b, 0.02)
        local idx = 1
        for i,o in ipairs(opts) do if o==def then idx=i; break end end
        S.bind(b.MouseButton1Click, function()
            idx = idx % #opts + 1
            b.Text = opts[idx]
            cb(opts[idx])
        end)
        return r
    end

    -- ============ ФИГУРА ЧЕЛОВЕКА ============
    local function buildFigure(parent)
        local fig = mk("Frame", parent, {
            BackgroundColor3=S.mkColor(22,22,28), BorderSizePixel=0,
            Size=UDim2.new(1,0,0,260), LayoutOrder=0,
        })
        corner(fig, 8); stroke(fig, S.mkColor(60,60,80), 1)

        local body = mk("Frame", fig, {
            BackgroundTransparency=1, AnchorPoint=Vector2.new(0.5,0.5),
            Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(160,220),
        })

        local buttons = {}
        local function partBtn(name, x, y, w, h, round)
            local b = mk("TextButton", body, {
                BackgroundColor3=C.Parts[name].Color, BorderSizePixel=0,
                Position=UDim2.fromOffset(x,y), Size=UDim2.fromOffset(w,h),
                Text="", AutoButtonColor=false,
            })
            corner(b, round or 4); stroke(b, S.mkColor(0,0,0), 1.5)
            buttons[name] = b
            local function apply()
                local on = C.Parts[name].Enabled
                b.BackgroundTransparency = on and 0.15 or 0.65
                b.BackgroundColor3 = C.Parts[name].Color
            end
            apply()
            S.bind(b.MouseButton1Click, function()
                C.Parts[name].Enabled = not C.Parts[name].Enabled
                apply()
                if S.ESP then S.ESP.applyStyles() end
                if S.Config.Save then pcall(S.Config.Save) end
            end)
            return b
        end

        -- Раскладка фигуры (в пикселях внутри 160x220):
        partBtn("Head",     60,  0,  40, 40, 20)   -- голова
        partBtn("Torso",    50, 44,  60, 76, 8)    -- торс
        partBtn("LeftArm",   8, 48,  36, 72, 8)    -- левая рука
        partBtn("RightArm",116, 48,  36, 72, 8)    -- правая рука
        partBtn("LeftLeg",  46,124,  30, 92, 8)    -- левая нога
        partBtn("RightLeg", 84,124,  30, 92, 8)    -- правая нога

        -- Цвета: клик с шифтом открывает мини-пикер
        S.bind(S.UserInputService.InputBegan, function(i)
            if i.UserInputType ~= Enum.UserInputType.MouseButton2 then return end
            local g = S.UserInputService:GetMouseLocation()
            -- не отслеживаем правый клик по кнопкам (упрощённо)
        end)

        -- Общий цвет
        mk("TextLabel", fig, {
            BackgroundTransparency=1, Position=UDim2.new(0,10,1,-32),
            Size=UDim2.new(1,-20,0,24), Font=Enum.Font.Gotham,
            Text="ЛКМ — вкл/выкл часть тела · клик по цвету справа", TextSize=11,
            TextColor3=S.mkColor(160,160,180), TextXAlignment=Enum.TextXAlignment.Left,
        })
        return fig, buttons
    end

    -- ============ EXCLUDE LIST ============
    local function buildExclude(parent)
        local wrap = section(parent, "Не подсвечивать (Exclude)", 10)

        -- поле ввода
        local r = row(wrap, 1, 30)
        local box = mk("TextBox", r, {
            BackgroundColor3=S.mkColor(45,45,58), BorderSizePixel=0,
            Size=UDim2.new(1,-90,1,0), Font=Enum.Font.Gotham,
            Text="", PlaceholderText="Имя игрока или UserId",
            PlaceholderColor3=S.mkColor(130,130,150), TextSize=12,
            TextColor3=S.mkColor(255,255,255), ClearTextOnFocus=false,
        })
        corner(box, 4); stroke(box, S.mkColor(60,60,80), 1)
        local add = mk("TextButton", r, {
            BackgroundColor3=ACCENT, BorderSizePixel=0,
            Size=UDim2.new(0,80,1,0), Position=UDim2.new(1,-80,0,0),
            Font=Enum.Font.GothamBold, Text="Добавить", TextSize=12,
            TextColor3=S.mkColor(0,0,0), AutoButtonColor=false,
        })
        corner(add, 4); S.addBtnFx(add, 0.03)
        S.bind(add.MouseButton1Click, function()
            local txt = (box.Text or ""):gsub("%s+","")
            if txt == "" then return end
            ESP.setExcluded(txt, true)
            if S.ESP then S.ESP.applyStyles() end
            box.Text = ""
            if S.Config and S.Config.Save then pcall(S.Config.Save) end
            S.refreshAllUI()
        end)

        -- список добавленных
        local list = mk("Frame", wrap, {
            BackgroundTransparency=1, Size=UDim2.new(1,0,0,0),
            AutomaticSize=Enum.AutomaticSize.Y, LayoutOrder=2,
        })
        mk("UIListLayout", list, {Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder})

        local function refresh()
            for _, c in ipairs(list:GetChildren()) do
                if c:IsA("Frame") then c:Destroy() end
            end
            local order = 0
            for name, v in pairs(C.Excluded) do
                if v then
                    order = order + 1
                    local rr = mk("Frame", list, {
                        BackgroundColor3=S.mkColor(38,38,48), BorderSizePixel=0,
                        Size=UDim2.new(1,0,0,26), LayoutOrder=order,
                    })
                    corner(rr, 4)
                    mk("TextLabel", rr, {
                        BackgroundTransparency=1, Size=UDim2.new(1,-34,1,0),
                        Position=UDim2.new(0,8,0,0), Font=Enum.Font.Gotham,
                        Text=tostring(name), TextSize=12, TextXAlignment=Enum.TextXAlignment.Left,
                        TextColor3=S.mkColor(220,220,240),
                    })
                    local del = mk("TextButton", rr, {
                        BackgroundColor3=S.mkColor(200,60,60), BorderSizePixel=0,
                        Size=UDim2.fromOffset(22,22), Position=UDim2.new(1,-28,0.5,-11),
                        Font=Enum.Font.GothamBold, Text="×", TextSize=14,
                        TextColor3=S.mkColor(255,255,255), AutoButtonColor=false,
                    })
                    corner(del, 4); S.addBtnFx(del, 0.04)
                    S.bind(del.MouseButton1Click, function()
                        ESP.setExcluded(name, false)
                        if S.Config and S.Config.Save then pcall(S.Config.Save) end
                        refresh()
                    end)
                end
            end
            if order == 0 then
                local empty = mk("Frame", list, {BackgroundTransparency=1,
                    Size=UDim2.new(1,0,0,24), LayoutOrder=1})
                mk("TextLabel", empty, {
                    BackgroundTransparency=1, Size=UDim2.fromScale(1,1),
                    Font=Enum.Font.Gotham, Text="(список пуст)", TextSize=11,
                    TextColor3=S.mkColor(120,120,140),
                })
            end
        end
        refresh()
        S.registerRefresh(refresh)
        return wrap
    end

    -- ============ СБОРКА СТРАНИЦЫ ============
    local function buildPage(parent)
        -- контейнер
        local scroll = mk("ScrollingFrame", parent, {
            BackgroundTransparency=1, BorderSizePixel=0,
            Size=UDim2.fromScale(1,1),
            CanvasSize=UDim2.new(0,0,0,0),
            AutomaticCanvasSize=Enum.AutomaticSize.Y,
            ScrollBarThickness=4,
            ScrollBarImageColor3=S.mkColor(100,100,120),
            ScrollBarImageTransparency=0.3,
        })
        mk("UIPadding", scroll, {PaddingTop=UDim.new(0,8), PaddingBottom=UDim.new(0,8),
            PaddingLeft=UDim.new(0,4), PaddingRight=UDim.new(0,8)})
        mk("UIListLayout", scroll, {Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder})

        -- 1) фигура
        buildFigure(scroll)

        -- 2) General
        local ge = section(scroll, "Основное", 1)
        toggle(ge, "ESP включен", C.Enabled, function(v)
            C.Enabled = v; if S.Config.Save then pcall(S.Config.Save) end
        end, 1)
        slider(ge, "Макс. дистанция", 100, 5000, C.MaxDistance, function(v)
            C.MaxDistance = v; if S.Config.Save then pcall(S.Config.Save) end
        end, 2)
        slider(ge, "Обновлений в сек.", 15, 144, math.floor(1/C.UpdateRate), function(v)
            C.UpdateRate = 1/v; if S.Config.Save then pcall(S.Config.Save) end
        end, 3)

        -- 3) Skeleton
        local sk = section(scroll, "Скелет", 2)
        toggle(sk, "Показывать скелет", C.Skeleton.Enabled, function(v)
            C.Skeleton.Enabled = v; if S.ESP then S.ESP.applyStyles() end
        end, 1)
        slider(sk, "Толщина", 0.5, 5, C.Skeleton.Thickness, function(v)
            C.Skeleton.Thickness = v; if S.ESP then S.ESP.applySkeleton() end
        end, 2)
        slider(sk, "Прозрачность", 0, 1, C.Skeleton.Transparency, function(v)
            C.Skeleton.Transparency = v; if S.ESP then S.ESP.applySkeleton() end
        end, 3)
        toggle(sk, "Точка на голове", C.Skeleton.HeadDot, function(v)
            C.Skeleton.HeadDot = v
        end, 4)
        slider(sk, "Радиус точки", 2, 20, C.Skeleton.HeadDotRadius, function(v)
            C.Skeleton.HeadDotRadius = v; if S.ESP then S.ESP.applySkeleton() end
        end, 5)
        toggle(sk, "Обводка головы", C.Skeleton.HeadOutline, function(v)
            C.Skeleton.HeadOutline = v
        end, 6)
        colorPick(sk, "Цвет скелета", C.Parts.Head.Color, function(c)
            for _, name in ipairs({"Head","Torso","LeftArm","RightArm","LeftLeg","RightLeg"}) do
                C.Parts[name].Color = c
            end
            if S.ESP then S.ESP.applySkeleton() end
            if S.Config.Save then pcall(S.Config.Save) end
        end, 7)

        -- 4) Box
        local bx = section(scroll, "Боксы", 3)
        toggle(bx, "Показывать бокс", C.Box.Enabled, function(v) C.Box.Enabled = v end, 1)
        dropdown(bx, "Режим", {"Full","Corner"}, C.Box.Mode, function(v)
            C.Box.Mode = v
            if S.ESP then S.ESP.rebuild() end
        end, 2)
        colorPick(bx, "Цвет бокса", C.Box.Color, function(c)
            C.Box.Color = c; if S.ESP then S.ESP.applyBox() end
        end, 3)
        slider(bx, "Толщина", 0.5, 5, C.Box.Thickness, function(v)
            C.Box.Thickness = v; if S.ESP then S.ESP.applyBox() end
        end, 4)
        slider(bx, "Прозрачность", 0, 1, C.Box.Transparency, function(v)
            C.Box.Transparency = v; if S.ESP then S.ESP.applyBox() end
        end, 5)
        slider(bx, "Уголок", 4, 40, C.Box.CornerSize, function(v) C.Box.CornerSize = v end, 6)

        -- 5) Text
        local tx = section(scroll, "Текст (HP / дистанция)", 4)
        toggle(tx, "Показывать текст", C.Text.Enabled, function(v) C.Text.Enabled = v end, 1)
        toggle(tx, "HP", C.Text.ShowHealth, function(v) C.Text.ShowHealth = v end, 2)
        toggle(tx, "Дистанция", C.Text.ShowDistance, function(v) C.Text.ShowDistance = v end, 3)
        colorPick(tx, "Цвет текста", C.Text.Color, function(c)
            C.Text.Color = c; if S.ESP then S.ESP.applyText() end
        end, 4)
        slider(tx, "Размер", 8, 32, C.Text.Size, function(v)
            C.Text.Size = v; if S.ESP then S.ESP.applyText() end
        end, 5)
        slider(tx, "Studs / метр", 0.5, 10, C.Text.StudsPerMeter, function(v)
            C.Text.StudsPerMeter = v
        end, 6)

        -- 6) Direction
        local dr = section(scroll, "Индикатор направления", 5)
        toggle(dr, "Включен", C.Direction.Enabled, function(v) C.Direction.Enabled = v end, 1)
        slider(dr, "Радиус круга", 60, 400, C.Direction.CircleRadius, function(v)
            C.Direction.CircleRadius = v
        end, 2)
        colorPick(dr, "Цвет круга", C.Direction.CircleColor, function(c)
            C.Direction.CircleColor = c; if S.ESP then S.ESP.applyDirection() end
        end, 3)
        colorPick(dr, "Цвет стрелки", C.Direction.ArrowColor, function(c)
            C.Direction.ArrowColor = c; if S.ESP then S.ESP.applyDirection() end
        end, 4)
        slider(dr, "Размер стрелки", 4, 40, C.Direction.ArrowSize, function(v)
            C.Direction.ArrowSize = v
        end, 5)
        toggle(dr, "Только вне экрана", C.Direction.ShowOnlyOffscreen, function(v)
            C.Direction.ShowOnlyOffscreen = v
        end, 6)

        -- 7) Exclude (внизу)
        buildExclude(scroll)

        return scroll
    end

    -- ============ РЕГИСТРАЦИЯ СТРАНИЦЫ ============
    local entry = { Name = "ESP", Icon = "rbxassetid://6031075937", Build = buildPage }

    if type(S.addPage) == "function" then
        S.addPage("ESP", entry.Icon, buildPage)
    elseif type(S.registerPage) == "function" then
        S.registerPage("ESP", entry.Icon, buildPage)
    elseif type(S.Tabs) == "table" and type(S.Tabs.Add) == "function" then
        S.Tabs.Add("ESP", entry.Icon, buildPage)
    else
        S.Pages = S.Pages or {}
        table.insert(S.Pages, entry)
    end

    return entry
end
