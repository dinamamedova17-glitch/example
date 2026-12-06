-- ============================================================
--  + автозапуск Infinite Yield FE
--  Игра: Fling Things and People
--  v4.26 (SPINE EDITION - линия выходит со спины, 60 точек изгиба)
-- ============================================================

task.spawn(function()
    pcall(function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))()
    end)
end)

-- ============================================================
--  AXIOM UI
-- ============================================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/katnaa-debug/AxiomUI/refs/heads/main/Library.lua"))()

pcall(function()
    for _, gui in ipairs(game:GetService("CoreGui"):GetChildren()) do
        if gui.Name == "ModernDashboardGui" then
            gui:Destroy()
        end
    end
end)
pcall(function()
    local lpGui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
    if lpGui then
        for _, gui in ipairs(lpGui:GetChildren()) do
            if gui.Name == "ModernDashboardGui" then
                gui:Destroy()
            end
        end
    end
end)

local Window = Library:CreateWindow({
    Title = "Grass & Visuals",
    Logo = "rbxassetid://71550806752290",
    Description = "v4.26",
    Collapsed = false,
    NotificationPosition = "TopRight",
    ConfigFolder = "GRASS_CFG",
    Watermark = true,
    Keybinds = true,
    WindowSize = Vector2.new(750, 650),
    OpenKeybind = Enum.KeyCode.RightShift,
    Theme = {
        Accent = Color3.fromRGB(110, 100, 255),
        Background = Color3.fromRGB(24, 23, 35),
        Sidebar = Color3.fromRGB(20, 19, 30),
        Card = Color3.fromRGB(34, 32, 48),
        Element = Color3.fromRGB(24, 23, 35),
        Input = Color3.fromRGB(16, 15, 23),
        Outlines = Color3.fromRGB(50, 48, 68),
        Text = Color3.fromRGB(245, 245, 250),
        TextMuted = Color3.fromRGB(145, 142, 165),
        BackgroundTrans = 0,
        BgImageTrans = 1,
        CardTrans = 0,
        ElementTrans = 0,
        InputTrans = 0,
        HUDTransparency = 0.45,
        BackgroundImage = "",
        TextFont = "Gotham",
        SubtextFont = "Gotham",
        MainOutlineEnabled = true,
        DoubleOutline = true,
        InternalOutlines = "Only Elements",
        ElementStyle = 1,
        CloseAnimation = 4,
        TopbarAlign = "Right",
        ShowSearchBar = true,
        ShowProfile = true,
        CornerRadius = 20,
        ElementsCornerRadius = 20,
        HUDCornerRadius = 10,
        SidebarPosition = "Left",
        DetachedSidebar = false,
        TogglePosition = "Right",
    },
})

local Players       = game:GetService("Players")
local Lighting      = game:GetService("Lighting")
local TweenService  = game:GetService("TweenService")
local RunService    = game:GetService("RunService")
local Terrain       = workspace:FindFirstChildOfClass("Terrain")
local LP            = Players.LocalPlayer

local WorldTab  = Window:CreateTab({ Name = "World",  Icon = "71550806752290" })
local SkyTab    = Window:CreateTab({ Name = "Sky",    Icon = "71550806752290" })
local PlayerTab = Window:CreateTab({ Name = "Player", Icon = "71550806752290" })

local MATERIAL_OPTIONS = { "None (Original)", "Cobblestone", "Marble", "Granite", "Basalt", "DiamondPlate", "Glacier" }
local OCEAN_MATERIAL_OPTIONS = { "None (Original)", "Water", "Glass", "Neon", "Ice", "ForceField", "Plastic", "SmoothPlastic", "Cobblestone", "Marble", "Granite", "Basalt", "DiamondPlate", "Glacier" }
local PICTURE_LIST = {
    { Name = "None", ID = "" },
    { Name = "Trollface", ID = "rbxthumb://type=Asset&id=6737559637&w=420&h=420" },
    { Name = "Miku", ID = "rbxthumb://type=Asset&id=100993935733153&w=420&h=420" },
    { Name = "Cat Boy", ID = "rbxthumb://type=Asset&id=631144075&w=420&h=420" },
    { Name = "Cat Girl", ID = "rbxthumb://type=Asset&id=422320914&w=420&h=420" },
}
local PICTURE_OPTIONS = {}
for _, p in ipairs(PICTURE_LIST) do
    table.insert(PICTURE_OPTIONS, p.Name)
end

-- ============================================================
--  СНИМОК / ВОССТАНОВЛЕНИЕ ВНЕШНЕГО ВИДА
-- ============================================================
local AppearanceStore = setmetatable({}, { __mode = "k" })
local function snapshotAppearance(part)
    if not part or not part:IsA("BasePart") or AppearanceStore[part] then
        return
    end
    local snap = { mv = part.MaterialVariant, tex = nil, decals = {} }
    if part:IsA("MeshPart") then
        snap.tex = part.TextureID
    end
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            table.insert(snap.decals, { obj = child, transparency = child.Transparency })
        end
    end
    AppearanceStore[part] = snap
end
local function restoreAppearance(part)
    local snap = part and AppearanceStore[part]
    if not snap then
        return
    end
    pcall(function()
        part.MaterialVariant = snap.mv or ""
    end)
    if part:IsA("MeshPart") and snap.tex then
        pcall(function()
            part.TextureID = snap.tex
        end)
    end
    for _, d in ipairs(snap.decals) do
        if d.obj and d.obj.Parent then
            pcall(function()
                d.obj.Transparency = d.transparency
            end)
        end
    end
    AppearanceStore[part] = nil
end
local function stripAppearance(part)
    if not part or not part.Parent or not part:IsA("BasePart") then
        return
    end
    snapshotAppearance(part)
    pcall(function()
        if part.MaterialVariant ~= "" then
            part.MaterialVariant = ""
        end
    end)
    if part:IsA("MeshPart") then
        pcall(function()
            if part.TextureID ~= "" then
                part.TextureID = ""
            end
        end)
    end
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            pcall(function()
                child.Transparency = 1
            end)
        elseif child:IsA("SurfaceAppearance") then
            pcall(function()
                child.ColorMap = ""
                child.NormalMap = ""
                child.MetalnessMap = ""
                child.RoughnessMap = ""
            end)
        end
    end
end

-- ============================================================
--  SHADERS
-- ============================================================
local ShaderBlock = WorldTab:CreateBlock({ Name = "Shaders", Side = "Left", Icon = "71550806752290" })
local ShaderEnabled = false
local ShaderColor = Color3.fromRGB(255, 200, 150)
local ShaderBrightness = 0.7
local ShaderContrast = 1
local ShaderSaturation = -0.5
local ShaderRaysIntensity = 0.1
local ShaderAtmosDensity = 0.5
local ShaderFogDensity = 44
local ShaderOriginalFog = { FogEnd = Lighting.FogEnd, FogStart = Lighting.FogStart, FogColor = Lighting.FogColor }
local ColorCorrection = nil
local Bloom = nil
local SunRays = nil
local Atmos = nil

local function applyShader()
    if not ShaderEnabled then
        return
    end
    if not ColorCorrection then
        ColorCorrection = Instance.new("ColorCorrectionEffect")
        ColorCorrection.Name = "VisualsShaderCC"
        ColorCorrection.Parent = Lighting
    end
    if not Bloom then
        Bloom = Instance.new("BloomEffect")
        Bloom.Name = "VisualsShaderBloom"
        Bloom.Intensity = 1
        Bloom.Size = 24
        Bloom.Parent = Lighting
    end
    if not SunRays then
        SunRays = Instance.new("SunRaysEffect")
        SunRays.Name = "VisualsShaderSunRays"
        SunRays.Spread = 1
        SunRays.Parent = Lighting
    end
    if not Atmos then
        Atmos = Instance.new("Atmosphere")
        Atmos.Name = "VisualsShaderAtmos"
        Atmos.Decay = ShaderColor
        Atmos.Glare = 0
        Atmos.Haze = 1.5
        Atmos.Offset = 0.25
        Atmos.Parent = Lighting
    end
    ColorCorrection.TintColor = ShaderColor
    ColorCorrection.Brightness = ShaderBrightness
    ColorCorrection.Contrast = ShaderContrast
    ColorCorrection.Saturation = ShaderSaturation
    SunRays.Intensity = ShaderRaysIntensity
    Atmos.Density = ShaderAtmosDensity
    Atmos.Color = ShaderColor
    Lighting.FogColor = ShaderColor
    Lighting.FogStart = 0
    if ShaderFogDensity == 0 then
        Lighting.FogEnd = 100000
    else
        Lighting.FogEnd = math.max(50, 100000 - (ShaderFogDensity * 995))
    end
end
local function restoreShader()
    if ColorCorrection then
        ColorCorrection:Destroy()
        ColorCorrection = nil
    end
    if Bloom then
        Bloom:Destroy()
        Bloom = nil
    end
    if SunRays then
        SunRays:Destroy()
        SunRays = nil
    end
    if Atmos then
        Atmos:Destroy()
        Atmos = nil
    end
    Lighting.FogEnd = ShaderOriginalFog.FogEnd
    Lighting.FogStart = ShaderOriginalFog.FogStart
    Lighting.FogColor = ShaderOriginalFog.FogColor
