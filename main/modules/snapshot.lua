return function(S)
    local Config = S.Config
    local HttpService = S.HttpService
    local mkColor = S.mkColor

    local function colToTable(c) return { math.round(c.R*255), math.round(c.G*255), math.round(c.B*255) } end
    local function tableToCol(t)
        if type(t) ~= "table" or not t[1] then return nil end
        local r,g,b = tonumber(t[1]), tonumber(t[2]), tonumber(t[3])
        if not (r and g and b) then return nil end
        return mkColor(math.clamp(r,0,255), math.clamp(g,0,255), math.clamp(b,0,255))
    end

    local function snapshot()
        local A, F, L, T, U, FV, B = Config.Aim, Config.Fling, Config.Local, Config.TP, Config.UI, Config.FOV, Config.Binds
        local G = Config.Graphics
        local sel = {}
        for uid in pairs(T.SelectedUsers) do sel[tostring(uid)] = true end
        local binds = {}
        for k, v in pairs(B) do binds[k] = v and v.Name or nil end
        local function col(n) return n and colToTable(n) or nil end
        return {
            Aim = { Active=A.Active, Smoothness=A.Smoothness, FOVRadius=A.FOVRadius, AimKey=A.AimKey.Name,
                    Mode=A.Mode, AimType=A.AimType,
                    TargetPlayers=A.TargetPlayers, TargetNPCs=A.TargetNPCs, ShowFOV=A.ShowFOV,
                    Triggerbot=A.Triggerbot, TriggerButton=A.TriggerButton, TriggerFOV=A.TriggerFOV,
                    TriggerCooldown=A.TriggerCooldown, TriggerWallCheck=A.TriggerWallCheck,
                    TriggerTeamCheck=A.TriggerTeamCheck, TriggerMaxDist=A.TriggerMaxDist },
            Fling = { Power=F.Power, WalkFling=F.WalkFling, AntiFling=F.AntiFling, NoClip=F.NoClip },
            Local = { SpeedEnabled=L.SpeedEnabled, Speed=L.Speed, JumpEnabled=L.JumpEnabled,
                      Jump=L.Jump, FOVEnabled=L.FOVEnabled, FOV=L.FOV,
                      ZoomEnabled=L.ZoomEnabled, Zoom=L.Zoom, DashDistance=L.DashDistance },
            Flight = { Speed=Config.Flight.Speed, Acceleration=Config.Flight.Acceleration,
                       TurnSpeed=Config.Flight.TurnSpeed, SpeedMultiplier=Config.Flight.SpeedMultiplier },
            TP = { SelectedUsers=sel, SelectAll=T.SelectAll, Rate=T.Rate,
                   OffX=T.OffX, OffY=T.OffY, OffZ=T.OffZ, MinHeight=T.MinHeight,
                   LookAt=T.LookAt, LoopActive=T.LoopActive },
            Binds = binds,
            FOV = { Color=colToTable(FV.Color), Thickness=FV.Thickness, Transparency=FV.Transparency },
            UI  = { Accent=colToTable(U.Accent), Button=colToTable(U.Button),
                    Scale=U.Scale, ToggleKey=U.ToggleKey.Name, HeaderImage=U.HeaderImage,
                    Font=U.Font.Name, FontScale=U.FontScale },
            Graphics = {
                Brightness=G.Brightness, ClockTime=G.ClockTime, Exposure=G.Exposure,
                GlobalShadows=G.GlobalShadows, EnvDiffuse=G.EnvDiffuse, EnvSpecular=G.EnvSpecular,
                GeographicLatitude=G.GeographicLatitude,
                Ambient=col(G.Ambient), OutdoorAmbient=col(G.OutdoorAmbient),
                ColorShiftTop=col(G.ColorShiftTop), ColorShiftBottom=col(G.ColorShiftBottom),
                FogStart=G.FogStart, FogEnd=G.FogEnd, FogColor=col(G.FogColor),
                BlurEnabled=G.BlurEnabled, BlurSize=G.BlurSize,
                BloomEnabled=G.BloomEnabled, BloomIntensity=G.BloomIntensity,
                BloomSize=G.BloomSize, BloomThreshold=G.BloomThreshold,
                CCEnabled=G.CCEnabled, CCBrightness=G.CCBrightness, CCContrast=G.CCContrast,
                CCSaturation=G.CCSaturation, CCTint=col(G.CCTint),
                SunRaysEnabled=G.SunRaysEnabled, SRIntensity=G.SRIntensity, SRSpread=G.SRSpread,
                DOFEnabled=G.DOFEnabled, DOFFar=G.DOFFar, DOFFocus=G.DOFFocus,
                DOFRadius=G.DOFRadius, DOFNear=G.DOFNear,
                AtmoEnabled=G.AtmoEnabled, AtmoDensity=G.AtmoDensity, AtmoOffset=G.AtmoOffset,
                AtmoGlare=G.AtmoGlare, AtmoHaze=G.AtmoHaze,
                AtmoColor=col(G.AtmoColor), AtmoDecay=col(G.AtmoDecay), -- ИСПРАВЛЕНО
                ColorGradingEnabled=G.ColorGradingEnabled, Tonemapper=G.Tonemapper,
                Skybox={Bk=G.Skybox.Bk, Dn=G.Skybox.Dn, Ft=G.Skybox.Ft,
                        Lf=G.Skybox.Lf, Rt=G.Skybox.Rt, Up=G.Skybox.Up},
                SkyRotateEnabled=G.SkyRotateEnabled, SkyRotateSpeed=G.SkyRotateSpeed,
                SunAngularSize=G.SunAngularSize, MoonAngularSize=G.MoonAngularSize,
                CelestialBodiesShown=G.CelestialBodiesShown, StarCount=G.StarCount,
                P_Enabled=G.P_Enabled, P_Mode=G.P_Mode, P_MultiCount=G.P_MultiCount,
                P_OrbRadius=G.P_OrbRadius, P_ShowOrb=G.P_ShowOrb,
                P_OrbColor=col(G.P_OrbColor), P_OrbTransparency=G.P_OrbTransparency,
                P_AutoRotate=G.P_AutoRotate, P_AutoRotateSpeed=G.P_AutoRotateSpeed,
                P_Texture=G.P_Texture, P_Rate=G.P_Rate,
                P_LifetimeMin=G.P_LifetimeMin, P_LifetimeMax=G.P_LifetimeMax,
                P_SizeMin=G.P_SizeMin, P_SizeMax=G.P_SizeMax,
                P_ColorStart=col(G.P_ColorStart), P_ColorEnd=col(G.P_ColorEnd),
                P_UseGradient=G.P_UseGradient,
                P_TranspStart=G.P_TranspStart, P_TranspMid=G.P_TranspMid, P_TranspEnd=G.P_TranspEnd,
                P_SpeedMin=G.P_SpeedMin, P_SpeedMax=G.P_SpeedMax,
                P_SpreadAngle=G.P_SpreadAngle, P_EmissionDir=G.P_EmissionDir,
                P_Shape=G.P_Shape, P_ShapeStyle=G.P_ShapeStyle, P_ShapeInOut=G.P_ShapeInOut,
                P_AccelX=G.P_AccelX, P_AccelY=G.P_AccelY, P_AccelZ=G.P_AccelZ,
                P_Drag=G.P_Drag, P_RotMin=G.P_RotMin, P_RotMax=G.P_RotMax,
                P_RotSpeedMin=G.P_RotSpeedMin, P_RotSpeedMax=G.P_RotSpeedMax,
                P_LightEmission=G.P_LightEmission, P_LightInfluence=G.P_LightInfluence,
                P_ZOffset=G.P_ZOffset, P_Squash=G.P_Squash, P_VelocityInherit=G.P_VelocityInherit,
                P_WindAffectsDrag=G.P_WindAffectsDrag, P_LockedToPart=G.P_LockedToPart,
                P_Orientation=G.P_Orientation, P_TimeScale=G.P_TimeScale, P_ShapePartial=G.P_ShapePartial,
                P_FlipbookLayout=G.P_FlipbookLayout,
                P_FlipbookFramerateMin=G.P_FlipbookFramerateMin, P_FlipbookFramerateMax=G.P_FlipbookFramerateMax,
                P_FlipbookMode=G.P_FlipbookMode, P_FlipbookStartRandom=G.P_FlipbookStartRandom,
            },
        }
    end

    local function saveSettingsFull()
        if type(writefile) ~= "function" then return end
        pcall(writefile, S.SETTINGS_FILE, HttpService:JSONEncode(snapshot()))
    end

    local function applySnapshot(s)
        if type(s) ~= "table" then return end
        -- ... (все старые проверки Aim, Fling, Local, Flight, TP, Binds, FOV, UI) ...
        
        if type(s.Graphics) == "table" then
            local g = s.Graphics
            local Gc = Config.Graphics
            local numProps = {"Brightness","ClockTime","Exposure","FogStart","FogEnd",
                "BlurSize","BloomIntensity","BloomSize","BloomThreshold",
                "CCBrightness","CCContrast","CCSaturation",
                "SRIntensity","SRSpread","DOFFar","DOFFocus","DOFRadius","DOFNear",
                "AtmoDensity","AtmoOffset","AtmoGlare","AtmoHaze",
                "SkyRotateSpeed","SunAngularSize","MoonAngularSize","StarCount",
                "GeographicLatitude"}
            for _, k in ipairs(numProps) do
                if g[k] ~= nil and tonumber(g[k]) then Gc[k] = tonumber(g[k]) end
            end
            local boolProps = {"BlurEnabled","BloomEnabled","CCEnabled","SunRaysEnabled",
                "DOFEnabled","AtmoEnabled","SkyRotateEnabled","ColorGradingEnabled","CelestialBodiesShown"}
            for _, k in ipairs(boolProps) do
                if type(g[k])=="boolean" then Gc[k] = g[k] end
            end
            if type(g.GlobalShadows)=="boolean" then Gc.GlobalShadows = g.GlobalShadows end
            if g.EnvDiffuse ~= nil then Gc.EnvDiffuse = g.EnvDiffuse end
            if g.EnvSpecular ~= nil then Gc.EnvSpecular = g.EnvSpecular end
            
            local colProps = {"Ambient","OutdoorAmbient","ColorShiftTop","ColorShiftBottom",
                "FogColor","CCTint","AtmoColor","AtmoDecay"}
            for _, k in ipairs(colProps) do
                local c = tableToCol(g[k]); if c then Gc[k] = c end
            end
            
            if type(g.Skybox)=="table" then
                for _, k in ipairs({"Bk","Dn","Ft","Lf","Rt","Up"}) do
                    if type(g.Skybox[k])=="string" then Gc.Skybox[k] = g.Skybox[k] end
                end
            end
            if type(g.Tonemapper)=="string" then Gc.Tonemapper = g.Tonemapper end
            local pNum = {"P_MultiCount","P_OrbRadius","P_OrbTransparency","P_AutoRotateSpeed",
                "P_Rate","P_LifetimeMin","P_LifetimeMax","P_SizeMin","P_SizeMax",
                "P_TranspStart","P_TranspMid","P_TranspEnd","P_SpeedMin","P_SpeedMax",
                "P_SpreadAngle","P_AccelX","P_AccelY","P_AccelZ","P_Drag",
                "P_RotMin","P_RotMax","P_RotSpeedMin","P_RotSpeedMax",
                "P_LightEmission","P_LightInfluence","P_ZOffset","P_Squash","P_VelocityInherit",
                "P_TimeScale","P_ShapePartial","P_FlipbookFramerateMin","P_FlipbookFramerateMax"}
            for _, k in ipairs(pNum) do
                if g[k] ~= nil and tonumber(g[k]) then Gc[k] = tonumber(g[k]) end
            end
            local pBool = {"P_Enabled","P_ShowOrb","P_AutoRotate","P_UseGradient",
                "P_WindAffectsDrag","P_LockedToPart","P_FlipbookStartRandom"}
            for _, k in ipairs(pBool) do
                if type(g[k])=="boolean" then Gc[k] = g[k] end
            end
            local pStr = {"P_Mode","P_Texture","P_EmissionDir","P_Shape","P_ShapeStyle","P_ShapeInOut",
                "P_Orientation","P_FlipbookLayout","P_FlipbookMode"}
            for _, k in ipairs(pStr) do
                if type(g[k])=="string" then Gc[k] = g[k] end
            end
            local c1 = tableToCol(g.P_OrbColor);   if c1 then Gc.P_OrbColor = c1 end
            local c2 = tableToCol(g.P_ColorStart); if c2 then Gc.P_ColorStart = c2 end
            local c3 = tableToCol(g.P_ColorEnd);   if c3 then Gc.P_ColorEnd = c3 end
            if S.applyGraphics then pcall(S.applyGraphics) end
        end
    end
end
