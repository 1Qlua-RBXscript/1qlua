return function(S)
    local Players          = S.Players
    local RunService       = S.RunService
    local LocalPlayer      = S.LocalPlayer
    local Camera           = workspace.CurrentCamera

    S.Config          = S.Config or {}
    S.Config.ESP      = S.Config.ESP or {}

    local defaults = {
        Enabled = false,
        MaxDistance = 1000,
        UpdateRate  = 1/60,
        Parts = {
            Head     = { Enabled=true, Color=Color3.fromRGB(0,255,120) },
            Torso    = { Enabled=true, Color=Color3.fromRGB(0,255,120) },
            LeftArm  = { Enabled=true, Color=Color3.fromRGB(0,255,120) },
            RightArm = { Enabled=true, Color=Color3.fromRGB(0,255,120) },
            LeftLeg  = { Enabled=true, Color=Color3.fromRGB(0,255,120) },
            RightLeg = { Enabled=true, Color=Color3.fromRGB(0,255,120) },
        },
        Skeleton  = { Thickness=1.5, Transparency=0.30, HeadDot=true, HeadDotRadius=6, HeadOutline=true },
        Box       = { Enabled=false, Mode="Full", Color=Color3.fromRGB(255,80,80), Thickness=1.5, Transparency=0.40, CornerSize=12 },
        Text      = { Enabled=false, Color=Color3.fromRGB(255,255,255), Size=14, Outline=true, OutlineColor=Color3.fromRGB(0,0,0), ShowHealth=true, ShowDistance=true, StudsPerMeter=3.5 },
        Excluded  = {},
    }
    local function deepMerge(dst, src)
        for k,v in pairs(src) do
            if type(v)=="table" and type(dst[k])=="table" then deepMerge(dst[k], v)
            elseif dst[k]==nil then dst[k]=v end
        end
    end
    deepMerge(S.Config.ESP, defaults)
    local C = S.Config.ESP

    local excludedSet = {}
    local function rebuildExcluded()
        excludedSet = {}
        for k,v in pairs(C.Excluded) do if v then excludedSet[tostring(k)] = true end end
    end
    rebuildExcluded()

    local function isExcluded(plr)
        if not plr then return false end
        return excludedSet[tostring(plr.UserId)] or excludedSet[plr.Name] or false
    end

    local function ND(cls, props)
        local o = Drawing.new(cls)
        for k,v in pairs(props or {}) do pcall(function() o[k]=v end) end
        return o
    end
    local function SS(o, k, v) pcall(function() o[k]=v end) end
    local function W2S(pos)
        if not Camera then Camera = workspace.CurrentCamera end
        if not Camera then return Vector2.new(0,0), false end
        local v, on = Camera:WorldToViewportPoint(pos)
        return Vector2.new(v.X, v.Y), on
    end

    local function GetParts(ch)
        local hum = ch:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return nil end
        local head = ch:FindFirstChild("Head")
        if not head then return nil end
        return {
            Humanoid = hum, Head = head,
            UpperTorso = ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"),
            LowerTorso = ch:FindFirstChild("LowerTorso"),
            LeftUpperArm  = ch:FindFirstChild("LeftUpperArm")  or ch:FindFirstChild("Left Arm"),
            RightUpperArm = ch:FindFirstChild("RightUpperArm") or ch:FindFirstChild("Right Arm"),
            LeftLowerArm  = ch:FindFirstChild("LeftLowerArm")  or ch:FindFirstChild("Left Arm"),
            RightLowerArm = ch:FindFirstChild("RightLowerArm") or ch:FindFirstChild("Right Arm"),
            LeftUpperLeg  = ch:FindFirstChild("LeftUpperLeg")  or ch:FindFirstChild("Left Leg"),
            RightUpperLeg = ch:FindFirstChild("RightUpperLeg") or ch:FindFirstChild("Right Leg"),
            LeftLowerLeg  = ch:FindFirstChild("LeftLowerLeg")  or ch:FindFirstChild("Left Leg"),
            RightLowerLeg = ch:FindFirstChild("RightLowerLeg") or ch:FindFirstChild("Right Leg"),
        }
    end

    local PD = {}

    local function partColor(name) return (C.Parts[name] and C.Parts[name].Color) or Color3.fromRGB(0,255,120) end
    local function partOn(name)   return C.Parts[name] and C.Parts[name].Enabled end

    local function mkLine(name)
        return ND("Line", { Color=partColor(name), Thickness=C.Skeleton.Thickness, Transparency=C.Skeleton.Transparency, Visible=false })
    end

    local function createESP(plr)
        if plr==LocalPlayer or PD[plr] then return end
        local d = { lines={Head={},Torso={},LeftArm={},RightArm={},LeftLeg={},RightLeg={}}, boxes={} }

        d.lines.Head.headToTorso        = mkLine("Head")
        d.lines.Torso.torsoMid          = mkLine("Torso")
        d.lines.LeftArm.torsoToUpper    = mkLine("LeftArm")
        d.lines.LeftArm.upperToLower    = mkLine("LeftArm")
        d.lines.RightArm.torsoToUpper   = mkLine("RightArm")
        d.lines.RightArm.upperToLower   = mkLine("RightArm")
        d.lines.LeftLeg.torsoToUpper    = mkLine("LeftLeg")
        d.lines.LeftLeg.upperToLower    = mkLine("LeftLeg")
        d.lines.RightLeg.torsoToUpper   = mkLine("RightLeg")
        d.lines.RightLeg.upperToLower   = mkLine("RightLeg")

        d.headDot = ND("Circle", { Radius=C.Skeleton.HeadDotRadius, Color=partColor("Head"), Filled=true, Transparency=C.Skeleton.Transparency, Visible=false })
        d.headOutline = ND("Circle", { Radius=C.Skeleton.HeadDotRadius+3, Color=partColor("Head"), Thickness=1, Filled=false, Transparency=C.Skeleton.Transparency, Visible=false })

        if C.Box.Mode == "Full" then
            d.boxes.square = ND("Square", { Color=C.Box.Color, Thickness=C.Box.Thickness, Transparency=C.Box.Transparency, Filled=false, Visible=false })
        else
            for _, k in ipairs({"tl","tr","bl","br"}) do
                d.boxes[k] = ND("Line", { Color=C.Box.Color, Thickness=C.Box.Thickness, Transparency=C.Box.Transparency, Visible=false })
            end
        end

        d.hpText   = ND("Text", { Color=C.Text.Color, Size=C.Text.Size, Center=true, Outline=C.Text.Outline, OutlineColor=C.Text.OutlineColor, Visible=false })
        d.distText = ND("Text", { Color=C.Text.Color, Size=C.Text.Size, Center=true, Outline=C.Text.Outline, OutlineColor=C.Text.OutlineColor, Visible=false })

        PD[plr] = d
    end

    local function removeESP(plr)
        local d = PD[plr]; if not d then return end
        for _, grp in pairs(d.lines) do for _, o in pairs(grp) do pcall(function() o:Remove() end) end end
        for _, o in pairs(d.boxes) do pcall(function() o:Remove() end) end
        for _, k in ipairs({"headDot","headOutline","hpText","distText"}) do
            if d[k] then pcall(function() d[k]:Remove() end) end
        end
        PD[plr] = nil
    end

    -- === ГЛАВНЫЙ ЦИКЛ РЕНДЕРА (Включается только когда ESP ON) ===
    local renderConn = nil
    
    local function startRender()
        if renderConn then return end
        local lastT = 0
        renderConn = RunService.RenderStepped:Connect(function()
            if not C.Enabled then return end -- Защита
            
            local now = tick()
            if now - lastT < C.UpdateRate then return end
            lastT = now
            if not Camera then Camera = workspace.CurrentCamera end

            for plr, d in pairs(PD) do
                if not plr.Parent then removeESP(plr)
                elseif isExcluded(plr) then
                    -- Hide All
                else
                    -- Твой код обновления позиций (updSkeleton, updBox, updText)
                end
            end
        end)
        table.insert(S.Runtime.Connections, renderConn)
    end

    local function stopRender()
        if renderConn then
            renderConn:Disconnect()
            renderConn = nil
        end
        for p in pairs(PD) do removeESP(p) end
    end

    -- API для UI
    S.ESP_ToggleRender = function(isOn)
        if isOn then startRender() else stopRender() end
    end

    -- Привязка к кнопке включения ESP
    -- (В esp_page.lua при нажатии на кнопку ESP нужно вызывать S.ESP_ToggleRender(C.Enabled))

    return {
        Config = C, 
        setExcluded = function(name, v)
            if v then C.Excluded[tostring(name)] = true else C.Excluded[tostring(name)] = nil end
            rebuildExcluded()
        end,
        isExcluded = isExcluded,
    }
end