end

ShaderBlock:CreateToggle({
    Name = "Enable Shaders",
    Default = false,
    Callback = function(state)
        ShaderEnabled = state
        if state then
            applyShader()
        else
            restoreShader()
        end
    end
})
ShaderBlock:CreateColorpicker({
    Name = "Shader Color",
    Default = ShaderColor,
    Callback = function(c)
        ShaderColor = c
        if ShaderEnabled then
            applyShader()
        end
    end
})
ShaderBlock:CreateSection("Light & Fog")
ShaderBlock:CreateSlider({
    Name = "Fog Density",
    Min = 0,
    Max = 100,
    Step = 1,
    Default = ShaderFogDensity,
    Callback = function(v)
        ShaderFogDensity = v
        if ShaderEnabled then
            applyShader()
        end
    end
})
ShaderBlock:CreateSlider({
    Name = "Rays Intensity",
    Min = 0,
    Max = 1,
    Step = 0.05,
    Default = ShaderRaysIntensity,
    Callback = function(v)
        ShaderRaysIntensity = v
        if ShaderEnabled then
            applyShader()
        end
    end
})
ShaderBlock:CreateSlider({
    Name = "Atmosphere Density",
    Min = 0,
    Max = 1,
    Step = 0.05,
    Default = ShaderAtmosDensity,
    Callback = function(v)
        ShaderAtmosDensity = v
        if ShaderEnabled then
            applyShader()
        end
    end
})
ShaderBlock:CreateSection("Color Correction")
ShaderBlock:CreateSlider({
    Name = "Brightness",
    Min = -1,
    Max = 1,
    Step = 0.1,
    Default = ShaderBrightness,
    Callback = function(v)
        ShaderBrightness = v
        if ShaderEnabled then
            applyShader()
        end
    end
})
ShaderBlock:CreateSlider({
    Name = "Contrast",
    Min = -1,
    Max = 1,
    Step = 0.1,
    Default = ShaderContrast,
    Callback = function(v)
        ShaderContrast = v
        if ShaderEnabled then
            applyShader()
        end
    end
})
ShaderBlock:CreateSlider({
    Name = "Saturation",
    Min = -1,
    Max = 1,
    Step = 0.1,
    Default = ShaderSaturation,
    Callback = function(v)
        ShaderSaturation = v
        if ShaderEnabled then
            applyShader()
        end
    end
})

-- ============================================================
--  GRASS & SAND COLOR
-- ============================================================
local function createColorModule(tab, name, targetNames, defaultColor)
    local block = tab:CreateBlock({ Name = name, Side = "Left", Icon = "71550806752290" })
    local enabled = false
    local color = defaultColor
    local parts = {}
    local conn = nil
    
    local function isTarget(p)
        return p:IsA("BasePart") and targetNames[p.Name] == true
    end
    local function apply(p)
        if p and p.Parent then
            if not parts[p] then
                parts[p] = { originalColor = p.Color }
            end
            p.Color = color
        end
    end
    local function scan()
        task.spawn(function()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if isTarget(obj) then
                    apply(obj)
                end
            end
        end)
    end
    local function restore()
        for p, data in pairs(parts) do
            if p and p.Parent then
                p.Color = data.originalColor
            end
        end
        parts = {}
    end
    
    block:CreateToggle({
        Name = "Enable " .. name,
        Default = false,
        Callback = function(state)
            enabled = state
            if state then
                scan()
                conn = workspace.DescendantAdded:Connect(function(obj)
                    if enabled and isTarget(obj) then
                        task.wait()
                        apply(obj)
                    end
                end)
            else
                if conn then
                    conn:Disconnect()
                    conn = nil
                end
                restore()
            end
        end
    })
    block:CreateColorpicker({
        Name = name .. " Color",
        Default = color,
        Callback = function(c)
            color = c
            if enabled then
                for p in pairs(parts) do
                    if p and p.Parent then
                        p.Color = color
                    end
                end
            end
        end
    })
    return block
end

createColorModule(WorldTab, "Grass", { Grass = true, LushGrass = true }, Color3.fromRGB(110, 200, 110))
createColorModule(WorldTab, "Sand", { Sand = true }, Color3.fromRGB(210, 180, 140))

-- ============================================================
--  OCEAN CUSTOM
-- ============================================================
local OceanBlock = WorldTab:CreateBlock({ Name = "Ocean Custom", Side = "Right", Icon = "71550806752290" })
local OCEAN_NAMES = { ["1"]=true, ["2"]=true, ["3"]=true, ["4"]=true, ["5"]=true, ["6"]=true, ["7"]=true, ["8"]=true, ["Ocean"]=true }
local OceanColorEnabled = false
local OceanColor = Color3.fromRGB(0, 150, 255)
local OceanMaterialEnabled = false
local OceanMaterial = "None (Original)"
local OceanParts = {}
local OceanConn = nil

local function isOcean(part)
    return part:IsA("BasePart") and OCEAN_NAMES[part.Name] == true
end
local function applyOceanVisuals(part)
    if not part or not part.Parent then
        return
    end
    if not OceanParts[part] then
        OceanParts[part] = { originalColor = part.Color, originalMaterial = part.Material }
    end
    local saved = OceanParts[part]
    if OceanColorEnabled then
        part.Color = OceanColor
    elseif part.Color ~= saved.originalColor then
        pcall(function()
            part.Color = saved.originalColor
        end)
    end
    if OceanMaterialEnabled and OceanMaterial ~= "None (Original)" then
        stripAppearance(part)
        local mat = Enum.Material[OceanMaterial]
        if mat and part.Material ~= mat then
            pcall(function()
                part.Material = mat
            end)
        end
    elseif part.Material ~= saved.originalMaterial then
        pcall(function()
            part.Material = saved.originalMaterial
        end)
        restoreAppearance(part)
    end
end
local function updateOceanSystem()
    local active = OceanColorEnabled or OceanMaterialEnabled
    if active then
        task.spawn(function()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if isOcean(obj) then
                    applyOceanVisuals(obj)
                end
            end
        end)
        if not OceanConn then
            OceanConn = workspace.DescendantAdded:Connect(function(obj)
                if (OceanColorEnabled or OceanMaterialEnabled) and isOcean(obj) then
                    task.wait()
                    applyOceanVisuals(obj)
                end
            end)
        end
    else
        if OceanConn then
            OceanConn:Disconnect()
            OceanConn = nil
        end
        for part, data in pairs(OceanParts) do
            if part and part.Parent then
                part.Color = data.originalColor
                pcall(function()
                    part.Material = data.originalMaterial
                end)
                restoreAppearance(part)
            end
        end
        OceanParts = {}
    end
end

OceanBlock:CreateSection("Color")
OceanBlock:CreateToggle({
    Name = "Enable Ocean Color",
    Default = false,
    Callback = function(state)
        OceanColorEnabled = state
        updateOceanSystem()
    end
})
OceanBlock:CreateColorpicker({
    Name = "Ocean Color",
    Default = OceanColor,
    Callback = function(c)
        OceanColor = c
        if OceanColorEnabled or OceanMaterialEnabled then
            for p in pairs(OceanParts) do
                if p and p.Parent then
                    p.Color = OceanColor
                end
            end
        end
    end
})
OceanBlock:CreateSection("Material")
OceanBlock:CreateToggle({
    Name = "Enable Ocean Material",
    Default = false,
    Callback = function(state)
        OceanMaterialEnabled = state
        updateOceanSystem()
    end
})
OceanBlock:CreateDropdown({
    Name = "Ocean Material",
    Options = OCEAN_MATERIAL_OPTIONS,
    Default = "None (Original)",
    Search = true,
    Callback = function(sel)
        OceanMaterial = sel
        if OceanColorEnabled or OceanMaterialEnabled then
            for p in pairs(OceanParts) do
                if p and p.Parent then
                    applyOceanVisuals(p)
                end
            end
        end
    end
})

-- ============================================================
--  DELETE WATER
-- ============================================================
local DeleteWaterEnabled = false
local DeleteWaterParts = setmetatable({}, { __mode = "k" })
local DeleteWaterConn = nil
local function applyDeleteWater(part)
    if part and part.Parent then
        DeleteWaterParts[part] = true
        pcall(function()
            part.Transparency = 1
        end)
    end
end

OceanBlock:CreateSection("Delete Water")
OceanBlock:CreateToggle({
    Name = "Enable Delete Water",
    Default = false,
    Callback = function(state)
        DeleteWaterEnabled = state
        if state then
            task.spawn(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("BasePart") and obj.Name:lower() == "ocean" then
                        applyDeleteWater(obj)
                    end
                end
            end)
            DeleteWaterConn = workspace.DescendantAdded:Connect(function(obj)
                if DeleteWaterEnabled and obj:IsA("BasePart") and obj.Name:lower() == "ocean" then
                    task.wait()
                    applyDeleteWater(obj)
                end
            end)
            Window:Notify({ Title = "Delete Water ON", Description = "Парты 'Ocean' скрыты.", Duration = 4, Icon = "71550806752290" })
        else
            if DeleteWaterConn then
                DeleteWaterConn:Disconnect()
                DeleteWaterConn = nil
            end
            for part in pairs(DeleteWaterParts) do
                if part and part.Parent then
                    pcall(function()
                        part.Transparency = 0
                    end)
                end
            end
            DeleteWaterParts = setmetatable({}, { __mode = "k" })
            Window:Notify({ Title = "Delete Water OFF", Description = "Прозрачность возвращена.", Duration = 4, Icon = "71550806752290" })
        end
    end
})

