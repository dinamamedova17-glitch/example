
-- ============================================================
--  GRASS + SAND + OCEAN + REALISTIC WATER + PALLET + SKY + PLAYER (AxiomUI)
--  + автозапуск Infinite Yield FE
--  v4.11
--
--  Что нового в v4.11:
--   * China Hat: НАЙДЕНА ПРИЧИНА, почему шляпа не меняла размер:
--     SpecialMesh (FileMesh) НЕ растягивается от Part.Size (в отличие
--     от MeshPart) — визуал всегда рендерился в родном размере меша,
--     поэтому не работали ни правки HAT_BASE_SIZE, ни слайдер, а
--     Part.Size влиял только на позицию части
--   * Размер визуала теперь задаётся через mesh.Scale: ширина конуса
--     увеличена в 2.5 раза от родной (Scale = 2.5, 1, 2.5), высота
--     оставлена родной
--   * Слайдер переименован в "Hat Width" и меняет ТОЛЬКО ширину;
--     позиция шляпы больше не зависит от слайдера
--
--  Правки v4.10 (сохранены):
--   * China Hat: шляпа увеличена в 2 раза (база 3.4 → 6.8 студов)
--     и угол наклона ската уменьшен вдвое: было ~33° (atan(1.1/1.7)),
--     стало ~16.4° (atan(1.0/3.4)) — высота конуса подобрана как
--     радиус * tan(половинный угол) ≈ 1.0; силуэт стал шире и площе,
--     посадка на голове (HAT_SINK) сохранена
--
--  Правки v4.8 (сохранены):
--   * Realistic Water: при выключении вода исчезает ПОЛНОСТЬЮ —
--     сохранённые регионы террейна восстанавливаются в обратном
--     порядке (LIFO), т.к. поздние снимки содержат воду ранних
--     заливок на стыках частей (главная причина остаточной воды);
--     если PasteRegion недоступен — точечная очистка вокселей воды
--     через ReadVoxels/WriteVoxels (песок и камень не затрагиваются)
--   * Ocean Custom: мастер-тоггл "Enable Ocean Custom" УБРАН —
--     включённые под-функции (цвет / материал) работают напрямую,
--     при выключении обеих океан автоматически восстанавливается
--   * Realistic Water перенесён в общий блок "Ocean Custom"
--   * Новая вкладка "Player":
--       - Third Person: включает третье лицо (гвард против принудительного
--         первого лица, работает после респавна), при выключении
--         возвращает первое лицо и оригинальные настройки камеры
--       - China Hat: 3D-конусная шляпа с низким наклоном (азиатская
--         соломенная, как на фото) на голове персонажа; настраиваются
--         цвет, прозрачность и размер; в первом лице скрывается
--         вместе с головой (LocalTransparencyModifier)
--
--  Правки v4.7 (сохранены):
--   * Picture/Ocean/Pallet: снимки внешнего вида восстанавливаются,
--     коннекты не накапливаются, guard не рестайлит при выключенном тоггле
--   * Realistic Water: CopyRegion/PasteRegion, скан карты без фриза,
--     сброс тоггла при отсутствии Terrain, слайдеры волн
-- ============================================================

-- ============================================================
--  INFINITE YIELD FE
-- ============================================================
task.spawn(function()
    pcall(function()
        loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"
        ))()
    end)
end)

-- ============================================================
--  AXIOM UI
-- ============================================================
local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/katnaa-debug/AxiomUI/refs/heads/main/Library.lua"
))()

local Window = Library:CreateWindow({
    Title = "Grass & Visuals",
    Logo = "rbxassetid://71550806752290",
    Description = "v4.11",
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
        HUDTransparency = 0.45,
        TextFont = "Gotham",
        SubtextFont = "Gotham",
        MainOutlineEnabled = true,
        DoubleOutline = true,
        InternalOutlines = "Only Elements",
        ElementStyle = 1,
        CornerRadius = 20,
        ElementsCornerRadius = 20,
        HUDCornerRadius = 10,
    },
})

-- ============================================================
--  SERVICES
-- ============================================================
local Players       = game:GetService("Players")
local Lighting      = game:GetService("Lighting")
local TweenService  = game:GetService("TweenService")
local RunService    = game:GetService("RunService")
local Terrain       = workspace:FindFirstChildOfClass("Terrain")
local LP            = Players.LocalPlayer

local WorldTab  = Window:CreateTab({ Name = "World",  Icon = "71550806752290" })
local SkyTab    = Window:CreateTab({ Name = "Sky",    Icon = "71550806752290" })
local PlayerTab = Window:CreateTab({ Name = "Player", Icon = "71550806752290" })

-- ============================================================
--  ОБЩИЕ ПАЛИТРЫ
-- ============================================================
local MATERIAL_OPTIONS = {
    "None (Original)", "Cobblestone", "Marble", "Granite", "Basalt", "DiamondPlate", "Glacier",
}

local OCEAN_MATERIAL_OPTIONS = {
    "None (Original)", "Water", "Glass", "Neon", "Ice", "ForceField", "Plastic", "SmoothPlastic", "Cobblestone", "Marble", "Granite", "Basalt", "DiamondPlate", "Glacier"
}

local PICTURE_LIST = {
    { Name = "None",      ID = "" },
    { Name = "Trollface", ID = "rbxthumb://type=Asset&id=6737559637&w=420&h=420" },
    { Name = "Miku",      ID = "rbxthumb://type=Asset&id=100993935733153&w=420&h=420" },
    { Name = "Cat Boy",   ID = "rbxthumb://type=Asset&id=631144075&w=420&h=420" },
    { Name = "Cat Girl",  ID = "rbxthumb://type=Asset&id=422320914&w=420&h=420" },
}
local PICTURE_OPTIONS = {}
for _, p in ipairs(PICTURE_LIST) do table.insert(PICTURE_OPTIONS, p.Name) end

-- ============================================================
--  СНИМОК / ВОССТАНОВЛЕНИЕ ВНЕШНЕГО ВИДА (v4.7)
--  Сохраняем то, что можно вернуть: MaterialVariant, TextureID,
--  прозрачность Decal/Texture. SurfaceAppearance — read-only из
--  скрипта, его карты вернуть нельзя (стрип остаётся необратимым).
-- ============================================================
local AppearanceStore = setmetatable({}, { __mode = "k" })

local function snapshotAppearance(part)
    if not part or not part:IsA("BasePart") or AppearanceStore[part] then return end
    local snap = { mv = part.MaterialVariant, tex = nil, decals = {} }
    if part:IsA("MeshPart") then snap.tex = part.TextureID end
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            table.insert(snap.decals, { obj = child, transparency = child.Transparency })
        end
    end
    AppearanceStore[part] = snap
end

