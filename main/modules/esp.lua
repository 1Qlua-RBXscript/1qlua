--[[ ESP CORE v1.0 — Drawing API, полностью уважает S.Config.ESP ]]
return function(S)
    local Players          = S.Players
    local RunService       = S.RunService
    local LocalPlayer      = S.LocalPlayer
    local Camera           = workspace.CurrentCamera

    S.Config          = S.Config or {}
    S.Config.ESP      = S.Config.ESP or {}

    -- ============ DEFAULTS ============
    local defaults = {
        Enabled = true,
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
        Skeleton  = { Thickness=1.5, Transparency=0.30,
                      HeadDot=true, HeadDotRadius=6, HeadOutline=true },
        Box       = { Enabled=true, Mode="Full",
                      Color=Color3.fromRGB(255,80,80),
                      Thickness=1.5, Transparency=0.40, CornerSize=12 },
        Text      = { Enabled=true, Color=Color3.fromRGB(255,255,255), Size=14,
                      Outline=true, OutlineColor=Color3.fromRGB(0,0,0),
                      ShowHealth=true, ShowDistance=true, StudsPerMeter=3.5 },
        Direction = { Enabled=true, CircleRadius=140,
                      CircleColor=Color3.fromRGB(255,255,255),
                      CircleThickness=1, CircleTransparency=0.6,
                      ArrowColor=Color3.fromRGB(255,200,0),
                      ArrowSize=12, ArrowThickness=2, ShowOnlyOffscreen=false },
        Excluded  = {}, -- [name_or_userid] = true
    }
    local function deepMerge(dst, src)
        for k,v in pairs(src) do
            if type(v)=="table" and type(dst[k])=="table" then deepMerge(dst[k], v)
            elseif dst[k]==nil then dst[k]=v end
        end
    end
    deepMerge(S.Config.ESP, defaults)
    local C = S.Config.ESP

    -- Index excluded fast lookup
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

    -- ============ DRAWING HELPERS ============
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

    local PD, DirCircle = {}, nil

    local function partColor(name) return (C.Parts[name] and C.Parts[name].Color) or Color3.fromRGB(0,255,120) end
    local function partOn(name)   return C.Parts[name] and C.Parts[name].Enabled end

    local function mkLine(name)
        return ND("Line", { Color=partColor(name), Thickness=C.Skeleton.Thickness,
                            Transparency=C.Skeleton.Transparency, Visible=false })
    end

    -- ============ CREATE / REMOVE ============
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

        d.headDot = ND("Circle", { Radius=C.Skeleton.HeadDotRadius, Color=partColor("Head"),
                                   Filled=true, Transparency=C.Skeleton.Transparency, Visible=false })
        d.headOutline = ND("Circle", { Radius=C.Skeleton.HeadDotRadius+3, Color=partColor("Head"),
                                       Thickness=1, Filled=false, Transparency=C.Skeleton.Transparency, Visible=false })

        -- Box
        if C.Box.Mode == "Full" then
            d.boxes.square = ND("Square", { Color=C.Box.Color, Thickness=C.Box.Thickness,
                                            Transparency=C.Box.Transparency, Filled=false, Visible=false })
        else
            for _, k in ipairs({"tl","tr","bl","br"}) do
                d.boxes[k] = ND("Line", { Color=C.Box.Color, Thickness=C.Box.Thickness,
                                          Transparency=C.Box.Transparency, Visible=false })
            end
        end

        d.arrow    = ND("Triangle", { Color=C.Direction.ArrowColor, Thickness=C.Direction.ArrowThickness,
                                      Filled=true, Transparency=0.2, Visible=false })
        d.hpText   = ND("Text",     { Color=C.Text.Color, Size=C.Text.Size, Center=true,
                                      Outline=C.Text.Outline, OutlineColor=C.Text.OutlineColor, Visible=false })
        d.distText = ND("Text",     { Color=C.Text.Color, Size=C.Text.Size, Center=true,
                                      Outline=C.Text.Outline, OutlineColor=C.Text.OutlineColor, Visible=false })

        PD[plr] = d
    end
    local function removeESP(plr)
        local d = PD[plr]; if not d then return end
        for _, grp in pairs(d.lines) do for _, o in pairs(grp) do pcall(function() o:Remove() end) end end
        for _, o in pairs(d.boxes) do pcall(function() o:Remove() end) end
        for _, k in ipairs({"headDot","headOutline","arrow","hpText","distText"}) do
            if d[k] then pcall(function() d[k]:Remove() end) end
        end
        PD[plr] = nil
    end
    local function rebuildAll()
        for p in pairs(PD) do removeESP(p) end
        for _, p in ipairs(Players:GetPlayers()) do if p~=LocalPlayer then createESP(p) end end
    end

    -- ============ STYLE APPLY ============
    local function applySkeleton()
        for _, d in pairs(PD) do
            for name, grp in pairs(d.lines) do
                for _, l in pairs(grp) do
                    SS(l, "Color", partColor(name))
                    SS(l, "Thickness", C.Skeleton.Thickness)
                    SS(l, "Transparency", C.Skeleton.Transparency)
                end
            end
            SS(d.headDot,    "Color", partColor("Head")); SS(d.headDot,    "Radius", C.Skeleton.HeadDotRadius)
            SS(d.headOutline,"Color", partColor("Head")); SS(d.headOutline,"Radius", C.Skeleton.HeadDotRadius+3)
        end
    end
    local function applyBox()
        for _, d in pairs(PD) do
            for _, b in pairs(d.boxes) do
                SS(b, "Color", C.Box.Color); SS(b, "Thickness", C.Box.Thickness)
                SS(b, "Transparency", C.Box.Transparency)
            end
        end
    end
    local function applyText()
        for _, d in pairs(PD) do
            for _, t in ipairs({d.hpText, d.distText}) do
                SS(t, "Color", C.Text.Color); SS(t, "Size", C.Text.Size)
                SS(t, "Outline", C.Text.Outline); SS(t, "OutlineColor", C.Text.OutlineColor)
            end
        end
    end
    local function applyDirection()
        for _, d in pairs(PD) do
            SS(d.arrow, "Color", C.Direction.ArrowColor)
            SS(d.arrow, "Thickness", C.Direction.ArrowThickness)
        end
    end
    local function applyAll() applySkeleton(); applyBox(); applyText(); applyDirection() end

    -- ============ UPDATERS ============
    local function hideAll(d)
        for _, grp in pairs(d.lines) do for _, l in pairs(grp) do SS(l, "Visible", false) end end
        for _, b in pairs(d.boxes)  do SS(b, "Visible", false) end
        SS(d.headDot, "Visible", false); SS(d.headOutline, "Visible", false)
        SS(d.arrow, "Visible", false); SS(d.hpText, "Visible", false); SS(d.distText, "Visible", false)
    end

    local function updSkeleton(d, p)
        if not C.Skeleton.Enabled then return end
        local hPos, hOn = W2S(p.Head.Position)
        if partOn("Head") then
            if hOn then
                SS(d.headDot, "Position", hPos)
                SS(d.headOutline, "Position", hPos)
                SS(d.headDot, "Visible", C.Skeleton.HeadDot)
                SS(d.headOutline, "Visible", C.Skeleton.HeadOutline)
            end
        end
        local torsoRef = p.UpperTorso or p.Head
        local tPos, tOn = W2S(torsoRef.Position)
        if not (hOn and tOn) then return end

        local function draw(l, a, b)
            if a and b then SS(l, "From", a); SS(l, "To", b); SS(l, "Visible", true) end
        end
        -- Head
        if partOn("Head") then draw(d.lines.Head.headToTorso, hPos, tPos) end
        -- Torso
        if partOn("Torso") and p.LowerTorso then
            local lPos, lOn = W2S(p.LowerTorso.Position)
            if lOn then draw(d.lines.Torso.torsoMid, tPos, lPos) end
        end
        -- Arms
        local function arm(side, upper, lower)
            if not partOn(side) or not upper then return end
            local u, uOn = W2S(upper.Position); if not uOn then return end
            local grp = d.lines[side]
            draw(grp.torsoToUpper, tPos, u)
            if lower then
                local l, lOn = W2S(lower.Position)
                if lOn then draw(grp.upperToLower, u, l) end
            end
        end
        arm("LeftArm",  p.LeftUpperArm,  p.LeftLowerArm)
        arm("RightArm", p.RightUpperArm, p.RightLowerArm)
        -- Legs
        local function leg(side, upper, lower)
            if not partOn(side) or not upper then return end
            local u, uOn = W2S(upper.Position); if not uOn then return end
            local grp = d.lines[side]
            draw(grp.torsoToUpper, tPos, u)
            if lower then
                local l, lOn = W2S(lower.Position)
                if lOn then draw(grp.upperToLower, u, l) end
            end
        end
        leg("LeftLeg",  p.LeftUpperLeg,  p.LeftLowerLeg)
        leg("RightLeg", p.RightUpperLeg, p.RightLowerLeg)
    end

    local function updBox(d, p)
        if not C.Box.Enabled or not p.UpperTorso then return end
        local top, tOn = W2S(p.Head.Position + Vector3.new(0,1,0))
        local footPos = p.LeftLowerLeg and p.LeftLowerLeg.Position
                        or (p.UpperTorso.Position - Vector3.new(0,3,0))
        local bot, bOn = W2S(footPos)
        if not (tOn and bOn) then return end
        local h = math.abs(bot.Y - top.Y)
        local w = h * 0.55
        local cx = (top.X + bot.X) * 0.5
        local L, R = cx - w/2, cx + w/2
        local ty, by = math.min(top.Y,bot.Y), math.max(top.Y,bot.Y)
        if C.Box.Mode == "Full" and d.boxes.square then
            SS(d.boxes.square, "Position", Vector2.new(L,ty))
            SS(d.boxes.square, "Size",     Vector2.new(w,h))
            SS(d.boxes.square, "Visible",  true)
        else
            local cs = C.Box.CornerSize
            local function c(l,a,b) SS(l,"From",a); SS(l,"To",b); SS(l,"Visible",true) end
            c(d.boxes.tl, Vector2.new(L,ty),       Vector2.new(L+cs,ty))
            c(d.boxes.tr, Vector2.new(R-cs,ty),    Vector2.new(R,ty))
            c(d.boxes.bl, Vector2.new(L,by),       Vector2.new(L+cs,by))
            c(d.boxes.br, Vector2.new(R-cs,by),    Vector2.new(R,by))
        end
    end

    local function updText(d, hrp, hum, p)
        if not C.Text.Enabled then return end
        local hPos, hOn = W2S(p.Head.Position)
        local footPos = p.LeftLowerLeg and p.LeftLowerLeg.Position
                        or (p.UpperTorso.Position - Vector3.new(0,3,0))
        local fPos, fOn = W2S(footPos)
        if C.Text.ShowHealth and hum and hOn then
            SS(d.hpText, "Text", string.format("%d HP", math.floor(hum.Health)))
            SS(d.hpText, "Position", Vector2.new(hPos.X, hPos.Y - 26))
            SS(d.hpText, "Visible", true)
        end
        if C.Text.ShowDistance and fOn and hrp then
            local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
                         / math.max(C.Text.StudsPerMeter, 0.1)
            SS(d.distText, "Text", string.format("%dm", math.floor(dist + 0.5)))
            SS(d.distText, "Position", Vector2.new(fPos.X, fPos.Y + 6))
            SS(d.distText, "Visible", true)
        end
    end

    local function updDir()
        if not C.Direction.Enabled then
            if DirCircle then SS(DirCircle, "Visible", false) end
            for _, d in pairs(PD) do SS(d.arrow, "Visible", false) end
            return
        end
        if not DirCircle then
            DirCircle = ND("Circle", {
                Radius=C.Direction.CircleRadius, Color=C.Direction.CircleColor,
                Thickness=C.Direction.CircleThickness,
                Transparency=C.Direction.CircleTransparency, Filled=false, Visible=true,
            })
        end
        local vp = Camera.ViewportSize
        local ctr = Vector2.new(vp.X/2, vp.Y/2)
        SS(DirCircle, "Position", ctr)
        SS(DirCircle, "Radius",   C.Direction.CircleRadius)
        SS(DirCircle, "Color",    C.Direction.CircleColor)
        SS(DirCircle, "Thickness",C.Direction.CircleThickness)
        SS(DirCircle, "Visible",  true)

        for plr, d in pairs(PD) do
            if isExcluded(plr) then SS(d.arrow, "Visible", false)
            else
                local ch = plr.Character
                local hrp = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
                if not hrp then SS(d.arrow, "Visible", false)
                else
                    local sp, on = W2S(hrp.Position)
                    if C.Direction.ShowOnlyOffscreen and on then
                        SS(d.arrow, "Visible", false)
                    else
                        local dir = sp - ctr
                        if dir.Magnitude < 1 then SS(d.arrow, "Visible", false)
                        else
                            local u = dir.Unit
                            local ap = ctr + u * (C.Direction.CircleRadius - C.Direction.ArrowSize)
                            local pp = Vector2.new(-u.Y, u.X) * C.Direction.ArrowSize
                            SS(d.arrow, "PointA", ap + u * C.Direction.ArrowSize)
                            SS(d.arrow, "PointB", ap + pp)
                            SS(d.arrow, "PointC", ap - pp)
                            SS(d.arrow, "Visible", true)
                        end
                    end
                end
            end
        end
    end

    -- ============ MAIN LOOP ============
    local lastT = 0
    local conn = RunService.RenderStepped:Connect(function()
        if not C.Enabled then
            for _, d in pairs(PD) do hideAll(d) end
            if DirCircle then SS(DirCircle, "Visible", false) end
            return
        end
        local now = tick()
        if now - lastT < C.UpdateRate then return end
        lastT = now
        if not Camera then Camera = workspace.CurrentCamera end

        for plr, d in pairs(PD) do
            if not plr.Parent then removeESP(plr)
            elseif isExcluded(plr) then hideAll(d)
            else
                local ch = plr.Character
                local hrp = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso"))
                if not hrp then hideAll(d)
                else
                    local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
                    if dist > C.MaxDistance then hideAll(d)
                    else
                        hideAll(d)
                        local parts = GetParts(ch)
                        if parts then
                            updSkeleton(d, parts)
                            updBox(d, parts)
                            updText(d, hrp, parts.Humanoid, parts)
                        end
                    end
                end
            end
        end
        updDir()
    end)
    S.Runtime.Connections[#S.Runtime.Connections+1] = conn

    Players.PlayerAdded:Connect(function(p) if p~=LocalPlayer then createESP(p) end end)
    Players.PlayerRemoving:Connect(removeESP)
    for _, p in ipairs(Players:GetPlayers()) do if p~=LocalPlayer then createESP(p) end end

    S.Runtime.CleanupESP = function()
        for p in pairs(PD) do removeESP(p) end
        if DirCircle then pcall(function() DirCircle:Remove() end) end
        if conn then pcall(function() conn:Disconnect() end) end
    end

    -- ============ PUBLIC API ============
    return {
        Config = C,
        rebuild = rebuildAll,
        applyStyles = applyAll,
        applySkeleton = applySkeleton,
        applyBox = applyBox,
        applyText = applyText,
        applyDirection = applyDirection,
        isExcluded = isExcluded,
        setExcluded = function(name, v)
            if v then C.Excluded[tostring(name)] = true
            else C.Excluded[tostring(name)] = nil end
            rebuildExcluded()
        end,
        refreshExcluded = rebuildExcluded,
    }
end