-- ============================================================
--  REALISTIC WATER
-- ============================================================
local RealisticWaterBlock = OceanBlock
local RealisticWaterEnabled = false
local RealisticWaterConn = nil
local HiddenParts = {}
local FilledWaterRegions = {}
local FilledKeys = {}
local RWToggle = nil

if not Terrain then
    Window:Notify({ Title = "Realistic Water", Description = "Terrain не найден.", Duration = 6, Icon = "71550806752290" })
end
local WaterOriginal = nil
if Terrain then
    WaterOriginal = {
        WaveSize = Terrain.WaterWaveSize,
        WaveSpeed = Terrain.WaterWaveSpeed,
        Reflectance = Terrain.WaterReflectance,
    }
end
local WaterSettings = {
    WaveSize = WaterOriginal and WaterOriginal.WaveSize or 0.15,
    WaveSpeed = WaterOriginal and WaterOriginal.WaveSpeed or 10,
    Reflectance = WaterOriginal and WaterOriginal.Reflectance or 0.1,
}

local function applyWaterSettings()
    if Terrain and RealisticWaterEnabled then
        pcall(function()
            Terrain.WaterWaveSize = WaterSettings.WaveSize
            Terrain.WaterWaveSpeed = WaterSettings.WaveSpeed
            Terrain.WaterReflectance = WaterSettings.Reflectance
        end)
    end
end
local function restoreWaterSettings()
    if Terrain and WaterOriginal then
        pcall(function()
            Terrain.WaterWaveSize = WaterOriginal.WaveSize
            Terrain.WaterWaveSpeed = WaterOriginal.WaveSpeed
            Terrain.WaterReflectance = WaterOriginal.Reflectance
        end)
    end
end
local function fillWaterAtPart(part)
    if not Terrain or not part or not part.Parent or not isOcean(part) or FilledKeys[part] then
        return
    end
    FilledKeys[part] = true
    if not HiddenParts[part] then
        HiddenParts[part] = {
            originalTransparency = part.Transparency,
            originalCanCollide = part.CanCollide,
            originalAnchored = part.Anchored,
        }
    end
    local ok, region = pcall(function()
        return Region3.new(part.Position - part.Size / 2, part.Position + part.Size / 2):ExpandToGrid(4)
    end)
    local saved = nil
    local corner = nil
    local regionSize = nil
    if ok and region then
        local ok2, terrainRegion = pcall(function()
            return Terrain:CopyRegion(region)
        end)
        if ok2 and terrainRegion then
            saved = terrainRegion
            corner = region.Min
            regionSize = region.Size
        end
    end
    table.insert(FilledWaterRegions, {
        part = part,
        cframe = part.CFrame,
        size = part.Size,
        saved = saved,
        corner = corner,
        regionSize = regionSize,
    })
    pcall(function()
        Terrain:FillBlock(part.CFrame, part.Size, Enum.Material.Water)
    end)
    part.Transparency = 1
    part.CanCollide = false
end
local function clearAllWater()
    if not Terrain then
        return
    end
    for i = #FilledWaterRegions, 1, -1 do
        local data = FilledWaterRegions[i]
        local restored = false
        if data.saved and data.corner then
            restored = pcall(function()
                Terrain:PasteRegion(data.saved, data.corner, false)
            end)
        end
        if not restored and data.corner and data.regionSize then
            local minV = data.corner
            local maxV = data.corner + data.regionSize
            local ok, res = pcall(function()
                return Terrain:ReadVoxels(Region3.new(minV, maxV):ExpandToGrid(4), 4)
            end)
            if ok and res then
                local m = res.Materials
                local sx = res.Size.X
                local sy = res.Size.Y
                local sz = res.Size.Z
                for ix = 1, sx do
                    for iy = 1, sy do
                        for iz = 1, sz do
                            if m[ix][iy][iz] == Enum.Material.Water then
                                m[ix][iy][iz] = Enum.Material.Air
                            end
                        end
                    end
                end
                pcall(function()
                    Terrain:WriteVoxels(Region3.new(minV, maxV):ExpandToGrid(4), res)
                end)
            end
        end
        if data.part then
            FilledKeys[data.part] = nil
        end
        FilledWaterRegions[i] = nil
    end
end
local function setRealisticWaterEnabled(state)
    RealisticWaterEnabled = state
    if not Terrain then
        if state and RWToggle then
            task.defer(function()
                RWToggle:Set(false)
            end)
        end
        return
    end
    if state then
        applyWaterSettings()
        task.spawn(function()
            for _, obj in ipairs(workspace:GetDescendants()) do
                if isOcean(obj) then
                    fillWaterAtPart(obj)
                end
            end
        end)
        RealisticWaterConn = workspace.DescendantAdded:Connect(function(obj)
            if RealisticWaterEnabled and isOcean(obj) then
                task.wait()
                fillWaterAtPart(obj)
            end
        end)
        Window:Notify({ Title = "Realistic Water ON", Description = "Вода заменена на настоящую.", Duration = 4, Icon = "71550806752290" })
    else
        if RealisticWaterConn then
            RealisticWaterConn:Disconnect()
            RealisticWaterConn = nil
        end
        clearAllWater()
        for part, data in pairs(HiddenParts) do
            if part and part.Parent then
                part.Transparency = data.originalTransparency
                part.CanCollide = data.originalCanCollide
                part.Anchored = data.originalAnchored
            end
        end
        HiddenParts = {}
        restoreWaterSettings()
        Window:Notify({ Title = "Realistic Water OFF", Description = "Вода удалена, детали возвращены.", Duration = 4, Icon = "71550806752290" })
    end
end
RWToggle = RealisticWaterBlock:CreateToggle({
    Name = "Enable Realistic Water (Swimmable)",
    Default = false,
    Callback = setRealisticWaterEnabled
})
RealisticWaterBlock:CreateSection("Wave Settings")
RealisticWaterBlock:CreateSlider({
    Name = "Wave Size",
    Min = 0,
    Max = 2,
    Step = 0.01,
    Default = math.clamp(WaterSettings.WaveSize, 0, 2),
    Callback = function(v)
        WaterSettings.WaveSize = v
        applyWaterSettings()
    end
})
RealisticWaterBlock:CreateSlider({
    Name = "Wave Speed",
    Min = 0,
    Max = 50,
    Step = 1,
    Default = math.clamp(WaterSettings.WaveSpeed, 0, 50),
    Callback = function(v)
        WaterSettings.WaveSpeed = v
        applyWaterSettings()
    end
})
RealisticWaterBlock:CreateSlider({
    Name = "Water Reflectance",
    Min = 0,
    Max = 1,
    Step = 0.01,
    Default = math.clamp(WaterSettings.Reflectance, 0, 1),
    Callback = function(v)
        WaterSettings.Reflectance = v
        applyWaterSettings()
    end
})
RealisticWaterBlock:CreateButton({
    Name = "Force Clear Water",
    Callback = function()
        clearAllWater()
        for part, data in pairs(HiddenParts) do
            if part and part.Parent then
                part.Transparency = data.originalTransparency
                part.CanCollide = data.originalCanCollide
                part.Anchored = data.originalAnchored
            end
        end
        HiddenParts = {}
        restoreWaterSettings()
        if RealisticWaterEnabled and RWToggle then
            task.defer(function()
                pcall(function()
                    RWToggle:Set(false)
                end)
            end)
        end
        Window:Notify({ Title = "Realistic Water", Description = "Вода очищена.", Duration = 4, Icon = "71550806752290" })
    end
})

-- ============================================================
--  PALLET CUSTOM
-- ============================================================
local PalletCustomBlock = WorldTab:CreateBlock({ Name = "Pallet Custom", Side = "Right", Icon = "71550806752290" })
PalletCustomBlock:CreateSection("Material & Color")
local HALF_TIME = 0.25
local ItemEnabled = false
local ItemMaterial = "None (Original)"
local ColorEnabled = false
local ItemColor = Color3.fromRGB(255, 255, 255)
local ItemPattern = "palletlightbrown"
local Listeners = {}
local TransitioningSet = {}
local TrackedParts = setmetatable({}, { __mode = "k" })
local Guarded = setmetatable({}, { __mode = "k" })
local PalletOriginals = setmetatable({}, { __mode = "k" })

local function isTargetItem(obj)
    if not obj then
        return false
    end
    local pat = ItemPattern:lower()
    if pat == "" then
        return false
    end
    if obj.Name:lower():find(pat, 1, true) then
        return true
    end
    if obj:IsA("BasePart") then
        local mv = (obj.MaterialVariant or ""):lower()
        if mv ~= "" and mv:find(pat, 1, true) then
            return true
        end
    end
    return false