local function restoreAppearance(part)
    local snap = part and AppearanceStore[part]
    if not snap then return end
    pcall(function() part.MaterialVariant = snap.mv or "" end)
    if part:IsA("MeshPart") and snap.tex then
        pcall(function() part.TextureID = snap.tex end)
    end
    for _, d in ipairs(snap.decals) do
        if d.obj and d.obj.Parent then
            pcall(function() d.obj.Transparency = d.transparency end)
        end
    end
    AppearanceStore[part] = nil
end

local function stripAppearance(part)
    if not part or not part.Parent or not part:IsA("BasePart") then return end
    snapshotAppearance(part) -- раньше стрип был необратимым, теперь снимок делается до изменений
    pcall(function() if part.MaterialVariant ~= "" then part.MaterialVariant = "" end end)
    if part:IsA("MeshPart") then pcall(function() if part.TextureID ~= "" then part.TextureID = "" end end) end
    for _, child in ipairs(part:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then pcall(function() child.Transparency = 1 end)
        elseif child:IsA("SurfaceAppearance") then pcall(function() child.ColorMap = ""; child.NormalMap = ""; child.MetalnessMap = ""; child.RoughnessMap = "" end) end
    end
end

-- ============================================================
--  GRASS COLOR
-- ============================================================
local GrassBlock = WorldTab:CreateBlock({ Name = "Grass Color", Side = "Left", Icon = "71550806752290" })
local GRASS_NAMES = { Grass = true, LushGrass = true }
local GrassEnabled = false
local GrassColor   = Color3.fromRGB(110, 200, 110)
local GrassParts   = {}
local GrassConn    = nil

local function isGrass(part) return part:IsA("BasePart") and GRASS_NAMES[part.Name] == true end
local function applyGrassColor(part)
    if part and part.Parent then
        if not GrassParts[part] then GrassParts[part] = { originalColor = part.Color } end
        part.Color = GrassColor
    end
end
local function scanGrass()
    task.spawn(function()
        for _, obj in ipairs(workspace:GetDescendants()) do if isGrass(obj) then applyGrassColor(obj) end end
    end)
end
local function refreshGrass()
    if not GrassEnabled then return end
    for part in pairs(GrassParts) do
        if part and part.Parent then part.Color = GrassColor else GrassParts[part] = nil end
    end
end
local function restoreGrass()
    for part, data in pairs(GrassParts) do if part and part.Parent then part.Color = data.originalColor end end
    GrassParts = {}
end
local function setGrassEnabled(state)
    GrassEnabled = state
    if state then
        scanGrass()
        GrassConn = workspace.DescendantAdded:Connect(function(obj)
            if GrassEnabled and isGrass(obj) then task.wait(); applyGrassColor(obj) end
        end)
    else
        if GrassConn then GrassConn:Disconnect(); GrassConn = nil end
        restoreGrass()
    end
end
GrassBlock:CreateToggle({ Name = "Enable Grass Color", Default = false, Callback = setGrassEnabled })
GrassBlock:CreateColorpicker({ Name = "Grass Color", Default = GrassColor, Callback = function(c) GrassColor = c; refreshGrass() end })

-- ============================================================
--  SAND COLOR
-- ============================================================
local SandBlock = WorldTab:CreateBlock({ Name = "Sand Color", Side = "Right", Icon = "71550806752290" })
local SandEnabled = false
local SandColor   = Color3.fromRGB(210, 180, 140)
local SandParts   = {}
local SandConn    = nil

local function isSand(part) return part:IsA("BasePart") and part.Name == "Sand" end
local function applySandColor(part)
    if part and part.Parent then
        if not SandParts[part] then SandParts[part] = { originalColor = part.Color } end
        part.Color = SandColor
    end
end
local function scanSand()
    task.spawn(function()
        for _, obj in ipairs(workspace:GetDescendants()) do if isSand(obj) then applySandColor(obj) end end
    end)
end
local function refreshSand()
    if not SandEnabled then return end
    for part in pairs(SandParts) do
        if part and part.Parent then part.Color = SandColor else SandParts[part] = nil end
    end
end
local function restoreSand()
    for part, data in pairs(SandParts) do if part and part.Parent then part.Color = data.originalColor end end
    SandParts = {}
end
local function setSandEnabled(state)
    SandEnabled = state
    if state then
        scanSand()
        SandConn = workspace.DescendantAdded:Connect(function(obj)
            if SandEnabled and isSand(obj) then task.wait(); applySandColor(obj) end
        end)
    else
        if SandConn then SandConn:Disconnect(); SandConn = nil end
        restoreSand()
    end
end
SandBlock:CreateToggle({ Name = "Enable Sand Color", Default = false, Callback = setSandEnabled })
SandBlock:CreateColorpicker({ Name = "Sand Color", Default = SandColor, Callback = function(c) SandColor = c; refreshSand() end })

-- ============================================================
--  OCEAN CUSTOM (Цвет + Материал)
-- ============================================================
local OceanBlock = WorldTab:CreateBlock({ Name = "Ocean Custom", Side = "Right", Icon = "71550806752290" })

local OCEAN_NAMES = { ["1"]=true, ["2"]=true, ["3"]=true, ["4"]=true, ["5"]=true, ["6"]=true, ["7"]=true, ["8"]=true, ["Ocean"]=true }
local OceanColorEnabled = false
local OceanColor = Color3.fromRGB(0, 150, 255)
local OceanMaterialEnabled = false
local OceanMaterial = "None (Original)"
local OceanParts = {}
local OceanConn = nil

local function isOcean(part) return part:IsA("BasePart") and OCEAN_NAMES[part.Name] == true end

local function applyOceanVisuals(part)
    if not part or not part.Parent then return end
    if not OceanParts[part] then
        OceanParts[part] = { originalColor = part.Color, originalMaterial = part.Material }
    end
    local saved = OceanParts[part]

    -- Цвет
    if OceanColorEnabled then
        part.Color = OceanColor
    elseif part.Color ~= saved.originalColor then
        pcall(function() part.Color = saved.originalColor end)
    end

    -- Материал
    if OceanMaterialEnabled then
        if OceanMaterial ~= "None (Original)" then
            stripAppearance(part) -- внутри теперь делается снимок внешнего вида
            local mat = Enum.Material[OceanMaterial]
            if mat and part.Material ~= mat then pcall(function() part.Material = mat end) end
        elseif part.Material ~= saved.originalMaterial then
            pcall(function() part.Material = saved.originalMaterial end)
        end
    else
        -- v4.7: материал выключили — возвращаем оригинал, если меняли
        if part.Material ~= saved.originalMaterial then
            pcall(function() part.Material = saved.originalMaterial end)
        end
        restoreAppearance(part)
    end
end

local function scanOcean()
    task.spawn(function()
        for _, obj in ipairs(workspace:GetDescendants()) do if isOcean(obj) then applyOceanVisuals(obj) end end
    end)
end

local function refreshOcean()
    if not (OceanColorEnabled or OceanMaterialEnabled) then return end
    for part in pairs(OceanParts) do
        if part and part.Parent then applyOceanVisuals(part) else OceanParts[part] = nil end
    end
end

local function restoreOcean()
    for part, data in pairs(OceanParts) do
        if part and part.Parent then
            part.Color = data.originalColor
            pcall(function() part.Material = data.originalMaterial end)
            restoreAppearance(part)
        end
    end
    OceanParts = {}
end

-- v4.8: мастер-тоггл убран — система сама включается, когда включён
-- любой из под-переключателей (цвет или материал), и полностью
-- восстанавливает океан, когда оба выключены
local function isOceanActive()
    return OceanColorEnabled or OceanMaterialEnabled
end

local function updateOceanSystem()
    if isOceanActive() then
        scanOcean()
        if not OceanConn then
            OceanConn = workspace.DescendantAdded:Connect(function(obj)
                if isOceanActive() and isOcean(obj) then task.wait(); applyOceanVisuals(obj) end
            end)
        end
    else
        if OceanConn then OceanConn:Disconnect(); OceanConn = nil end
        restoreOcean()
    end
end

OceanBlock:CreateSection("Color")
OceanBlock:CreateToggle({ Name = "Enable Ocean Color", Default = false, Callback = function(state) OceanColorEnabled = state; updateOceanSystem() end })
OceanBlock:CreateColorpicker({ Name = "Ocean Color", Default = OceanColor, Callback = function(c) OceanColor = c; refreshOcean() end })

OceanBlock:CreateSection("Material")
OceanBlock:CreateToggle({ Name = "Enable Ocean Material", Default = false, Callback = function(state) OceanMaterialEnabled = state; updateOceanSystem() end })
OceanBlock:CreateDropdown({ Name = "Ocean Material", Options = OCEAN_MATERIAL_OPTIONS, Default = "None (Original)", Search = true, Callback = function(sel) OceanMaterial = sel; refreshOcean() end })

-- ============================================================
--  REALISTIC WATER (Настоящая вода в Terrain)
--  v4.8: находится в общем блоке "Ocean Custom"
-- ============================================================
local RealisticWaterBlock = OceanBlock

local RealisticWaterEnabled = false
local RealisticWaterConn = nil
local HiddenParts = {}
local FilledWaterRegions = {} -- v4.8: упорядоченный список заливок (для LIFO-отката)
local FilledKeys = {}         -- v4.8: set уже залитых частей
local RWToggle = nil -- ссылка на тоггл, чтобы сбросить его при отсутствии Terrain

if not Terrain then
    Window:Notify({
        Title = "Realistic Water",
        Description = "Terrain не найден на этой карте. Вода не может быть создана.",
        Duration = 6, Icon = "71550806752290",
    })
end

-- v4.7: настройки волн Terrain (применяются только при включённой воде)
local WaterOriginal = nil
if Terrain then
    WaterOriginal = {
        WaveSize    = Terrain.WaterWaveSize,
        WaveSpeed   = Terrain.WaterWaveSpeed,
        Reflectance = Terrain.WaterReflectance,
    }
end
local WaterSettings = {
    WaveSize    = WaterOriginal and WaterOriginal.WaveSize    or 0.15,
    WaveSpeed   = WaterOriginal and WaterOriginal.WaveSpeed   or 10,
    Reflectance = WaterOriginal and WaterOriginal.Reflectance or 0.1,
}

local function applyWaterSettings()
    if not Terrain or not RealisticWaterEnabled then return end
    pcall(function()
        Terrain.WaterWaveSize    = WaterSettings.WaveSize
        Terrain.WaterWaveSpeed   = WaterSettings.WaveSpeed
        Terrain.WaterReflectance = WaterSettings.Reflectance
    end)
end

local function restoreWaterSettings()
    if not Terrain or not WaterOriginal then return end
    pcall(function()
        Terrain.WaterWaveSize    = WaterOriginal.WaveSize
        Terrain.WaterWaveSpeed   = WaterOriginal.WaveSpeed
        Terrain.WaterReflectance = WaterOriginal.Reflectance
    end)
end

-- v4.8: точечная очистка вокселей воды в регионе — фолбэк, если
-- PasteRegion недоступен. Читает террейн чанками по 128 клеток (512 студов)
-- и меняет ТОЛЬКО воду на воздух — песок/камень не затрагиваются.
local TERRAIN_CELL = 4
local ERASE_CHUNK_CELLS = 128

local function eraseWaterVoxels(region)
    if not Terrain or not region then return end
    local ok, snapped = pcall(function() return region:ExpandToGrid(TERRAIN_CELL) end)
    if not ok or not snapped then return end
    local minV, maxV = snapped.Min, snapped.Max
    local chunk = ERASE_CHUNK_CELLS * TERRAIN_CELL
    for cx = minV.X, maxV.X - 0.01, chunk do
        for cy = minV.Y, maxV.Y - 0.01, chunk do
            for cz = minV.Z, maxV.Z - 0.01, chunk do
                local cMin = Vector3.new(cx, cy, cz)
                local cMax = Vector3.new(
                    math.min(cx + chunk, maxV.X),
                    math.min(cy + chunk, maxV.Y),
                    math.min(cz + chunk, maxV.Z)
                )
                local readOk, res = pcall(function()
                    return Terrain:ReadVoxels(Region3.new(cMin, cMax):ExpandToGrid(TERRAIN_CELL), TERRAIN_CELL)
                end)
                if readOk and res then
                    local changed = false
                    local m = res.Materials
                    local sx, sy, sz = res.Size.X, res.Size.Y, res.Size.Z
                    for ix = 1, sx do
                        for iy = 1, sy do
                            for iz = 1, sz do
                                if m[ix][iy][iz] == Enum.Material.Water then
                                    m[ix][iy][iz] = Enum.Material.Air
                                    changed = true
                                end
                            end
                        end
                    end
                    if changed then
                        pcall(function()
                            Terrain:WriteVoxels(Region3.new(cMin, cMax):ExpandToGrid(TERRAIN_CELL), res)
                        end)
                    end
                end
            end
        end
    end
end

local function fillWaterAtPart(part)
    if not Terrain or not part or not part.Parent then return end
    if not isOcean(part) then return end
    if FilledKeys[part] then return end -- v4.8: часть уже залита
    FilledKeys[part] = true

    if not HiddenParts[part] then
        HiddenParts[part] = {
            originalTransparency = part.Transparency,
            originalCanCollide = part.CanCollide,
            originalAnchored = part.Anchored,
        }
    end

    -- перед заливкой сохраняем снимок террейна (CopyRegion),
    -- а также границы региона — для проверки и фолбэк-очистки
    local saved, corner, regionSize = nil, nil, nil
    local ok, region = pcall(function()
        local minV = part.Position - part.Size / 2
        local maxV = part.Position + part.Size / 2
        return Region3.new(minV, maxV):ExpandToGrid(4)
    end)
    if ok and region then
        local ok2, terrainRegion = pcall(function() return Terrain:CopyRegion(region) end)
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

    -- Заполняем регион водой в террейне
    pcall(function() Terrain:FillBlock(part.CFrame, part.Size, Enum.Material.Water) end)

    -- Скрываем оригинальную часть
    part.Transparency = 1
    part.CanCollide = false
end

local function clearAllWater()
    if not Terrain then return end
    -- v4.8: восстанавливаем в ОБРАТНОМ порядке (LIFO). Снимки, сделанные
    -- позже, содержат воду более ранних заливок на стыках частей, поэтому
    -- восстанавливать нужно от новых к старым — тогда самый старый снимок
    -- кладёт чистый террейн поверх стыков и вода исчезает ПОЛНОСТЬЮ
    for i = #FilledWaterRegions, 1, -1 do
        local data = FilledWaterRegions[i]
        local restored = false
        if data.saved and data.corner then
            restored = pcall(function() Terrain:PasteRegion(data.saved, data.corner, false) end)
        end
        -- фолбэк: точечно стираем оставшиеся воксели воды (не трогая песок),
        -- либо воздух с запасом, если регион не сохранился вообще
        if not restored then
            if data.corner and data.regionSize then
                eraseWaterVoxels(Region3.new(data.corner, data.corner + data.regionSize))
            else
                local clearSize = data.size + Vector3.new(1, 1, 1)
                pcall(function() Terrain:FillBlock(data.cframe, clearSize, Enum.Material.Air) end)
            end
        end
        if data.part then FilledKeys[data.part] = nil end
        FilledWaterRegions[i] = nil
    end
end

local function restoreAllParts()
    for part, data in pairs(HiddenParts) do
        if part and part.Parent then
            part.Transparency = data.originalTransparency
            part.CanCollide = data.originalCanCollide
            part.Anchored = data.originalAnchored
        end
    end
    HiddenParts = {}
end

local function scanRealisticWater()
    if not Terrain then return end
    -- v4.7: скан в отдельном потоке, чтобы не фризить на большой карте
    task.spawn(function()
        for _, obj in ipairs(workspace:GetDescendants()) do
            if isOcean(obj) then
                fillWaterAtPart(obj)
            end
        end
    end)
end

local function setRealisticWaterEnabled(state)
    RealisticWaterEnabled = state
    if not Terrain then
        -- v4.7: Terrain нет — сбрасываем тоггл (без цикла: только если state == true)
        if state then
            RealisticWaterEnabled = false
            if RWToggle then task.defer(function() RWToggle:Set(false) end) end
        end
        return
    end

    if state then
        applyWaterSettings()
        scanRealisticWater()
        if not RealisticWaterConn then
            RealisticWaterConn = workspace.DescendantAdded:Connect(function(obj)
                if RealisticWaterEnabled and isOcean(obj) then
                    task.wait()
                    fillWaterAtPart(obj)
                end
            end)
        end
        Window:Notify({
            Title = "Realistic Water ON",
            Description = "Вода заменена на настоящую (с плаванием).",
            Duration = 4, Icon = "71550806752290",
        })
    else
        if RealisticWaterConn then
            RealisticWaterConn:Disconnect()
            RealisticWaterConn = nil
        end
        clearAllWater()
        restoreAllParts()
        restoreWaterSettings()
        Window:Notify({
            Title = "Realistic Water OFF",
            Description = "Вода полностью удалена, оригинальные детали возвращены.",
            Duration = 4, Icon = "71550806752290",
        })
    end
end

-- v4.8: тоггл воды внутри блока Ocean Custom
RWToggle = RealisticWaterBlock:CreateToggle({
    Name = "Enable Realistic Water (Swimmable)",
    Default = false,
    Callback = setRealisticWaterEnabled,
})

RealisticWaterBlock:CreateSection("Wave Settings")
RealisticWaterBlock:CreateSlider({
    Name = "Wave Size", Min = 0, Max = 2, Step = 0.01,
    Default = math.clamp(WaterSettings.WaveSize, 0, 2),
    Callback = function(v) WaterSettings.WaveSize = v; applyWaterSettings() end,
})
RealisticWaterBlock:CreateSlider({
    Name = "Wave Speed", Min = 0, Max = 50, Step = 1,
    Default = math.clamp(WaterSettings.WaveSpeed, 0, 50),
    Callback = function(v) WaterSettings.WaveSpeed = v; applyWaterSettings() end,
})
RealisticWaterBlock:CreateSlider({
    Name = "Water Reflectance", Min = 0, Max = 1, Step = 0.01,
    Default = math.clamp(WaterSettings.Reflectance, 0, 1),
    Callback = function(v) WaterSettings.Reflectance = v; applyWaterSettings() end,
})

RealisticWaterBlock:CreateButton({
    Name = "Force Clear Water",
    Callback = function()
        -- v4.8: принудительная полная очистка + сброс тоггла в off
        clearAllWater()
        restoreAllParts()
        restoreWaterSettings()
        if RealisticWaterEnabled and RWToggle then
            task.defer(function() pcall(function() RWToggle:Set(false) end) end)
        end
        Window:Notify({
            Title = "Realistic Water",
            Description = "Вся созданная вода принудительно очищена.",
            Duration = 4, Icon = "71550806752290",
        })
    end,
})

-- ============================================================
--  PALLET CUSTOM (Material + Picture)
-- ============================================================
local PalletCustomBlock = WorldTab:CreateBlock({ Name = "Pallet Custom", Side = "Right", Icon = "71550806752290" })

PalletCustomBlock:CreateSection("Material & Color")

local HALF_TIME = 0.25
local ItemEnabled, ItemMaterial, ColorEnabled, ItemColor, DebugEnabled, ItemPattern = false, "None (Original)", false, Color3.fromRGB(255,255,255), false, "palletlightbrown"
local Listeners, TransitioningSet, TrackedParts, Guarded = {}, {}, setmetatable({}, { __mode = "k" }), setmetatable({}, { __mode = "k" })
-- v4.7: снимок оригинального материала/цвета для полного отката при выключении
local PalletOriginals = setmetatable({}, { __mode = "k" })

local function isTargetItem(obj)
    if not obj then return false end
    local pat = ItemPattern:lower()
    if pat == "" then return false end
    if obj.Name:lower():find(pat, 1, true) then return true end
    if obj:IsA("BasePart") then
        local mv = (obj.MaterialVariant or ""):lower()
        if mv ~= "" and mv:find(pat, 1, true) then return true end
    end
    return false
end

-- v4.7: запоминаем оригинальные материал и цвет до первого изменения
local function rememberOriginal(part)
    if PalletOriginals[part] then return end
    PalletOriginals[part] = { material = part.Material, color = part.Color }
end

local function applyAppearance(part)
    if not part or not part.Parent or not part:IsA("BasePart") then return end
    rememberOriginal(part)
    if ItemMaterial ~= "None (Original)" then
        local mat = Enum.Material[ItemMaterial]
        if mat and part.Material ~= mat then pcall(function() part.Material = mat end) end
    end
    if ColorEnabled and part.Color ~= ItemColor then pcall(function() part.Color = ItemColor end) end
end

-- v4.7: полный откат паллет к оригинальному виду
local function restorePalletParts()
    for part, orig in pairs(PalletOriginals) do
        if part and part.Parent then
            if part.Material ~= orig.material then pcall(function() part.Material = orig.material end) end
            if part.Color ~= orig.color then pcall(function() part.Color = orig.color end) end
            restoreAppearance(part)
        end
    end
    PalletOriginals = setmetatable({}, { __mode = "k" })
    TrackedParts = setmetatable({}, { __mode = "k" })
end

local function installGuard(part)
    if Guarded[part] then return end
    Guarded[part] = true
    local function reapply()
        -- v4.7: при выключенной фиче guard больше не рестайлит части
        if not ItemEnabled then return end
        if TransitioningSet[part] then return end
        if not part or not part.Parent then return end
        stripAppearance(part); applyAppearance(part)
    end
    pcall(function() part:GetPropertyChangedSignal("Material"):Connect(reapply) end)
    pcall(function() part:GetPropertyChangedSignal("MaterialVariant"):Connect(reapply) end)
    pcall(function() part:GetPropertyChangedSignal("Color"):Connect(reapply) end)
    if part:IsA("MeshPart") then pcall(function() part:GetPropertyChangedSignal("TextureID"):Connect(reapply) end) end
    pcall(function() part.ChildAdded:Connect(function(c) if c:IsA("Texture") or c:IsA("Decal") or c:IsA("SurfaceAppearance") then task.defer(reapply) end end) end)
end
local function transformPart(part)
    if not part or not part.Parent or TransitioningSet[part] then return end
    TransitioningSet[part] = true
    local origTrans = part.Transparency
    local out = TweenService:Create(part, TweenInfo.new(HALF_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Transparency = 1 })
    out:Play(); out.Completed:Wait()
    if not part.Parent then TransitioningSet[part] = nil; return end
    stripAppearance(part); applyAppearance(part)
    local inTw = TweenService:Create(part, TweenInfo.new(HALF_TIME, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = origTrans })
    inTw:Play(); inTw.Completed:Wait()
    TransitioningSet[part] = nil; installGuard(part); TrackedParts[part] = true
    task.spawn(function()
        local t0 = tick()
        while tick() - t0 < 3 and part.Parent do
            if not TransitioningSet[part] then stripAppearance(part); applyAppearance(part) end
            task.wait(0.1)
        end
    end)
end
local function collectParts(obj)
    local parts = {}
    if not obj then return parts end
    if obj:IsA("BasePart") then table.insert(parts, obj) end
    for _, c in ipairs(obj:GetDescendants()) do if c:IsA("BasePart") then table.insert(parts, c) end end
    return parts
end
local function processItem(obj, doFade)
    if not obj or not obj.Parent or (ItemMaterial == "None (Original)" and not ColorEnabled) then return end
    for _, part in ipairs(collectParts(obj)) do
        if not TransitioningSet[part] then
            if doFade then task.spawn(transformPart, part) else stripAppearance(part); applyAppearance(part); installGuard(part); TrackedParts[part] = true end
        end
    end
end
local function onAdded(obj)
    if not ItemEnabled or not isTargetItem(obj) then return end
    processItem(obj, true)
    pcall(function() obj.DescendantAdded:Connect(function(child) if child:IsA("BasePart") and ItemEnabled then task.wait(0.05); task.spawn(transformPart, child) end end) end)
end
local function scanExisting(doFade)
    local count = 0
    local function scan(root)
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if not ok then return end
        for _, obj in ipairs(descendants) do if isTargetItem(obj) then count = count + 1; processItem(obj, doFade) end end
    end
    scan(workspace); scan(LP); return count
end
local function setItemEnabled(state)
    ItemEnabled = state
    if state then
        table.insert(Listeners, workspace.DescendantAdded:Connect(onAdded))
        table.insert(Listeners, LP.DescendantAdded:Connect(onAdded))
        scanExisting(true)
    else
        for _, c in ipairs(Listeners) do pcall(function() c:Disconnect() end) end
        Listeners = {}
        -- v4.7: при выключении возвращаем оригинальные материал/цвет/текстуры
        restorePalletParts()
    end
end
local function refreshTracked()
    for part in pairs(TrackedParts) do if part and part.Parent then stripAppearance(part); applyAppearance(part) end end
end

PalletCustomBlock:CreateToggle({ Name = "Enable Material & Color", Default = false, Callback = setItemEnabled })
PalletCustomBlock:CreateDropdown({ Name = "Material", Options = MATERIAL_OPTIONS, Default = "None (Original)", Search = true, Callback = function(sel) ItemMaterial = sel; refreshTracked() end })
PalletCustomBlock:CreateToggle({ Name = "Enable Color", Default = false, Callback = function(state) ColorEnabled = state; refreshTracked() end })
PalletCustomBlock:CreateColorpicker({ Name = "Item Color", Default = Color3.fromRGB(255, 255, 255), Callback = function(col) ItemColor = col; refreshTracked() end })
PalletCustomBlock:CreateInput({ Name = "Item Name Pattern", Placeholder = "palletlightbrown", Callback = function(text) if text and text ~= "" then ItemPattern = text end end })
PalletCustomBlock:CreateButton({ Name = "Force Apply", Callback = function() scanExisting(false) end })

PalletCustomBlock:CreateSection("Picture")

local PictureEnabled, PictureSelection = false, "None"
local PictureTracked = setmetatable({}, { __mode = "k" })
-- v4.7: храним коннекты, чтобы отключать их при выключении тоггла
local PictureConns = {}

local function getPictureId(name)
    for _, p in ipairs(PICTURE_LIST) do if p.Name == name then return p.ID end end
    return ""
end
local function applyPictureToObject(obj)
    if not obj or not obj.Parent or not isTargetItem(obj) then return end
    local icon = getPictureId(PictureSelection)
    local parts = collectParts(obj)
    if #parts == 0 then return end
    if icon == "" then
        local existing = obj:FindFirstChild("PalletPictureOverlay")
        if existing then existing:Destroy() end
        PictureTracked[obj] = nil
        return
    end
    local overlay = obj:FindFirstChild("PalletPictureOverlay")
    if not overlay then
        overlay = Instance.new("Part")
        overlay.Name = "PalletPictureOverlay"; overlay.Transparency = 1; overlay.CanCollide = false; overlay.CanQuery = false; overlay.CanTouch = false; overlay.CastShadow = false; overlay.Massless = true; overlay.Anchored = false; overlay.Parent = obj
    end
    local mainPart = obj.PrimaryPart or parts[1]
    local maxVol = 0
    for _, p in ipairs(parts) do local vol = p.Size.X * p.Size.Y * p.Size.Z; if vol > maxVol then maxVol = vol; mainPart = p end end
    local cf = mainPart.CFrame
    local localMin = Vector3.new(math.huge, math.huge, math.huge)
    local localMax = Vector3.new(-math.huge, -math.huge, -math.huge)
    for _, p in ipairs(parts) do
        local relativeCf = cf:ToObjectSpace(p.CFrame)
        local sz = p.Size
        for i = -1, 1, 2 do for j = -1, 1, 2 do for k = -1, 1, 2 do
            local corner = relativeCf * Vector3.new(sz.X/2*i, sz.Y/2*j, sz.Z/2*k)
            localMin = Vector3.new(math.min(localMin.X, corner.X), math.min(localMin.Y, corner.Y), math.min(localMin.Z, corner.Z))
            localMax = Vector3.new(math.max(localMax.X, corner.X), math.max(localMax.Y, corner.Y), math.max(localMax.Z, corner.Z))
        end end end
    end
    local localSize = localMax - localMin
    local localCenter = (localMax + localMin) / 2
    overlay.Size = Vector3.new(localSize.X, 0.01, localSize.Z)
    overlay.CFrame = cf * CFrame.new(localCenter + Vector3.new(0, localSize.Y/2 + 0.01, 0))
    local weld = overlay:FindFirstChildOfClass("WeldConstraint") or Instance.new("WeldConstraint")
    weld.Part0 = overlay; weld.Part1 = mainPart; weld.Parent = overlay
    local sg = overlay:FindFirstChild("PalletPicture")
    if not sg then
        sg = Instance.new("SurfaceGui"); sg.Name = "PalletPicture"; sg.Face = Enum.NormalId.Top; sg.AlwaysOnTop = false; sg.LightInfluence = false; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 100; sg.Parent = overlay
    end
    local img = sg:FindFirstChild("Image")
    if not img then img = Instance.new("ImageLabel"); img.Name = "Image"; img.BackgroundTransparency = 1; img.Parent = sg end
    img.Size = UDim2.fromScale(1, 1); img.Position = UDim2.fromScale(0, 0); img.ScaleType = Enum.ScaleType.Stretch; img.Image = icon
    PictureTracked[obj] = overlay
end
local function scanExistingForPicture()
    local function scan(root)
        local ok, descendants = pcall(function() return root:GetDescendants() end)
        if not ok then return end
        for _, obj in ipairs(descendants) do if isTargetItem(obj) then applyPictureToObject(obj) end end
    end
    scan(workspace); scan(LP)
end

PalletCustomBlock:CreateToggle({
    Name = "Enable Picture", Default = false,
    Callback = function(state)
        PictureEnabled = state
        if state then
            -- v4.7: коннекты сохраняются и отключаются при выключении
            table.insert(PictureConns, workspace.DescendantAdded:Connect(function(obj) if PictureEnabled and isTargetItem(obj) then task.wait(0.05); applyPictureToObject(obj) end end))
            table.insert(PictureConns, LP.DescendantAdded:Connect(function(obj) if PictureEnabled and isTargetItem(obj) then task.wait(0.05); applyPictureToObject(obj) end end))
            scanExistingForPicture()
        else
            for _, c in ipairs(PictureConns) do pcall(function() c:Disconnect() end) end
            PictureConns = {}
            for obj, overlay in pairs(PictureTracked) do if overlay and overlay.Parent then overlay:Destroy() end end
            PictureTracked = setmetatable({}, { __mode = "k" })
        end
    end
})
PalletCustomBlock:CreateDropdown({ Name = "Picture", Options = PICTURE_OPTIONS, Default = "None", Callback = function(sel) PictureSelection = sel; if PictureEnabled then scanExistingForPicture() end end })

-- ============================================================
--  CUSTOM SKY
-- ============================================================
local SkyBlock = SkyTab:CreateBlock({ Name = "Custom Sky", Side = "Left", Icon = "71550806752290" })

local OriginalLighting = {
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime, FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor, FogStart = Lighting.FogStart,
    EnvDiff = Lighting.EnvironmentDiffuseScale, EnvSpec = Lighting.EnvironmentSpecularScale, Shadows = Lighting.GlobalShadows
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
    ["Stormy"] = { Bk = "http://www.roblox.com/asset/?id=18703245834", Dn = "http://www.roblox.com/asset/?id=18703243349", Ft = "http://www.roblox.com/asset/?id=18703240532", Lf = "http://www.roblox.com/asset/?id=18703237556", Rt = "http://www.roblox.com/asset/?id=18703235430", Up = "http://www.roblox.com/asset/?id=18703232671" },
    ["Pink"] = { Bk = "rbxassetid://12216109205", Dn = "rbxassetid://12216109875", Ft = "rbxassetid://12216109489", Lf = "rbxassetid://12216110170", Rt = "rbxassetid://12216110471", Up = "rbxassetid://12216108877" },
    ["Sunset"] = { Bk = "rbxassetid://600830446", Dn = "rbxassetid://600831635", Ft = "rbxassetid://600832720", Lf = "rbxassetid://600886090", Rt = "rbxassetid://600833862", Up = "rbxassetid://600835177" },
    ["Arctic"] = { Bk = "http://www.roblox.com/asset/?id=225469390", Dn = "http://www.roblox.com/asset/?id=225469395", Ft = "http://www.roblox.com/asset/?id=225469403", Lf = "http://www.roblox.com/asset/?id=225469450", Rt = "http://www.roblox.com/asset/?id=225469471", Up = "http://www.roblox.com/asset/?id=225469481" },
    ["Space"] = { Bk = "http://www.roblox.com/asset/?id=166509999", Dn = "http://www.roblox.com/asset/?id=166510057", Ft = "http://www.roblox.com/asset/?id=166510116", Lf = "http://www.roblox.com/asset/?id=166510092", Rt = "http://www.roblox.com/asset/?id=166510131", Up = "http://www.roblox.com/asset/?id=166510114" },
    ["Roblox Default"] = { Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex", Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex", Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex" },
    ["Red Night"] = { Bk = "http://www.roblox.com/asset/?id=401664839", Dn = "http://www.roblox.com/asset/?id=401664862", Ft = "http://www.roblox.com/asset/?id=401664960", Lf = "http://www.roblox.com/asset/?id=401664881", Rt = "http://www.roblox.com/asset/?id=401664901", Up = "http://www.roblox.com/asset/?id=401664936" },
    ["Deep Space 1"] = { Bk = "http://www.roblox.com/asset/?id=149397692", Dn = "http://www.roblox.com/asset/?id=149397686", Ft = "http://www.roblox.com/asset/?id=149397697", Lf = "http://www.roblox.com/asset/?id=149397684", Rt = "http://www.roblox.com/asset/?id=149397688", Up = "http://www.roblox.com/asset/?id=149397702" },
    ["Pink Skies"] = { Bk = "http://www.roblox.com/asset/?id=151165214", Dn = "http://www.roblox.com/asset/?id=151165197", Ft = "http://www.roblox.com/asset/?id=151165224", Lf = "http://www.roblox.com/asset/?id=151165191", Rt = "http://www.roblox.com/asset/?id=151165206", Up = "http://www.roblox.com/asset/?id=151165227" },
    ["Purple Sunset"] = { Bk = "rbxassetid://264908339", Dn = "rbxassetid://264907909", Ft = "rbxassetid://264909420", Lf = "rbxassetid://264909758", Rt = "rbxassetid://264908886", Up = "rbxassetid://264907379" },
    ["Blue Night"] = { Bk = "http://www.roblox.com/asset/?id=12064107", Dn = "http://www.roblox.com/asset/?id=12064152", Ft = "http://www.roblox.com/asset/?id=12064121", Lf = "http://www.roblox.com/asset/?id=12063984", Rt = "http://www.roblox.com/asset/?id=12064115", Up = "http://www.roblox.com/asset/?id=12064131" },
    ["Blossom Daylight"] = { Bk = "http://www.roblox.com/asset/?id=271042516", Dn = "http://www.roblox.com/asset/?id=271077243", Ft = "http://www.roblox.com/asset/?id=271042556", Lf = "http://www.roblox.com/asset/?id=271042310", Rt = "http://www.roblox.com/asset/?id=271042467", Up = "http://www.roblox.com/asset/?id=271077958" },
    ["Blue Nebula"] = { Bk = "http://www.roblox.com/asset?id=135207744", Dn = "http://www.roblox.com/asset?id=135207662", Ft = "http://www.roblox.com/asset?id=135207770", Lf = "http://www.roblox.com/asset?id=135207615", Rt = "http://www.roblox.com/asset?id=135207695", Up = "http://www.roblox.com/asset?id=135207794" },
    ["Blue Planet"] = { Bk = "rbxassetid://218955819", Dn = "rbxassetid://218953419", Ft = "rbxassetid://218954524", Lf = "rbxassetid://218958493", Rt = "rbxassetid://218957134", Up = "rbxassetid://218950090" },
    ["Deep Space 2"] = { Bk = "http://www.roblox.com/asset/?id=159248188", Dn = "http://www.roblox.com/asset/?id=159248183", Ft = "http://www.roblox.com/asset/?id=159248187", Lf = "http://www.roblox.com/asset/?id=159248173", Rt = "http://www.roblox.com/asset/?id=159248192", Up = "http://www.roblox.com/asset/?id=159248176" },
    ["Summer"] = { Bk = "rbxassetid://16648590964", Dn = "rbxassetid://16648617436", Ft = "rbxassetid://16648595424", Lf = "rbxassetid://16648566370", Rt = "rbxassetid://16648577071", Up = "rbxassetid://16648598180" },
    ["Galaxy"] = { Bk = "rbxassetid://15983968922", Dn = "rbxassetid://15983966825", Ft = "rbxassetid://15983965025", Lf = "rbxassetid://15983967420", Rt = "rbxassetid://15983966246", Up = "rbxassetid://15983964246" },
    ["Stylized"] = { Bk = "rbxassetid://18351376859", Dn = "rbxassetid://18351374919", Ft = "rbxassetid://18351376800", Lf = "rbxassetid://18351376469", Rt = "rbxassetid://18351376457", Up = "rbxassetid://18351377189" },
    ["Minecraft"] = { Bk = "rbxassetid://8735166756", Dn = "http://www.roblox.com/asset/?id=8735166707", Ft = "http://www.roblox.com/asset/?id=8735231668", Lf = "http://www.roblox.com/asset/?id=8735166755", Rt = "http://www.roblox.com/asset/?id=8735166751", Up = "http://www.roblox.com/asset/?id=8735166729" },
    ["Cloudy Rain"] = { Bk = "http://www.roblox.com/asset/?id=4498828382", Dn = "http://www.roblox.com/asset/?id=4498828812", Ft = "http://www.roblox.com/asset/?id=4498829917", Lf = "http://www.roblox.com/asset/?id=4498830911", Rt = "http://www.roblox.com/asset/?id=4498830417", Up = "http://www.roblox.com/asset/?id=4498831746" },
    ["Black Cloudy Rain"] = { Bk = "http://www.roblox.com/asset/?id=149679669", Dn = "http://www.roblox.com/asset/?id=149681979", Ft = "http://www.roblox.com/asset/?id=149679690", Lf = "http://www.roblox.com/asset/?id=149679709", Rt = "http://www.roblox.com/asset/?id=149679722", Up = "http://www.roblox.com/asset/?id=149680199" },
}

local SKY_OPTIONS = { "None" }
for k in pairs(SkyboxAssets) do table.insert(SKY_OPTIONS, k) end
table.sort(SKY_OPTIONS)

local function resetSky()
    if CustomSkyObj then CustomSkyObj:Destroy(); CustomSkyObj = nil end
    for _, obj in ipairs(HiddenGameObjects) do
        if obj and obj.Parent == nil then obj.Parent = Lighting end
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
            -- v4.7: не добавляем дубликаты при повторном applySky
            if not table.find(HiddenGameObjects, child) then
                table.insert(HiddenGameObjects, child)
                child.Parent = nil
            end
        end
    end
end

local function applySky()
    if CustomSkyObj then CustomSkyObj:Destroy(); CustomSkyObj = nil end
    if SkySelection == "None" then resetSky(); return end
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
        CustomSkyObj.SkyboxBk = s.Bk; CustomSkyObj.SkyboxDn = s.Dn; CustomSkyObj.SkyboxFt = s.Ft
        CustomSkyObj.SkyboxLf = s.Lf; CustomSkyObj.SkyboxRt = s.Rt; CustomSkyObj.SkyboxUp = s.Up
        CustomSkyObj.Parent = Lighting
    end
end

SkyBlock:CreateDropdown({
    Name = "Sky Preset", Options = SKY_OPTIONS, Default = "None", Search = true,
    Callback = function(selected) SkySelection = selected; if SkyEnabled then applySky() end end
})
SkyBlock:CreateToggle({
    Name = "Enable Custom Sky", Default = false,
    Callback = function(state)
        SkyEnabled = state
        if state then applySky() else resetSky() end
    end
})
SkyBlock:CreateButton({
    Name = "Refresh Sky",
    Callback = function() if SkyEnabled then applySky() end end
})

-- ============================================================
--  PLAYER TAB: THIRD PERSON (v4.8)
--  Открывает третье лицо; при выключении возвращает первое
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
    if not TPSaved then return end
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
        -- запоминаем оригинальные настройки камеры один раз (до наших правок)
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
            -- гвард: если игра принудительно возвращает первое лицо
            -- (в том числе после респавна) — заново открываем третье лицо
            while TPEnabled and gen == TPGen do
                if LP.CameraMode ~= Enum.CameraMode.Classic then
                    applyThirdPersonCamera()
                end
                task.wait(0.5)
            end
        end)
        Window:Notify({
            Title = "Third Person",
            Description = "Третье лицо включено.",
            Duration = 3, Icon = "71550806752290",
        })
    else
        restoreCamera()
        Window:Notify({
            Title = "Third Person",
            Description = "Возвращено первое лицо.",
            Duration = 3, Icon = "71550806752290",
        })
    end
end

ThirdPersonBlock:CreateToggle({ Name = "Enable Third Person", Default = false, Callback = setThirdPerson })

-- при респавне заново применяем камеру, если тоггл включён
LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    if TPEnabled then applyThirdPersonCamera() end
end)

-- ============================================================
--  PLAYER TAB: CHINA HAT (v4.11)
--  3D-конусная шляпа на голове: широкий конус с низким углом
--  наклона (азиатская соломенная шляпа, как на фото).
--  Настраиваются цвет, прозрачность и размер.
-- ============================================================
local HatBlock = PlayerTab:CreateBlock({ Name = "China Hat", Side = "Right", Icon = "71550806752290" })

local HatEnabled = false
local HatColor = Color3.fromRGB(232, 190, 128)
local HatTransparency = 0
local HatScale = 1
local HatPart = nil
local HatConns = {}

local HAT_MESH_ID = "rbxassetid://1033714"       -- стандартный конус Roblox
-- v4.11: ГЛАВНОЕ: SpecialMesh (FileMesh) НЕ растягивается от Part.Size
-- (в отличие от MeshPart) — визуал конуса всегда был в родном размере
-- меша, поэтому шляпа не реагировала на HAT_BASE_SIZE и слайдер.
-- Визуальный размер теперь задаёт ТОЛЬКО mesh.Scale: ширина увеличена
-- в 2.5 раза от родной, высота оставлена родной.
-- Part.Size ниже — прокси-бокс для позиционирования (коллизии выключены).
-- v4.10: база 6.8 → 17 (в 2.5 раза), высота 1.0 → 2.5, угол ската ~16.4°
-- v4.9: шляпа увеличена в 2 раза (база 3.4 → 6.8), угол ската уменьшен вдвое
local HAT_BASE_SIZE = Vector3.new(17, 2.5, 17)   -- прокси-бокс, визуал не задаёт
local HAT_MESH_SCALE = Vector3.new(2.5, 1, 2.5)  -- визуал: ширина ×2.5, высота родная
local HAT_SINK = 0.3                             -- насколько шляпа "надета" на голову