end
local function rememberOriginal(part)
    if not PalletOriginals[part] then
        PalletOriginals[part] = { material = part.Material, color = part.Color }
    end
end
local function applyAppearance(part)
    if not part or not part.Parent or not part:IsA("BasePart") then
        return
    end
    rememberOriginal(part)
    if ItemMaterial ~= "None (Original)" then
        local mat = Enum.Material[ItemMaterial]
        if mat and part.Material ~= mat then
            pcall(function()
                part.Material = mat
            end)
        end
    end
    if ColorEnabled and part.Color ~= ItemColor then
        pcall(function()
            part.Color = ItemColor
        end)
    end
end
local function restorePalletParts()
    for part, orig in pairs(PalletOriginals) do
        if part and part.Parent then
            if part.Material ~= orig.material then
                pcall(function()
                    part.Material = orig.material
                end)
            end
            if part.Color ~= orig.color then
                pcall(function()
                    part.Color = orig.color
                end)
            end
            restoreAppearance(part)
        end
    end
    PalletOriginals = setmetatable({}, { __mode = "k" })
    TrackedParts = setmetatable({}, { __mode = "k" })
end
local function installGuard(part)
    if Guarded[part] then
        return
    end
    Guarded[part] = true
    local function reapply()
        if not ItemEnabled or TransitioningSet[part] or not part or not part.Parent then
            return
        end
        stripAppearance(part)
        applyAppearance(part)
    end
    pcall(function()
        part:GetPropertyChangedSignal("Material"):Connect(reapply)
    end)
    pcall(function()
        part:GetPropertyChangedSignal("MaterialVariant"):Connect(reapply)
    end)
    pcall(function()
        part:GetPropertyChangedSignal("Color"):Connect(reapply)
    end)
    if part:IsA("MeshPart") then
        pcall(function()
            part:GetPropertyChangedSignal("TextureID"):Connect(reapply)
        end)
    end
    pcall(function()
        part.ChildAdded:Connect(function(c)
            if c:IsA("Texture") or c:IsA("Decal") or c:IsA("SurfaceAppearance") then
                task.defer(reapply)
            end
        end)
    end)
end
local function transformPart(part)
    if not part or not part.Parent or TransitioningSet[part] then
        return
    end
    TransitioningSet[part] = true
    local origTrans = part.Transparency
    local out = TweenService:Create(part, TweenInfo.new(HALF_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 })
    out:Play()
    out.Completed:Wait()
    if not part.Parent then
        TransitioningSet[part] = nil
        return
    end
    stripAppearance(part)
    applyAppearance(part)
    local inTw = TweenService:Create(part, TweenInfo.new(HALF_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = origTrans })
    inTw:Play()
    inTw.Completed:Wait()
    TransitioningSet[part] = nil
    installGuard(part)
    TrackedParts[part] = true
    task.spawn(function()
        local t0 = tick()
        while tick() - t0 < 3 and part.Parent do
            if not TransitioningSet[part] then
                stripAppearance(part)
                applyAppearance(part)
            end
            task.wait(0.1)
        end
    end)
end
local function collectParts(obj)
    local parts = {}
    if not obj then
        return parts
    end
    if obj:IsA("BasePart") then
        table.insert(parts, obj)
    end
    for _, c in ipairs(obj:GetDescendants()) do
        if c:IsA("BasePart") then
            table.insert(parts, c)
        end
    end
    return parts
end
local function processItem(obj, doFade)
    if not obj or not obj.Parent or (ItemMaterial == "None (Original)" and not ColorEnabled) then
        return
    end
    for _, part in ipairs(collectParts(obj)) do
        if not TransitioningSet[part] then
            if doFade then
                task.spawn(transformPart, part)
            else
                stripAppearance(part)
                applyAppearance(part)
                installGuard(part)
                TrackedParts[part] = true
            end
        end
    end
end
local function onAdded(obj)
    if not ItemEnabled or not isTargetItem(obj) then
        return
    end
    processItem(obj, true)
    pcall(function()
        obj.DescendantAdded:Connect(function(child)
            if child:IsA("BasePart") and ItemEnabled then
                task.wait(0.05)
                task.spawn(transformPart, child)
            end
        end)
    end)
end
local function scanExisting(doFade)
    local count = 0
    local function scan(root)
        local ok, descendants = pcall(function()
            return root:GetDescendants()
        end)
        if not ok then
            return
        end
        for _, obj in ipairs(descendants) do
            if isTargetItem(obj) then
                count = count + 1
                processItem(obj, doFade)
            end
        end
    end
    scan(workspace)
    scan(LP)
    return count
end
local function setItemEnabled(state)
    ItemEnabled = state
    if state then
        table.insert(Listeners, workspace.DescendantAdded:Connect(onAdded))
        table.insert(Listeners, LP.DescendantAdded:Connect(onAdded))
        scanExisting(true)
    else
        for _, c in ipairs(Listeners) do
            pcall(function()
                c:Disconnect()
            end)
        end
        Listeners = {}
        restorePalletParts()
    end
end
local function refreshTracked()
    for part in pairs(TrackedParts) do
        if part and part.Parent then
            stripAppearance(part)
            applyAppearance(part)
        end
    end
end

PalletCustomBlock:CreateToggle({ Name = "Enable Material & Color", Default = false, Callback = setItemEnabled })
PalletCustomBlock:CreateDropdown({
    Name = "Material",
    Options = MATERIAL_OPTIONS,
    Default = "None (Original)",
    Search = true,
    Callback = function(sel)
        ItemMaterial = sel
        refreshTracked()
    end
})
PalletCustomBlock:CreateToggle({
    Name = "Enable Color",
    Default = false,
    Callback = function(state)
        ColorEnabled = state
        refreshTracked()
    end
})
PalletCustomBlock:CreateColorpicker({
    Name = "Item Color",
    Default = Color3.fromRGB(255, 255, 255),
    Callback = function(col)
        ItemColor = col
        refreshTracked()
    end
})
PalletCustomBlock:CreateInput({
    Name = "Item Name Pattern",
    Placeholder = "palletlightbrown",
    Callback = function(text)
        if text and text ~= "" then
            ItemPattern = text
        end
    end
})
PalletCustomBlock:CreateButton({
    Name = "Force Apply",
    Callback = function()
        scanExisting(false)
    end
})

PalletCustomBlock:CreateSection("Picture")
local PictureEnabled = false
local PictureSelection = "None"
local PictureTracked = setmetatable({}, { __mode = "k" })
local PictureConns = {}

local function getPictureId(name)
    for _, p in ipairs(PICTURE_LIST) do
        if p.Name == name then
            return p.ID
        end
    end
    return ""
end
local function applyPictureToObject(obj)
    if not obj or not obj.Parent or not isTargetItem(obj) then
        return
    end
    local icon = getPictureId(PictureSelection)
    local parts = collectParts(obj)
    if #parts == 0 then
        return
    end
    if icon == "" then
        local existing = obj:FindFirstChild("PalletPictureOverlay")
        if existing then
            existing:Destroy()
        end
        PictureTracked[obj] = nil
        return
    end
    local overlay = obj:FindFirstChild("PalletPictureOverlay")
    if not overlay then
        overlay = Instance.new("Part")
        overlay.Name = "PalletPictureOverlay"
        overlay.Transparency = 1
        overlay.CanCollide = false
        overlay.CanQuery = false
        overlay.CanTouch = false
        overlay.CastShadow = false
        overlay.Massless = true
        overlay.Anchored = false
        overlay.Parent = obj
    end
    local mainPart = obj.PrimaryPart or parts[1]
    local maxVol = 0
    for _, p in ipairs(parts) do
        local vol = p.Size.X * p.Size.Y * p.Size.Z
        if vol > maxVol then
            maxVol = vol
            mainPart = p
        end
    end
    local cf = mainPart.CFrame
    local localMin = Vector3.new(math.huge, math.huge, math.huge)
    local localMax = Vector3.new(-math.huge, -math.huge, -math.huge)
    for _, p in ipairs(parts) do
        local relativeCf = cf:ToObjectSpace(p.CFrame)
        local sz = p.Size
        for i = -1, 1, 2 do
            for j = -1, 1, 2 do
                for k = -1, 1, 2 do
                    local corner = relativeCf * Vector3.new(sz.X/2*i, sz.Y/2*j, sz.Z/2*k)
                    localMin = Vector3.new(math.min(localMin.X, corner.X), math.min(localMin.Y, corner.Y), math.min(localMin.Z, corner.Z))
                    localMax = Vector3.new(math.max(localMax.X, corner.X), math.max(localMax.Y, corner.Y), math.max(localMax.Z, corner.Z))
                end
            end
        end
    end
    local localSize = localMax - localMin
    local localCenter = (localMax + localMin) / 2
    overlay.Size = Vector3.new(localSize.X, 0.01, localSize.Z)
    overlay.CFrame = cf * CFrame.new(localCenter + Vector3.new(0, localSize.Y/2 + 0.01, 0))
    local weld = overlay:FindFirstChildOfClass("WeldConstraint") or Instance.new("WeldConstraint")
    weld.Part0 = overlay
    weld.Part1 = mainPart
    weld.Parent = overlay
    local sg = overlay:FindFirstChild("PalletPicture")
    if not sg then
        sg = Instance.new("SurfaceGui")
        sg.Name = "PalletPicture"
        sg.Face = Enum.NormalId.Top
        sg.AlwaysOnTop = false
        sg.LightInfluence = false
        sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        sg.PixelsPerStud = 100
        sg.Parent = overlay
    end
    local img = sg:FindFirstChild("Image")
    if not img then
        img = Instance.new("ImageLabel")
        img.Name = "Image"
        img.BackgroundTransparency = 1
        img.Parent = sg
    end
    img.Size = UDim2.fromScale(1, 1)
    img.Position = UDim2.fromScale(0, 0)
    img.ScaleType = Enum.ScaleType.Stretch
    img.Image = icon
    PictureTracked[obj] = overlay
end
local function scanExistingForPicture()
    local function scan(root)
        local ok, descendants = pcall(function()
            return root:GetDescendants()
        end)
        if not ok then
            return
        end
        for _, obj in ipairs(descendants) do
            if isTargetItem(obj) then
                applyPictureToObject(obj)
            end
        end
    end
    scan(workspace)
    scan(LP)
end

PalletCustomBlock:CreateToggle({
    Name = "Enable Picture",
    Default = false,
    Callback = function(state)
        PictureEnabled = state
        if state then
            table.insert(PictureConns, workspace.DescendantAdded:Connect(function(obj)
                if PictureEnabled and isTargetItem(obj) then
                    task.wait(0.05)
                    applyPictureToObject(obj)
                end
            end))
            table.insert(PictureConns, LP.DescendantAdded:Connect(function(obj)
                if PictureEnabled and isTargetItem(obj) then
                    task.wait(0.05)
                    applyPictureToObject(obj)
                end
            end))
            scanExistingForPicture()
        else
            for _, c in ipairs(PictureConns) do
                pcall(function()
                    c:Disconnect()
                end)
            end
            PictureConns = {}
            for obj, overlay in pairs(PictureTracked) do
                if overlay and overlay.Parent then
                    overlay:Destroy()
                end
            end
            PictureTracked = setmetatable({}, { __mode = "k" })
        end
    end
})
PalletCustomBlock:CreateDropdown({
    Name = "Picture",
    Options = PICTURE_OPTIONS,
    Default = "None",
    Callback = function(sel)
        PictureSelection = sel
        if PictureEnabled then
            scanExistingForPicture()
        end
    end
})

-- ============================================================
--  CUSTOM SKY
-- ============================================================
local SkyBlock = SkyTab:CreateBlock({ Name = "Custom Sky", Side = "Left", Icon = "71550806752290" })
local OriginalLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    FogEnd = Lighting.FogEnd,
    FogColor = Lighting.FogColor,
    FogStart = Lighting.FogStart,
    EnvDiff = Lighting.EnvironmentDiffuseScale,
    EnvSpec = Lighting.EnvironmentSpecularScale,
    Shadows = Lighting.GlobalShadows,
}
local SkyEnabled = false
local SkySelection = "None"
local CustomSkyObj = nil
local HiddenGameObjects = {}

local SkyboxAssets = {
    ["Black Storm"] = { Bk = "rbxassetid://15502511288", Dn = "rbxassetid://15502508460", Ft = "rbxassetid://15502510289", Lf = "rbxassetid://15502507918", Rt = "rbxassetid://15502509398", Up = "rbxassetid://15502511911" },
    ["HD"] = { Bk = "http://www.roblox.com/asset/?id=16553658937", Dn = "http://www.roblox.com/asset/?id=16553660713", Ft = "http://www.roblox.com/asset/?id=16553662144", Lf = "http://www.roblox.com/asset/?id=16553664042", Rt = "http://www.roblox.com/asset/?id=16553665766", Up = "http://www.roblox.com/asset/?id=16553667750" },
    ["Snow"] = { Bk = "http://www.roblox.com/asset/?id=155657655", Dn = "http://www.roblox.com/asset/?id=155674246", Ft = "http://www.roblox.com/asset/?id=155657609", Lf = "http://www.roblox.com/asset/?id=155657671", Rt = "http://www.roblox.com/asset/?id=155657619", Up = "http://www.roblox.com/asset/?id=155674931" },
    ["Blue Space"] = { Bk = "rbxassetid://15536110634", Dn = "rbxassetid://15536112543", Ft = "rbxassetid://15536116141", Lf = "rbxassetid://15536114370", Rt = "rbxassetid://15536118762", Up = "rbxassetid://15536117282" },
    ["Realistic"] = { Bk = "rbxassetid://653719502", Dn = "rbxassetid://653718790", Ft = "rbxassetid://653719067", Lf = "rbxassetid://653719190", Rt = "rbxassetid://653718931", Up = "rbxassetid://653719321" },
    ["Pink"] = { Bk = "rbxassetid://12216109205", Dn = "rbxassetid://12216109875", Ft = "rbxassetid://12216109489", Lf = "rbxassetid://12216110170", Rt = "rbxassetid://12216110471", Up = "rbxassetid://12216108877" },
    ["Sunset"] = { Bk = "rbxassetid://600830446", Dn = "rbxassetid://600831635", Ft = "rbxassetid://600832720", Lf = "rbxassetid://600886090", Rt = "rbxassetid://600833862", Up = "rbxassetid://600835177" },
    ["Space"] = { Bk = "http://www.roblox.com/asset/?id=166509999", Dn = "http://www.roblox.com/asset/?id=166510057", Ft = "http://www.roblox.com/asset/?id=166510116", Lf = "http://www.roblox.com/asset/?id=166510092", Rt = "http://www.roblox.com/asset/?id=166510131", Up = "http://www.roblox.com/asset/?id=166510114" },
    ["Roblox Default"] = { Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex", Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex", Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex" },
    ["Galaxy"] = { Bk = "rbxassetid://15983968922", Dn = "rbxassetid://15983966825", Ft = "rbxassetid://15983965025", Lf = "rbxassetid://15983967420", Rt = "rbxassetid://15983966246", Up = "rbxassetid://15983964246" },
    ["Summer"] = { Bk = "rbxassetid://16648590964", Dn = "rbxassetid://16648617436", Ft = "rbxassetid://16648595424", Lf = "rbxassetid://16648566370", Rt = "rbxassetid://16648577071", Up = "rbxassetid://16648598180" },
}
local SKY_OPTIONS = { "None" }
for k in pairs(SkyboxAssets) do
    table.insert(SKY_OPTIONS, k)
end
table.sort(SKY_OPTIONS)

local function resetSky()
    if CustomSkyObj then
        CustomSkyObj:Destroy()
        CustomSkyObj = nil
    end
    for _, obj in ipairs(HiddenGameObjects) do
        if obj and obj.Parent == nil then
            obj.Parent = Lighting
        end
    end
    HiddenGameObjects = {}
    Lighting.Ambient = OriginalLighting.Ambient
    Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
    Lighting.Brightness = OriginalLighting.Brightness
    Lighting.ClockTime = OriginalLighting.ClockTime
    Lighting.FogEnd = OriginalLighting.FogEnd
    Lighting.FogColor = OriginalLighting.FogColor
    Lighting.FogStart = OriginalLighting.FogStart
    Lighting.EnvironmentDiffuseScale = OriginalLighting.EnvDiff
    Lighting.EnvironmentSpecularScale = OriginalLighting.EnvSpec
    Lighting.GlobalShadows = OriginalLighting.Shadows
end
local function hideGameAtmosphere()
    for _, child in ipairs(Lighting:GetChildren()) do
        if (child:IsA("Sky") and child ~= CustomSkyObj) or child:IsA("Atmosphere") then
            if not table.find(HiddenGameObjects, child) then
                table.insert(HiddenGameObjects, child)
                child.Parent = nil
            end
        end
    end
end
local function applySky()
    if CustomSkyObj then
        CustomSkyObj:Destroy()
        CustomSkyObj = nil
    end
    if SkySelection == "None" then
        resetSky()
        return
    end
    hideGameAtmosphere()
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0
    Lighting.GlobalShadows = false
    Lighting.Brightness = 2
    Lighting.FogEnd = 100000
    Lighting.Ambient = Color3.fromRGB(130, 130, 130)
    Lighting.OutdoorAmbient = Color3.fromRGB(130, 130, 130)
    local s = SkyboxAssets[SkySelection]
    if s then
        CustomSkyObj = Instance.new("Sky")
        CustomSkyObj.Name = "CustomSkyBox"
        CustomSkyObj.SkyboxBk = s.Bk
        CustomSkyObj.SkyboxDn = s.Dn
        CustomSkyObj.SkyboxFt = s.Ft
        CustomSkyObj.SkyboxLf = s.Lf
        CustomSkyObj.SkyboxRt = s.Rt
        CustomSkyObj.SkyboxUp = s.Up
        CustomSkyObj.Parent = Lighting
    end
end

SkyBlock:CreateDropdown({
    Name = "Sky Preset",
    Options = SKY_OPTIONS,
    Default = "None",
    Search = true,
    Callback = function(selected)
        SkySelection = selected
        if SkyEnabled then
            applySky()
        end
    end
})
SkyBlock:CreateToggle({
    Name = "Enable Custom Sky",
    Default = false,
    Callback = function(state)
        SkyEnabled = state
        if state then
            applySky()
        else
            resetSky()
        end
    end
})
SkyBlock:CreateButton({
    Name = "Refresh Sky",
    Callback = function()
        if SkyEnabled then
            applySky()
        end
    end
})

-- ============================================================
--  PLAYER TAB: THIRD PERSON
-- ============================================================
local ThirdPersonBlock = PlayerTab:CreateBlock({ Name = "Third Person", Side = "Left", Icon = "71550806752290" })
local TPEnabled = false
local TPSaved = nil
local TPGen = 0
local TP_SETTINGS = { MinZoom = 0.5, MaxZoom = 128 }

local function applyThirdPersonCamera()
    pcall(function()
        LP.CameraMode = Enum.CameraMode.Classic
        LP.CameraMinZoomDistance = TP_SETTINGS.MinZoom
        LP.CameraMaxZoomDistance = TP_SETTINGS.MaxZoom
    end)
end
local function restoreCamera()
    if not TPSaved then
        return
    end
    pcall(function()
        LP.CameraMode = TPSaved.mode
        LP.CameraMinZoomDistance = TPSaved.min
        LP.CameraMaxZoomDistance = TPSaved.max
    end)
end
local function setThirdPerson(state)
    TPEnabled = state
    TPGen = TPGen + 1
    if state then
        if not TPSaved then
            TPSaved = {
                mode = LP.CameraMode,
                min = LP.CameraMinZoomDistance,
                max = LP.CameraMaxZoomDistance,
            }
        end
        applyThirdPersonCamera()
        local gen = TPGen
        task.spawn(function()
            while TPEnabled and gen == TPGen do
                if LP.CameraMode ~= Enum.CameraMode.Classic then
                    applyThirdPersonCamera()
                end
                task.wait(0.5)
            end
        end)
        Window:Notify({ Title = "Third Person", Description = "Третье лицо включено.", Duration = 3, Icon = "71550806752290" })
    else
        restoreCamera()
        Window:Notify({ Title = "Third Person", Description = "Возвращено первое лицо.", Duration = 3, Icon = "71550806752290" })
    end
end
ThirdPersonBlock:CreateToggle({ Name = "Enable Third Person", Default = false, Callback = setThirdPerson })
LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if TPEnabled then
        applyThirdPersonCamera()
    end
end)