local function getHatHead(char)
    char = char or LP.Character
    if not char then return nil end
    return char:FindFirstChild("Head")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("HumanoidRootPart")
end

local function destroyHat()
    if HatPart then
        pcall(function() HatPart:Destroy() end)
        HatPart = nil
    end
end

local function buildHat()
    destroyHat()
    if not HatEnabled then return end
    local char = LP.Character
    if not char or not char.Parent then return end
    local head = getHatHead(char)
    if not head then return end

    local part = Instance.new("Part")
    part.Name = "ChinaHatVisual"
    part.Size = HAT_BASE_SIZE -- v4.11: фиксированный прокси-бокс, визуал задаёт mesh.Scale
    -- надеваем на голову: центр конуса над макушкой, чуть утоплен в голову
    -- v4.11: позиция больше не зависит от слайдера (визуал от Part.Size не зависит)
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
    -- v4.11: визуальный размер конуса: ширина = родная × 2.5 × HatScale, высота родная
    mesh.Scale = Vector3.new(HAT_MESH_SCALE.X * HatScale, HAT_MESH_SCALE.Y, HAT_MESH_SCALE.Z * HatScale)
    mesh.Parent = part

    part.Parent = char

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = part
    weld.Part1 = head
    weld.Parent = part

    HatPart = part