-- ============================================================
--  PLAYER TAB: CHINA HAT
-- ============================================================
local HatBlock = PlayerTab:CreateBlock({ Name = "China Hat", Side = "Right", Icon = "71550806752290" })
local HatEnabled = false
local HatColor = Color3.fromRGB(232, 190, 128)
local HatTransparency = 0
local HatPart = nil
local HatConns = {}
local HAT_MESH_ID = "rbxassetid://1033714"
local HAT_BASE_SIZE = Vector3.new(17, 2.5, 17)
local HAT_MESH_SCALE = Vector3.new(2.0, 1, 2.0)
local HAT_SINK = 0.8

local function getHatHead(char)
    char = char or LP.Character
    if not char then
        return nil
    end
    return char:FindFirstChild("Head") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
end
local function destroyHat()
    if HatPart then
        pcall(function()
            HatPart:Destroy()
        end)
        HatPart = nil
    end
end
local function buildHat()
    destroyHat()
    if not HatEnabled then
        return
    end
    local char = LP.Character
    if not char or not char.Parent then
        return
    end
    local head = getHatHead(char)
    if not head then
        return
    end
    local part = Instance.new("Part")
    part.Name = "ChinaHatVisual"
    part.Size = HAT_BASE_SIZE
    part.CFrame = head.CFrame * CFrame.new(0, head.Size.Y / 2 + HAT_BASE_SIZE.Y / 2 - HAT_SINK, 0)
    part.Color = HatColor
    part.Transparency = HatTransparency
    part.Material = Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.Massless = true
    part.CastShadow = false
    part.Anchored = false
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh
    mesh.MeshId = HAT_MESH_ID
    mesh.Scale = HAT_MESH_SCALE
    mesh.Parent = part
    part.Parent = char
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = part
    weld.Part1 = head
    weld.Parent = part
    HatPart = part
end
local function refreshHat()
    if not (HatPart and HatPart.Parent) then
        return
    end
    pcall(function()
        HatPart.Color = HatColor
        HatPart.Transparency = HatTransparency
    end)
end
local function setHatEnabled(state)
    HatEnabled = state
    for _, c in ipairs(HatConns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    HatConns = {}
    if state then
        buildHat()
        table.insert(HatConns, LP.CharacterAdded:Connect(function()
            task.wait(0.4)
            if HatEnabled then
                buildHat()
            end
        end))
        table.insert(HatConns, RunService.RenderStepped:Connect(function()
            local part = HatPart
            if not (part and part.Parent) then
                return
            end
            local head = getHatHead(part.Parent)
            if head then
                pcall(function()
                    part.LocalTransparencyModifier = head.LocalTransparencyModifier
                end)
            end
        end))
    else
        destroyHat()
    end
end
HatBlock:CreateToggle({ Name = "Enable China Hat", Default = false, Callback = setHatEnabled })
HatBlock:CreateColorpicker({
    Name = "Hat Color",
    Default = HatColor,
    Callback = function(c)
        HatColor = c
        refreshHat()
    end
})
HatBlock:CreateSlider({
    Name = "Hat Transparency",
    Min = 0,
    Max = 1,
    Step = 0.01,
    Default = HatTransparency,
    Callback = function(v)
        HatTransparency = v
        refreshHat()
    end
})

-- ============================================================
--  PLAYER TAB: FIELD OF VIEW
-- ============================================================
local FOVBlock = PlayerTab:CreateBlock({ Name = "Field of View", Side = "Left", Icon = "71550806752290" })
local FOVEnabled = false
local FOVValue = 70
local FOVOriginal = nil
local FOVConns = {}

local function applyFOV()
    if not FOVEnabled then
        return
    end
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then
            cam.FieldOfView = FOVValue
        end
    end)
end
local function setFOV(state)
    FOVEnabled = state
    for _, c in ipairs(FOVConns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    FOVConns = {}
    if state then
        if not FOVOriginal then
            pcall(function()
                local cam = workspace.CurrentCamera
                if cam then
                    FOVOriginal = cam.FieldOfView
                end
            end)
        end
        applyFOV()
        table.insert(FOVConns, LP.CharacterAdded:Connect(function()
            task.wait(0.5)
            applyFOV()
        end))
    else
        pcall(function()
            local cam = workspace.CurrentCamera
            if cam and FOVOriginal then
                cam.FieldOfView = FOVOriginal
            end
        end)
        FOVOriginal = nil
    end
end
FOVBlock:CreateToggle({ Name = "Enable FOV", Default = false, Callback = setFOV })
FOVBlock:CreateSlider({
    Name = "FOV",
    Min = 1,
    Max = 120,
    Step = 1,
    Default = 70,
    Callback = function(v)
        FOVValue = v
        applyFOV()
    end
})

-- ============================================================
--  PLAYER TAB: JUMP CIRCLE
-- ============================================================
local function setupJumpCircle()
    local JumpCircleBlock = PlayerTab:CreateBlock({ Name = "Jump Circle", Side = "Right", Icon = "71550806752290" })
    local JumpCircleEnabled = false
    local JumpCircleColor = Color3.fromRGB(255, 255, 255)
    local RingThicknessPx = 16
    local JCConns = {}
    local JCWatcherStarted = false
    local JCLastSpawn = 0
    local JCWasGrounded = true
    local JC_FINAL_SIZE = 5
    local JC_EXPAND_TIME = 0.45
    local JC_FADE_TIME = 0.35
    local JC_RING_START = 0.08
    local JC_WALL_MIN_PX = 4
    local RING_THICKNESS_OPTIONS = { "Thin", "Medium", "Thick" }
    local RING_THICKNESS_MAP = { Thin = 10, Medium = 16, Thick = 24 }
    
    local function getJumpCircleGroundPos(char)
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not root then
            return nil
        end
        local hip = (hum and hum.HipHeight) or 0
        local ok, result = pcall(function()
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Exclude
            params.FilterDescendantsInstances = { char }
            return workspace:Raycast(root.Position, Vector3.new(0, -(root.Size.Y / 2 + hip + 60), 0), params)
        end)
        if ok and result then
            return result.Position + Vector3.new(0, 0.06, 0)
        end
        return root.Position - Vector3.new(0, root.Size.Y / 2 + hip + 0.1, 0)
    end
    local function spawnJumpCircleImpl(char, source)
        local pos = getJumpCircleGroundPos(char)
        if not pos then
            return
        end
        local part = Instance.new("Part")
        part.Name = "JumpShockwaveFX"
        part.Size = Vector3.new(JC_FINAL_SIZE, 0.05, JC_FINAL_SIZE)
        part.CFrame = CFrame.new(pos)
        part.Anchored = true
        part.CanCollide = false
        part.CanQuery = false
        part.CanTouch = false
        part.CastShadow = false
        part.Material = Enum.Material.SmoothPlastic
        part.Color = JumpCircleColor
        part.Transparency = 0.999
        part.Parent = workspace
        local sg = Instance.new("SurfaceGui")
        sg.Name = "JumpCircle"
        sg.Face = Enum.NormalId.Top
        sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
        sg.PixelsPerStud = 100
        sg.LightInfluence = 0
        sg.AlwaysOnTop = false
        sg.Parent = part
        local ring = Instance.new("Frame")
        ring.Name = "Ring"
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromScale(JC_RING_START, JC_RING_START)
        ring.BackgroundTransparency = 1
        ring.BorderSizePixel = 0
        ring.Parent = sg
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1, 0)
        corner.Parent = ring
        local stroke = Instance.new("UIStroke")
        stroke.Name = "Wall"
        stroke.Color = JumpCircleColor
        stroke.Thickness = RingThicknessPx
        stroke.Transparency = 0
        stroke.Parent = ring
        TweenService:Create(ring, TweenInfo.new(JC_EXPAND_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(0.94, 0.94) }):Play()
        TweenService:Create(stroke, TweenInfo.new(JC_EXPAND_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Thickness = JC_WALL_MIN_PX }):Play()
        TweenService:Create(stroke, TweenInfo.new(JC_FADE_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, JC_EXPAND_TIME * 0.55), { Transparency = 1 }):Play()
        task.delay(JC_EXPAND_TIME + JC_FADE_TIME + 0.1, function()
            if part and part.Parent then
                part:Destroy()
            end
        end)
    end
    local function spawnJumpCircle(char, source)
        pcall(function()
            spawnJumpCircleImpl(char, source)
        end)
    end
    local function triggerJumpCircle(source)
        if not JumpCircleEnabled then
            return
        end
        local now = os.clock()
        if now - JCLastSpawn < 0.15 then
            return
        end
        local char = LP.Character
        if not (char and char.Parent) then
            return
        end
        JCLastSpawn = now
        spawnJumpCircle(char, source)
    end
    local function startJCWatcher()
        if JCWatcherStarted then
            return
        end
        JCWatcherStarted = true
        table.insert(JCConns, RunService.RenderStepped:Connect(function()
            local char = LP.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not (hum and root) then
                JCWasGrounded = true
                return
            end
            local grounded = (hum.FloorMaterial ~= Enum.Material.Air) or (hum:GetState() == Enum.HumanoidStateType.Jumping)
            if JCWasGrounded and not grounded then
                local vy = 0
                pcall(function()
                    vy = root.AssemblyLinearVelocity.Y
                end)
                if vy > 10 then
                    task.defer(triggerJumpCircle, "velocity")
                end
            end
            JCWasGrounded = grounded
        end))
    end
    local function clearJCConns()
        for _, c in ipairs(JCConns) do
            pcall(function()
                c:Disconnect()
            end)
        end
        JCConns = {}
        JCWatcherStarted = false
        JCWasGrounded = true
    end
    local function hookJCCharacter(char)
        task.spawn(function()
            if not (char and char.Parent and JumpCircleEnabled) then
                return
            end
            local hum = char:WaitForChild("Humanoid", 10)
            if not hum or not JumpCircleEnabled or hum.Parent ~= char then
                return
            end
            local okJump, connJump = pcall(function()
                return hum.Jumping:Connect(function(active)
                    if JumpCircleEnabled and active == true then
                        task.defer(triggerJumpCircle, "Humanoid.Jumping")
                    end
                end)
            end)
            if okJump and connJump then
                table.insert(JCConns, connJump)
            end
            local okState, connState = pcall(function()
                return hum.StateChanged:Connect(function(_, new)
                    if JumpCircleEnabled and new == Enum.HumanoidStateType.Jumping then
                        task.defer(triggerJumpCircle, "StateChanged")
                    end
                end)
            end)
            if okState and connState then
                table.insert(JCConns, connState)
            end
        end)
    end
    local function setJumpCircleEnabled(state)
        JumpCircleEnabled = state
        clearJCConns()
        if state then
            startJCWatcher()
            if LP.Character then
                hookJCCharacter(LP.Character)
            end
            table.insert(JCConns, LP.CharacterAdded:Connect(function(char)
                task.wait(0.3)
                if JumpCircleEnabled then
                    hookJCCharacter(char)
                end
            end))
            Window:Notify({ Title = "Jump Circle ON", Description = "Ударная волна расходится под тобой.", Duration = 4, Icon = "71550806752290" })
        else
            Window:Notify({ Title = "Jump Circle OFF", Description = "Эффект выключен.", Duration = 4, Icon = "71550806752290" })
        end
    end
    JumpCircleBlock:CreateToggle({ Name = "Enable Jump Circle", Default = false, Callback = setJumpCircleEnabled })
    JumpCircleBlock:CreateDropdown({
        Name = "Ring Thickness",
        Options = RING_THICKNESS_OPTIONS,
        Default = "Medium",
        Search = true,
        Callback = function(sel)
            RingThicknessPx = RING_THICKNESS_MAP[sel] or 16
        end
    })
    JumpCircleBlock:CreateColorpicker({
        Name = "Ring Color",
        Default = Color3.fromRGB(255, 255, 255),
        Callback = function(c)
            JumpCircleColor = c
        end
    })
    JumpCircleBlock:CreateButton({
        Name = "Test Circle (Spawn Now)",
        Callback = function()
            local char = LP.Character
            if char then
                spawnJumpCircle(char, "test")
            end
        end
    })
end
setupJumpCircle()