end

local function refreshHat()
    if not (HatPart and HatPart.Parent) then return end
    pcall(function()
        HatPart.Color = HatColor
        HatPart.Transparency = HatTransparency
    end)
end

local function setHatEnabled(state)
    HatEnabled = state
    for _, c in ipairs(HatConns) do pcall(function() c:Disconnect() end) end
    HatConns = {}
    if state then
        buildHat()
        -- пересоздаём шляпу после респавна
        table.insert(HatConns, LP.CharacterAdded:Connect(function()
            task.wait(0.4)
            if HatEnabled then buildHat() end
        end))
        -- в первом лице шляпа скрывается вместе с головой,
        -- повторяя LocalTransparencyModifier головы
        table.insert(HatConns, RunService.RenderStepped:Connect(function()
            local part = HatPart
            if not (part and part.Parent) then return end
            local head = getHatHead(part.Parent)
            if head then
                pcall(function() part.LocalTransparencyModifier = head.LocalTransparencyModifier end)
            end
        end))
    else
        destroyHat()
    end
end

HatBlock:CreateToggle({ Name = "Enable China Hat", Default = false, Callback = setHatEnabled })
HatBlock:CreateColorpicker({ Name = "Hat Color", Default = HatColor, Callback = function(c) HatColor = c; refreshHat() end })
HatBlock:CreateSlider({
    Name = "Hat Transparency", Min = 0, Max = 1, Step = 0.01,
    Default = HatTransparency,
    Callback = function(v) HatTransparency = v; refreshHat() end,
})
HatBlock:CreateSlider({
    Name = "Hat Width", Min = 0.5, Max = 3, Step = 0.05,
    Default = HatScale,
    Callback = function(v) HatScale = v; if HatEnabled then buildHat() end end,
})

-- ============================================================
--  NOTIFY
-- ============================================================
task.spawn(function()
    task.wait(1)
    Window:Notify({ Title = "Visuals v4.11", Description = "RightShift — меню", Duration = 5, Icon = "71550806752290" })
end)