-- ============================================================
--  PLAYER TAB: CUSTOM LINE (SPINE EDITION v4.26)
-- ============================================================
local function setupCustomLine()
    local CustomLineBlock = PlayerTab:CreateBlock({ Name = "Custom Line", Side = "Left", Icon = "71550806752290" })
    
    local LINE_TEXTURES = {
        { Name = "Fire",      ID = "rbxassetid://18654087394" },
        { Name = "Energy",    ID = "rbxassetid://6091329360" },
        { Name = "Lightning", ID = "rbxassetid://7151778311" },
        { Name = "Exotic",    ID = "rbxassetid://86406621856457" },
        { Name = "Wave",      ID = "rbxassetid://77923445718065" },
        { Name = "Triangle",  ID = "rbxassetid://95665851828847" },
    }
    local LINE_TEXTURE_OPTIONS = {}
    for _, t in ipairs(LINE_TEXTURES) do
        table.insert(LINE_TEXTURE_OPTIONS, t.Name)
    end
    
    local function getLineTextureId(name)
        for _, t in ipairs(LINE_TEXTURES) do
            if t.Name == name then
                return t.ID
            end
        end
        return LINE_TEXTURES[1].ID
    end

    local CustomLineEnabled = false
    local UseCustomTexture = true
    local SelectedTexture = "Fire"
    local CustomLineTextureId = getLineTextureId(SelectedTexture)
    local OnlyMyLine = false

    local CL_RenderConn = nil
    local ActiveBeams = setmetatable({}, { __mode = "k" })
    local ContentProvider = game:GetService("ContentProvider")

    local function preloadTexture()
        task.spawn(function()
            pcall(function()
                ContentProvider:PreloadAsync({ CustomLineTextureId })
            end)
        end)
    end

    -- Определяем часть тела для спины (R6 или R15)
    local function getSpinePart(char)
        if not char then
            return nil
        end
        -- R15: UpperTorso или LowerTorso
        local upperTorso = char:FindFirstChild("UpperTorso")
        if upperTorso then
            return upperTorso
        end
        local lowerTorso = char:FindFirstChild("LowerTorso")
        if lowerTorso then
            return lowerTorso
        end
        -- R6: Torso
        local torso = char:FindFirstChild("Torso")
        if torso then
            return torso
        end
        -- Фолбэк: HumanoidRootPart
        return char:FindFirstChild("HumanoidRootPart")
    end

    -- Создаём Attachment на спине
    local function createSpineAttachment(char)
        local spinePart = getSpinePart(char)
        if not spinePart then
            return nil
        end
        
        -- Проверяем, не создан ли уже наш Attachment
        local existingAttach = spinePart:FindFirstChild("CustomLineSpineAttach")
        if existingAttach then
            return existingAttach
        end
        
        local attach = Instance.new("Attachment")
        attach.Name = "CustomLineSpineAttach"
        
        -- Позиция на спине (задняя часть тела)
        attach.Position = Vector3.new(0, 0, -0.5)
        attach.Parent = spinePart
        
        return attach
    end

    -- Применяем настройки к Beam
    local function applyBeamSettings(beam)
        if not CustomLineEnabled then
            return
        end
        
        -- Сохраняем оригинальный Attachment0, если ещё не сохранён
        if ActiveBeams[beam] == nil then
            ActiveBeams[beam] = {
                originalAttachment0 = beam.Attachment0,
                originalTexture = beam.Texture
            }
        end
        
        -- Устанавливаем текстуру
        if UseCustomTexture then
            if beam.Texture ~= CustomLineTextureId then
                beam.Texture = CustomLineTextureId
            end
        else
            local orig = ActiveBeams[beam]
            if orig and beam.Texture ~= orig.originalTexture then
                beam.Texture = orig.originalTexture
            end
        end
        
        -- Устанавливаем 60 точек изгиба
        beam.Segments = 60
        
        -- Привязываем к спине персонажа
        if OnlyMyLine then
            local char = LP.Character
            if char then
                local a0 = beam.Attachment0
                local a1 = beam.Attachment1
                
                -- Определяем, какой Attachment привязан к нашему персонажу
                local myAttach = nil
                if a0 and a0:IsDescendantOf(char) then
                    myAttach = a0
                elseif a1 and a1:IsDescendantOf(char) then
                    myAttach = a1
                end
                
                if myAttach then
                    -- Создаём Attachment на спине
                    local spineAttach = createSpineAttachment(char)
                    if spineAttach then
                        -- Привязываем Beam к спине
                        if a0 == myAttach then
                            beam.Attachment0 = spineAttach
                        else
                            beam.Attachment1 = spineAttach
                        end
                    end
                end
            end
        else
            -- Применяем ко всем Beam'ам (не только моим)
            local char = LP.Character
            if char then
                local a0 = beam.Attachment0
                local a1 = beam.Attachment1
                
                -- Проверяем, привязан ли Beam к какому-либо персонажу
                local targetChar = nil
                local myAttach = nil
                
                if a0 and a0.Parent and a0.Parent:IsA("Model") and a0.Parent:FindFirstChild("Humanoid") then
                    targetChar = a0.Parent
                    myAttach = a0
                elseif a1 and a1.Parent and a1.Parent:IsA("Model") and a1.Parent:FindFirstChild("Humanoid") then
                    targetChar = a1.Parent
                    myAttach = a1
                end
                
                if targetChar and myAttach then
                    local spineAttach = createSpineAttachment(targetChar)
                    if spineAttach then
                        if a0 == myAttach then
                            beam.Attachment0 = spineAttach
                        else
                            beam.Attachment1 = spineAttach
                        end
                    end
                end
            end
        end
    end

    -- Отслеживаем появление новых Beam'ов
    workspace.DescendantAdded:Connect(function(obj)
        if obj:IsA("Beam") and obj.Name == "GrabBeam" then
            task.defer(function()
                if obj and obj.Parent then
                    applyBeamSettings(obj)
                end
            end)
        end
    end)

    -- Принудительное обновление каждый кадр
    local function forceUpdateBeams()
        if not CustomLineEnabled then
            return
        end
        for beam, data in pairs(ActiveBeams) do
            if beam and beam.Parent and beam:IsA("Beam") then
                applyBeamSettings(beam)
            else
                ActiveBeams[beam] = nil
            end
        end
    end

    local function setCustomLineEnabled(state)
        CustomLineEnabled = state
        preloadTexture()
        if CL_RenderConn then
            CL_RenderConn:Disconnect()
            CL_RenderConn = nil
        end

        if state then
            -- Сканируем существующие Beam'ы
            task.spawn(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    if obj:IsA("Beam") and obj.Name == "GrabBeam" then
                        applyBeamSettings(obj)
                    end
                end
            end)
            CL_RenderConn = RunService.RenderStepped:Connect(forceUpdateBeams)
            Window:Notify({ Title = "Custom Line ON", Description = "Линия выходит со спины. Segments: 60", Duration = 4, Icon = "71550806752290" })
        else
            -- Возвращаем оригинальные Attachment'ы и текстуры
            for beam, data in pairs(ActiveBeams) do
                if beam and beam.Parent and beam:IsA("Beam") then
                    pcall(function()
                        beam.Attachment0 = data.originalAttachment0
                        beam.Texture = data.originalTexture
                        beam.Segments = 10 -- Возвращаем стандартное значение
                    end)
                end
            end
            ActiveBeams = setmetatable({}, { __mode = "k" })
            
            -- Удаляем созданные нами Attachment'ы
            if LP.Character then
                local spinePart = getSpinePart(LP.Character)
                if spinePart then
                    local customAttach = spinePart:FindFirstChild("CustomLineSpineAttach")
                    if customAttach then
                        customAttach:Destroy()
                    end
                end
            end
            
            Window:Notify({ Title = "Custom Line OFF", Description = "Родные настройки возвращены.", Duration = 4, Icon = "71550806752290" })
        end
    end

    CustomLineBlock:CreateToggle({ Name = "Enable Custom Line", Default = false, Callback = setCustomLineEnabled })
    
    CustomLineBlock:CreateDropdown({
        Name = "Line Texture",
        Options = LINE_TEXTURE_OPTIONS,
        Default = "Fire",
        Search = true,
        Callback = function(sel)
            SelectedTexture = sel
            CustomLineTextureId = getLineTextureId(sel)
            preloadTexture()
            if CustomLineEnabled and UseCustomTexture then
                Window:Notify({ Title = "Custom Line", Description = "Текстура изменена на: " .. sel, Duration = 3, Icon = "71550806752290" })
            end
        end
    })

    CustomLineBlock:CreateToggle({
        Name = "Use Custom Texture",
        Default = true,
        Callback = function(state)
            UseCustomTexture = state
            if state then
                Window:Notify({ Title = "Mode", Description = "Применение кастомной текстуры", Duration = 3, Icon = "71550806752290" })
            else
                Window:Notify({ Title = "Mode", Description = "Возврат к оригинальной текстуре", Duration = 3, Icon = "71550806752290" })
            end
        end
    })

    CustomLineBlock:CreateToggle({
        Name = "Only My Line",
        Default = false,
        Callback = function(state)
            OnlyMyLine = state
        end
    })
end
setupCustomLine()

-- ============================================================
--  PLAYER TAB: DYNAMIC TRAIL
-- ============================================================
local TrailBlock = PlayerTab:CreateBlock({ Name = "Dynamic Trail", Side = "Right", Icon = "71550806752290" })
local TrailEnabled = false
local TrailColor = Color3.fromRGB(255, 100, 100)
local TrailLifetime = 3.0
local TrailObj = nil
local Attach0 = nil
local Attach1 = nil
local TrailConns = {}

local function cleanupTrail()
    if TrailObj then
        TrailObj:Destroy()
        TrailObj = nil
    end
    if Attach0 then
        Attach0:Destroy()
        Attach0 = nil
    end
    if Attach1 then
        Attach1:Destroy()
        Attach1 = nil
    end
end

local function createTrail(char)
    cleanupTrail()
    if not char or not char.Parent then
        return
    end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        return
    end

    Attach0 = Instance.new("Attachment")
    Attach0.Name = "TrailAttach0"
    Attach0.Position = Vector3.new(0, -2.0, 0)
    Attach0.Parent = hrp

    Attach1 = Instance.new("Attachment")
    Attach1.Name = "TrailAttach1"
    Attach1.Position = Vector3.new(0, -2.5, 0)
    Attach1.Parent = hrp

    TrailObj = Instance.new("Trail")
    TrailObj.Name = "DynamicVisualTrail"
    TrailObj.Attachment0 = Attach0
    TrailObj.Attachment1 = Attach1
    TrailObj.Color = ColorSequence.new(TrailColor)
    TrailObj.Lifetime = TrailLifetime
    TrailObj.MinLength = 0.5
    TrailObj.WidthScale = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.2, 1.5),
        NumberSequenceKeypoint.new(0.8, 1.5),
        NumberSequenceKeypoint.new(1, 0)
    })
    TrailObj.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.2),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 0.8)
    })
    TrailObj.LightEmission = 0.5
    TrailObj.Parent = hrp
end

local function updateTrailProps()
    if TrailObj then
        TrailObj.Color = ColorSequence.new(TrailColor)
        TrailObj.Lifetime = TrailLifetime
    end
end

local function setTrailEnabled(state)
    TrailEnabled = state
    for _, c in ipairs(TrailConns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    TrailConns = {}
    if state then
        if LP.Character then
            createTrail(LP.Character)
        end
        table.insert(TrailConns, LP.CharacterAdded:Connect(function(char)
            task.wait(0.5)
            if TrailEnabled then
                createTrail(char)
            end
        end))
        Window:Notify({ Title = "Dynamic Trail ON", Description = "Тропа за персонажем активирована.", Duration = 3, Icon = "71550806752290" })
    else
        cleanupTrail()
        Window:Notify({ Title = "Dynamic Trail OFF", Description = "Тропа удалена.", Duration = 3, Icon = "71550806752290" })
    end
end

TrailBlock:CreateToggle({ Name = "Enable Dynamic Trail", Default = false, Callback = setTrailEnabled })
TrailBlock:CreateColorpicker({
    Name = "Trail Color",
    Default = TrailColor,
    Callback = function(c)
        TrailColor = c
        updateTrailProps()
    end
})
TrailBlock:CreateSlider({
    Name = "Trail Lifetime (sec)",
    Min = 1,
    Max = 15,
    Step = 0.5,
    Default = TrailLifetime,
    Callback = function(v)
        TrailLifetime = v
        updateTrailProps()
    end
})

-- ============================================================
--  NOTIFY
-- ============================================================
task.spawn(function()
    task.wait(1)
    Window:Notify({ Title = "Visuals v4.26", Description = "RightShift — меню. Линия выходит со спины!", Duration = 5, Icon = "71550806752290" })
end)
