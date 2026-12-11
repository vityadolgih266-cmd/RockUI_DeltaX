--[[═══════════════════════════════════════════════════════════════════
        RockUI v2.0 «Cloudy Edition» — интерфейс в стиле Cloudy client
        Roblox Luau / Delta X.  Дизайн 1:1 по референсу:
        • тёмное окно с боковой навигацией и круглыми кнопками управления
        • карточки функций (заголовок + описание) с iOS-переключателями
        • синие слайдеры и бейджи значений, featured-карточка с градиентом
        • правая колонка: контекстные настройки + панель тем (3 темы)
        Горячие клавиши: RightShift / Ctrl+K — показать/скрыть меню
        Файл совместим с загрузчиком: readfile("RockUI_DeltaX.lua")
═══════════════════════════════════════════════════════════════════]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local LocalPlayer = Players.LocalPlayer

local guiParent = nil
do
        local ok, h = pcall(function()
                if gethui then return gethui() end
                return nil
        end)
        if ok and h then guiParent = h end
        if not guiParent then
                local ok2, cg = pcall(function() return game:GetService("CoreGui") end)
                if ok2 and cg then guiParent = cg end
        end
        if not guiParent then guiParent = LocalPlayer:WaitForChild("PlayerGui") end
end

local CANVAS_OK = pcall(function()
        local x = Instance.new("CanvasGroup")
        x:Destroy()
end)

local FONT = Enum.Font.Gotham
local FONT_MED = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

--───────────────────────────── Состояние ─────────────────────────────
local S = {
        -- Интерфейс
        cfgAutoLoad = false, autoSave = true, autoSaveDelay = 120,
        menuKey = "RightShift",
        visuals = true, visualPreset = "Натуральный", timeMode = "Из игры",
        notifyOn = true, animOn = true, winOpacity = 0, clickSounds = true,
        theme = "Тёмная",
        sfxVolume = 30, hotkeyOverlay = true,
        backdropStyle = "Пинстрип", backdropIntensity = 25, backdropMotion = true,
        -- ESP
        esp = true, espKiller = true, espSurvivor = true, espMe = false, espBots = true,
        espAura = true, espNames = true, espDistance = true, espHealth = true,
        espHooks = true, espCensor = false, espBotsShow = true,
        espGenerators = false, espGenProgress = true, espGenEta = true,
        espGenAlert = true, espGenAlertAt = 90,
        espHooksObj = false, espPallets = false, espVaults = false, espGates = false,
        espBlood = false, espSCP = false, espTraps = false, espPumpkins = false,
        espRange = 99999, espFade = true, espFadeStart = 60, espFadeMax = 220,
        espFillT = 60, espOutlineT = 10, espStyle = "Стандарт", espTextSize = 12,
        espTracers = false, espTracerTarget = "Все", espTracerOrigin = "Снизу",
        espTracerStyle = "Линия",
        espColorKiller = { 255, 70, 70 }, espColorSurv = { 75, 220, 120 },
        espColorInjured = { 65, 200, 105 }, espColorKnocked = { 55, 180, 95 },
        espColorMe = { 75, 220, 120 }, espColorGen = { 255, 235, 145 },
        espColorHook = { 255, 70, 70 }, espColorPallet = { 255, 155, 55 },
        espColorVault = { 255, 155, 55 }, espColorGate = { 255, 195, 125 },
        espColorBlood = { 180, 0, 0 }, espColorSCP = { 150, 0, 255 },
        espColorTrap = { 255, 190, 70 }, espColorPumpkin = { 255, 140, 0 },
        espColorTracer = { 255, 255, 255 },
        radar = false,
        -- Аимбот
        silentAim = false, silentFov = 200, silentPriority = "Ближайший",
        silentShowFov = true, silentTarget = "Убийца",
        prediction = true, projSpeed = 800,
        revAim = false, revKey = "ПКМ", revPart = "Верх торса",
        revSmooth = 0, revFov = 150, revOffsetX = 12, revOffsetY = 5,
        revPrediction = true, revBulletSpeed = 800, revShowFov = false,
        spearAim = false, spearKey = "ПКМ", spearSmooth = 5, spearFov = 150,
        spearSpeed = 165, spearGravity = 98, spearLead = 45, spearVertical = 20,
        crosshair = false, crossStyle = "Классика", crossColor = { 0, 255, 255 },
        crossSize = 10,
        fov = 70, infZoom = false, cameraZoom = 12.8, zoomLock = false,
        -- Выживший
        autoParry = false, parryRange = 14, parryPingComp = true,
        parryFacing = true, parryWall = true, parryEsp = false,
        parryOnlyInView = false, frenzyParry = false, ignoreLunge = false,
        autoSkill = false, instantSkill = false, skillMode = "Идеально",
        perfectRate = 100, noSkillChecks = false, skillSpeed = 100,
        speedBoost = false, boostMult = 30, boostTeam = "Обе",
        countPerks = true, customSpeeds = false,
        cs1 = 1.02, cs2 = 1.15, cs3 = 1.35,
        quickRecovery = false, perfectLanding = false,
        vaultFast = false, noTurnLoss = false,
        autoFarm = false, farmRun = true, farmRunSpeed = 24, farmFlee = true,
        farmRescue = true, autoHeal = false,
        dropPallet = false,
        -- Убийца
        killAura = false, lungeInfinite = false, lungeTime = 2,
        doubleTap = false, fastAttack = false, breakFast = false,
        noStun = false, farmKiller = false,
        -- Движение
        fly = false, flySpeed = 24, flyVertical = 60,
        noclip = false, infJump = true, walkSpeed = 16, walkSpeedOn = false,
        jumpMult = 100, jumpDistMult = 100,
        moonwalk = false, moonSwaySpeed = 14, moonSwayAmp = 65,
        moonShake = 5, moonReverse = false, moonNoVault = true,
        noclipVaults = false, fakeLag = false, fakeLagMs = 200,
        desync = false, desyncT = 50,
        -- Визуал
        fullbright = false, noFog = false,
        banner = false, bannerMap = true, bannerKiller = true,
        bannerFps = true, bannerPing = true,
        -- Клавиши функций
        profileSel = "",
        keyESP = "None", keyParry = "None", keySkill = "None",
        keySpeed = "None", keyMoon = "None", keyNoclip = "None",
        keyFly = "None", keyVaults = "None", keyDrop = "None",
        keyDouble = "None", keyNoclipV = "None", keyFake = "None",
        -- A0-перенос (VDOpenSRC)
        perfMode = false, fpsCap = "Без лимита",
        rtxBoost = false, rtxSat = 25, rtxContrast = 12,
        cineDof = false,
        customFog = false, fogStart = 0, fogEnd = 800, fogColor = { 120, 160, 200 },
        customLight = false, lightColor = { 255, 255, 255 }, lightBright = 20,
        sunRays = false, sunRaysInt = 10,
        skybox = "Из игры",
        auraFx = false, auraColor = { 255, 120, 40 }, auraRate = 25, auraSize = 10,
        genSound = false, genSoundId = "rbxassetid://124429695332529",
        dbdSounds = false, dbdVolume = 30,
        noBlind = false,
        rainbowChar = false, rainbowMode = "Аура",
        walkEmote = false,
        blockInteract = false,
        noLandSlow = false,
        spearTraj = false,
        spectators = false,
        perk1 = "Нет", perk2 = "Нет", perk3 = "Нет",
        hiddenMods = false, leapCd = 0, m2Cd = 0,
        keyHeal = "None", keyTraj = "None", keyPerf = "None", keyStopAnim = "None",
        keyHiddenLeap = "None", keyHiddenM2 = "None",
}

local function copyTable(src)
        local out = {}
        for k, v in pairs(src) do
                if type(v) == "table" then out[k] = copyTable(v) else out[k] = v end
        end
        return out
end
local DEFAULTS = copyTable(S)

--────────────────────────────── Темы ─────────────────────────────────
local THEMES = {
        ["Тёмная"] = {
                window = Color3.fromRGB(15, 15, 19),
                card = Color3.fromRGB(28, 28, 34),
                cardHover = Color3.fromRGB(38, 38, 46),
                panel = Color3.fromRGB(27, 27, 32),
                inset = Color3.fromRGB(48, 48, 57),
                track = Color3.fromRGB(52, 52, 61),
                badge = Color3.fromRGB(44, 44, 52),
                stroke = Color3.fromRGB(45, 45, 54),
                text = Color3.fromRGB(242, 242, 245),
                sub = Color3.fromRGB(138, 138, 150),
                faint = Color3.fromRGB(163, 166, 177),
                accent = Color3.fromRGB(59, 130, 246),
                thumb = Color3.fromRGB(255, 255, 255),
        },
        ["Светлая"] = {
                window = Color3.fromRGB(238, 239, 244),
                card = Color3.fromRGB(255, 255, 255),
                cardHover = Color3.fromRGB(245, 246, 250),
                panel = Color3.fromRGB(255, 255, 255),
                inset = Color3.fromRGB(226, 228, 235),
                track = Color3.fromRGB(222, 224, 231),
                badge = Color3.fromRGB(238, 240, 246),
                stroke = Color3.fromRGB(216, 218, 226),
                text = Color3.fromRGB(24, 25, 30),
                sub = Color3.fromRGB(124, 128, 139),
                faint = Color3.fromRGB(148, 152, 163),
                accent = Color3.fromRGB(45, 110, 235),
                thumb = Color3.fromRGB(255, 255, 255),
        },
}

local themeName = "Тёмная"
local function resolveTheme(name)
        if name == "Системная" then
                local t = Lighting.ClockTime
                if t >= 7 and t < 19 then return THEMES["Светлая"] end
                return THEMES["Тёмная"]
        end
        return THEMES[name] or THEMES["Тёмная"]
end
local function T()
        return resolveTheme(themeName)
end
local function isDark()
        return resolveTheme(themeName) == THEMES["Тёмная"]
end

local painted = {}
local function paint(obj, prop, d, l)
        local dv, lv
        if l == nil then
                dv = THEMES["Тёмная"][d]
                lv = THEMES["Светлая"][d]
        else
                dv, lv = d, l
        end
        table.insert(painted, { o = obj, p = prop, d = dv, l = lv })
        obj[prop] = isDark() and dv or lv
        return obj
end

--────────────────────────── Базовые хелперы ──────────────────────────
local function mk(class, props, parent)
        local o = Instance.new(class)
        if props then
                for k, v in pairs(props) do o[k] = v end
        end
        o.Parent = parent
        return o
end

local function corner(o, r)
        mk("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o)
end

local function addStroke(o, th, role)
        local s = mk("UIStroke", {
                Thickness = th or 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Color = T()[role or "stroke"],
        }, o)
        paint(s, "Color", role or "stroke")
        return s
end

local function label(parent, txt, size, font, role, props)
        local p = props or {}
        local t = mk("TextLabel", {
                BackgroundTransparency = 1,
                Text = txt,
                Font = font or FONT,
                TextSize = size or 12,
                Size = p.Size or UDim2.new(1, 0, 0, (size or 12) + 4),
                Position = p.Position or UDim2.new(0, 0, 0, 0),
                AnchorPoint = p.AnchorPoint or Vector2.new(0, 0),
                TextXAlignment = p.TextXAlignment or Enum.TextXAlignment.Left,
                TextYAlignment = p.TextYAlignment or Enum.TextYAlignment.Center,
                TextWrapped = p.TextWrapped or false,
                TextTruncate = p.TextTruncate or Enum.TextTruncate.None,
                TextColor3 = T()[role or "text"],
        }, parent)
        paint(t, "TextColor3", role or "text")
        return t
end

local function click()
        if _G.__RockUISFX then pcall(_G.__RockUISFX, "Click") return end
        if not S.clickSounds then return end
        pcall(function()
                local snd = Instance.new("Sound")
                snd.SoundId = "rbxasset://sounds/electronicpingshort.wav"
                snd.Volume = 0.2
                snd.PlaybackSpeed = 1.5
                snd.Parent = SoundService
                snd:Play()
                task.delay(1, function() snd:Destroy() end)
        end)
end

--─────────────────────────────── GUI ─────────────────────────────────
local gui = mk("ScreenGui", {
        Name = "RockUI_Cloudy",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 999,
}, guiParent)

local root
if CANVAS_OK then
        root = mk("CanvasGroup", { BackgroundTransparency = 0, BorderSizePixel = 0 }, gui)
else
        root = mk("Frame", { BorderSizePixel = 0 }, gui)
end
root.Name = "Window"
root.AnchorPoint = Vector2.new(0.5, 0.5)
root.Position = UDim2.new(0.5, 0, 0.5, 0)
root.Size = UDim2.fromOffset(850, 530)
root.BackgroundColor3 = T().window
paint(root, "BackgroundColor3", "window")
corner(root, 22)
addStroke(root, 1, "stroke")

local winScale = mk("UIScale", { Scale = 1 }, root)
local function updateScale()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        winScale.Scale = math.clamp(math.min(vp.X / 900, vp.Y / 600), 0.55, 1)
end
updateScale()
pcall(function()
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end)

local function applyOpacity()
        if CANVAS_OK then
                root.GroupTransparency = math.clamp(S.winOpacity, 0, 90) / 100
        end
end

-- колонки: сайдбар | центр | правая панель
local sidebar = mk("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.new(0, 150, 1, -28),
}, root)

local body = mk("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(182, 14),
        Size = UDim2.new(1, -196, 1, -28),
}, root)

local mid = mk("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 42),
        Size = UDim2.new(0, 354, 1, -42),
}, body)

local rightCol = mk("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, 0, 0, 42),
        Size = UDim2.new(0, 288, 1, -42),
}, body)

--────────────────────── Кнопки верхней полосы ────────────────────────
local function circleBtn(parent, size, pos, anchor)
        local b = mk("TextButton", {
                Text = "",
                AutoButtonColor = false,
                Active = true,
                BackgroundColor3 = T().card,
                AnchorPoint = anchor or Vector2.new(0, 0),
                Position = pos,
                Size = UDim2.fromOffset(size, size),
        }, parent)
        corner(b, size / 2)
        paint(b, "BackgroundColor3", "card")
        b.MouseEnter:Connect(function()
                TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = T().cardHover }):Play()
        end)
        b.MouseLeave:Connect(function()
                TweenService:Create(b, TweenInfo.new(0.15), { BackgroundColor3 = T().card }):Play()
        end)
        return b
end

-- иконка шестерёнки (кольцо + зубцы + точка)
local function drawGear(parent, boxSize)
        local g = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(boxSize, boxSize) }, parent)
        local ring = mk("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.fromOffset(boxSize - 4, boxSize - 4),
        }, g)
        corner(ring, (boxSize - 4) / 2)
        local rs = addStroke(ring, 1.8, "faint")
        for i = 0, 2 do
                local tooth = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(2, boxSize),
                        Rotation = i * 60,
                        BackgroundColor3 = T().faint,
                }, g)
                corner(tooth, 1)
                paint(tooth, "BackgroundColor3", "faint")
        end
        local dot = mk("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.fromOffset(4, 4),
                BackgroundColor3 = T().faint,
        }, g)
        corner(dot, 2)
        paint(dot, "BackgroundColor3", "faint")
        return g, rs
end

local gearBtn = circleBtn(body, 34, UDim2.fromOffset(0, 2))
local gearIcon = drawGear(gearBtn, 16)
gearIcon.Position = UDim2.fromOffset(9, 9)

-- кнопки справа: свернуть правую панель и закрыть
local btnExpand = circleBtn(body, 30, UDim2.new(1, -38, 0, 4), Vector2.new(1, 0))
local btnClose = circleBtn(body, 30, UDim2.new(1, 0, 0, 4), Vector2.new(1, 0))

do -- иконка «стрелки наружу» (свернуть/развернуть)
        local box = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(14, 14) }, btnExpand)
        box.Position = UDim2.fromOffset(8, 8)
        local cornerRects = {
                { x = 0, y = 0, w = 5, h = 2 }, { x = 0, y = 0, w = 2, h = 5 },
                { x = 9, y = 0, w = 5, h = 2 }, { x = 12, y = 0, w = 2, h = 5 },
                { x = 0, y = 12, w = 5, h = 2 }, { x = 0, y = 9, w = 2, h = 5 },
                { x = 9, y = 12, w = 5, h = 2 }, { x = 12, y = 9, w = 2, h = 5 },
        }
        for _, r in ipairs(cornerRects) do
                local f = mk("Frame", {
                        Position = UDim2.fromOffset(r.x, r.y),
                        Size = UDim2.fromOffset(r.w, r.h),
                        BackgroundColor3 = T().faint,
                }, box)
                corner(f, 1)
                paint(f, "BackgroundColor3", "faint")
        end
end

do -- иконка «X»
        local box = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(12, 12) }, btnClose)
        box.Position = UDim2.fromOffset(9, 9)
        for _, rot in ipairs({ 45, -45 }) do
                local f = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(2, 12),
                        Rotation = rot,
                        BackgroundColor3 = T().faint,
                }, box)
                corner(f, 1)
                paint(f, "BackgroundColor3", "faint")
        end
end

--─────────────────────────── Сайдбар ─────────────────────────────────
do -- логотип: облачко из кругов
        local cloud = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 20) }, sidebar)
        cloud.Position = UDim2.fromOffset(0, 2)
        local parts = {
                { 0, 6, 12, 12 }, { 8, 0, 11, 11 }, { 16, 4, 11, 11 },
        }
        for _, p in ipairs(parts) do
                local c = mk("Frame", {
                        Position = UDim2.fromOffset(p[1], p[2]),
                        Size = UDim2.fromOffset(p[3], p[4]),
                        BackgroundColor3 = T().text,
                }, cloud)
                corner(c, 6)
                paint(c, "BackgroundColor3", "text")
        end
        local base = mk("Frame", {
                Position = UDim2.fromOffset(3, 11),
                Size = UDim2.fromOffset(24, 8),
                BackgroundColor3 = T().text,
        }, cloud)
        corner(base, 4)
        paint(base, "BackgroundColor3", "text")
end

label(sidebar, "RockUI", 14, FONT_BOLD, "text", {
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.fromOffset(110, 16),
})
label(sidebar, "Exploit client", 9, FONT, "sub", {
        Position = UDim2.fromOffset(38, 17),
        Size = UDim2.fromOffset(110, 11),
})

--──────────────────────────── Навигация ──────────────────────────────
local selectTab = nil -- определяется ниже (страницы)

local navHolder = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 52), Size = UDim2.new(1, 0, 1, -52) }, sidebar)
mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, navHolder)

local currentTabId = "aim"
local navRefs = {}

local function drawIcon(kind, parent, parts)
        local box = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(18, 18) }, parent)
        local function seg(x, y, w, h, rot)
                local f = mk("Frame", {
                        Position = UDim2.fromOffset(x, y),
                        Size = UDim2.fromOffset(w, h),
                        Rotation = rot or 0,
                        BackgroundColor3 = T().faint,
                }, box)
                corner(f, math.max(1, math.floor(math.min(w, h) / 2)))
                paint(f, "BackgroundColor3", "faint")
                table.insert(parts, f)
                return f
        end
        local function ring(x, y, w, h)
                local f = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h) }, box)
                corner(f, math.floor(math.min(w, h) / 2))
                local st = addStroke(f, 1.8, "faint")
                table.insert(parts, st)
                return f
        end
        if kind == "aim" then
                ring(1, 1, 14, 14)
                seg(6, 6, 5, 5)
        elseif kind == "esp" then
                ring(1, 3, 16, 12)
                seg(7, 7, 4, 4)
                seg(0, 8, 2, 2)
                seg(16, 8, 2, 2)
        elseif kind == "survivor" then
                ring(5, 1, 8, 8)
                seg(6, 10, 6, 7)
                seg(2, 10, 3, 2)
                seg(13, 10, 3, 2)
        elseif kind == "killer" then
                seg(8, 1, 4, 10)
                seg(6, 12, 8, 2)
                seg(9, 14, 2, 4)
        elseif kind == "visual" then
                ring(1, 4, 16, 10)
                seg(6, 6, 5, 5)
        elseif kind == "move" then
                seg(2, 11, 3, 6)
                seg(7, 7, 3, 10)
                seg(12, 3, 3, 14)
        elseif kind == "configs" then
                seg(2, 2, 7, 4)
                seg(2, 5, 14, 11)
        elseif kind == "settings" then
                ring(2, 2, 14, 14)
                seg(8, 0, 2, 18, 0)
                seg(8, 0, 2, 18, 60)
                seg(8, 0, 2, 18, 120)
                seg(7, 7, 4, 4)
        end
        return box
end

local TABS = {
        { id = "aim", name = "Аимбот" },
        { id = "esp", name = "ESP" },
        { id = "survivor", name = "Выживший" },
        { id = "killer", name = "Убийца" },
        { id = "move", name = "Движение" },
        { id = "visual", name = "Визуал" },
        { id = "configs", name = "Конфиги" },
        { id = "settings", name = "Настройки" },
}

for i, tab in ipairs(TABS) do
        local btn = mk("TextButton", {
                Text = "",
                AutoButtonColor = false,
                Active = true,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 34),
                LayoutOrder = i,
        }, navHolder)
        corner(btn, 10)
        local parts = {}
        local icon = drawIcon(tab.id, btn, parts)
        icon.Position = UDim2.fromOffset(12, 8)
        local lb = label(btn, tab.name, 12, FONT_MED, "faint", {
                Position = UDim2.fromOffset(40, 0),
                Size = UDim2.new(1, -44, 1, 0),
        })
        table.insert(parts, lb)
        navRefs[tab.id] = { pill = btn, parts = parts, label = lb }
        btn.Activated:Connect(function()
                click()
                if selectTab then selectTab(tab.id) end
        end)
        btn.MouseEnter:Connect(function()
                if currentTabId ~= tab.id then
                        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.55, BackgroundColor3 = T().cardHover }):Play()
                end
        end)
        btn.MouseLeave:Connect(function()
                if currentTabId ~= tab.id then
                        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 1 }):Play()
                end
        end)
end

local function refreshNav(anim)
        local dur = anim and 0.2 or 0
        for _, tab in ipairs(TABS) do
                local e = navRefs[tab.id]
                local active = (currentTabId == tab.id)
                local col = active and T().text or T().faint
                TweenService:Create(e.pill, TweenInfo.new(dur), {
                        BackgroundTransparency = active and 0 or 1,
                        BackgroundColor3 = T().cardHover,
                }):Play()
                for _, o in ipairs(e.parts) do
                        if o:IsA("UIStroke") then
                                TweenService:Create(o, TweenInfo.new(dur), { Color = col }):Play()
                        else
                                TweenService:Create(o, TweenInfo.new(dur), { TextColor3 = col, BackgroundColor3 = col }):Play()
                        end
                end
        end
end

--─────────────────── Центральная колонка (карточки) ──────────────────
-- страницы вкладок создаются ниже (pageFor) вместе со своими скроллами

--────────────────────── Правая колонка: панель ───────────────────────
local panel = mk("Frame", {
        BackgroundColor3 = T().panel,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BorderSizePixel = 0,
}, rightCol)
corner(panel, 16)
paint(panel, "BackgroundColor3", "panel")
mk("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, panel)

local panelTitle = label(panel, "", 12, FONT_BOLD, "text", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.fromOffset(0, 0),
})

local rowsHolder = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(0, 26) }, panel)
mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, rowsHolder)

--────────────────────── Правая колонка: темы ─────────────────────────
local applyTheme = nil -- присваивается ниже (замыкания выше ссылаются на неё)
local notify = nil -- присваивается ниже

local themesPanel = mk("Frame", {
        BackgroundColor3 = T().panel,
        Size = UDim2.new(1, 0, 0, 132),
        BorderSizePixel = 0,
        LayoutOrder = 2,
}, rightCol)
corner(themesPanel, 16)
paint(themesPanel, "BackgroundColor3", "panel")
mk("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }, rightCol)
mk("UIPadding", { PaddingTop = UDim.new(0, 12), PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }, themesPanel)

label(themesPanel, "Темы", 12, FONT_BOLD, "text", { Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 0) })
label(themesPanel, "Смените вашу тему", 10, FONT, "sub", { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.fromOffset(0, 18) })

local themeCardsRow = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 64), Position = UDim2.fromOffset(0, 38) }, themesPanel)
mk("UIListLayout", { Padding = UDim.new(0, 8), FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder }, themeCardsRow)

local themeCards = {}
local THEME_PREVIEWS = {
        ["Светлая"] = { bg = Color3.fromRGB(209, 211, 219), fg = Color3.fromRGB(58, 61, 70) },
        ["Тёмная"] = { bg = Color3.fromRGB(33, 34, 41), fg = Color3.fromRGB(233, 234, 240) },
        ["Системная"] = { bg = Color3.fromRGB(28, 29, 35), fg = Color3.fromRGB(152, 155, 165) },
}
for i, tname in ipairs({ "Светлая", "Тёмная", "Системная" }) do
        local prev = THEME_PREVIEWS[tname]
        local b = mk("TextButton", {
                Text = "",
                AutoButtonColor = false,
                Active = true,
                BackgroundColor3 = prev.bg,
                Size = UDim2.fromOffset(81, 64),
                LayoutOrder = i,
        }, themeCardsRow)
        corner(b, 12)
        local st = addStroke(b, 0.8, "stroke")
        local lb = mk("TextLabel", {
                BackgroundTransparency = 1,
                Text = tname,
                Font = FONT_MED,
                TextSize = 10,
                Size = UDim2.new(1, 0, 1, 0),
                TextColor3 = prev.fg,
        }, b)
        table.insert(themeCards, { name = tname, btn = b, stroke = st })
        b.Activated:Connect(function()
                click()
                applyTheme(tname, false)
                notify("Темы", "Тема изменена: " .. tname, "info")
        end)
end

local function updateThemeCards(anim)
        local dur = anim and 0.25 or 0
        for _, tc in ipairs(themeCards) do
                local sel = (themeName == tc.name)
                local col
                if sel then
                        col = isDark() and Color3.fromRGB(235, 236, 242) or Color3.fromRGB(28, 30, 38)
                else
                        col = T().stroke
                end
                TweenService:Create(tc.stroke, TweenInfo.new(dur), { Color = col, Thickness = sel and 1.8 or 0.8 }):Play()
        end
end

--──────────────────────── Смена темы (твин) ──────────────────────────
function applyTheme(name, instant)
        themeName = name
        S.theme = name
        local pal = T()
        local ti = TweenInfo.new(instant and 0 or 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        for _, e in ipairs(painted) do
                local target = isDark() and e.d or e.l
                if instant then
                        e.o[e.p] = target
                else
                        pcall(function()
                                TweenService:Create(e.o, ti, { [e.p] = target }):Play()
                        end)
                end
        end
        refreshNav(not instant)
        updateThemeCards(not instant)
end

--──────────────────────────── Уведомления ────────────────────────────
local notifyHolder = mk("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 48),
        Size = UDim2.new(0, 248, 1, -60),
}, root)
mk("UIListLayout", {
        Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
}, notifyHolder)

local notifyOrder = 0
local KIND_COLORS = {
        info = Color3.fromRGB(59, 130, 246),
        success = Color3.fromRGB(52, 199, 89),
        warn = Color3.fromRGB(255, 176, 32),
        error = Color3.fromRGB(255, 93, 93),
}

local function notifyImpl(title, text, kind, dur)
        kind = kind or "info"
        dur = dur or 3
        if not S.notifyOn and kind ~= "error" then return nil end
        if _G.__RockUISFX then pcall(_G.__RockUISFX, "Notify", kind) end
        notifyOrder = notifyOrder + 1
        local toast = mk("Frame", {
                BackgroundColor3 = T().panel,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = notifyOrder,
                BorderSizePixel = 0,
                ZIndex = 90,
        }, notifyHolder)
        corner(toast, 12)
        paint(toast, "BackgroundColor3", "panel")
        addStroke(toast, 1, "stroke")
        local bar = mk("Frame", {
                BackgroundColor3 = KIND_COLORS[kind] or KIND_COLORS.info,
                Size = UDim2.new(0, 3, 0, 30),
                Position = UDim2.fromOffset(10, 9),
        }, toast)
        corner(bar, 2)
        label(toast, title, 12, FONT_MED, "text", { Position = UDim2.fromOffset(22, 8), Size = UDim2.new(1, -32, 0, 14) })
        label(toast, text or "", 10, FONT, "sub", { Position = UDim2.fromOffset(22, 24), Size = UDim2.new(1, -32, 0, 30), TextWrapped = true })
        local sc = mk("UIScale", { Scale = 0.9 }, toast)
        TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        task.delay(dur, function()
                local tw = TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 })
                tw:Play()
                for _, d in ipairs(toast:GetDescendants()) do
                        if d:IsA("TextLabel") then
                                TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
                        elseif d:IsA("Frame") then
                                TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
                        elseif d:IsA("UIStroke") then
                                TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
                        end
                end
                task.wait(0.32)
                toast:Destroy()
        end)
        return toast
end

function notify(title, text, kind, dur)
        return notifyImpl(title, text, kind, dur)
end

--────────────────────── Всплывающие окна (popup) ─────────────────────
local currentPopup = nil
local function closePopup()
        if currentPopup then
                local p = currentPopup
                currentPopup = nil
                p:Destroy()
        end
end

UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if currentPopup and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                local m = UserInputService:GetMouseLocation()
                local p = currentPopup
                local pos, sz = p.AbsolutePosition, p.AbsoluteSize
                if m.X < pos.X or m.X > pos.X + sz.X or m.Y < pos.Y or m.Y > pos.Y + sz.Y then
                        closePopup()
                end
        end
end)

local function popupBase(anchor, w, h)
        local f = mk("Frame", { BackgroundColor3 = T().panel, BorderSizePixel = 0, ZIndex = 100 }, root)
        corner(f, 12)
        paint(f, "BackgroundColor3", "panel")
        addStroke(f, 1, "stroke")
        f.Size = UDim2.fromOffset(w, h)
        local rp = root.AbsolutePosition
        local bp = anchor.AbsolutePosition
        local x = bp.X - rp.X + anchor.AbsoluteSize.X - w
        local y = bp.Y - rp.Y + anchor.AbsoluteSize.Y + 8
        if y + h > root.AbsoluteSize.Y - 10 then y = bp.Y - rp.Y - h - 8 end
        if y < 10 then y = 10 end
        if x < 10 then x = 10 end
        if x + w > root.AbsoluteSize.X - 10 then x = root.AbsoluteSize.X - 10 - w end
        f.Position = UDim2.fromOffset(x, y)
        return f
end

--─────────────────────── Компоненты: контроль ────────────────────────
local ctrlRefs = {}
local pageFor, renderPanel, setVisible -- форвард-объявления
local applyVisuals, saveConfig, loadConfig, resetAll -- присваиваются ниже

local function fmtDeg(v)
        return math.floor(v + 0.5) .. "°"
end

local function fmtPct(v)
        return math.floor(v + 0.5) .. "%"
end

local function fmtNum(v)
        return tostring(math.floor(v + 0.5))
end

local function newToggle(parent, small)
        local w = small and 36 or 40
        local h = small and 20 or 22
        local btn = mk("TextButton", {
                Text = "",
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(w, h),
                BackgroundColor3 = T().inset,
        }, parent)
        corner(btn, h / 2)
        paint(btn, "BackgroundColor3", "inset")
        local knob = mk("Frame", {
                Size = UDim2.fromOffset(h - 4, h - 4),
                Position = UDim2.fromOffset(2, 2),
                BackgroundColor3 = T().thumb,
        }, btn)
        corner(knob, (h - 4) / 2)
        paint(knob, "BackgroundColor3", "thumb")
        local on = false
        local obj = {}
        local function render(anim)
                local dur = anim and 0.25 or 0
                TweenService:Create(btn, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        BackgroundColor3 = on and T().accent or T().inset,
                }):Play()
                TweenService:Create(knob, TweenInfo.new(dur, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                        Position = UDim2.fromOffset(on and (w - h + 2) or 2, 2),
                }):Play()
        end
        function obj.set(v, silent)
                local nv = v and true or false
                local changed = (nv ~= on)
                on = nv
                render(not silent)
                if changed and obj.on then obj.on(on) end
        end
        obj.get = function() return on end
        obj.btn = btn
        btn.Activated:Connect(function()
                click()
                obj.set(not on)
        end)
        return obj
end

local function newSlider(parent, w, min, max, def, fmt)
        fmt = fmt or fmtNum
        local zone = mk("TextButton", {
                Text = "",
                AutoButtonColor = false,
                Active = true,
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(w, 22),
        }, parent)
        local track = mk("Frame", {
                Size = UDim2.fromOffset(w, 6),
                Position = UDim2.new(0, 0, 0.5, -3),
                BackgroundColor3 = T().track,
        }, zone)
        corner(track, 3)
        paint(track, "BackgroundColor3", "track")
        local fill = mk("Frame", {
                Size = UDim2.fromOffset(w, 6),
                BackgroundColor3 = T().accent,
        }, track)
        corner(fill, 3)
        paint(fill, "BackgroundColor3", "accent")
        local knob = mk("Frame", {
                Size = UDim2.fromOffset(12, 12),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                BackgroundColor3 = T().thumb,
                ZIndex = 3,
        }, track)
        corner(knob, 6)
        paint(knob, "BackgroundColor3", "thumb")
        local tip = mk("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0, 0, 0, -8),
                Size = UDim2.fromOffset(48, 18),
                BackgroundColor3 = T().badge,
                Font = FONT_MED,
                TextSize = 10,
                Text = "",
                Visible = false,
                ZIndex = 5,
                TextColor3 = T().text,
        }, zone)
        corner(tip, 6)
        paint(tip, "BackgroundColor3", "badge")
        paint(tip, "TextColor3", "text")
        addStroke(tip, 1, "stroke")
        local value = def
        local obj = { zone = zone }
        local dragging = false
        local function render()
                local p = (value - min) / (max - min)
                p = math.clamp(p, 0, 1)
                fill.Size = UDim2.new(0, math.max(p * w, 8), 1, 0)
                knob.Position = UDim2.new(p, 0, 0.5, 0)
                tip.Position = UDim2.new(p, 0, 0, -8)
                tip.Text = fmt(value)
        end
        local function fromMouse()
                local m = UserInputService:GetMouseLocation()
                local ax = track.AbsolutePosition.X
                local p = math.clamp((m.X - ax) / w, 0, 1)
                value = min + (max - min) * p
                render()
                if obj.live then obj.live(value) end
        end
        zone.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        tip.Visible = true
                        fromMouse()
                end
        end)
        zone.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        if dragging then
                                dragging = false
                                tip.Visible = false
                                if obj.done then obj.done(value) end
                        end
                end
        end)
        UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        if dragging then
                                dragging = false
                                tip.Visible = false
                        end
                end
        end)
        UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        fromMouse()
                end
        end)
        function obj.set(v)
                value = math.clamp(v, min, max)
                render()
        end
        obj.get = function() return value end
        render()
        return obj
end

--──────────────── Открывашки всплывающих окон ────────────────────────
local function openValuePopup(anchor, title, min, max, get, set, fmt)
        closePopup()
        local f = popupBase(anchor, 212, 88)
        label(f, title, 11, FONT_MED, "text", { Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -80, 0, 14) })
        local valLabel = label(f, fmt(get()), 11, FONT_MED, "accent", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 10),
                Size = UDim2.fromOffset(60, 14),
                TextXAlignment = Enum.TextXAlignment.Right,
        })
        local s = newSlider(f, 188, min, max, get(), fmt)
        s.zone.Position = UDim2.fromOffset(12, 44)
        s.live = function(v)
                set(v)
                valLabel.Text = fmt(v)
        end
        currentPopup = f
end

local function openDropdownPopup(anchor, options, current, onPick)
        closePopup()
        local rowH = 30
        local h = math.min(#options, 6) * rowH + 12
        local f = popupBase(anchor, 190, h)
        local list = mk("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                CanvasSize = UDim2.new(0, 0, 0, #options * rowH),
                Size = UDim2.new(1, -8, 1, -8),
                Position = UDim2.fromOffset(4, 4),
        }, f)
        paint(list, "ScrollBarImageColor3", "track")
        for i, opt in ipairs(options) do
                local b = mk("TextButton", {
                        Text = "",
                        AutoButtonColor = false,
                        BackgroundColor3 = T().card,
                        BackgroundTransparency = 1,
                        Size = UDim2.new(1, -4, 0, rowH),
                        LayoutOrder = i,
                }, list)
                corner(b, 8)
                label(b, opt, 11, FONT, (opt == current) and "accent" or "text", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.new(0, 12, 0.5, 0),
                        Size = UDim2.new(1, -34, 0, 14),
                })
                if opt == current then
                        local dot = mk("Frame", {
                                AnchorPoint = Vector2.new(1, 0.5),
                                Position = UDim2.new(1, -12, 0.5, 0),
                                Size = UDim2.fromOffset(6, 6),
                                BackgroundColor3 = T().accent,
                        }, b)
                        corner(dot, 3)
                        paint(dot, "BackgroundColor3", "accent")
                end
                b.MouseEnter:Connect(function() b.BackgroundTransparency = 0.4 end)
                b.MouseLeave:Connect(function() b.BackgroundTransparency = 1 end)
                b.Activated:Connect(function()
                        click()
                        closePopup()
                        onPick(opt)
                end)
        end
        currentPopup = f
end

local function openKeyPopup(anchor, onKey)
        closePopup()
        local f = popupBase(anchor, 212, 66)
        label(f, "Нажмите клавишу…", 11, FONT_MED, "text", { Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 14) })
        label(f, "Esc — отмена", 10, FONT, "sub", { Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 12) })
        currentPopup = f
        local conn
        conn = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                        conn:Disconnect()
                        local k = input.KeyCode
                        if currentPopup == f then currentPopup = nil end
                        f:Destroy()
                        if k ~= Enum.KeyCode.Escape then
                                onKey(k.Name)
                        end
                end
        end)
        f.Destroying:Connect(function()
                pcall(function() conn:Disconnect() end)
        end)
end

local function openColorPopup(anchor, get, set)
        closePopup()
        local f = popupBase(anchor, 176, 172)
        local start = get()
        local col = Color3.fromRGB(start[1], start[2], start[3])
        local hh, ss, vv = Color3.toHSV(col)
        local sv = mk("Frame", {
                Size = UDim2.fromOffset(152, 104),
                Position = UDim2.fromOffset(12, 12),
                BorderSizePixel = 0,
                BackgroundColor3 = Color3.fromHSV(hh, 1, 1),
                Active = true,
        }, f)
        corner(sv, 8)
        local whiteL = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(255, 255, 255) }, sv)
        corner(whiteL, 8)
        mk("UIGradient", { Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(1, 1),
        }) }, whiteL)
        local blackL = mk("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(0, 0, 0) }, sv)
        corner(blackL, 8)
        mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(1, 0),
        }) }, blackL)
        local cursor = mk("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(10, 10),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                ZIndex = 5,
        }, sv)
        corner(cursor, 5)
        addStroke(cursor, 1.5, "stroke")
        local hue = mk("Frame", {
                Size = UDim2.fromOffset(152, 12),
                Position = UDim2.fromOffset(12, 128),
                BorderSizePixel = 0,
                Active = true,
        }, f)
        corner(hue, 6)
        mk("UIGradient", {
                Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
                }),
        }, hue)
        local hueCur = mk("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(8, 16),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                ZIndex = 5,
        }, hue)
        corner(hueCur, 4)
        addStroke(hueCur, 1.5, "stroke")
        cursor.Position = UDim2.new(ss, 0, 1 - vv, 0)
        hueCur.Position = UDim2.new(hh, 0, 0.5, 0)
        local function commit()
                col = Color3.fromHSV(hh, ss, vv)
                set({
                        math.floor(col.R * 255 + 0.5),
                        math.floor(col.G * 255 + 0.5),
                        math.floor(col.B * 255 + 0.5),
                })
        end
        local draggingFn = nil
        local function hookDrag(frame, fn)
                frame.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                                draggingFn = fn
                                fn()
                        end
                end)
        end
        UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        draggingFn = nil
                end
        end)
        UserInputService.InputChanged:Connect(function(input)
                if draggingFn and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        draggingFn()
                end
        end)
        local function svDrag()
                local m = UserInputService:GetMouseLocation()
                local p = sv.AbsolutePosition
                ss = math.clamp((m.X - p.X) / 152, 0, 1)
                vv = math.clamp(1 - (m.Y - p.Y) / 104, 0, 1)
                cursor.Position = UDim2.new(ss, 0, 1 - vv, 0)
                commit()
        end
        local function hueDrag()
                local m = UserInputService:GetMouseLocation()
                local p = hue.AbsolutePosition
                hh = math.clamp((m.X - p.X) / 152, 0, 1)
                hueCur.Position = UDim2.new(hh, 0, 0.5, 0)
                sv.BackgroundColor3 = Color3.fromHSV(hh, 1, 1)
                commit()
        end
        hookDrag(sv, svDrag)
        hookDrag(hue, hueDrag)
        currentPopup = f
end

--──────────────────── Привязка контролов к S ─────────────────────────
local function bindToggle(holder, spec)
        local tog = newToggle(holder, spec.small)
        tog.btn.AnchorPoint = Vector2.new(1, 0.5)
        tog.btn.Position = UDim2.new(1, 0, 0.5, 0)
        ctrlRefs[spec.key] = {
                set = function(v, silent)
                        S[spec.key] = (v and true or false)
                        tog.set(v, silent)
                        if (not silent) and spec.onSet then spec.onSet(S[spec.key]) end
                end,
                get = tog.get,
        }
        tog.set(S[spec.key], true)
        return ctrlRefs[spec.key]
end

local function bindSlider(holder, spec)
        local s = newSlider(holder, spec.w or 116, spec.min, spec.max, S[spec.key], spec.fmt)
        s.zone.AnchorPoint = Vector2.new(1, 0.5)
        s.zone.Position = UDim2.new(1, 0, 0.5, 0)
        s.live = function(v)
                S[spec.key] = v
                if spec.onLive then spec.onLive(v) end
        end
        ctrlRefs[spec.key] = {
                set = function(v, silent)
                        S[spec.key] = v
                        s.set(v)
                end,
                get = s.get,
        }
        return s
end

local function bindBadge(holder, spec)
        local b = mk("TextButton", {
                Text = spec.fmt(S[spec.key]),
                Font = FONT_MED,
                TextSize = 11,
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(spec.bw or 56, 24),
                BackgroundColor3 = T().badge,
                TextColor3 = T().text,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
        }, holder)
        corner(b, 8)
        paint(b, "TextColor3", "text")
        paint(b, "BackgroundColor3", "badge")
        ctrlRefs[spec.key] = {
                set = function(v, silent)
                        S[spec.key] = v
                        b.Text = spec.fmt(v)
                end,
                get = function() return S[spec.key] end,
        }
        b.Activated:Connect(function()
                click()
                openValuePopup(b, spec.ptitle or spec.title, spec.min, spec.max, function()
                        return S[spec.key]
                end, function(v)
                        ctrlRefs[spec.key].set(v)
                end, spec.fmt)
        end)
        return b
end

local function bindDropdown(holder, spec)
        local b = mk("TextButton", {
                Text = tostring(S[spec.key]),
                Font = FONT_MED,
                TextSize = 11,
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(spec.bw or 116, 24),
                BackgroundColor3 = T().badge,
                TextColor3 = T().text,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
        }, holder)
        corner(b, 8)
        paint(b, "TextColor3", "text")
        paint(b, "BackgroundColor3", "badge")
        ctrlRefs[spec.key] = {
                set = function(v, silent)
                        S[spec.key] = v
                        b.Text = tostring(v)
                        if (not silent) and spec.onSet then spec.onSet(v) end
                end,
                get = function() return S[spec.key] end,
        }
        b.Activated:Connect(function()
                click()
                openDropdownPopup(b, spec.options, S[spec.key], function(opt)
                        ctrlRefs[spec.key].set(opt)
                end)
        end)
        return b
end

local function bindKey(holder, spec)
        local b = mk("TextButton", {
                Text = S.menuKey,
                Font = FONT_MED,
                TextSize = 10,
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(96, 24),
                BackgroundColor3 = T().badge,
                TextColor3 = T().text,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
        }, holder)
        corner(b, 8)
        paint(b, "TextColor3", "text")
        paint(b, "BackgroundColor3", "badge")
        ctrlRefs.menuKey = {
                set = function(v, silent)
                        S.menuKey = v
                        b.Text = v
                end,
                get = function() return S.menuKey end,
        }
        b.Activated:Connect(function()
                click()
                openKeyPopup(b, function(name)
                        ctrlRefs.menuKey.set(name)
                        notify("Настройки", "Клавиша меню: " .. name, "success")
                end)
        end)
        return b
end

local function bindColor(holder, spec)
        local sw = mk("TextButton", {
                Text = "",
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(44, 24),
                BackgroundColor3 = Color3.fromRGB(S[spec.key][1], S[spec.key][2], S[spec.key][3]),
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
        }, holder)
        corner(sw, 8)
        addStroke(sw, 1, "stroke")
        ctrlRefs[spec.key] = {
                set = function(v, silent)
                        S[spec.key] = v
                        sw.BackgroundColor3 = Color3.fromRGB(v[1], v[2], v[3])
                end,
                get = function() return S[spec.key] end,
        }
        sw.Activated:Connect(function()
                click()
                openColorPopup(sw, ctrlRefs[spec.key].get, function(rgb)
                        ctrlRefs[spec.key].set(rgb)
                end)
        end)
        return sw
end

local function bindButton(holder, spec)
        local b = mk("TextButton", {
                Text = spec.label,
                Font = FONT_MED,
                TextSize = 11,
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(spec.bw or 84, 26),
                BackgroundColor3 = spec.accent and T().accent or T().badge,
                TextColor3 = T().thumb,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
        }, holder)
        corner(b, 8)
        if spec.accent then
                paint(b, "BackgroundColor3", "accent")
                paint(b, "TextColor3", "thumb")
        else
                paint(b, "BackgroundColor3", "badge")
                paint(b, "TextColor3", "text")
        end
        if spec.red then
                paint(b, "TextColor3", Color3.fromRGB(255, 122, 122), Color3.fromRGB(212, 74, 74))
        end
        b.Activated:Connect(function()
                click()
                spec.fn()
        end)
        return b
end

--────────────────────── Графика (Lighting) ───────────────────────────
local visInst = {}
local PRESET_LIST = { "Натуральный", "Золотой час", "Кинематик", "Мрачный", "Ночь" }
local TIME_LIST = { "Из игры", "Утро", "День", "Закат", "Ночь" }
local PRESETS = {
        ["Натуральный"] = { time = 13.5, bright = 2, bloom = 0.35, rays = 0.15, atmo = 0.3, sat = 0, contrast = 0 },
        ["Золотой час"] = { time = 17.6, bright = 2.2, bloom = 0.55, rays = 0.3, atmo = 0.42, sat = 0.05, contrast = 2, tint = Color3.fromRGB(255, 222, 185) },
        ["Кинематик"] = { time = 19.3, bright = 1.8, bloom = 0.7, rays = 0.25, atmo = 0.5, sat = -0.05, contrast = 8 },
        ["Мрачный"] = { time = 20.5, bright = 1.2, bloom = 0.25, rays = 0.05, atmo = 0.62, sat = -0.2, contrast = 5 },
        ["Ночь"] = { time = 0, bright = 1, bloom = 0.45, rays = 0, atmo = 0.75, sat = 0, contrast = 0, tint = Color3.fromRGB(198, 210, 255) },
}
local TIMES = { ["Из игры"] = nil, ["Утро"] = 8, ["День"] = 13, ["Закат"] = 18.4, ["Ночь"] = 0 }

local function removeVisuals()
        for _, inst in ipairs(visInst) do
                pcall(function() inst:Destroy() end)
        end
        visInst = {}
end

function applyVisuals()
        removeVisuals()
        if not S.visuals then return end
        local p = PRESETS[S.visualPreset] or PRESETS["Натуральный"]
        pcall(function()
                Lighting.Brightness = p.bright
                Lighting.EnvironmentDiffuseScale = 0.85
                Lighting.EnvironmentSpecularScale = 0.85
                Lighting.ExposureCompensation = 0.1
                table.insert(visInst, mk("BloomEffect", { Name = "RockUI_Bloom", Intensity = p.bloom, Size = 24, Threshold = 0.92 }, Lighting))
                table.insert(visInst, mk("SunRaysEffect", { Name = "RockUI_Rays", Intensity = p.rays }, Lighting))
                table.insert(visInst, mk("Atmosphere", { Name = "RockUI_Atmo", Density = p.atmo, Offset = 0.4, Glare = 0.2, Haze = 1.5 }, Lighting))
                table.insert(visInst, mk("ColorCorrectionEffect", { Name = "RockUI_CC", Saturation = p.sat, Contrast = p.contrast, TintColor = p.tint or Color3.fromRGB(255, 255, 255) }, Lighting))
                local tm = TIMES[S.timeMode]
                if tm ~= nil then
                        Lighting.ClockTime = tm
                else
                        Lighting.ClockTime = p.time
                end
        end)
end

--──────────────────────── Конфиги (файлы) ────────────────────────────
local CONFIG_PATH = "RockUI_Config.json"

function saveConfig()
        local ok = pcall(function()
                writefile(CONFIG_PATH, HttpService:JSONEncode(S))
        end)
        if ok then
                notify("Конфиги", "Конфиг сохранён", "success")
        else
                notify("Конфиги", "writefile недоступен в этом окружении", "error")
        end
end

function loadConfig(silent)
        local ok, data = pcall(function()
                return HttpService:JSONDecode(readfile(CONFIG_PATH))
        end)
        if ok and type(data) == "table" then
                for k, v in pairs(data) do
                        local c = ctrlRefs[k]
                        if c then
                                c.set(v, true)
                        elseif type(v) == "table" then
                                S[k] = copyTable(v)
                        else
                                S[k] = v
                        end
                end
                applyTheme(S.theme or "Тёмная", true)
                applyVisuals()
                applyOpacity()
                if not silent then notify("Конфиги", "Конфиг загружен", "success") end
        else
                if not silent then notify("Конфиги", "Конфиг не найден", "warn") end
        end
end

function resetAll()
        for k, dv in pairs(DEFAULTS) do
                local c = ctrlRefs[k]
                if c then
                        c.set(copyTable(dv), true)
                else
                        S[k] = copyTable(dv)
                end
        end
        applyTheme(S.theme, true)
        applyVisuals()
        applyOpacity()
        notify("Конфиги", "Настройки сброшены", "info")
end

--──────────────────────── Карточки центра ────────────────────────────
local function baseCard(page, spec, order)
        local featured = spec.featured
        local h = featured and 62 or (spec.sub and 54 or 44)
        local c = mk("Frame", {
                BackgroundColor3 = T().card,
                Size = UDim2.new(1, -2, 0, h),
                LayoutOrder = order,
                BorderSizePixel = 0,
        }, page)
        corner(c, 12)
        paint(c, "BackgroundColor3", "card")
        if featured then
                mk("UIGradient", {
                        Rotation = 100,
                        Color = ColorSequence.new(Color3.fromRGB(41, 98, 209), Color3.fromRGB(88, 146, 250)),
                }, c)
        end
        local cw = spec.cw or 130
        local tRole = featured and "thumb" or "text"
        local title = label(c, spec.title, featured and 13 or 12, featured and FONT_BOLD or FONT_MED, tRole, {
                Position = spec.sub and UDim2.fromOffset(0, 10) or UDim2.new(0, 0, 0.5, 0),
                AnchorPoint = spec.sub and Vector2.new(0, 0) or Vector2.new(0, 0.5),
                Size = UDim2.new(1, -cw - 14, 0, 14),
                TextTruncate = Enum.TextTruncate.AtEnd,
        })
        if spec.sub then
                label(c, spec.sub, 10, FONT, tRole, {
                        Position = UDim2.fromOffset(0, 30),
                        Size = UDim2.new(1, -cw - 14, 0, 12),
                        TextTruncate = Enum.TextTruncate.AtEnd,
                })
        end
        if not featured then
                c.MouseEnter:Connect(function()
                        TweenService:Create(c, TweenInfo.new(0.15), { BackgroundColor3 = T().cardHover }):Play()
                end)
                c.MouseLeave:Connect(function()
                        TweenService:Create(c, TweenInfo.new(0.15), { BackgroundColor3 = T().card }):Play()
                end)
        end
        local holder = mk("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(cw, h - 14),
        }, c)
        return c, holder
end

local function cardToggle(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindToggle(holder, { key = spec.key, small = spec.small, onSet = spec.onSet })
        return c
end

local function cardSlider(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindSlider(holder, spec)
        return c
end

local function cardBadge(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindBadge(holder, spec)
        return c
end

local function cardDropdown(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindDropdown(holder, spec)
        return c
end

local function cardKey(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindKey(holder, spec)
        return c
end

local function cardColor(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindColor(holder, spec)
        return c
end

local function cardButton(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        bindButton(holder, spec)
        return c
end

--────────────────── Строки правой панели ─────────────────────────────
local function panelRow(parent, spec, order)
        local r = mk("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 28),
                LayoutOrder = order,
        }, parent)
        label(r, spec.label, 11, FONT, "text", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, -160, 0, 14),
                TextTruncate = Enum.TextTruncate.AtEnd,
        })
        local holder = mk("Frame", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(152, 28),
        }, r)
        return holder
end

local PANELS = {}

function renderPanel(id)
        for _, ch in ipairs(rowsHolder:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
        end
        local data = PANELS[id] or { title = "", rows = {} }
        panelTitle.Text = data.title
        for i, spec in ipairs(data.rows) do
                if not (spec.key == "winOpacity" and not CANVAS_OK) then
                        local holder = panelRow(rowsHolder, spec, i)
                        if spec.t == "toggle" then
                                bindToggle(holder, { key = spec.key, small = true })
                        elseif spec.t == "slider" then
                                bindSlider(holder, spec)
                        elseif spec.t == "static" then
                                local b = mk("Frame", {
                                        BackgroundColor3 = T().badge,
                                        Size = UDim2.fromOffset(spec.bw or 128, 24),
                                        AnchorPoint = Vector2.new(1, 0.5),
                                        Position = UDim2.new(1, 0, 0.5, 0),
                                }, holder)
                                corner(b, 8)
                                paint(b, "BackgroundColor3", "badge")
                                local lb = label(b, spec.text, 9, FONT_MED, "text", {
                                        Size = UDim2.new(1, -10, 1, 0),
                                        Position = UDim2.fromOffset(5, 0),
                                        TextXAlignment = Enum.TextXAlignment.Center,
                                        TextTruncate = Enum.TextTruncate.AtEnd,
                                })
                                lb.TextSize = 9
                        end
                end
        end
end

local PAGE_BUILD = {}
local pages = {}
function pageFor(id)
        if pages[id] then return pages[id] end
        local pg
        if CANVAS_OK then
                pg = mk("CanvasGroup", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, 0), Visible = false }, mid)
        else
                pg = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 1, 0), Visible = false }, mid)
        end
        local sf = mk("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageTransparency = 0.3,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Size = UDim2.new(1, 0, 1, 0),
        }, pg)
        paint(sf, "ScrollBarImageColor3", "track")
        mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, sf)
        mk("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 10), PaddingRight = UDim.new(0, 4), PaddingLeft = UDim.new(0, 2) }, sf)
        pages[id] = pg
        -- Защита: вкладка никогда не остаётся пустой — при ошибке показываем текст
        local ok, err = pcall(PAGE_BUILD[id], sf)
        if not ok then
                local box = mk("Frame", {
                        BackgroundColor3 = Color3.fromRGB(60, 24, 28),
                        Size = UDim2.new(1, -2, 0, 84),
                        LayoutOrder = 9999,
                        BorderSizePixel = 0,
                }, sf)
                corner(box, 12)
                label(box, "Ошибка сборки вкладки: " .. tostring(err), 11, FONT_MED, "text", {
                        Position = UDim2.fromOffset(10, 8),
                        Size = UDim2.new(1, -20, 0, 60),
                        TextWrapped = true,
                })
                local retry = mk("TextButton", {
                        Text = "Повторить",
                        Font = FONT_BOLD,
                        TextSize = 11,
                        TextColor3 = Color3.fromRGB(235, 240, 245),
                        BackgroundColor3 = Color3.fromRGB(120, 44, 52),
                        Size = UDim2.fromOffset(96, 26),
                        Position = UDim2.fromOffset(10, 52),
                        AutoButtonColor = true,
                }, box)
                corner(retry, 8)
                retry.Activated:Connect(function()
                        pages[id] = nil
                        pg:Destroy()
                        selectTab(id)
                end)
        end
        return pg
end

function selectTab(id)
        if currentTabId == id and pages[id] and pages[id].Visible then return end
        currentTabId = id
        closePopup()
        refreshNav(true)
        for pid, pg in pairs(pages) do
                pg.Visible = (pid == id)
        end
        local pg = pageFor(id)
        pg.Visible = true
        if CANVAS_OK then
                pg.GroupTransparency = 1
                TweenService:Create(pg, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
        end
        renderPanel(id)
end

--─────────────────────── Кнопки окна ─────────────────────────────────
local expanded = true
btnExpand.Activated:Connect(function()
        click()
        expanded = not expanded
        rightCol.Visible = expanded
        local wTarget = expanded and 850 or 550
        TweenService:Create(root, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = UDim2.fromOffset(wTarget, 530),
        }):Play()
        if not expanded then
                notify("Интерфейс", "Правая панель скрыта", "info")
        end
end)

btnClose.Activated:Connect(function()
        click()
        setVisible(false)
end)

gearBtn.Activated:Connect(function()
        click()
        selectTab("settings")
end)

--─────────────────── Перетаскивание окна ─────────────────────────────
do
        local dragging = false
        local dragStart, startPos
        root.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        local m = UserInputService:GetMouseLocation()
                        local rp = root.AbsolutePosition
                        local inTop = m.Y <= rp.Y + 50
                        local inSide = m.X <= rp.X + 176
                        if not (inTop or inSide) then return end
                        local hitBtn = false
                        pcall(function()
                                local overs = gui:GetGuiObjectsAtPosition(m.X, m.Y)
                                for _, o in ipairs(overs) do
                                        if o:IsA("GuiButton") then hitBtn = true break end
                                end
                        end)
                        if hitBtn then return end
                        dragging = true
                        dragStart = m
                        startPos = root.Position
                end
        end)
        UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        local m = UserInputService:GetMouseLocation()
                        local dx = m.X - dragStart.X
                        local dy = m.Y - dragStart.Y
                        root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + dx, startPos.Y.Scale, startPos.Y.Offset + dy)
                end
        end)
        UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                end
        end)
end

--────────────────────── Показ / скрытие окна ─────────────────────────
local openFns = {}
function setVisible(v)
        if root.Visible == v then return end
        root.Visible = v
        closePopup()
        if v then
                if themeName == "Системная" then
                        applyTheme("Системная", false)
                end
                for _, fn in ipairs(openFns) do
                        pcall(fn)
                end
        end
end

UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        local ctrlHeld = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
        if input.KeyCode == Enum.KeyCode.K and ctrlHeld then
                setVisible(not root.Visible)
        elseif input.KeyCode.Name == S.menuKey then
                setVisible(not root.Visible)
        elseif input.KeyCode == Enum.KeyCode.RightShift and S.menuKey ~= "RightShift" then
                setVisible(not root.Visible)
        end
end)

--─────────────────────── Публичный API ───────────────────────────────
local UI = {}
function UI:Notify(title, text, kind, dur)
        return notify(title, text, kind, dur)
end
function UI:OnOpen(fn)
        table.insert(openFns, fn)
end
function UI:Show() setVisible(true) end
function UI:Hide() setVisible(false) end
function UI:Toggle() setVisible(not root.Visible) end
function UI:SetTheme(name) applyTheme(name, false) end
UI.Config = {
        Save = saveConfig,
        Load = function() loadConfig(false) end,
        Reset = resetAll,
}
UI.State = S
getgenv().RockUI = UI

-- Автозапуск и return UI перенесены в конец файла (после движков и страниц)
--[[═══════════════════════════════════════════════════════════════════
        RockUI v3.0 «Aether Edition» — часть A: ядро движка
        Функции перенесены из AetherZero VD Open SRC:
        SFX-звуки интерфейса, хоткеи функций + оверлей, фон окна (стили),
        общие утилиты (роли, пинг, ремоуты, баллистика).
═══════════════════════════════════════════════════════════════════]]

local RunService = game:GetService("RunService")
local PathfindingService = game:GetService("PathfindingService")
local StatsService = game:GetService("Stats")
local CollectionService = game:GetService("CollectionService")

local E = { buffs = {}, controllerPatches = {}, noclipRestore = {} }
E.genStats = {}

--────────────────────────── Общие утилиты ────────────────────────────
local function rgb(t)
        if type(t) == "table" then
                return Color3.fromRGB(t[1] or 255, t[2] or 255, t[3] or 255)
        end
        return Color3.fromRGB(255, 255, 255)
end
E.rgb = rgb

function E.round(v)
        return math.floor(v + 0.5)
end

function E.lchar()
        local c = LocalPlayer.Character
        if not c or not c.Parent then return nil, nil end
        return c, c:FindFirstChildOfClass("Humanoid")
end

function E.lroot()
        local c = E.lchar()
        local r = c and c:FindFirstChild("HumanoidRootPart")
        return r, c
end

function E.alive()
        local c, h = E.lchar()
        return c ~= nil and h ~= nil and h.Health > 0
end

function E.ping()
        local ok, v = pcall(function()
                return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
        end)
        if ok and type(v) == "number" then return v end
        return 80
end

-- Роль локального игрока: "Killer" / "Survivors" / nil
function E.myRole()
        local team = LocalPlayer.Team
        if team then
                local n = team.Name:lower()
                if n:find("killer") or n:find("убийц") then return "Killer" end
                if n:find("surviv") or n:find("выжив") then return "Survivors" end
        end
        local c = E.lchar()
        if c then
                if c.Parent and c.Parent.Name:lower():find("killer") then return "Killer" end
                local names = { "Survivors", "Survivor", "Killers", "Killer" }
                if c.Parent and table.find(names, c.Parent.Name) then
                        return c.Parent.Name:lower():find("killer") and "Killer" or "Survivors"
                end
        end
        return nil
end

-- Роль произвольного игрока по команде/персонажу
function E.roleOf(plr)
        local team = plr.Team
        if team then
                local n = team.Name:lower()
                if n:find("killer") or n:find("убийц") then return "Killer" end
                if n:find("surviv") or n:find("выжив") then return "Survivors" end
        end
        local char = plr.Character
        if char then
                local pn = char.Parent and char.Parent.Name:lower() or ""
                if pn:find("killer") or char:FindFirstChild("StunEvent") then return "Killer" end
                if pn:find("surviv") then return "Survivors" end
                if char.Name:lower():find("killer") then return "Killer" end
                if char.Name:lower():find("surviv") then return "Survivors" end
        end
        return nil
end

function E.isSCP(char)
        if not char then return false end
        local v = char:GetAttribute("Cured")
        return v == 3 or v == "3"
end

-- Атрибут или Value-объект (Knocked / IsHooked / HookedProgress …)
function E.readValue(obj, name)
        if not obj then return nil end
        local v = obj:GetAttribute(name)
        if v ~= nil then return v end
        local ch = obj:FindFirstChild(name)
        if ch and ch:IsA("ValueBase") then return ch.Value end
        return nil
end

function E.truthy(v)
        return v == true or v == 1 or (type(v) == "string" and v:lower() == "true")
end

-- Разрешение ремоута по цепочке имён: E.remote("Remotes","Generator","RepairEvent")
function E.remote(...)
        local ok, rs = pcall(function() return game:GetService("ReplicatedStorage") end)
        if not ok or not rs then return nil end
        local cur = rs
        for i = 1, select("#", ...) do
                local name = select(i, ...)
                if type(cur) ~= "Instance" then return nil end
                cur = cur:FindFirstChild(name)
                if not cur then return nil end
        end
        return cur
end

-- ГАЙД по ремоутам игры (найдены в AetherZero):
--  Generator.RepairEvent:FireServer(point, true/false, nil, GUID, char)
--  Items["Parrying Dagger"].parry / parryResult
--  Items["Twist of Fate"].Fire(gun, direction)
--  Killers.Veil.SpearThrow / SpearState
--  Killers.SlowAttack, Pallet.PalletDropEvent, Carry.SelfUnHookEvent
--  Window.VaultEvent(part, fast) / VaultCompleteEvent

local GUID = HttpService:GenerateGUID(false)
E.GUID = GUID

--───────────────────────── SFX интерфейса ────────────────────────────
-- Звуки перенесены из AetherZero SFXManager (кулдауны + питч-джиттер)
do
        local assets = {
                Click = "rbxassetid://82845990304289",
                Open = "rbxassetid://70452176150315",
                Toggle = "rbxassetid://9119713951",
                Notify = "rbxassetid://70452176150315",
                Select = "rbxassetid://82845990304289",
        }
        local cds = { Click = 0.035, Toggle = 0.055, Open = 0.07, Notify = 0.1, Select = 0.045 }
        local pool, last = {}, {}
        for i = 1, 4 do
                local snd = Instance.new("Sound")
                snd.Name = "RockUISound"
                snd.Volume = 0.4
                snd.Parent = SoundService
                pool[i] = snd
        end
        _G.__RockUISFX = function(name, kind)
                if name == "Notify" then
                        if not S.notifyOn then return end
                elseif not S.clickSounds then
                        return
                end
                local now = os.clock()
                if last[name] and now - last[name] < (cds[name] or 0.05) then return end
                last[name] = now
                local id = assets[name] or assets.Click
                local speed = 1 + (math.random() - 0.5) * 0.04
                if name == "Notify" then
                        speed = (kind == "error" and 0.92) or (kind == "warn" and 0.98) or 1.08
                end
                for _, snd in ipairs(pool) do
                        if not snd.IsPlaying then
                                snd.SoundId = id
                                snd.Volume = math.clamp((S.sfxVolume or 30) / 100 * 0.7, 0.02, 1)
                                snd.PlaybackSpeed = math.clamp(speed, 0.6, 1.6)
                                snd:Play()
                                return
                        end
                end
        end
end

--────────────── Хоткеи функций + оверлей (как в AetherZero) ──────────
E.Hotkeys = {}
function E.registerHotkey(def)
        -- def = { key = "keyESP" (ключ в S), name = "ESP", toggle = fn, active = fn }
        for _, hk in ipairs(E.Hotkeys) do
                if hk.key == def.key then return end
        end
        table.insert(E.Hotkeys, def)
end

-- Русские подписи клавиш
local KEY_LABELS = {
        MB1 = "ЛКМ", MB2 = "ПКМ", MB3 = "СКМ", None = "Нет",
        LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl",
        RightControl = "RCtrl", Space = "Пробел", Backquote = "~",
        Minus = "-", Equals = "=", LeftAlt = "LAlt", RightAlt = "RAlt",
        CapsLock = "Caps",
}
function E.keyLabel(key)
        if type(key) ~= "string" or key == "" then return "Нет" end
        return KEY_LABELS[key] or key
end

-- Диспетчер: нажатие клавиши функции
do
        local debounce = {}
        UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                local name = nil
                local t = input.UserInputType
                if t == Enum.UserInputType.Keyboard then
                        name = input.KeyCode.Name
                elseif t == Enum.UserInputType.MouseButton1 then
                        name = "MB1"
                elseif t == Enum.UserInputType.MouseButton2 then
                        name = "MB2"
                elseif t == Enum.UserInputType.MouseButton3 then
                        name = "MB3"
                end
                if not name or name == "Unknown" or name == "Escape" then return end
                for _, hk in ipairs(E.Hotkeys) do
                        if S[hk.key] == name then
                                local now = os.clock()
                                if not debounce[hk.key] or now - debounce[hk.key] > 0.15 then
                                        debounce[hk.key] = now
                                        pcall(hk.toggle)
                                end
                        end
                end
        end)
end

-- Оверлей хоткеев (перетаскиваемая панель, видна при скрытом меню)
do
        local ovGui = mk("ScreenGui", {
                Name = "RockUI_Hotkeys",
                ResetOnSpawn = false,
                IgnoreGuiInset = true,
                DisplayOrder = 900,
        }, guiParent)
        local panel = mk("Frame", {
                BackgroundColor3 = T().panel,
                Position = UDim2.fromOffset(14, 120),
                Size = UDim2.fromOffset(172, 30),
                BorderSizePixel = 0,
                Active = true,
                Draggable = false,
        }, ovGui)
        corner(panel, 10)
        paint(panel, "BackgroundColor3", "panel")
        addStroke(panel, 1, "stroke")
        local ttl = label(panel, "ХОТКЕИ", 10, FONT_BOLD, "faint", {
                Position = UDim2.fromOffset(12, 6),
                Size = UDim2.new(1, -24, 0, 14),
        })
        local list = mk("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 0) }, panel)
        mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)
        mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8) }, list)
        local dragData = { on = false, start = nil, pos = nil }
        ttl.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragData.on = true
                        dragData.start = inp.Position
                        dragData.pos = panel.Position
                end
        end)
        UserInputService.InputChanged:Connect(function(inp)
                if dragData.on and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                        local d = inp.Position - dragData.start
                        panel.Position = UDim2.new(dragData.pos.X.Scale, dragData.pos.X.Offset + d.X, dragData.pos.Y.Scale, dragData.pos.Y.Offset + d.Y)
                end
        end)
        UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        dragData.on = false
                end
        end)

        local rows = {}
        local function refresh()
                for _, r in ipairs(rows) do r:Destroy() end
                rows = {}
                local o = 1
                for _, hk in ipairs(E.Hotkeys) do
                        local key = S[hk.key]
                        if key and key ~= "None" then
                                local row = mk("Frame", {
                                        BackgroundTransparency = 1,
                                        Size = UDim2.new(1, 0, 0, 18),
                                        LayoutOrder = o,
                                }, list)
                                local active = false
                                if hk.active then active = hk.active() == true end
                                if active then
                                        local bg = mk("Frame", {
                                                BackgroundColor3 = T().accent,
                                                BackgroundTransparency = 0.85,
                                                Size = UDim2.new(1, 0, 1, 0),
                                                BorderSizePixel = 0,
                                        }, row)
                                        corner(bg, 6)
                                end
                                label(row, hk.name, 10, FONT_MED, active and "accent" or "text", {
                                        Size = UDim2.new(1, -46, 1, 0),
                                })
                                label(row, E.keyLabel(key), 10, FONT_BOLD, active and "accent" or "faint", {
                                        AnchorPoint = Vector2.new(1, 0),
                                        Position = UDim2.new(1, 0, 0, 0),
                                        Size = UDim2.fromOffset(42, 18),
                                        TextXAlignment = Enum.TextXAlignment.Right,
                                })
                                table.insert(rows, row)
                                o = o + 1
                        end
                end
                local n = #rows
                panel.Size = UDim2.fromOffset(172, 30 + n * 20)
                ovGui.Enabled = S.hotkeyOverlay and n > 0 and not root.Visible and root.Parent ~= nil
        end
        E.refreshHotkeyOverlay = refresh
        task.spawn(function()
                while ovGui.Parent do
                        pcall(refresh)
                        task.wait(0.4)
                end
        end)
end

--──────────────── Фон окна: стили полос (из AetherZero) ──────────────
do
        local holder = mk("Frame", {
                Name = "RockUI_Backdrop",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                ZIndex = 0,
                ClipsDescendants = true,
        }, root)
        local specs = {
                ["Пинстрип"] = { Gap = 14, Width = 2, Rot = 45, every = 3 },
                ["Диагональ"] = { Gap = 22, Width = 7, Rot = 45, every = 1 },
                ["Точки"] = { Kind = "dots", Gap = 40, Size = 5 },
                ["Сканлайнии"] = { Kind = "scan", Gap = 7, Width = 1 },
                ["Дождь"] = { Kind = "rain", Gap = 26, Width = 2 },
        }
        local bars = {}
        local mover = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 220, 1, 220), Position = UDim2.fromOffset(-110, -110) }, holder)
        local motionTween = nil
        local builtStyle, builtAlpha, builtThemeKey = nil, nil, nil

        local function alpha()
                return math.clamp((S.backdropIntensity or 25) / 100, 0, 1)
        end

        local function bar(x, y, w, h, rot, transparency)
                local f = mk("Frame", {
                        Position = UDim2.fromOffset(x, y),
                        Size = UDim2.fromOffset(w, h),
                        Rotation = rot or 0,
                        BackgroundColor3 = T().accent,
                        BackgroundTransparency = transparency,
                        BorderSizePixel = 0,
                        AnchorPoint = Vector2.new(0.5, 0.5),
                }, mover)
                corner(f, math.max(1, math.floor(math.min(w, h) / 2)))
                return f
        end

        local function build()
                for _, b in ipairs(bars) do b:Destroy() end
                bars = {}
                local spec = specs[S.backdropStyle]
                if not spec or not T then return end
                local a = alpha()
                local tAccent = 1 - math.clamp(a * 0.55, 0.02, 0.9)
                local tSoft = 1 - math.clamp(a * 0.3, 0.01, 0.95)
                local W, H = 850, 530
                if spec.Kind == "dots" then
                        local ix, iy = 0, 0
                        local y = 20
                        while y < H + 40 do
                                local x = 20 + ((iy % 2 == 1) and spec.Gap / 2 or 0)
                                while x < W + 40 do
                                        bar(x, y, spec.Size, spec.Size, 0, (ix + iy) % 2 == 0 and tAccent or tSoft)
                                        x = x + spec.Gap
                                        ix = ix + 1
                                end
                                y = y + spec.Gap
                                iy = iy + 1
                        end
                elseif spec.Kind == "scan" then
                        local y = 4
                        while y < H + 40 do
                                bar(W / 2, y, W + 200, spec.Width, 0, tAccent)
                                y = y + spec.Gap
                        end
                elseif spec.Kind == "rain" then
                        local rng = Random.new(1337)
                        local x = 12
                        while x < W + 60 do
                                local len = rng:NextNumber(26, 90)
                                local f = bar(x, rng:NextNumber(-20, H), spec.Width, len, 0, rng:NextNumber(0, 1) < 0.3 and tAccent or tSoft)
                                local g = mk("UIGradient", {
                                        Rotation = 90,
                                        Transparency = NumberSequence.new({
                                                NumberSequenceKeypoint.new(0, 1),
                                                NumberSequenceKeypoint.new(1, 0),
                                        }),
                                }, f)
                                table.insert(bars, g)
                                x = x + spec.Gap
                        end
                else
                        local span = W + H + 200
                        local x = -span / 2
                        local i = 0
                        while x < span / 2 do
                                local soft = (spec.every > 1) and (i % spec.every ~= 0)
                                bar(x, 0, spec.Width, span, spec.Rot, soft and tSoft or tAccent)
                                x = x + spec.Gap
                                i = i + 1
                        end
                end
                builtStyle = S.backdropStyle
                builtAlpha = S.backdropIntensity
                builtThemeKey = tostring(T().accent.Color)
        end

        local function startMotion()
                if motionTween then motionTween:Cancel() motionTween = nil end
                if not (S.backdropMotion and S.animOn and S.backdropStyle ~= "Чистый") then return end
                local spec = specs[S.backdropStyle]
                local step = (spec and (spec.Gap or 26)) or 26
                local dir = (spec and spec.Kind == "scan") and Vector2.new(0, step) or Vector2.new(step, step)
                local dur = math.max(0.8, step / 18)
                motionTween = TweenService:Create(mover, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
                        Position = UDim2.fromOffset(-110 - dir.X, -110 - dir.Y),
                })
                motionTween.Completed:Connect(function()
                        mover.Position = UDim2.fromOffset(-110, -110)
                        if S.backdropMotion and S.animOn and S.backdropStyle ~= "Чистый" then
                                task.wait(0.05)
                                startMotion()
                        end
                end)
                motionTween:Play()
        end

        function E.applyBackdrop()
                local want = S.backdropStyle
                if want == builtStyle and want ~= "Чистый" and builtAlpha == S.backdropIntensity and builtThemeKey == tostring(T().accent.Color) then
                        startMotion()
                        return
                end
                holder.Visible = (want ~= "Чистый")
                mover.Visible = holder.Visible
                if want ~= "Чистый" then
                        build()
                end
                startMotion()
        end
end

--[[═══════════════════════════════════════════════════════════════════
        Часть B: движок ESP (перенос A0ESP: Highlight + Billboard)
        • игроки: роли, состояния (здоров/ранен/нокнут/крюк), хуки
        • карта: генераторы (прогресс/ETA/тревога), крюки, доски, окна,
          выходы, кровь, SCP, капканы, тыквы — по тегам/именам из A0
        • трейсеры (Drawing или повёрнутые фреймы), дистанционное затухание
        • радар-миникарта (камера-относительная проекция)
═══════════════════════════════════════════════════════════════════]]

do
        local HAS_DRAWING = false
        pcall(function()
                HAS_DRAWING = (Drawing ~= nil)
        end)

        local bbParent = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if not bbParent then bbParent = guiParent end
        local hlParent = workspace

        local plrESP = {}          -- [player] = данные
        local botESP = {}          -- [model] = данные
        local mapESP = { Generators = {}, Hooks = {}, Pallets = {}, Vaults = {}, Gates = {}, Blood = {}, SCPs = {}, Traps = {}, Pumpkins = {} }
        local mapCfg = nil
        local genStats = E.genStats
        local lastPlayersUpdate = 0
        local mapOrder = { "Generators", "Hooks", "Pallets", "Vaults", "Gates", "Blood", "SCPs", "Traps", "Pumpkins" }
        local mapIndex = 1
        local lastScan = 0
        local espColorCache = {}

        E.mapObjects = mapESP

        local function espColor(key)
                local cached = espColorCache[key]
                if cached then return cached end
                local c = rgb(S["espColor" .. key] or { 255, 255, 255 })
                espColorCache[key] = c
                return c
        end

        task.spawn(function()
                while true do
                        task.wait(1)
                        espColorCache = {}
                end
        end)

        --────────────────────── Аналитика генераторов ────────────────────
        function E.genProgress(gen)
                local v = E.readValue(gen, "RepairProgress")
                if v == nil then
                        local c = gen:FindFirstChild("RepairProgress")
                        if c then v = c.Value end
                end
                local n = tonumber(v)
                if n then return math.clamp(E.round(n), 0, 100) end
                return nil
        end

        function E.genRegressing(gen)
                if E.truthy(E.readValue(gen, "Regressing")) then return true end
                local hit = gen:FindFirstChild("HitBox") or gen:FindFirstChild("Hitbox") or gen:FindFirstChild("Engine") or gen.PrimaryPart
                if hit and E.truthy(E.readValue(hit, "Regressing")) then return true end
                return false
        end

        function E.genCompleted(gen)
                local v = E.readValue(gen, "Completed")
                return E.truthy(v)
        end

        function E.updateGenAnalytics(gens)
                local now = os.clock()
                local threshold = S.espGenAlertAt or 90
                for _, gen in ipairs(gens) do
                        if gen and gen.Parent and not E.genCompleted(gen) then
                                local prog = E.genProgress(gen)
                                if prog then
                                        local st = genStats[gen]
                                        if not st then
                                                genStats[gen] = { lastP = prog, lastT = now, hist = {}, speed = 0, eta = nil, etaTxt = "", alerted = prog >= threshold }
                                        else
                                                local dt = now - st.lastT
                                                if dt >= 0.75 then
                                                        local delta = prog - st.lastP
                                                        local rate = 0
                                                        if delta ~= 0 then
                                                                rate = delta / dt
                                                        elseif E.genRegressing(gen) then
                                                                rate = -0.5
                                                        end
                                                        table.insert(st.hist, rate)
                                                        if #st.hist > 5 then table.remove(st.hist, 1) end
                                                        local sum = 0
                                                        for _, r in ipairs(st.hist) do sum = sum + r end
                                                        local avg = sum / #st.hist
                                                        local sm = st.speed + (avg - st.speed) * 0.25
                                                        if math.abs(sm) < 0.05 then sm = 0 end
                                                        if sm > 0.1 then
                                                                local need = math.max(0, (100 - prog) / sm)
                                                                st.eta = (st.eta or need) + (need - (st.eta or need)) * 0.2
                                                                if st.eta < 60 then
                                                                        st.etaTxt = string.format("%dс", math.ceil(st.eta))
                                                                else
                                                                        st.etaTxt = string.format("%dм %02dс", math.floor(st.eta / 60), math.ceil(st.eta % 60))
                                                                end
                                                        else
                                                                st.eta = nil
                                                                st.etaTxt = ""
                                                        end
                                                        st.speed = sm
                                                        st.lastP = prog
                                                        st.lastT = now
                                                end
                                        end
                                end
                        else
                                genStats[gen] = nil
                        end
                end
        end

        --────────────────── Создание/удаление ESP игроков ────────────────
        local function espTextSize()
                return math.clamp(S.espTextSize or 12, 8, 20)
        end

        local function espBillboardSize(style, mapMode)
                if style == "Компакт" then return mapMode and 110 or 150, mapMode and 18 or 22 end
                if style == "Мини" then return 110, 18 end
                if style == "Аура" then return 1, 1 end
                return mapMode and 130 or 180, mapMode and 26 or 50
        end

        local function createEntry(store, key)
                if store[key] then return store[key] end
                local hl = Instance.new("Highlight")
                hl.FillTransparency = math.clamp((S.espFillT or 60) / 100, 0, 1)
                hl.OutlineTransparency = math.clamp((S.espOutlineT or 10) / 100, 0, 1)
                hl.Enabled = false
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = hlParent
                local bb = Instance.new("BillboardGui")
                bb.AlwaysOnTop = true
                bb.StudsOffset = Vector3.new(0, 3.5, 0)
                bb.Enabled = false
                bb.Parent = bbParent
                local cont = Instance.new("Frame")
                cont.Name = "Container"
                cont.BackgroundTransparency = 1
                cont.BorderSizePixel = 0
                cont.Size = UDim2.fromScale(1, 1)
                cont.Parent = bb
                local nameL = Instance.new("TextLabel")
                nameL.BackgroundTransparency = 1
                nameL.Font = Enum.Font.GothamBold
                nameL.TextStrokeColor3 = Color3.new(0, 0, 0)
                nameL.TextStrokeTransparency = 0.4
                nameL.Parent = cont
                local infoL = Instance.new("TextLabel")
                infoL.BackgroundTransparency = 1
                infoL.Font = Enum.Font.Gotham
                infoL.TextStrokeColor3 = Color3.new(0, 0, 0)
                infoL.TextStrokeTransparency = 0.5
                infoL.Parent = cont
                local entry = { hl = hl, bb = bb, cont = cont, name = nameL, info = infoL,
                        adornee = nil, auraOn = nil, bbOn = nil, lastText = nil, fade = nil, tracer = nil }
                store[key] = entry
                return entry
        end

        local function destroyEntry(store, key)
                local e = store[key]
                if e then
                        pcall(function() e.hl:Destroy() end)
                        pcall(function() e.bb:Destroy() end)
                        if e.tracer then
                                pcall(function()
                                        if type(e.tracer) == "table" then
                                                for _, d in pairs(e.tracer) do
                                                        if d.Remove then d:Remove() else d:Destroy() end
                                                end
                                        else
                                                e.tracer:Destroy()
                                        end
                                end)
                        end
                        store[key] = nil
                end
        end

        -- Трейсер: Drawing.Line если доступен, иначе повёрнутый фрейм
        local tracerGui = nil
        local function ensureTracerGui()
                if tracerGui and tracerGui.Parent then return tracerGui end
                tracerGui = Instance.new("ScreenGui")
                tracerGui.Name = "RockUI_Tracers"
                tracerGui.ResetOnSpawn = false
                tracerGui.IgnoreGuiInset = true
                tracerGui.DisplayOrder = 800
                tracerGui.Parent = bbParent
                return tracerGui
        end

        local function makeTracer()
                if HAS_DRAWING then
                        local ok, line = pcall(function() return Drawing.new("Line") end)
                        if ok and line then
                                line.Thickness = 1.5
                                line.Visible = false
                                return { line = line, drawing = true }
                        end
                end
                local g = ensureTracerGui()
                local f = Instance.new("Frame")
                f.BorderSizePixel = 0
                f.BackgroundColor3 = Color3.new(1, 1, 1)
                f.AnchorPoint = Vector2.new(0.5, 0.5)
                f.Visible = false
                f.Parent = g
                return { frame = f, drawing = false }
        end

        local function killTracer(tr)
                if not tr then return end
                pcall(function()
                        if tr.drawing and tr.line then tr.line:Remove()
                        elseif tr.frame then tr.frame:Destroy() end
                end)
        end

        local function drawTracer(tr, origin, target, color, alpha)
                if not tr then return end
                if tr.drawing and tr.line then
                        local l = tr.line
                        l.Color = color
                        l.Transparency = math.clamp(alpha, 0, 1)
                        l.Visible = alpha > 0.02
                        if l.Visible then
                                l.From = origin
                                l.To = target
                        end
                elseif tr.frame then
                        local f = tr.frame
                        local delta = target - origin
                        local len = delta.Magnitude
                        if len < 2 or alpha <= 0.02 then
                                f.Visible = false
                                return
                        end
                        f.Visible = true
                        f.Size = UDim2.fromOffset(len, 1.5)
                        f.Position = UDim2.fromOffset((origin.X + target.X) / 2, (origin.Y + target.Y) / 2)
                        f.Rotation = math.deg(math.atan2(delta.Y, delta.X))
                        f.BackgroundColor3 = color
                        f.BackgroundTransparency = math.clamp(1 - alpha, 0, 1)
                end
        end

        --────────────────── Состояния и подписи игроков ──────────────────
        local hookWatch = {}

        local function playerState(plr, char)
                local knocked = E.truthy(E.readValue(char, "Knocked"))
                local hooked = E.truthy(E.readValue(char, "IsHooked"))
                if not hooked then
                        local hp = tonumber(E.readValue(char, "HookedProgress") or E.readValue(plr, "HookedProgress"))
                        if hp then
                                local w = hookWatch[plr]
                                if not w then
                                        w = { last = hp, t = 0 }
                                        hookWatch[plr] = w
                                end
                                if w.last ~= hp then w.t = os.clock() end
                                w.last = hp
                                if os.clock() - w.t < 2 then hooked = true end
                        end
                end
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local health, maxHealth = 100, 100
                if hum then health, maxHealth = hum.Health, math.max(hum.MaxHealth, 1) end
                local hooks = tonumber(E.readValue(char, "HookCount")) or 0
                if hooks == 0 then
                        local ws = workspace:FindFirstChild(plr.Name)
                        if ws then hooks = tonumber(E.readValue(ws, "HookCount")) or hooks end
                end
                return knocked, hooked, health, maxHealth, hooks
        end

        local function fadeAlpha(dist)
                if not S.espFade then return 1 end
                local start = S.espFadeStart or 60
                local maxD = S.espFadeMax or 220
                if dist >= maxD then return 0 end
                if dist > start then
                        return 1 - ((dist - start) / math.max(maxD - start, 1))
                end
                return 1
        end

        --───────────────────────── Игроки + боты ─────────────────────────
        local function styleLabel(state, dist, hooks, isKiller)
                local parts = {}
                if S.espDistance then
                        table.insert(parts, tostring(E.round(dist)) .. "м")
                end
                if S.espHealth and not isKiller then
                        if state == "hooked" then table.insert(parts, "На крюке")
                        elseif state == "knocked" then table.insert(parts, "Нокнут")
                        elseif state == "injured" then table.insert(parts, "Ранен")
                        else table.insert(parts, "Здоров") end
                end
                if S.espHooks and not isKiller and hooks > 0 then
                        table.insert(parts, "Крюки: " .. hooks)
                end
                return table.concat(parts, " · ")
        end

        local function applyEntry(e, adorneeChar, adorneeRoot, color, aura, textName, textInfo, alpha, style)
                if e.adornee ~= adorneeChar then
                        e.hl.Adornee = adorneeChar
                        e.bb.Adornee = adorneeRoot
                        e.adornee = adorneeChar
                end
                local fillT = math.clamp((S.espFillT or 60) / 100, 0, 1)
                local outT = math.clamp((S.espOutlineT or 10) / 100, 0, 1)
                e.hl.FillColor = color
                e.hl.OutlineColor = color
                e.hl.FillTransparency = 1 - ((1 - fillT) * alpha)
                e.hl.OutlineTransparency = 1 - ((1 - outT) * alpha)
                e.hl.Enabled = aura and alpha > 0.005
                local ts = espTextSize()
                local bw, bh = espBillboardSize(style, false)
                if style == "Аура" or alpha <= 0.005 or textName == "" then
                        e.bb.Enabled = false
                        e.bbOn = false
                        return
                end
                if e.bb.Size ~= UDim2.fromOffset(bw, bh) then
                        e.bb.Size = UDim2.fromOffset(bw, bh)
                end
                e.bb.StudsOffset = Vector3.new(0, 3.5, 0)
                e.cont.Size = UDim2.fromScale(1, 1)
                local fullName = textName
                local info = textInfo
                if style == "Компакт" or style == "Мини" then
                        fullName = textName
                        info = textInfo
                        e.name.Position = UDim2.new(0.5, 0, 0, 0)
                        e.name.Size = UDim2.new(1, 0, 0.5, 0)
                        e.info.Position = UDim2.new(0.5, 0, 0.5, 0)
                        e.info.Size = UDim2.new(1, 0, 0.5, 0)
                else
                        e.name.Position = UDim2.new(0, 8, 0, 6)
                        e.name.Size = UDim2.new(1, -16, 0, ts + 2)
                        e.info.Position = UDim2.new(0, 8, 0, ts + 10)
                        e.info.Size = UDim2.new(1, -16, 0, ts + 2)
                end
                e.name.TextSize = ts
                e.info.TextSize = math.max(ts - 1, 8)
                e.name.TextColor3 = color
                e.info.TextColor3 = (style == "Компакт" or style == "Мини") and color or Color3.fromRGB(220, 220, 220)
                local txt = fullName
                if info ~= "" and (style ~= "Компакт" and style ~= "Мини") then
                        txt = fullName
                elseif info ~= "" then
                        txt = fullName .. "  " .. info
                end
                if e.lastText ~= txt or e.name.Text ~= fullName then
                        e.name.Text = fullName
                        e.info.Text = info
                        e.lastText = txt
                end
                e.bb.Enabled = true
        end

        local function disableEntry(e)
                if e.auraOn ~= false then e.hl.Enabled = false e.auraOn = false end
                if e.bbOn ~= false then e.bb.Enabled = false e.bbOn = false end
                if e.tracer then drawTracer(e.tracer, Vector2.new(), Vector2.new(), Color3.new(), 0) end
                e.adornee = nil
        end

        local function updateTargets()
                local cam = workspace.CurrentCamera
                if not cam then return end
                local root, _ = E.lroot()
                local myPos = root and root.Position or nil
                local hidden = not S.esp or not (S.espKiller or S.espSurvivor or S.espMe or S.espBots)
                -- игроки
                for _, plr in ipairs(Players:GetPlayers()) do
                        local e = plrESP[plr]
                        if hidden then
                                if e then disableEntry(e) end
                        else
                                local char = plr.Character
                                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                                local isMe = (plr == LocalPlayer)
                                if not e then
                                        e = createEntry(plrESP, plr)
                                end
                                if isMe and not S.espMe then
                                        disableEntry(e)
                                elseif char and hrp then
                                        local role = E.roleOf(plr)
                                        local scp = E.isSCP(char)
                                        local want = false
                                        if isMe then want = true
                                        elseif scp then want = S.espSCP and true or S.espKiller
                                        elseif role == "Killer" then want = S.espKiller
                                        elseif role == "Survivors" then want = S.espSurvivor
                                        else want = S.espBots and true or false end
                                        if not want then
                                                disableEntry(e)
                                        else
                                                local dist = (isMe or not myPos) and 0 or (myPos - hrp.Position).Magnitude
                                                local knocked, hooked, health, maxHealth, hooks = playerState(plr, char)
                                                local color
                                                local state = "healthy"
                                                if isMe then color = espColor("Me")
                                                elseif scp then color = espColor("SCP")
                                                elseif role == "Killer" then color = espColor("Killer")
                                                else
                                                        if hooked or knocked then
                                                                color = espColor("Knocked")
                                                                state = hooked and "hooked" or "knocked"
                                                        elseif health < maxHealth then
                                                                color = espColor("Injured")
                                                                state = "injured"
                                                        else
                                                                color = espColor("Surv")
                                                        end
                                                end
                                                local alpha = fadeAlpha(dist)
                                                local style = S.espStyle or "Стандарт"
                                                local aura = S.espAura
                                                if isMe and style == "Аура" then aura = true end
                                                local nm = (S.espCensor and not isMe) and "[Скрыт]" or (plr.DisplayName ~= "" and plr.DisplayName or plr.Name)
                                                if isMe then nm = plr.Name .. " (вы)" end
                                                local info = styleLabel(state, dist, hooks, role == "Killer" or scp)
                                                if style == "Мини" then info = "" end
                                                if S.espNames == false then nm = "" end
                                                applyEntry(e, char, hrp, color, aura, nm, info, alpha, style)
                                                -- трейсер
                                                if S.espTracers then
                                                        local allowed = true
                                                        if S.espTracerTarget == "Убийцы" then allowed = (role == "Killer" or scp)
                                                        elseif S.espTracerTarget == "Выжившие" then allowed = (role == "Survivors") end
                                                        if allowed and not isMe then
                                                                if not e.tracer then e.tracer = makeTracer() end
                                                                local sp, onScreen = cam:WorldToViewportPoint(hrp.Position)
                                                                if onScreen and sp.Z > 0 then
                                                                        local origin = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y)
                                                                        if S.espTracerOrigin == "Центр" then origin = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                                                                        elseif S.espTracerOrigin == "Сверху" then origin = Vector2.new(cam.ViewportSize.X / 2, 0) end
                                                                        local a = 0.8 * alpha
                                                                        drawTracer(e.tracer, origin, Vector2.new(sp.X, sp.Y), espColor("Tracer"), a)
                                                                else
                                                                        drawTracer(e.tracer, Vector2.new(), Vector2.new(), color, 0)
                                                                end
                                                        else
                                                                killTracer(e.tracer)
                                                                e.tracer = nil
                                                        end
                                                elseif e.tracer then
                                                        killTracer(e.tracer)
                                                        e.tracer = nil
                                                end
                                        end
                                else
                                        disableEntry(e)
                                end
                        end
                end
                -- боты (модели с гуманоидом вне игроков) — из кэша скана
                if S.espBots and not hidden and S.espSurvivor and myPos then
                        for obj in pairs(mapESP._Bots or {}) do
                                if obj.Parent and not Players:GetPlayerFromCharacter(obj) then
                                        local hum = obj:FindFirstChildOfClass("Humanoid")
                                        local hrp = obj:FindFirstChild("HumanoidRootPart")
                                        if hum and hum.Health > 0 and hrp then
                                                local e = createEntry(botESP, obj)
                                                local dist = (myPos - hrp.Position).Magnitude
                                                local alpha = fadeAlpha(dist)
                                                local color = espColor("Surv")
                                                if hum.Health < math.max(hum.MaxHealth, 1) then color = espColor("Injured") end
                                                local style = S.espStyle or "Стандарт"
                                                applyEntry(e, obj, hrp, color, S.espAura, obj.Name, E.round(dist) .. "м", alpha, style == "Аура" and "Стандарт" or style)
                                        end
                                end
                        end
                end
                for m, e in pairs(botESP) do
                        if not m.Parent or hidden or not S.espSurvivor or not S.espBots then
                                destroyEntry(botESP, m)
                        end
                end
        end

        Players.PlayerRemoving:Connect(function(plr)
                destroyEntry(plrESP, plr)
                hookWatch[plr] = nil
        end)

        --───────────────────────── Карта (объекты) ───────────────────────
        mapCfg = {
                Generators = { enabled = function() return S.espGenerators end, color = function() return espColor("Gen") end,
                        text = function(obj, dist)
                                local p = E.genProgress(obj)
                                local st = genStats[obj]
                                local parts = {}
                                if S.espGenProgress and p then table.insert(parts, p .. "%") end
                                if S.espGenEta and st and st.etaTxt ~= "" then table.insert(parts, "~" .. st.etaTxt) end
                                if S.espGenAlert and p and p >= (S.espGenAlertAt or 90) then table.insert(parts, "!") end
                                table.insert(parts, E.round(dist) .. "м")
                                return "Генератор · " .. table.concat(parts, " · ")
                        end },
                Hooks = { enabled = function() return S.espHooksObj end, color = function() return espColor("Hook") end,
                        text = function(_, dist) return "Крюк · " .. E.round(dist) .. "м" end },
                Pallets = { enabled = function() return S.espPallets end, color = function() return espColor("Pallet") end,
                        text = function(_, dist) return "Доска · " .. E.round(dist) .. "м" end },
                Vaults = { enabled = function() return S.espVaults end, color = function() return espColor("Vault") end,
                        text = function(_, dist) return "Окно · " .. E.round(dist) .. "м" end, adorn = true },
                Gates = { enabled = function() return S.espGates end, color = function() return espColor("Gate") end,
                        text = function(obj, dist)
                                local p = tonumber(E.readValue(obj, "ActivationProgress") or E.readValue(obj, "Progress") or E.readValue(obj, "RepairProgress"))
                                local extra = p and (E.round(p) .. "% · ") or ""
                                return "Выход · " .. extra .. E.round(dist) .. "м"
                        end },
                Blood = { enabled = function() return S.espBlood end, color = function() return espColor("Blood") end,
                        text = function() return "Кровь" end },
                SCPs = { enabled = function() return S.espSCP end, color = function() return espColor("SCP") end,
                        text = function(_, dist) return "SCP · " .. E.round(dist) .. "м" end },
                Traps = { enabled = function() return S.espTraps end, color = function() return espColor("Trap") end,
                        text = function() return "Капкан" end },
                Pumpkins = { enabled = function() return S.espPumpkins end, color = function() return espColor("Pumpkin") end,
                        text = function() return "Тыква" end },
        }

        local function modelPart(obj)
                if obj:IsA("BasePart") then return obj end
                if obj:IsA("Model") and obj.PrimaryPart then return obj.PrimaryPart end
                return obj:FindFirstChildWhichIsA("BasePart", true)
        end

        local function createMapEntry(typeKey, obj)
                local store = mapESP[typeKey]
                if store[obj] then return store[obj] end
                local cfg = mapCfg[typeKey]
                local hl
                if cfg.adorn then
                        hl = Instance.new("BoxHandleAdornment")
                        hl.AlwaysOnTop = true
                        hl.ZIndex = 5
                        hl.Transparency = math.clamp((S.espFillT or 60) / 100, 0, 1)
                        hl.Color3 = cfg.color()
                else
                        hl = Instance.new("Highlight")
                        hl.FillTransparency = math.clamp((S.espFillT or 60) / 100, 0, 1)
                        hl.OutlineTransparency = math.clamp((S.espOutlineT or 10) / 100, 0, 1)
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        hl.FillColor = cfg.color()
                        hl.OutlineColor = cfg.color()
                end
                hl.Enabled = false
                hl.Parent = hlParent
                local bb = Instance.new("BillboardGui")
                bb.AlwaysOnTop = true
                bb.StudsOffset = Vector3.new(0, 3, 0)
                bb.Enabled = false
                bb.Parent = bbParent
                local lab = Instance.new("TextLabel")
                lab.BackgroundTransparency = 1
                lab.Font = Enum.Font.GothamMedium
                lab.Size = UDim2.fromScale(1, 1)
                lab.TextStrokeColor3 = Color3.new(0, 0, 0)
                lab.TextStrokeTransparency = 0.4
                lab.TextSize = math.clamp((S.espTextSize or 12) - 1, 8, 18)
                lab.Parent = bb
                local part = modelPart(obj)
                local entry = { hl = hl, bb = bb, lab = lab, part = part, adornee = obj, on = nil, text = nil }
                store[obj] = entry
                return entry
        end

        local function removeMapEntry(typeKey, obj)
                local e = mapESP[typeKey][obj]
                if e then
                        pcall(function() e.hl:Destroy() end)
                        pcall(function() e.bb:Destroy() end)
                        mapESP[typeKey][obj] = nil
                end
        end

        local function updateMapType(typeKey)
                local cfg = mapCfg[typeKey]
                local store = mapESP[typeKey]
                local enabled = S.esp and cfg.enabled()
                local root, _ = E.lroot()
                local myPos = root and root.Position
                local objects = mapESP["_" .. typeKey] or {}
                if not enabled then
                        for obj in pairs(store) do
                                local e = store[obj]
                                if e and e.on ~= false then
                                        e.hl.Enabled = false
                                        e.bb.Enabled = false
                                        e.on = false
                                end
                        end
                        return
                end
                local color = cfg.color()
                for _, obj in ipairs(objects) do
                        if obj and obj.Parent then
                                local e = createMapEntry(typeKey, obj)
                                local part = e.part
                                if not part or not part.Parent then
                                        part = modelPart(obj)
                                        e.part = part
                                end
                                if part and myPos then
                                        local pos = part.Position
                                        local dist = (myPos - pos).Magnitude
                                        local alpha = fadeAlpha(dist)
                                        local fillT = math.clamp((S.espFillT or 60) / 100, 0, 1)
                                        local outT = math.clamp((S.espOutlineT or 10) / 100, 0, 1)
                                        if e.adornee ~= obj then
                                                e.hl.Adornee = obj
                                                e.bb.Adornee = part
                                                e.adornee = obj
                                                if cfg.adorn and part:IsA("BasePart") then
                                                        e.hl.Size = part.Size
                                                        e.hl.CFrame = CFrame.new()
                                                end
                                        end
                                        if cfg.adorn then
                                                e.hl.Color3 = color
                                                e.hl.Visible = alpha > 0.005
                                                e.hl.Transparency = 1 - ((1 - fillT) * alpha)
                                        else
                                                e.hl.FillColor = color
                                                e.hl.OutlineColor = color
                                                e.hl.FillTransparency = 1 - ((1 - fillT) * alpha)
                                                e.hl.OutlineTransparency = 1 - ((1 - outT) * alpha)
                                                e.hl.Enabled = alpha > 0.005
                                        end
                                        if alpha > 0.005 and S.espStyle ~= "Аура" then
                                                e.lab.TextColor3 = color
                                                local txt = cfg.text(obj, dist)
                                                if e.text ~= txt then e.lab.Text = txt e.text = txt end
                                                e.bb.Size = UDim2.fromOffset(140, 22)
                                                e.bb.Enabled = true
                                        else
                                                e.bb.Enabled = false
                                        end
                                        e.on = true
                                end
                        end
                end
                -- сборка мусора
                for obj in pairs(store) do
                        if not obj.Parent then removeMapEntry(typeKey, obj) end
                end
        end

        -- Скан карты: классификация объектов по правилам A0
        local function classify(obj, bucket)
                local name = obj.Name:lower()
                if obj:IsA("Model") then
                        if obj:FindFirstChildOfClass("Humanoid") and obj:FindFirstChild("HumanoidRootPart")
                                and not Players:GetPlayerFromCharacter(obj) and not E.isSCP(obj)
                                and not name:find("generator") then
                                bucket.Bots[obj] = true
                                return
                        end
                        if name:find("generator") then bucket.Generators[obj] = true return end
                        if name:find("hook") and not obj:FindFirstChildOfClass("Humanoid") then
                                bucket.Hooks[obj] = true return
                        end
                        if name:find("pallet") or obj:FindFirstChild("Intact") or (obj.Parent and obj.Parent.Name == "Pallets") then
                                local stP = E.readValue(obj, "PalletState")
                                if not (stP == "Broken" or E.truthy(E.readValue(obj, "Broken"))) then
                                        bucket.Pallets[obj] = true
                                end
                                return
                        end
                        if name:find("pumpkin") and obj.Parent and (obj.Parent.Name == "Pumpkins" or (obj.Parent.Parent and obj.Parent.Parent.Name == "Pumpkins")) then
                                if not E.truthy(E.readValue(obj, "Collected")) and not E.truthy(E.readValue(obj, "Crushed")) then
                                        bucket.Pumpkins[obj] = true
                                end
                                return
                        end
                        if name:match("^scp") then bucket.SCPs[obj] = true return end
                        if name:find("gate") or obj:FindFirstChild("ExitLever", true) then
                                if not name:find("spawn") and not name:find("marker") then
                                        bucket.Gates[obj] = true return
                                end
                        end
                elseif obj:IsA("BasePart") then
                        if obj.Name == "BloodEffect" then bucket.Blood[obj] = true return end
                        if obj.Name == "BearTrap" then
                                if not E.truthy(E.readValue(obj, "Collected")) then bucket.Traps[obj] = true end
                                return
                        end
                end
                -- теги
                local ok, tagged = pcall(function() return CollectionService:GetTag(obj) end)
                if ok and tagged then
                        if tagged == "window" then bucket.Vaults[obj] = true
                        elseif tagged == "BearTrap" then bucket.Traps[obj] = true end
                end
                if obj:FindFirstChild("vaulttrigger") or name:find("vault") then
                        if obj:IsA("Model") or obj:IsA("BasePart") then bucket.Vaults[obj] = true end
                end
        end

        function E.scanMap()
                local bucket = {}
                for k in pairs(mapESP) do
                        if k:sub(1, 1) ~= "_" then bucket[k] = {} end
                end
                bucket.Bots = {}
                local base = workspace:FindFirstChild("Map") or workspace
                local ok = pcall(function()
                        for _, obj in ipairs(base:GetDescendants()) do
                                classify(obj, bucket)
                        end
                end)
                if not ok then return end
                for typeKey, objs in pairs(bucket) do
                        local newStore = {}
                        for obj in pairs(objs) do newStore[obj] = true end
                        mapESP["_" .. typeKey] = objs
                        local store = mapESP[typeKey]
                        if store then
                                for obj in pairs(store) do
                                        if not newStore[obj] then removeMapEntry(typeKey, obj) end
                                end
                        end
                end
        end

        workspace.DescendantAdded:Connect(function(obj)
                if not S.esp then return end
                local bucket = {}
                classify(obj, bucket)
                for typeKey, objs in pairs(bucket) do
                        local cur = mapESP["_" .. typeKey]
                        if cur then
                                for o in pairs(objs) do cur[o] = true end
                        end
                end
        end)

        --──────────────────────── Радар-миникарта ────────────────────────
        do
                local radarGui = Instance.new("ScreenGui")
                radarGui.Name = "RockUI_Radar"
                radarGui.ResetOnSpawn = false
                radarGui.IgnoreGuiInset = true
                radarGui.DisplayOrder = 850
                radarGui.Parent = bbParent
                local card = Instance.new("Frame")
                card.Name = "Card"
                card.Size = UDim2.fromOffset(130, 130)
                card.Position = UDim2.new(1, -146, 0, 12)
                card.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
                card.BackgroundTransparency = 0.25
                card.BorderSizePixel = 0
                card.Parent = radarGui
                local c1 = Instance.new("UICorner")
                c1.CornerRadius = UDim.new(0.5, 0)
                c1.Parent = card
                local st = Instance.new("UIStroke")
                st.Thickness = 1
                st.Color = Color3.fromRGB(90, 90, 110)
                st.Transparency = 0.3
                st.Parent = card
                local dots = {}
                for i = 1, 48 do
                        local d = Instance.new("Frame")
                        d.Size = UDim2.fromOffset(5, 5)
                        d.BorderSizePixel = 0
                        d.Visible = false
                        d.ZIndex = 3
                        d.Parent = card
                        local dc = Instance.new("UICorner")
                        dc.CornerRadius = UDim.new(1, 0)
                        dc.Parent = d
                        dots[i] = d
                end
                local lastRadar = 0
                local function plot(pos, color, myPos, cam)
                        local rel = pos - myPos
                        local look = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
                        local right = Vector3.new(cam.CFrame.RightVector.X, 0, cam.CFrame.RightVector.Z)
                        if look.Magnitude < 0.01 or right.Magnitude < 0.01 then return false end
                        look = look.Unit
                        right = right.Unit
                        local x = rel:Dot(right)
                        local y = rel:Dot(look)
                        local scale = 60 / 130
                        local px = 65 + x * scale
                        local py = 65 - y * scale
                        if (Vector2.new(px, py) - Vector2.new(65, 65)).Magnitude > 58 then return false end
                        for _, d in ipairs(dots) do
                                if not d.Visible then
                                        d.Position = UDim2.fromOffset(px - 2.5, py - 2.5)
                                        d.BackgroundColor3 = color
                                        d.Visible = true
                                        return true
                                end
                        end
                        return false
                end
                RunService.Heartbeat:Connect(function()
                        if not S.radar or not S.esp then
                                radarGui.Enabled = false
                                return
                        end
                        radarGui.Enabled = true
                        local now = os.clock()
                        if now - lastRadar < 0.1 then return end
                        lastRadar = now
                        for _, d in ipairs(dots) do d.Visible = false end
                        local cam = workspace.CurrentCamera
                        local root, _ = E.lroot()
                        if not cam or not root then return end
                        local myPos = root.Position
                        for _, plr in ipairs(Players:GetPlayers()) do
                                if plr ~= LocalPlayer and plr.Character then
                                        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                        if hrp then
                                                local role = E.roleOf(plr)
                                                local col = (role == "Killer") and Color3.fromRGB(255, 70, 70) or Color3.fromRGB(80, 255, 130)
                                                plot(hrp.Position, col, myPos, cam)
                                        end
                                end
                        end
                        if S.espGenerators then
                                for obj in pairs(mapESP.Generators) do
                                        if obj.Parent and not E.genCompleted(obj) then
                                                local p = modelPart(obj)
                                                if p then plot(p.Position, Color3.fromRGB(0, 200, 255), myPos, cam) end
                                        end
                                end
                        end
                        if S.espHooksObj then
                                for obj in pairs(mapESP.Hooks) do
                                        if obj.Parent then
                                                local p = modelPart(obj)
                                                if p then plot(p.Position, Color3.fromRGB(255, 150, 0), myPos, cam) end
                                        end
                                end
                        end
                        if S.espPallets then
                                for obj in pairs(mapESP.Pallets) do
                                        if obj.Parent then
                                                local p = modelPart(obj)
                                                if p then plot(p.Position, Color3.fromRGB(180, 130, 70), myPos, cam) end
                                        end
                                end
                        end
                end)
        end

        --──────────────────────── Главный цикл ESP ───────────────────────
        RunService.Heartbeat:Connect(function()
                if not S.esp then
                        if os.clock() - lastPlayersUpdate > 0.5 then
                                lastPlayersUpdate = os.clock()
                                updateTargets()
                        end
                        return
                end
                local now = os.clock()
                if now - lastPlayersUpdate >= 0.05 then
                        lastPlayersUpdate = now
                        updateTargets()
                end
                if now - lastScan >= 4 then
                        lastScan = now
                        task.spawn(E.scanMap)
                end
                local typeKey = mapOrder[mapIndex]
                mapIndex = mapIndex + 1
                if mapIndex > #mapOrder then mapIndex = 1 end
                pcall(updateMapType, typeKey)
        end)

        task.spawn(function()
                while true do
                        task.wait(0.4)
                        if S.esp and S.espGenerators then
                                pcall(function()
                                        E.updateGenAnalytics(mapESP._Generators or {})
                                end)
                        end
                end
        end)

        E.scanMap()
end

--[[═══════════════════════════════════════════════════════════════════
        Часть C: аим-движок + геймплейные движки (перенос A0Features)
        • баллистика: SolveLinearIntercept + SolveIntercept (гравитация)
        • сглаживание скорости цели (Motion:Sample)
        • Silent Aim: мост hookmetamethod(__namecall) — Twist of Fate /
          SpearThrow, быстрое окно (VaultEvent), блок FlingReport
        • видимые аимботы: револьвер (камера+корпус) и копьё (баллистика)
        • выживший: AutoParry, AutoSkillCheck, SpeedBoost, ферма, хилки
        • убийца: lunge, даблтап, быстрый лом, NoStun, ферма
        • движение: полёт, ноклип, муунвок, фейклаг/десинк, зум
═══════════════════════════════════════════════════════════════════]]

--─────────────────────────── Баллистика ──────────────────────────────
function E.solveLinear(Origin, Target, Velocity, Speed)
        if type(Speed) ~= "number" or Speed <= 0 or Speed ~= Speed or Speed == math.huge then return nil end
        local Delta = Target - Origin
        if Delta.Magnitude < 0.001 then return nil end
        local a = Velocity:Dot(Velocity) - Speed * Speed
        local b = 2 * Delta:Dot(Velocity)
        local c = Delta:Dot(Delta)
        local t = nil
        if math.abs(a) < 1e-7 then
                if math.abs(b) > 1e-7 then
                        local r = -c / b
                        if r > 0 then t = r end
                end
        else
                local disc = b * b - 4 * a * c
                if disc >= 0 then
                        local rootK = math.sqrt(disc)
                        local q = -0.5 * (b + (b >= 0 and rootK or -rootK))
                        local t1 = q / a
                        local t2 = nil
                        if math.abs(q) > 1e-12 then t2 = c / q end
                        if t1 > 0 then t = t1 end
                        if t2 and t2 > 0 and (not t or t2 < t) then t = t2 end
                end
        end
        if not t or t > 8 then return nil end
        local Impact = Target + Velocity * t
        return (Impact - Origin).Unit
end

function E.solveBallistic(Origin, Target, Velocity, Speed, Gravity)
        if type(Speed) ~= "number" or Speed <= 0 then return nil end
        if type(Gravity) ~= "number" or Gravity ~= Gravity or Gravity == math.huge then return nil end
        local Delta = Target - Origin
        if Delta.Magnitude < 0.001 then return nil end
        if Velocity.Magnitude < 0.001 and Gravity > 0 then
                local H = Delta.X * Delta.X + Delta.Z * Delta.Z
                local S2 = Speed * Speed
                local disc = S2 * S2 - Gravity * (Gravity * H + 2 * Delta.Y * S2)
                if disc < 0 then return nil end
                local denom = S2 - Gravity * Delta.Y + math.sqrt(disc)
                if denom <= 0 then return nil end
                local t = math.sqrt(2 * Delta:Dot(Delta) / denom)
                if t <= 0 or t > 8 then return nil end
                local Offset = Delta + Vector3.new(0, 0.5 * Gravity * t * t, 0)
                return Offset.Unit
        end
        if Gravity == 0 then
                return E.solveLinear(Origin, Target, Velocity, Speed)
        end
        local Force = Vector3.new(0, Gravity, 0)
        local function required(t)
                local h = 0.5 * t * t
                local X = Delta.X + Velocity.X * t + Force.X * h
                local Y = Delta.Y + Velocity.Y * t + Force.Y * h
                local Z = Delta.Z + Velocity.Z * t + Force.Z * h
                return X * X + Y * Y + Z * Z - Speed * Speed * t * t
        end
        local lower, upper = 0, nil
        local limit = math.min(8, math.max(0.5, Delta.Magnitude / Speed * 3 + 1))
        for i = 1, 64 do
                local probe = limit * i / 64
                if required(probe) <= 0 then upper = probe break end
                lower = probe
        end
        if not upper then return nil end
        for _ = 1, 18 do
                local mid = (lower + upper) * 0.5
                if required(mid) > 0 then lower = mid else upper = mid end
        end
        local t = (lower + upper) * 0.5
        local Impact = Target + Velocity * t
        local Offset = Impact - Origin + Vector3.new(0, Gravity * 0.5 * t * t, 0)
        if Offset.Magnitude < 0.001 then return nil end
        return Offset.Unit
end

-- Сглаживание скорости цели (порт A0Features.Motion:Sample)
local motionHist = setmetatable({}, { __mode = "k" })
function E.smoothVel(key, raw, part)
        if not key or not part then return raw end
        local h = motionHist[key]
        local now = os.clock()
        if not h then
                h = { t = now, pos = part.Position, vel = raw }
                motionHist[key] = h
                return raw
        end
        local dt = now - h.t
        if dt < 0.04 then return h.vel end
        local measured = (part.Position - h.pos) / dt
        if measured.Magnitude > 100 then measured = raw end
        local blended = raw:Lerp(measured, 0.65)
        local alpha = 1 - math.exp(-dt * 14)
        local vel = h.vel:Lerp(blended, alpha)
        if vel.Magnitude < 0.5 then vel = Vector3.new(0, 0, 0) end
        h.t = now
        h.pos = part.Position
        h.vel = vel
        return vel
end

-- Выбор цели по приоритету (порт A0Features.SelectTarget)
function E.selectTarget(cands, priority)
        if not cands or #cands == 0 then return nil end
        priority = priority or "Ближайший"
        if priority == "Дальнейший" then
                table.sort(cands, function(a, b) return a.dist > b.dist end)
        elseif priority == "Раненый" then
                table.sort(cands, function(a, b)
                        local ra, rb = a.health / math.max(a.maxHealth, 1), b.health / math.max(b.maxHealth, 1)
                        if ra ~= rb then return ra < rb end
                        return a.dist < b.dist
                end)
        elseif priority == "Здоровый" then
                table.sort(cands, function(a, b)
                        local ra, rb = a.health / math.max(a.maxHealth, 1), b.health / math.max(b.maxHealth, 1)
                        if ra ~= rb then return ra > rb end
                        return a.dist < b.dist
                end)
        else
                table.sort(cands, function(a, b)
                        if a.dist ~= b.dist then return a.dist < b.dist end
                        return a.health < b.health
                end)
        end
        return cands[1]
end

function E.partForChar(char, ru)
        if not char then return nil end
        local map = { ["Голова"] = "Head", ["Верх торса"] = "UpperTorso", ["Торс"] = "Torso", ["Корневая"] = "HumanoidRootPart" }
        local want = map[ru] or "UpperTorso"
        return char:FindFirstChild(want) or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

--────────────── Круги FOV (silent по центру / револьвер у мыши) ───────
do
        local fovGui = Instance.new("ScreenGui")
        fovGui.Name = "RockUI_FOV"
        fovGui.ResetOnSpawn = false
        fovGui.IgnoreGuiInset = true
        fovGui.DisplayOrder = 890
        fovGui.Parent = guiParent
        local function makeCircle()
                local fr = Instance.new("Frame")
                fr.AnchorPoint = Vector2.new(0.5, 0.5)
                fr.BackgroundTransparency = 1
                fr.Visible = false
                fr.Parent = fovGui
                local c = Instance.new("UICorner")
                c.CornerRadius = UDim.new(0.5, 0)
                c.Parent = fr
                local s = Instance.new("UIStroke")
                s.Thickness = 1.5
                s.Transparency = 0.3
                s.Color = Color3.fromRGB(0, 240, 255)
                s.Parent = fr
                return fr, s
        end
        local silentFr, silentSt = makeCircle()
        local revFr, revSt = makeCircle()
        RunService.RenderStepped:Connect(function()
                local cam = workspace.CurrentCamera
                if not cam then return end
                local vp = cam.ViewportSize
                -- silent FOV: центр экрана
                if S.silentAim and S.silentShowFov then
                        silentFr.Position = UDim2.fromOffset(vp.X / 2, vp.Y / 2)
                        silentFr.Size = UDim2.fromOffset((S.silentFov or 200) * 2, (S.silentFov or 200) * 2)
                        silentSt.Color = rgb(S.espColorTracer or { 255, 255, 255 })
                        silentFr.Visible = true
                else
                        silentFr.Visible = false
                end
                -- револьвер FOV: у курсора (мобайл — центр)
                if S.revAim and S.revShowFov then
                        local pos = Vector2.new(vp.X / 2, vp.Y / 2)
                        pcall(function()
                                local m = UserInputService:GetMouseLocation()
                                pos = Vector2.new(m.X, m.Y)
                        end)
                        revFr.Position = UDim2.fromOffset(pos.X, pos.Y)
                        revFr.Size = UDim2.fromOffset((S.revFov or 150) * 2, (S.revFov or 150) * 2)
                        revSt.Color = rgb(S.crossColor or { 0, 255, 255 })
                        revFr.Visible = true
                else
                        revFr.Visible = false
                end
        end)
end

--───────────────────── Активация по клавише аимбота ──────────────────
local function aimKeyActive(keyName)
        if keyName == "ЛКМ" or keyName == "MB1" then
                return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
        elseif keyName == "ПКМ" or keyName == "MB2" then
                return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        elseif keyName == "СКМ" or keyName == "MB3" then
                return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton3)
        end
        if type(keyName) == "string" and keyName ~= "None" then
                local ok, st = pcall(function() return UserInputService:IsKeyDown(Enum.KeyCode[keyName]) end)
                if ok then return st end
        end
        return false
end
E.aimKeyActive = aimKeyActive

--────────────────────────── Silent Aim мост ──────────────────────────
E.recoveryBuff = function(kind)
        if kind == "quick" and S.quickRecovery then E.buffs.quick = os.clock() + 1.2 end
        if kind == "landing" and S.perfectLanding then E.buffs.landing = os.clock() + 1.2 end
end

do
        local bridgeReady = false
        local warned = false
        local chargeStart = nil

        local function allowedBySilentTarget(teamName)
                local want = S.silentTarget or "Убийца"
                if want == "Обе команды" then return true end
                if not teamName then return false end
                local n = teamName:lower()
                if want == "Убийца" then return n:find("killer") ~= nil or n:find("убийц") ~= nil end
                if want == "Выжившие" then return n:find("surviv") ~= nil or n:find("выжив") ~= nil end
                return false
        end

        function E.pickSilentTarget(partName)
                local cam = workspace.CurrentCamera
                if not cam then return nil end
                local radius = math.clamp(tonumber(S.silentFov) or 200, 1, 2000)
                local cands = {}
                for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer then
                                local char = plr.Character
                                local hum = char and char:FindFirstChildOfClass("Humanoid")
                                if hum and hum.Health > 0 then
                                        if not (E.truthy(E.readValue(char, "Knocked")) or E.truthy(E.readValue(char, "IsHooked")) or E.truthy(E.readValue(char, "IsCarried"))) then
                                                if allowedBySilentTarget(plr.Team and plr.Team.Name or nil) then
                                                        local part = char:FindFirstChild(partName) or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
                                                        if part and part:IsA("BasePart") then
                                                                local sp, vis = cam:WorldToViewportPoint(part.Position)
                                                                if vis and sp.Z > 0 then
                                                                        local dx, dy = sp.X - cam.ViewportSize.X / 2, sp.Y - cam.ViewportSize.Y / 2
                                                                        local d = math.sqrt(dx * dx + dy * dy)
                                                                        if d <= radius then
                                                                                cands[#cands + 1] = { part = part, dist = d, health = hum.Health, maxHealth = math.max(hum.MaxHealth, 1) }
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                end
                local t = E.selectTarget(cands, S.silentPriority or "Ближайший")
                return t and t.part or nil
        end

        local function silentRevolver(packed)
                local target = E.pickSilentTarget("Head")
                if not target then return end
                if typeof and typeof(packed[2]) ~= "Vector3" then return end
                if type(packed[2]) ~= "userdata" and type(packed[2]) ~= "table" then return end
                local char = E.lchar()
                local origin = nil
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                        origin = root.CFrame:PointToWorldSpace(Vector3.new(0.7, 1.373, -2.5))
                else
                        local cam = workspace.CurrentCamera
                        origin = cam and cam.CFrame.Position or nil
                end
                if not origin then return end
                local vel = E.smoothVel(target.Parent, target.AssemblyLinearVelocity, target)
                local dir
                if S.prediction then
                        dir = E.solveLinear(origin, target.Position, vel, tonumber(S.projSpeed) or 800)
                end
                if not dir then
                        local off = target.Position - origin
                        if off.Magnitude > 0.001 then dir = off.Unit end
                end
                if dir then packed[2] = dir end
        end

        local function silentSpear(packed)
                local target = E.pickSilentTarget("UpperTorso")
                if not target then return end
                local cam = workspace.CurrentCamera
                if not cam then return end
                local origin = cam.CFrame.Position + cam.CFrame.LookVector * 3
                local speed = tonumber(S.spearSpeed) or 165
                if chargeStart then
                        speed = math.clamp(math.clamp(os.clock() - chargeStart, 0.4, 7) * 165, 1, 165)
                end
                local gravity = tonumber(S.spearGravity) or 98
                local vel = E.smoothVel(target.Parent, target.AssemblyLinearVelocity, target)
                vel = Vector3.new(vel.X, math.clamp(vel.Y, -14, 14), vel.Z)
                local lead = math.clamp((tonumber(S.spearLead) or 45) / 100, 0, 0.25)
                local lift = 0.2 + (tonumber(S.spearVertical) or 20) / 100
                local aimPos = target.Position + Vector3.new(0, lift, 0) + vel * lead
                local dir = E.solveBallistic(origin, aimPos, vel, speed, gravity)
                if not dir then
                        local off = aimPos - origin
                        if off.Magnitude > 0.001 then dir = off.Unit end
                end
                if not dir then return end
                -- схемы пакета копья (из A0 Veil:Parameters/Apply)
                if type(packed[1]) == "table" then
                        local copy = {}
                        for k, v in pairs(packed[1]) do copy[k] = v end
                        copy.Direction = dir
                        copy.Origin = origin
                        if copy.Velocity ~= nil then copy.Velocity = dir * speed end
                        packed[1] = copy
                elseif type(packed[2]) == "userdata" and typeof and typeof(packed[2]) == "Vector3" then
                        packed[2] = dir
                else
                        packed[1] = dir
                end
        end

        local function bridgeHandler(object, packed)
                -- блок телеметрии
                if object.Name == "FlingReport" then return false end
                local nm = object.Name
                -- быстрое окно
                if S.vaultFast and nm == "VaultEvent" then
                        packed[2] = true
                end
                -- трекинг заряда копья
                if nm == "SpearState" and packed[1] == "charge" then
                        chargeStart = os.clock()
                elseif nm == "SpearState" and packed[1] == "cancel" then
                        chargeStart = nil
                end
                -- быстрые баффы от своих же вызовов
                if nm == "VaultCompleteEvent" or nm == "VaultEvent" then
                        E.recoveryBuff("quick")
                elseif nm == "Fall" then
                        E.recoveryBuff("landing")
                end
                -- silent aim
                if S.silentAim and bridgeReady then
                        if nm == "Fire" then
                                local pn = object.Parent and object.Parent.Name:lower() or ""
                                if pn:find("twist") or pn:find("revolver") then
                                        pcall(silentRevolver, packed)
                                end
                        elseif nm:lower() == "spearthrow" then
                                pcall(silentSpear, packed)
                        end
                end
                return nil -- nil = обычный вызов
        end

        function E.installBridge()
                if bridgeReady then return true end
                local okHook = type(hookmetamethod) == "function"
                local okCC = type(newcclosure) == "function"
                if not okHook or not okCC then
                        if not warned then
                                warned = true
                                notify("Silent Aim", "hookmetamethod недоступен на этом экзекуторе", "error")
                        end
                        return false
                end
                local ok, original = pcall(hookmetamethod, game, "__namecall", newcclosure(function(self, ...)
                        local b = _G.__RockUIBridge
                        local okM, method = pcall(getnamecallmethod)
                        if b and b.Handler and okM and (method == "FireServer" or method == "fireServer") and type(self) == "userdata" then
                                local packed = table.pack(...)
                                local handled = false
                                pcall(function()
                                        local res = b.Handler(self, packed)
                                        if res == false then handled = true end
                                end)
                                if handled then return nil end
                                return b.Original(self, table.unpack(packed, 1, packed.n))
                        end
                        local orig = (b and b.Original) or original
                        return orig(self, ...)
                end))
                if not ok or not original then
                        if not warned then
                                warned = true
                                notify("Silent Aim", "не удалось установить хук __namecall", "error")
                        end
                        return false
                end
                _G.__RockUIBridge = { Original = original, Handler = bridgeHandler }
                bridgeReady = true
                return true
        end
end

--───────────────────── Видимый аимбот револьвера ─────────────────────
do
        local locked = nil
        local function closestToMouse()
                local cam = workspace.CurrentCamera
                if not cam then return nil end
                local radius = math.clamp(tonumber(S.revFov) or 150, 1, 2000)
                local mouse = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2)
                pcall(function()
                        local m = UserInputService:GetMouseLocation()
                        mouse = Vector2.new(m.X, m.Y)
                end)
                local cands = {}
                for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer then
                                local role = E.roleOf(plr)
                                local roleOk = (S.silentTarget == "Обе команды") or (role == "Killer" and S.silentTarget == "Убийца") or (role == "Survivors" and S.silentTarget == "Выжившие")
                                if roleOk then
                                        local char = plr.Character
                                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                                        if hum and hum.Health > 0 then
                                                local part = E.partForChar(char, S.revPart)
                                                if part then
                                                        local sp, vis = cam:WorldToViewportPoint(part.Position)
                                                        if vis and sp.Z > 0 then
                                                                local d = (Vector2.new(sp.X, sp.Y) - mouse).Magnitude
                                                                if d <= radius then
                                                                        cands[#cands + 1] = { part = part, dist = d, health = hum.Health, maxHealth = math.max(hum.MaxHealth, 1) }
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                end
                local t = E.selectTarget(cands, S.silentPriority or "Ближайший")
                return t and t.part or nil
        end

        RunService:BindToRenderStep("RockUI_RevAim", Enum.RenderPriority.Camera.Value + 1, function()
                if not S.revAim then locked = nil return end
                if not E.alive() then locked = nil return end
                local active = aimKeyActive(S.revKey or "ПКМ")
                if not active then locked = nil return end
                if not locked or not locked.Parent or not (locked.Parent:FindFirstChildOfClass("Humanoid") and locked.Parent:FindFirstChildOfClass("Humanoid").Health > 0) then
                        locked = closestToMouse()
                end
                if not locked then return end
                local cam = workspace.CurrentCamera
                if not cam then return end
                local aimPos = locked.Position
                if S.revPrediction then
                        local hr = locked.Parent and locked.Parent:FindFirstChild("HumanoidRootPart")
                        if hr then
                                local tof = (cam.CFrame.Position - aimPos).Magnitude / math.max(tonumber(S.revBulletSpeed) or 800, 1)
                                aimPos = aimPos + hr.AssemblyLinearVelocity * tof
                        end
                end
                aimPos = aimPos + cam.CFrame.RightVector * ((tonumber(S.revOffsetX) or 0) / 10)
                        + cam.CFrame.UpVector * ((tonumber(S.revOffsetY) or 0) / 10)
                -- доворот корпуса (ствол смотрит на цель)
                pcall(function()
                        local hr = E.lroot()
                        if hr then
                                local flat = Vector3.new(aimPos.X, hr.Position.Y, aimPos.Z)
                                hr.CFrame = CFrame.new(hr.Position, flat)
                        end
                end)
                local goal = CFrame.new(cam.CFrame.Position, aimPos)
                local sm = math.clamp((tonumber(S.revSmooth) or 0) / 100, 0, 1)
                if sm <= 0 then
                        cam.CFrame = goal
                else
                        cam.CFrame = cam.CFrame:Lerp(goal, sm)
                end
        end)
end

--──────────────────────── Аимбот копья ───────────────────────────────
do
        local locked = nil
        local nextScan = 0
        RunService:BindToRenderStep("RockUI_SpearAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
                if not S.spearAim then locked = nil return end
                if not E.alive() then locked = nil return end
                local active = aimKeyActive(S.spearKey or "ПКМ")
                if not active then locked = nil return end
                local cam = workspace.CurrentCamera
                if not cam then return end
                local now = os.clock()
                if now >= nextScan then
                        nextScan = now + 0.05
                        local radius = math.clamp(tonumber(S.spearFov) or 150, 1, 2000)
                        local cands = {}
                        for _, plr in ipairs(Players:GetPlayers()) do
                                if plr ~= LocalPlayer then
                                        local role = E.roleOf(plr)
                                        if role == "Survivors" then
                                                local char = plr.Character
                                                local hum = char and char:FindFirstChildOfClass("Humanoid")
                                                if hum and hum.Health > 0
                                                        and not E.truthy(E.readValue(char, "Knocked"))
                                                        and not E.truthy(E.readValue(char, "IsHooked"))
                                                        and not E.truthy(E.readValue(char, "IsCarried")) then
                                                        local part = E.partForChar(char, "Верх торса")
                                                        if part then
                                                                local sp, vis = cam:WorldToViewportPoint(part.Position)
                                                                if vis and sp.Z > 0 then
                                                                        local d = (Vector2.new(sp.X, sp.Y) - cam.ViewportSize / 2).Magnitude
                                                                        if d <= radius then
                                                                                cands[#cands + 1] = { part = part, dist = d, health = hum.Health, maxHealth = math.max(hum.MaxHealth, 1) }
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                        local t = E.selectTarget(cands, S.silentPriority or "Ближайший")
                        locked = t and t.part or nil
                end
                if not locked or not locked.Parent then return end
                local hum = locked.Parent:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then locked = nil return end
                local vel = E.smoothVel(locked.Parent, locked.AssemblyLinearVelocity, locked)
                vel = Vector3.new(vel.X, math.clamp(vel.Y, -14, 14), vel.Z)
                local lead = math.clamp((tonumber(S.spearLead) or 45) / 100, 0, 0.25)
                local aimPos = locked.Position + Vector3.new(0, 0.2 + (tonumber(S.spearVertical) or 20) / 100, 0) + vel * lead
                local dir = E.solveBallistic(cam.CFrame.Position, aimPos, vel, tonumber(S.spearSpeed) or 165, tonumber(S.spearGravity) or 98)
                if not dir then dir = (aimPos - cam.CFrame.Position).Unit end
                local goal = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + dir)
                local sm = math.clamp((tonumber(S.spearSmooth) or 5) / 100, 0, 1)
                local alpha = 1
                if sm > 0 then
                        alpha = 1 - (1 - sm) ^ (math.clamp(dt or 1 / 60, 0, 0.1) * 60)
                end
                cam.CFrame = cam.CFrame:Lerp(goal, alpha)
        end)
end

--─────────────────────────── ДВИЖЕНИЕ ────────────────────────────────
do
        local flyOn = false
        local noclipOn = false
        local moonOn = false
        local moonVaultCheck = 0
        local moonVaultAllow = true
        local lagPhase = 0
        local lastJumpBoost = 0

        local function setCanCollide(char, val)
                if not char then return end
                for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") then
                                p.CanCollide = val
                        end
                end
        end

        local function restoreCollide(char)
                if not char then return end
                for _, p in ipairs(char:GetDescendants()) do
                        if p:IsA("BasePart") then
                                pcall(function() p.CanCollide = p:GetAttribute("RockUIOrigCollide") end)
                        end
                end
        end

        E.onCharacter = {}
        function E.fireCharacter(char)
                for _, fn in ipairs(E.onCharacter) do pcall(fn, char) end
        end

        Players.LocalPlayer.CharacterAdded:Connect(function(char)
                task.wait(0.5)
                E.fireCharacter(char)
        end)

        -- Полёт
        RunService.RenderStepped:Connect(function(dt)
                local char, hum = E.lchar()
                local root = E.lroot()
                -- Ноклип
                if S.noclip and char then
                        setCanCollide(char, false)
                        noclipOn = true
                elseif noclipOn and char then
                        setCanCollide(char, true)
                        noclipOn = false
                end
                -- Полёт
                if S.fly and root and hum then
                        flyOn = true
                        root.Anchored = true
                        local cam = workspace.CurrentCamera
                        if cam then
                                local move = hum.MoveDirection
                                local vel = Vector3.new(0, 0, 0)
                                if move.Magnitude > 0.01 then vel = move.Unit * (tonumber(S.flySpeed) or 24) end
                                local up = 0
                                if UserInputService:IsKeyDown(Enum.KeyCode.Space) or hum.Jump then up = up + 1 end
                                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then up = up - 1 end
                                vel = vel + Vector3.new(0, up * (tonumber(S.flyVertical) or 60), 0)
                                root.CFrame = root.CFrame + vel * math.clamp(dt, 0, 0.1)
                        end
                elseif flyOn and root then
                        root.Anchored = false
                        flyOn = false
                end
                -- Муунвок (разворот корпуса)
                if S.moonwalk and root and hum then
                        local allow = true
                        if S.moonNoVault then
                                local nowM = os.clock()
                                if nowM - (moonVaultCheck or 0) > 0.2 then
                                        moonVaultCheck = nowM
                                        moonVaultAllow = true
                                        for typeKey in pairs({ Vaults = true, Pallets = true }) do
                                                for obj in pairs(E.mapObjects[typeKey] or {}) do
                                                        if obj.Parent then
                                                                local part = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
                                                                if part and (part.Position - root.Position).Magnitude < 18 then
                                                                        moonVaultAllow = false
                                                                        break
                                                                end
                                                        end
                                                end
                                                if not moonVaultAllow then break end
                                        end
                                end
                                allow = moonVaultAllow ~= false
                        end
                        if allow then
                                moonOn = true
                                hum.AutoRotate = false
                                local cam = workspace.CurrentCamera
                                if cam then
                                        local yaw = math.atan2(-cam.CFrame.LookVector.X, -cam.CFrame.LookVector.Z)
                                        if S.moonReverse then yaw = yaw + math.pi end
                                        local t = os.clock()
                                        yaw = yaw + math.sin(t * (tonumber(S.moonSwaySpeed) or 14)) * ((tonumber(S.moonSwayAmp) or 65) / 100)
                                        yaw = yaw + (math.random() - 0.5) * ((tonumber(S.moonShake) or 5) / 100)
                                        local cur = select(2, root.CFrame:ToEulerAnglesYXZ())
                                        local delta = ((yaw - cur) + math.pi) % (2 * math.pi) - math.pi
                                        cur = cur + delta * math.clamp(dt * 5.5, 0, 1)
                                        root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, cur, 0)
                                end
                        else
                                hum.AutoRotate = true
                        end
                elseif moonOn and root then
                        local _, hum2 = E.lchar()
                        if hum2 then hum2.AutoRotate = true end
                        moonOn = false
                end
                -- Фейклаг / Десинк
                if (S.fakeLag or S.desync) and root and hum then
                        root.Anchored = true
                        root.CFrame = root.CFrame + hum.MoveDirection * (hum.WalkSpeed * math.clamp(dt, 0, 0.1))
                        if S.fakeLag and not S.desync then
                                local ms = math.clamp((tonumber(S.fakeLagMs) or 200) / 1000, 0.05, 1)
                                if os.clock() - lagPhase >= ms then
                                        lagPhase = os.clock()
                                        root.Anchored = false
                                        task.delay(0.08, function()
                                                local r = E.lroot()
                                                if r and S.fakeLag and r.Parent then r.Anchored = true end
                                        end)
                                end
                        end
                end
        end)

        -- Восстановление при выключении (опрос 0.2с)
        task.spawn(function()
                while true do
                        task.wait(0.2)
                        local char, hum = E.lchar()
                        local root = E.lroot()
                        if root and not (S.fly or S.fakeLag or S.desync) then
                                if root.Anchored then root.Anchored = false end
                        end
                        if hum and not S.moonwalk and hum.AutoRotate == false then
                                hum.AutoRotate = true
                        end
                end
        end)

        -- Бесконечный прыжок + множители прыжка
        local lastInfJump = 0
        UserInputService.JumpRequest:Connect(function()
                if not S.infJump then return end
                local char, hum = E.lchar()
                local root = E.lroot()
                if char and hum and root and hum.Health > 0 then
                        local now = os.clock()
                        if not lastInfJump or now - lastInfJump > 0.08 then
                                lastInfJump = now
                                local jp = hum.JumpPower > 0 and hum.JumpPower or 50
                                root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, jp, root.AssemblyLinearVelocity.Z)
                        end
                end
        end)

        local function applyJumpBoost()
                local char, hum = E.lchar()
                local root = E.lroot()
                if not char or not hum or not root then return end
                local mult = (tonumber(S.jumpDistMult) or 100) / 100
                if mult > 1.01 then
                        local flat = root.AssemblyLinearVelocity
                        local look = root.CFrame.LookVector
                        local flatLook = Vector3.new(look.X, 0, look.Z)
                        if flatLook.Magnitude > 0.01 and flat.Magnitude > 1 then
                                root.AssemblyLinearVelocity = flat + flatLook.Unit * (flatLook.Magnitude * (mult - 1))
                        end
                end
        end
        task.spawn(function()
                local char = E.lchar()
                if char then
                        local hum = char:FindFirstChildOfClass("Humanoid")
                        if hum then
                                hum.StateChanged:Connect(function(_, new)
                                        if new == Enum.HumanoidStateType.Jumping then
                                                pcall(applyJumpBoost)
                                        end
                                end)
                        end
                end
        end)
        table.insert(E.onCharacter, function(char)
                task.wait(0.3)
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                        hum.StateChanged:Connect(function(_, new)
                                if new == Enum.HumanoidStateType.Jumping then
                                        pcall(applyJumpBoost)
                                end
                                if new == Enum.HumanoidStateType.Landed then
                                        E.recoveryBuff("landing")
                                end
                        end)
                end
        end)

        -- Ноклип окон и досок (правила A0: inviswall/bottom/vault/glass/pane)
        E.noclipVaultsApply = function(on)
                if on then
                        E.noclipRestore = {}
                        for typeKey in pairs({ Vaults = true, Pallets = true }) do
                                for obj in pairs(E.mapObjects[typeKey] or {}) do
                                        if obj.Parent then
                                                for _, p in ipairs(obj:GetDescendants()) do
                                                        if p:IsA("BasePart") then
                                                                local n = p.Name:lower()
                                                                if typeKey == "Pallets" or n == "inviswall" or n == "bottom" or n:find("vault") or n == "glass" or n == "pane" then
                                                                        E.noclipRestore[p] = p.CanCollide
                                                                        p.CanCollide = false
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                else
                        for p, v in pairs(E.noclipRestore) do
                                pcall(function() p.CanCollide = v end)
                        end
                        E.noclipRestore = {}
                end
        end
end

--────────────────────── Скорость / SpeedBoost ────────────────────────
do
        local origBoost = nil
        E.customSpeedSlot = 0

        function E.effectiveBoost()
                local base = 1 + (tonumber(S.boostMult) or 30) / 100
                if E.customSpeedSlot == 1 then base = tonumber(S.cs1) or 1.02 end
                if E.customSpeedSlot == 2 then base = tonumber(S.cs2) or 1.15 end
                if E.customSpeedSlot == 3 then base = tonumber(S.cs3) or 1.35 end
                local now = os.clock()
                if S.quickRecovery and E.buffs.quick and now < E.buffs.quick then base = base + 0.4 end
                if S.perfectLanding and E.buffs.landing and now < E.buffs.landing then base = base + 0.4 end
                return base
        end

        function E.boostAllowed()
                local want = S.boostTeam or "Обе"
                if want == "Обе" then return true end
                local role = E.myRole()
                if want == "Выжившие" then return role == "Survivors" end
                if want == "Убийца" then return role == "Killer" end
                return true
        end

        task.spawn(function()
                while true do
                        task.wait(0.15)
                        local char = E.lchar()
                        if char then
                                if S.speedBoost and E.boostAllowed() then
                                        if origBoost == nil then
                                                origBoost = char:GetAttribute("speedboost") or 1
                                        end
                                        local v = E.effectiveBoost()
                                        if E.customSpeedSlot == 0 and not S.countPerks then
                                                v = math.max(v, 1.01)
                                        end
                                        char:SetAttribute("speedboost", v)
                                else
                                        if origBoost ~= nil then
                                                char:SetAttribute("speedboost", origBoost)
                                                origBoost = nil
                                        end
                                end
                                -- скорость ходьбы
                                local hum = char:FindFirstChildOfClass("Humanoid")
                                if hum then
                                        if S.walkSpeedOn and (tonumber(S.walkSpeed) or 16) > 16 then
                                                hum.WalkSpeed = tonumber(S.walkSpeed) or 16
                                        end
                                        if (tonumber(S.jumpMult) or 100) ~= 100 then
                                                hum.JumpPower = 50 * (tonumber(S.jumpMult) or 100) / 100
                                        end
                                end
                        end
                end
        end)
end

--─────────────────────── Выживший: AutoParry ─────────────────────────
do
        local AP = { killers = {}, cdEnd = 0, last = 0, running = false, conns = {} }
        local PARRY_ANIM_BLOCK = { Idle = true, Walk = true, Run = true }

        local function killersList()
                local out = {}
                for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and E.roleOf(plr) == "Killer" then
                                local c = plr.Character
                                if c then table.insert(out, c) end
                        end
                end
                local ok, tagged = pcall(function() return CollectionService:GetTagged("Killer") end)
                if ok and tagged then
                        for _, m in ipairs(tagged) do
                                if m and m.Parent and not table.find(out, m) then table.insert(out, m) end
                        end
                end
                return out
        end

        local function busyKiller(k)
                local c = k:FindFirstChild("CheckInterractable")
                if c then
                        for _, a in ipairs({ "isVaulting", "isSliding", "isDroppingPallet", "isBreakingPallet", "isBreakingGen", "isHealing", "isUnhooking", "isExiting" }) do
                                if c:GetAttribute(a) then return true end
                        end
                end
                for _, a in ipairs({ "IsCarrying", "IsStunned", "Immobile" }) do
                        if E.truthy(k:GetAttribute(a)) then return true end
                end
                return false
        end

        local function wallBetween(kroot, root)
                if not S.parryWall then return false end
                local params = RaycastParams.new()
                params.FilterDescendantsInstances = { E.lchar() }
                params.FilterType = Enum.RaycastFilterType.Exclude
                local ok, hit = pcall(function()
                        return workspace:Raycast(root.Position, kroot.Position - root.Position, params)
                end)
                if ok and hit and hit.Instance and not hit.Instance:IsDescendantOf(kroot.Parent) then
                        return true
                end
                return false
        end

        local function facingMe(kroot, root)
                if not S.parryFacing then return true end
                local dir = (root.Position - kroot.Position)
                local flatDir = Vector3.new(dir.X, 0, dir.Z)
                local look = kroot.CFrame.LookVector
                local flatLook = Vector3.new(look.X, 0, look.Z)
                if flatDir.Magnitude < 0.5 or flatLook.Magnitude < 0.01 then return true end
                return flatLook.Unit:Dot(flatDir.Unit) > 0.25
        end

        local function parryRange()
                local base = tonumber(S.parryRange) or 14
                if S.parryPingComp then
                        base = base + E.ping() * 0.015
                end
                return base
        end

        local function fireParry(killer)
                local char, hum = E.lchar()
                if not char or not hum or hum.Health <= 0 then return end
                if E.truthy(E.readValue(char, "Knocked")) or E.truthy(E.readValue(char, "IsHooked")) or E.truthy(E.readValue(char, "IsCarried")) then return end
                if S.frenzyParry and E.truthy(killer:GetAttribute("Frenzy")) then return end
                if busyKiller(killer) and not S.frenzyParry then return end
                local now = os.clock()
                if now < AP.cdEnd or now - AP.last <= 0.5 then return end
                local tool = char:FindFirstChild("Parrying Dagger") or LocalPlayer.Backpack and LocalPlayer.Backpack:FindFirstChild("Parrying Dagger")
                if not tool then return end
                AP.last = now
                task.spawn(function()
                        pcall(function()
                                if tool.Parent ~= char and hum then
                                        hum:EquipTool(tool)
                                        task.wait(0.03)
                                end
                        end)
                        -- (1) нативный клиентский объект (если доступен)
                        local done = false
                        pcall(function()
                                if getgc and hookfunction then
                                        -- нативный ParryClient: пропускаем, т.к. требует hookfunction-модулей
                                end
                        end)
                        -- (2) именованный ремоут
                        local remote = E.remote("Remotes", "Items", "Parrying Dagger", "parry")
                        if remote then
                                remote:FireServer(char)
                                done = true
                        end
                        -- (3) активация тулза
                        if not done and tool:IsA("Tool") then
                                pcall(function() tool:Activate() end)
                        end
                        notify("AutoParry", "Паррия выполнена", "success")
                end)
        end

        local function checkParry(killer, hitbox)
                local root = E.lroot()
                local kroot = killer and killer:FindFirstChild("HumanoidRootPart")
                if not root or not kroot then return end
                local raw = (kroot.Position - root.Position).Magnitude
                local range = parryRange()
                local ok = false
                if hitbox and hitbox.Parent then
                        -- хитбокс атаки рядом с нами
                        local center = hitbox.Position
                        ok = (center - root.Position).Magnitude <= range + 4
                else
                        ok = raw <= range
                end
                if ok and facingMe(kroot, root) and not wallBetween(kroot, root) then
                        fireParry(killer)
                end
        end

        function E.parrySetRunning(on)
                if on and not AP.running then
                        AP.running = true
                        -- анимации убийцы
                        for _, k in ipairs(killersList()) do
                                local hum = k:FindFirstChildOfClass("Humanoid")
                                local anim = hum and hum:FindFirstChildOfClass("Animator")
                                if anim and not AP.conns[anim] then
                                        AP.conns[anim] = anim.AnimationPlayed:Connect(function(track)
                                                if not S.autoParry then return end
                                                if track.Looped then return end
                                                local nm = track.Animation and track.Animation.Name or ""
                                                if PARRY_ANIM_BLOCK[nm] then return end
                                                if track.TimePosition <= 0.45 then
                                                        checkParry(k, nil)
                                                end
                                        end)
                                end
                        end
                        -- хитбоксы
                        if not AP.conns.desc then
                                AP.conns.desc = workspace.DescendantAdded:Connect(function(part)
                                        if not S.autoParry or not part:IsA("BasePart") then return end
                                        local n = part.Name:lower()
                                        if n:find("hitbox") or n:find("collider") or n:find("swing") or n:find("slash") or n:match("^wallhitbox") then
                                                local root = E.lroot()
                                                if root and (part.Position - root.Position).Magnitude <= 30 then
                                                        for _, k in ipairs(killersList()) do
                                                                local kroot = k:FindFirstChild("HumanoidRootPart")
                                                                if kroot and (kroot.Position - root.Position).Magnitude < 15 then
                                                                        task.delay(0.05, function() checkParry(k, part) end)
                                                                        break
                                                                end
                                                        end
                                                end
                                        end
                                end)
                        end
                        -- кулдаун от сервера
                        if not AP.conns.result then
                                local res = E.remote("Remotes", "Items", "Parrying Dagger", "parryResult")
                                if res then
                                        AP.conns.result = res.OnClientEvent:Connect(function(_, cooldown)
                                                if type(cooldown) == "number" and cooldown > 0 then
                                                        AP.cdEnd = os.clock() + cooldown
                                                end
                                        end)
                                end
                        end
                elseif not on and AP.running then
                        AP.running = false
                        for _, c in pairs(AP.conns) do pcall(function() c:Disconnect() end) end
                        AP.conns = {}
                end
        end

        -- Круг паррии (CylinderHandleAdornment)
        local parryAdorn = nil
        task.spawn(function()
                while true do
                        task.wait(0.25)
                        if S.autoParry and S.parryEsp and E.alive() then
                                local root = E.lroot()
                                if root then
                                        if not parryAdorn or not parryAdorn.Parent then
                                                parryAdorn = Instance.new("CylinderHandleAdornment")
                                                parryAdorn.Name = "RockUI_ParryRange"
                                                parryAdorn.Height = 3
                                                parryAdorn.Radius = parryRange()
                                                parryAdorn.Color3 = Color3.fromRGB(0, 240, 255)
                                                parryAdorn.Transparency = 0.6
                                                parryAdorn.AlwaysOnTop = false
                                                parryAdorn.Adornee = root
                                                parryAdorn.Parent = root
                                        end
                                        parryAdorn.Radius = parryRange()
                                        parryAdorn.Visible = true
                                end
                        elseif parryAdorn then
                                parryAdorn.Visible = false
                        end
                end
        end)

        -- Обновление списка убийц раз в секунду
        task.spawn(function()
                while true do
                        task.wait(1)
                        if S.autoParry then
                                E.parrySetRunning(true)
                        else
                                E.parrySetRunning(false)
                        end
                end
        end)
end

--────────────────────── Выживший: скил-чеки ──────────────────────────
do
        local lastPress = 0
        local SKILL_ZONE = { ["Идеально"] = { 104, 114 }, ["Обычно"] = { 125, 155 } }

        local function findSkillGui()
                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                if not pg then return nil end
                return pg:FindFirstChild("SkillCheckPromptGui") or pg:FindFirstChild("SkillCheckPromptGui-con")
        end

        local function pressSkill()
                local now = os.clock()
                if now - lastPress < 0.08 then return end
                lastPress = now
                pcall(function()
                        local vim = game:FindService("VirtualInputManager") or (VirtualInputManager and VirtualInputManager or nil)
                        if vim then
                                vim:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                                task.delay(0.03, function()
                                        pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.Space, false, game) end)
                                end)
                        end
                end)
        end

        task.spawn(function()
                while true do
                        task.wait(0.03)
                        if S.autoSkill then
                                local gui = findSkillGui()
                                if gui and gui.Enabled then
                                        local check = gui:FindFirstChild("Check")
                                        if check and check.Visible then
                                                local line = check:FindFirstChild("Line")
                                                local goal = check:FindFirstChild("Goal")
                                                if line and goal then
                                                        local zmin, zmax
                                                        if S.skillMode == "Микс" then
                                                                if math.random(1, 100) <= (tonumber(S.perfectRate) or 100) then
                                                                        zmin, zmax = SKILL_ZONE["Идеально"][1], SKILL_ZONE["Идеально"][2]
                                                                else
                                                                        zmin, zmax = SKILL_ZONE["Обычно"][1], SKILL_ZONE["Обычно"][2]
                                                                end
                                                        else
                                                                local z = SKILL_ZONE[S.skillMode] or SKILL_ZONE["Идеально"]
                                                                zmin, zmax = z[1], z[2]
                                                        end
                                                        if S.instantSkill then
                                                                local rel = ((line.Rotation - goal.Rotation) % 360)
                                                                if rel < zmin or rel > zmax then
                                                                        pcall(function()
                                                                                line.Rotation = goal.Rotation + (zmin + zmax) / 2
                                                                        end)
                                                                        pressSkill()
                                                                end
                                                        else
                                                                local rel = ((line.Rotation - goal.Rotation) % 360)
                                                                if rel >= zmin and rel <= zmax then
                                                                        pressSkill()
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                        -- скорость скил-чеков
                        local char = E.lchar()
                        if char then
                                local want = (tonumber(S.skillSpeed) or 100) ~= 100
                                if want then
                                        local v = (tonumber(S.skillSpeed) or 100) < 20 and 0.2 or (100 / (tonumber(S.skillSpeed) or 100))
                                        char:SetAttribute("skillcheckspeed", v)
                                        char:SetAttribute("SkillCheckSpeed", v)
                                end
                        end
                end
        end)

        -- NoSkillChecks: прячем локальные скрипты скил-чеков
        local hiddenScripts = {}
        task.spawn(function()
                while true do
                        task.wait(1)
                        local char = E.lchar()
                        if char and S.noSkillChecks then
                                for _, sc in ipairs(char:GetDescendants()) do
                                        if sc:IsA("LocalScript") and sc.Name:lower():find("skillcheck") and sc.Parent then
                                                hiddenScripts[sc] = sc.Parent
                                                sc.Parent = nil
                                        end
                                end
                        elseif not S.noSkillChecks then
                                for sc, par in pairs(hiddenScripts) do
                                    pcall(function()
                                        if par then sc.Parent = par end
                                    end)
                                    hiddenScripts[sc] = nil
                                end
                        end
                end
        end)
end

--──────────────── Выживший: мгновенная лечение / ферма ───────────────
do
        -- InstantHeal
        task.spawn(function()
                while true do
                        task.wait(0.15)
                        if S.autoHeal then
                                local char, hum = E.lchar()
                                if char and hum then
                                        if E.truthy(E.readValue(char, "Knocked")) or E.truthy(E.readValue(LocalPlayer, "Knocked")) then
                                                if hum.Health < hum.MaxHealth then
                                                        hum.Health = hum.MaxHealth
                                                end
                                                pcall(function()
                                                        char:SetAttribute("Knocked", false)
                                                        LocalPlayer:SetAttribute("Knocked", false)
                                                end)
                                        end
                                end
                        end
                end
        end)

        -- Удалённый пульс ремонта (для фермы/спасения)
        function E.repairPulse(point, on)
                local remote = E.remote("Remotes", "Generator", "RepairEvent")
                local char = E.lchar()
                if remote and point and char then
                    pcall(function()
                        remote:FireServer(point, on and true or false, nil, E.GUID, char)
                    end)
                end
        end

        -- Автоферма выжившего (путь к генератору + пульс + бегство)
        local farmState = { path = nil, gen = nil, point = nil, moving = false }
        function E.farmTick()
                if not S.autoFarm then return end
                if E.myRole() ~= "Survivors" then return end
                local char, hum = E.lchar()
                local root = E.lroot()
                if not char or not hum or not root or hum.Health <= 0 then return end
                -- бегство от убийцы
                local fleeKiller = nil
                local minKd = math.huge
                for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LocalPlayer and E.roleOf(plr) == "Killer" and plr.Character then
                                local kr = plr.Character:FindFirstChild("HumanoidRootPart")
                                if kr then
                                        local d = (kr.Position - root.Position).Magnitude
                                        if d < minKd then minKd = d fleeKiller = kr end
                                end
                        end
                end
                if S.farmFlee and fleeKiller and minKd < 35 then
                        if farmState.point then E.repairPulse(farmState.point, false) farmState.point = nil end
                        local away = (root.Position - fleeKiller.Position)
                        local flat = Vector3.new(away.X, 0, away.Z)
                        if flat.Magnitude > 0.5 then
                                local dest = root.Position + flat.Unit * 20
                                hum:MoveTo(Vector3.new(dest.X, root.Position.Y, dest.Z))
                        end
                        return
                end
                -- спасение напарника с крюка
                if S.farmRescue then
                        for _, plr in ipairs(Players:GetPlayers()) do
                                if plr ~= LocalPlayer and plr.Character and E.truthy(E.readValue(plr.Character, "IsHooked")) then
                                        local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                                        if hrp and (hrp.Position - root.Position).Magnitude < 40 then
                                                hum:MoveTo(hrp.Position)
                                                farmState.moving = true
                                                return
                                        end
                                end
                        end
                end
                -- выбор генератора
                local best, bestScore, bestDist = nil, -math.huge, 0
                for obj in pairs(E.mapObjects.Generators or {}) do
                        if obj.Parent and not E.genCompleted(obj) then
                                local part = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
                                if part then
                                        local d = (part.Position - root.Position).Magnitude
                                        if d < 300 then
                                                local prog = E.genProgress(obj) or 0
                                                local score = prog - d * 0.5
                                                if score > bestScore then best, bestScore, bestDist = obj, score, d end
                                        end
                                end
                        end
                end
                if not best then return end
                if bestDist > 7 then
                        -- сбросить пульс при уходе
                        if farmState.gen ~= best and farmState.point then
                                E.repairPulse(farmState.point, false)
                                farmState.point = nil
                        end
                        farmState.gen = best
                        local speed = S.farmRun and math.clamp(tonumber(S.farmRunSpeed) or 24, 16, 30) or 16
                        pcall(function() hum.WalkSpeed = speed end)
                        if os.clock() - (farmState.nextPath or 0) > 1.2 then
                                farmState.nextPath = os.clock()
                                local ok = pcall(function()
                                        local path = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true, WaypointSpacing = 4 })
                                        path:ComputeAsync(root.Position, best:GetModelCFrame().Position)
                                        if path.Status == Enum.PathStatus.Success then
                                                local wps = path:GetWaypoints()
                                                local wp = wps[math.min(2, #wps)]
                                                if wp then hum:MoveTo(wp.Position) end
                                        else
                                                hum:MoveTo(best:GetModelCFrame().Position)
                                        end
                                end)
                                if not ok then
                                        local part = best:IsA("BasePart") and best or best.PrimaryPart or best:FindFirstChildWhichIsA("BasePart", true)
                                        if part then hum:MoveTo(part.Position) end
                                end
                        end
                        farmState.moving = true
                else
                        -- у генератора: найти point и держать пульс
                        if farmState.gen == best and farmState.point and farmState.point.Parent then
                                if os.clock() - (farmState.lastPulse or 0) > 1.5 then
                                        farmState.lastPulse = os.clock()
                                        E.repairPulse(farmState.point, true)
                                end
                        else
                                local point = nil
                                for _, ch in ipairs(best:GetChildren()) do
                                        if ch.Name:lower():find("point") then point = ch break end
                                end
                                if not point then
                                        local part = best:IsA("BasePart") and best or best.PrimaryPart or best:FindFirstChildWhichIsA("BasePart", true)
                                        point = part
                                end
                                farmState.gen = best
                                farmState.point = point
                                farmState.lastPulse = os.clock()
                                E.repairPulse(point, true)
                        end
                end
        end

        function E.farmStop()
                local hum = E.lchar()
                if farmState.point then E.repairPulse(farmState.point, false) end
                farmState.point = nil
                farmState.gen = nil
        end

        -- Кнопки-действия
        function E.selfUnhook()
                task.spawn(function()
                        notify("Спасение", "Последовательность запущена", "info")
                        local char, hum = E.lchar()
                        local root = E.lroot()
                        if not char or not root then return end
                        local saved = root.CFrame
                        -- ближайший генератор
                        local gen, gd = nil, math.huge
                        for obj in pairs(E.mapObjects.Generators or {}) do
                                if obj.Parent then
                                        local part = obj:IsA("BasePart") and obj or obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
                                        if part then
                                                local d = (part.Position - root.Position).Magnitude
                                                if d < gd then gd = d gen = part end
                                        end
                                end
                        end
                        if gen then
                                root.CFrame = gen.CFrame + Vector3.new(0, 3, 0)
                                local point = nil
                                for _, ch in ipairs(gen.Parent and gen.Parent:GetChildren() or {}) do
                                        if ch.Name:lower():find("point") then point = ch break end
                                end
                                E.repairPulse(point or gen, true)
                                task.wait(0.3)
                                E.repairPulse(point or gen, false)
                        end
                        -- прятаться под убийцей пока анти-кемп не зарядится
                        for i = 1, 200 do
                                if not (E.truthy(E.readValue(char, "IsHooked")) or E.truthy(E.readValue(char, "HookedProgress"))) then
                                        break
                                end
                                local charge = tonumber(E.readValue(char, "anticampCharge") or E.readValue(LocalPlayer, "anticampCharge") or E.readValue(char, "AntiCampCharge") or 0)
                                if charge >= 100 then break end
                                local kroot = nil
                                for _, plr in ipairs(Players:GetPlayers()) do
                                        if E.roleOf(plr) == "Killer" and plr.Character then
                                                kroot = plr.Character:FindFirstChild("HumanoidRootPart") or kroot
                                        end
                                end
                                if kroot then
                                        root.CFrame = CFrame.new(kroot.Position - Vector3.new(0, 16, 0))
                                        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                                end
                                task.wait(0.25)
                        end
                        root.CFrame = saved
                        local unhook = E.remote("Remotes", "Carry", "SelfUnHookEvent")
                        if unhook then
                                pcall(function() unhook:FireServer() end)
                                notify("Спасение", "SelfUnHook отправлен", "success")
                        else
                                notify("Спасение", "Ремоут SelfUnHookEvent не найден", "warn")
                        end
                end)
        end

        function E.dropAllPallets()
                task.spawn(function()
                        local char = E.lchar()
                        local remote = E.remote("Remotes", "Pallet", "PalletDropEvent")
                        if not remote then
                                notify("Доски", "Ремоут PalletDropEvent не найден", "warn")
                                return
                        end
                        local n = 0
                        for obj in pairs(E.mapObjects.Pallets or {}) do
                                if obj.Parent then
                                        local point = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
                                        if point then
                                                pcall(function()
                                                        remote:FireServer(point, point.Position, Vector3.new(0, 0, 0), E.GUID, char)
                                                end)
                                                n = n + 1
                                        end
                                end
                        end
                        notify("Доски", "Сброшено досок: " .. n, "success")
                end)
        end

        function E.tpEscape()
                task.spawn(function()
                        local root = E.lroot()
                        if not root then return end
                        local target, td = nil, math.huge
                        local ok = pcall(function()
                                for _, p in ipairs(workspace:GetDescendants()) do
                                        if p:IsA("BasePart") then
                                                local n = p.Name:lower()
                                                if n:find("finishline") or n:find("fininshline") or n:find("exitgate") then
                                                        local d = (p.Position - root.Position).Magnitude
                                                        if d < td then td = d target = p end
                                                end
                                        end
                                end
                        end)
                        if target then
                                root.CFrame = target.CFrame + Vector3.new(0, 4, 0)
                                notify("Телепорт", "К выходу", "success")
                        else
                                notify("Телепорт", "Финиш не найден", "warn")
                        end
                end)
        end
end

--─────────────────────────── УБИЙЦА ──────────────────────────────────
do
        local lastAttack = 0

        function E.killerAttack()
                local now = os.clock()
                if now - lastAttack < 0.35 then return false end
                lastAttack = now
                local remote = E.remote("Remotes", "Killers", "SlowAttack")
                if remote then
                        pcall(function() remote:FireServer(false) end)
                        return true
                end
                return false
        end

        -- KillAura + ферма убийцы
        task.spawn(function()
                while true do
                        task.wait(0.2)
                        if E.myRole() == "Killer" then
                                local char, hum = E.lchar()
                                local root = E.lroot()
                                if char and root and hum and hum.Health > 0 then
                                        local nearest, nd = nil, math.huge
                                        for _, plr in ipairs(Players:GetPlayers()) do
                                                if plr ~= LocalPlayer and E.roleOf(plr) == "Survivors" and plr.Character then
                                                        local c = plr.Character
                                                        if not E.truthy(E.readValue(c, "IsHooked")) and not E.truthy(E.readValue(c, "IsCarried")) then
                                                                local h = c:FindFirstChildOfClass("Humanoid")
                                                                local hr = c:FindFirstChild("HumanoidRootPart")
                                                                if h and h.Health > 0 and hr then
                                                                        local d = (hr.Position - root.Position).Magnitude
                                                                        if d < nd then nd = d nearest = hr end
                                                                end
                                                        end
                                                end
                                        end
                                        if nearest then
                                                if S.killAura and nd < 9 then
                                                        E.killerAttack()
                                                end
                                                if S.farmKiller then
                                                        if nd > 5 then
                                                                pcall(function() hum:MoveTo(nearest.Position) end)
                                                        else
                                                                E.killerAttack()
                                                        end
                                                end
                                        end
                                end
                        end
                end
        end)

        -- Двойной удар: OnClientEvent → повторная атака
        local dtConn = nil
        task.spawn(function()
                task.wait(1)
                local remote = E.remote("Remotes", "Killers", "SlowAttack")
                if remote then
                        dtConn = remote.OnClientEvent:Connect(function()
                                if S.doubleTap then
                                        task.delay(0.05, function() E.killerAttack() end)
                                end
                        end)
                end
        end)

        -- Бесконечный lunge / быстрая атака (патч контроллеров через getgc)
        local patched = {}
        function E.lungeApply()
                -- восстановить всё
                if not (S.lungeInfinite or S.fastAttack) then
                        for obj, saved in pairs(patched) do
                                pcall(function()
                                        if saved.maxHold then obj.maxHold = saved.maxHold end
                                        if saved.attackCooldown then obj.attackCooldown = saved.attackCooldown end
                                end)
                                patched[obj] = nil
                        end
                        return
                end
                local ok, gc = pcall(function() return getgc(true) end)
                if not ok or type(gc) ~= "table" then return end
                for _, obj in ipairs(gc) do
                        if type(obj) == "table" and not patched[obj] then
                                local isCtrl = false
                                pcall(function()
                                        if type(obj.maxHold) == "number" and obj.humanoid then isCtrl = "lunge" end
                                end)
                                pcall(function()
                                        if type(obj.attackCooldown) == "number" and obj.humanoid then isCtrl = "cd" end
                                end)
                                if isCtrl then
                                        patched[obj] = { maxHold = obj.maxHold, attackCooldown = obj.attackCooldown }
                                        if isCtrl == "lunge" and S.lungeInfinite then
                                                if S.lungeTime >= 999 then
                                                        obj.maxHold = math.huge
                                                else
                                                        obj.maxHold = tonumber(S.lungeTime) or 2
                                                end
                                        end
                                        if S.fastAttack then
                                                obj.attackCooldown = 0
                                        end
                                end
                        end
                end
        end

        task.spawn(function()
                while true do
                        task.wait(1)
                        pcall(E.lungeApply)
                end
        end)

        -- Мгновенный слом досок
        task.spawn(function()
                while true do
                        task.wait(0.3)
                        local char = E.lchar()
                        if char then
                                if S.breakFast and E.myRole() == "Killer" then
                                        char:SetAttribute("breakspeed", 10)
                                else
                                        if char:GetAttribute("breakspeed") == 10 then
                                                char:SetAttribute("breakspeed", 1)
                                        end
                                end
                        end
                end
        end)

        -- NoStun: удаляем стаб-хитбоксы рядом (по появлению)
        workspace.DescendantAdded:Connect(function(p)
                if S.noStun and E.myRole() == "Killer" and p:IsA("BasePart") and p.Name:lower():find("stun") then
                        task.delay(0.05, function()
                                local root = E.lroot()
                                if root and p.Parent and S.noStun and (p.Position - root.Position).Magnitude < 12 then
                                        pcall(function() p:Destroy() end)
                                end
                        end)
                end
        end)
end

--[[═══════════════════════════════════════════════════════════════════
        Часть D: визуальные оверлеи, профили конфигов, страницы вкладок
═══════════════════════════════════════════════════════════════════]]

--──────────────────────────── Прицел ─────────────────────────────────
do
        local guiC = Instance.new("ScreenGui")
        guiC.Name = "RockUI_Crosshair"
        guiC.ResetOnSpawn = false
        guiC.IgnoreGuiInset = true
        guiC.DisplayOrder = 880
        guiC.Parent = guiParent
        local holder = Instance.new("Frame")
        holder.AnchorPoint = Vector2.new(0.5, 0.5)
        holder.Position = UDim2.fromScale(0.5, 0.5)
        holder.Size = UDim2.fromOffset(4, 4)
        holder.BackgroundTransparency = 1
        holder.Parent = guiC
        local parts = {}
        local cacheKey = nil

        local function clear()
                for _, p in ipairs(parts) do p:Destroy() end
                parts = {}
        end

        local function build()
                clear()
                local col = rgb(S.crossColor or { 0, 255, 255 })
                local sc = (tonumber(S.crossSize) or 10) / 10
                local style = S.crossStyle or "Классика"
                local function frame(szX, szY, x, y, rot)
                        local f = Instance.new("Frame")
                        f.AnchorPoint = Vector2.new(0.5, 0.5)
                        f.Position = UDim2.fromOffset(x, y)
                        f.Size = UDim2.fromOffset(math.max(1, szX), math.max(1, szY))
                        f.Rotation = rot or 0
                        f.BackgroundColor3 = col
                        f.BorderSizePixel = 0
                        f.Parent = holder
                        local st = Instance.new("UIStroke")
                        st.Thickness = 1
                        st.Color = Color3.new(0, 0, 0)
                        st.Transparency = 0.3
                        st.Parent = f
                        table.insert(parts, f)
                        return f
                end
                local function dot(sz)
                        local f = frame(sz, sz, 0, 0)
                        local c = Instance.new("UICorner")
                        c.CornerRadius = UDim.new(1, 0)
                        c.Parent = f
                end
                local function ring(sz, th)
                        local f = Instance.new("Frame")
                        f.AnchorPoint = Vector2.new(0.5, 0.5)
                        f.Position = UDim2.fromOffset(0, 0)
                        f.Size = UDim2.fromOffset(sz, sz)
                        f.BackgroundTransparency = 1
                        f.Parent = holder
                        local c = Instance.new("UICorner")
                        c.CornerRadius = UDim.new(1, 0)
                        c.Parent = f
                        local st = Instance.new("UIStroke")
                        st.Thickness = math.max(1, th)
                        st.Color = col
                        st.Parent = f
                        local sh = Instance.new("UIStroke")
                        sh.Thickness = math.max(1, th)
                        sh.Color = Color3.new(0, 0, 0)
                        sh.Transparency = 0.5
                        sh.Parent = f
                        table.insert(parts, f)
                end
                if style == "Точка" or style == "Точка+Круг" or style == "Тактический" then
                        dot(math.max(2, 3 * sc))
                end
                if style == "Круг" or style == "Точка+Круг" then
                        ring(math.max(6, 12 * sc), math.max(1, 1.2 * sc))
                elseif style == "Тактический" then
                        ring(math.max(6, 14 * sc), math.max(1, 1.2 * sc))
                end
                if style == "Классика" or style == "Тактический" then
                        local len = 6 * sc
                        local th = math.max(1, 1.5 * sc)
                        local gap = len / 2 + 2
                        frame(len, th, 0, -gap - len / 2)
                        frame(len, th, 0, gap + len / 2)
                        frame(th, len, -gap - len / 2, 0)
                        frame(th, len, gap + len / 2, 0)
                        if style == "Тактический" then
                                local len2 = len * 2
                                frame(len2, th, 0, -gap - len - len2 / 2)
                                frame(len2, th, 0, gap + len + len2 / 2)
                        end
                end
        end

        task.spawn(function()
                while guiC.Parent do
                        task.wait(0.3)
                        local key = table.concat({ tostring(S.crosshair), tostring(S.crossStyle), tostring(S.crossColor and (S.crossColor[1] .. S.crossColor[2] .. S.crossColor[3]) or ""), tostring(S.crossSize) }, "|")
                        if key ~= cacheKey then
                                cacheKey = key
                                if S.crosshair then pcall(build) end
                        end
                        guiC.Enabled = S.crosshair and true or false
                end
        end)
end

--─────────────────── Инфо-баннер (карта/убийца/FPS/пинг) ─────────────
do
        local guiB = Instance.new("ScreenGui")
        guiB.Name = "RockUI_Banner"
        guiB.ResetOnSpawn = false
        guiB.IgnoreGuiInset = true
        guiB.DisplayOrder = 860
        guiB.Parent = guiParent
        local bar = Instance.new("Frame")
        bar.AnchorPoint = Vector2.new(0.5, 0)
        bar.Position = UDim2.new(0.5, 0, 0, 8)
        bar.AutomaticSize = Enum.AutomaticSize.XY
        bar.BackgroundColor3 = Color3.fromRGB(12, 12, 16)
        bar.BackgroundTransparency = 0.15
        bar.BorderSizePixel = 0
        bar.Parent = guiB
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 10)
        bc.Parent = bar
        local bst = Instance.new("UIStroke")
        bst.Thickness = 1
        bst.Color = Color3.fromRGB(60, 60, 75)
        bst.Transparency = 0.4
        bst.Parent = bar
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 6)
        pad.PaddingBottom = UDim.new(0, 6)
        pad.PaddingLeft = UDim.new(0, 10)
        pad.PaddingRight = UDim.new(0, 10)
        pad.Parent = bar
        local lay = Instance.new("UIListLayout")
        lay.FillDirection = Enum.FillDirection.Horizontal
        lay.Padding = UDim.new(0, 14)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = bar
        local chips = {}
        local function chip(order)
                local lb = Instance.new("TextLabel")
                lb.AutomaticSize = Enum.AutomaticSize.XY
                lb.Size = UDim2.fromOffset(0, 14)
                lb.BackgroundTransparency = 1
                lb.Font = Enum.Font.GothamMedium
                lb.TextSize = 12
                lb.RichText = true
                lb.TextColor3 = Color3.fromRGB(235, 235, 240)
                lb.LayoutOrder = order
                lb.Parent = bar
                chips[order] = lb
                return lb
        end
        local brandC = chip(1)
        local mapC = chip(2)
        local killerC = chip(3)
        local fpsC = chip(4)
        local pingC = chip(5)

        local frames = 0
        local fpsAcc = 0
        local fpsVal = 60
        RunService.RenderStepped:Connect(function(dt)
                frames = frames + 1
                fpsAcc = fpsAcc + dt
                if fpsAcc >= 1 then
                        fpsVal = math.floor(frames / fpsAcc + 0.5)
                        frames = 0
                        fpsAcc = 0
                end
        end)

        task.spawn(function()
                while guiB.Parent do
                        task.wait(1)
                        guiB.Enabled = S.banner and true or false
                        if S.banner then
                                local a = T().accent
                                local hex = string.format("#%02X%02X%02X", math.floor(a.R * 255), math.floor(a.G * 255), math.floor(a.B * 255))
                                brandC.Text = '<font color="' .. hex .. '"><b>RockUI</b></font>'
                                if S.bannerMap then
                                        local mapName = "Неизвестно"
                                        pcall(function()
                                                local m = workspace:FindFirstChild("Map")
                                                if m then mapName = m.Name end
                                        end)
                                        mapC.Text = '<b>Карта</b> ' .. mapName
                                        mapC.Visible = true
                                else
                                        mapC.Visible = false
                                end
                                if S.bannerKiller then
                                        local kn = "—"
                                        pcall(function()
                                                for _, plr in ipairs(Players:GetPlayers()) do
                                                        if plr ~= LocalPlayer and E.roleOf(plr) == "Killer" then
                                                                kn = plr.DisplayName
                                                                break
                                                        end
                                                end
                                        end)
                                        killerC.Text = '<b>Убийца</b> ' .. kn
                                        killerC.Visible = true
                                else
                                        killerC.Visible = false
                                end
                                if S.bannerFps then
                                        fpsC.Text = '<font color="#A8E6CF"><b>' .. fpsVal .. ' FPS</b></font>'
                                        fpsC.Visible = true
                                else
                                        fpsC.Visible = false
                                end
                                if S.bannerPing then
                                        pingC.Text = '<font color="#FFD3B6"><b>' .. E.round(E.ping()) .. 'мс</b></font>'
                                        pingC.Visible = true
                                else
                                        pingC.Visible = false
                                end
                        end
                end
        end)
end

--────────────── Камера: FOV, зум, фуллбрайт, без тумана ──────────────
do
        task.spawn(function()
                while true do
                        task.wait(0.5)
                        local cam = workspace.CurrentCamera
                        if cam then
                                pcall(function()
                                        local wantFov = tonumber(S.fov) or 70
                                        if math.abs(cam.FieldOfView - wantFov) > 0.5 then
                                                cam.FieldOfView = wantFov
                                        end
                                        if S.infZoom then
                                                if cam.MaxZoomDistance < 5000 then cam.MaxZoomDistance = 5000 end
                                        elseif S.zoomLock then
                                                local z = math.clamp(tonumber(S.cameraZoom) or 12.8, 0.5, 2000)
                                                if math.abs(cam.MaxZoomDistance - z) > 0.1 then cam.MaxZoomDistance = z end
                                        else
                                                if cam.MaxZoomDistance > 200 then cam.MaxZoomDistance = 128 end
                                        end
                                end)
                        end
                end
        end)
        task.spawn(function()
                while true do
                        task.wait(2)
                        local light = game:GetService("Lighting")
                        pcall(function()
                                if S.fullbright then
                                        if light.Brightness < 3 then light.Brightness = 3 end
                                        if light.ClockTime < 11 or light.ClockTime > 15 then light.ClockTime = 14 end
                                        if light.FogEnd < 100000 then light.FogEnd = 100000 end
                                        local amb = light.OutdoorAmbient
                                        if amb.R < 0.4 then light.OutdoorAmbient = Color3.fromRGB(140, 140, 140) end
                                end
                                if S.noFog then
                                        if light.FogEnd < 100000 then light.FogEnd = 100000 end
                                        for _, obj in ipairs(light:GetChildren()) do
                                                if obj:IsA("Atmosphere") and obj.Density > 0.1 then
                                                        obj.Density = 0.05
                                                end
                                        end
                                end
                        end)
                end
        end)
end

--────────────── Профили конфигов (writefile / listfiles) ─────────────
do
        local CFG_DIR = "RockUI"
        local PROF_DIR = CFG_DIR .. "/profiles"

        function E.listProfiles()
                local out = {}
                local ok, files = pcall(listfiles, PROF_DIR)
                if ok and type(files) == "table" then
                        for _, f in ipairs(files) do
                                local n = string.match(f, "([^/\\]+)%.json$")
                                if n then table.insert(out, n) end
                        end
                end
                return out
        end

        function E.saveProfile(name)
                name = tostring(name or ""):gsub("[%c/\\]", "")
                if name == "" then
                        notify("Профили", "Введите имя профиля", "warn")
                        return
                end
                pcall(makefolder, CFG_DIR)
                pcall(makefolder, PROF_DIR)
                local ok = pcall(function()
                        writefile(PROF_DIR .. "/" .. name .. ".json", HttpService:JSONEncode(S))
                end)
                if ok then
                        notify("Профили", "Профиль «" .. name .. "» сохранён", "success")
                else
                        notify("Профили", "writefile недоступен", "error")
                end
        end

        function E.loadProfile(name)
                local ok, data = pcall(function()
                        return HttpService:JSONDecode(readfile(PROF_DIR .. "/" .. tostring(name) .. ".json"))
                end)
                if ok and type(data) == "table" then
                        for k, v in pairs(data) do
                                local c = ctrlRefs[k]
                                if c then
                                        c.set(v, true)
                                elseif type(v) == "table" then
                                        S[k] = copyTable(v)
                                else
                                        S[k] = v
                                end
                        end
                        applyTheme(S.theme or "Тёмная", true)
                        applyVisuals()
                        applyOpacity()
                        pcall(E.applyBackdrop)
                        notify("Профили", "Профиль «" .. tostring(name) .. "» загружен", "success")
                else
                        notify("Профили", "Профиль не найден", "warn")
                end
        end

        function E.deleteProfile(name)
                local ok = pcall(function()
                        delfile(PROF_DIR .. "/" .. tostring(name) .. ".json")
                end)
                notify("Профили", ok and "Профиль удалён" or "Не удалось удалить", ok and "success" or "warn")
        end
end

--────────────── Всплывающий ввод текста (имя профиля) ────────────────
local function openTextPopup(anchor, title, def, onText)
        closePopup()
        local f = popupBase(anchor, 230, 104)
        label(f, title, 11, FONT_MED, "text", { Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 14) })
        local tb = mk("TextBox", {
                Position = UDim2.fromOffset(12, 32),
                Size = UDim2.new(1, -24, 0, 26),
                Text = def or "",
                PlaceholderText = "Имя профиля",
                Font = FONT_MED,
                TextSize = 11,
                ClearTextOnFocus = false,
                BackgroundColor3 = T().inset,
                TextColor3 = T().text,
        }, f)
        corner(tb, 8)
        paint(tb, "BackgroundColor3", "inset")
        paint(tb, "TextColor3", "text")
        local ok = mk("TextButton", {
                Text = "Сохранить",
                Font = FONT_MED,
                TextSize = 11,
                TextColor3 = Color3.new(1, 1, 1),
                BackgroundColor3 = T().accent,
                Position = UDim2.new(1, -12, 1, -12),
                AnchorPoint = Vector2.new(1, 1),
                Size = UDim2.fromOffset(96, 26),
                AutoButtonColor = false,
        }, f)
        corner(ok, 8)
        ok.Activated:Connect(function()
                local v = tb.Text
                if currentPopup == f then currentPopup = nil end
                f:Destroy()
                pcall(onText, v)
        end)
        currentPopup = f
end

--────────────── Карточка выбора клавиши функции ──────────────────────
local function openKeyPopupEx(anchor, onKey)
        closePopup()
        local f = popupBase(anchor, 212, 66)
        label(f, "Нажмите клавишу или ЛКМ/ПКМ…", 11, FONT_MED, "text", { Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 14) })
        label(f, "Esc — отмена", 10, FONT, "sub", { Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 12) })
        currentPopup = f
        local conn
        conn = UserInputService.InputBegan:Connect(function(input, gpe)
                if gpe then return end
                local name = nil
                local t = input.UserInputType
                if t == Enum.UserInputType.Keyboard then
                        name = input.KeyCode.Name
                elseif t == Enum.UserInputType.MouseButton1 then
                        name = "MB1"
                elseif t == Enum.UserInputType.MouseButton2 then
                        name = "MB2"
                elseif t == Enum.UserInputType.MouseButton3 then
                        name = "MB3"
                end
                if not name then return end
                conn:Disconnect()
                if currentPopup == f then currentPopup = nil end
                f:Destroy()
                if name ~= "Escape" then onKey(name) end
        end)
        f.Destroying:Connect(function()
                pcall(function() conn:Disconnect() end)
        end)
end

local function cardKeyEx(page, spec, order)
        local c, holder = baseCard(page, spec, order)
        local b = mk("TextButton", {
                Text = E.keyLabel(S[spec.key]),
                Font = FONT_MED,
                TextSize = 10,
                AutoButtonColor = false,
                Active = true,
                Size = UDim2.fromOffset(96, 24),
                BackgroundColor3 = T().badge,
                TextColor3 = T().text,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, 0, 0.5, 0),
        }, holder)
        corner(b, 8)
        paint(b, "TextColor3", "text")
        paint(b, "BackgroundColor3", "badge")
        ctrlRefs[spec.key] = {
                set = function(v)
                        S[spec.key] = v
                        b.Text = E.keyLabel(v)
                end,
                get = function() return S[spec.key] end,
        }
        b.Activated:Connect(function()
                click()
                openKeyPopupEx(b, function(name)
                        ctrlRefs[spec.key].set(name)
                        notify("Хоткей", spec.title .. ": " .. E.keyLabel(name), "success")
                        if E.refreshHotkeyOverlay then E.refreshHotkeyOverlay() end
                end)
        end)
        return c
end

--──────────────── V2: функции, перенесённые из A0 (VDOpenSRC) ────────
do
        E.vfx = {}

        local function vfxAdd(inst)
                table.insert(E.vfx, inst)
                return inst
        end

        -- Полная очистка созданных V2-эффектов
        function E.vfxClear()
                for _, inst in ipairs(E.vfx) do
                        pcall(function() inst:Destroy() end)
                end
                E.vfx = {}
        end

        -- 1) Перк-лоадаут (Remotes.Shop.EquipPerk / UnequipPerk)
        local PERKS = {
                "Нет", "None", "Group Project", "No Pain No Gain", "On Screen Fear", "Flowstate",
                "Adrenaline", "Sprint Burst", "Self Care", "Decisive Strike", "Dead Hard",
                "Iron Will", "Resilience", "Prove Thyself", "Kindred", "Spine Chill",
                "Urban Evasion", "Borrowed Time", "We're Gonna Live Forever", "Blast Mine", "Flashbang",
        }
        E.PERK_LIST = PERKS
        function E.perkApply()
                local ok, err = pcall(function()
                        local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                        local shop = remotes and remotes:FindFirstChild("Shop")
                        local unequip = shop and shop:FindFirstChild("UnequipPerk")
                        local equip = shop and shop:FindFirstChild("EquipPerk")
                        if not equip or not unequip then
                                error("ремоуты магазина не найдены (зайдите в раунд)")
                        end
                        unequip:FireServer(3)
                        task.wait(0.05)
                        unequip:FireServer(2)
                        task.wait(0.05)
                        unequip:FireServer(1)
                        task.wait(0.05)
                        local slots = { S.perk1, S.perk2, S.perk3 }
                        for i = 3, 1, -1 do
                                local p = slots[i]
                                if p and p ~= "Нет" and p ~= "None" and p ~= "" then
                                        equip:FireServer(p, i)
                                        task.wait(0.05)
                                end
                        end
                end)
                if ok then
                        notify("Перки", "Лоадаут применён", "success")
                else
                        notify("Перки", "Ошибка: " .. tostring(err), "error")
                end
        end

        -- 2) Радуга персонажа (Highlight: заливка или контур)
        local rainbowConn = nil
        function E.rainbowApply(on)
                if rainbowConn then
                        pcall(function() rainbowConn:Disconnect() end)
                        rainbowConn = nil
                end
                local function clearHighlight()
                        pcall(function()
                                local c = LocalPlayer.Character
                                local h = c and c:FindFirstChild("RockUI_Rainbow")
                                if h then h:Destroy() end
                        end)
                end
                clearHighlight()
                if not on then return end
                local hue = 0
                rainbowConn = RunService.RenderStepped:Connect(function(dt)
                        pcall(function()
                                local c = LocalPlayer.Character
                                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                                if not hrp then return end
                                local h = c:FindFirstChild("RockUI_Rainbow")
                                if S.rainbowMode == "Контур" and h then
                                        -- в режиме контура убираем заливку
                                        h.FillTransparency = 1
                                end
                                if not h then
                                        h = Instance.new("Highlight")
                                        h.Name = "RockUI_Rainbow"
                                        h.FillTransparency = (S.rainbowMode == "Контур") and 1 or 0.35
                                        h.OutlineTransparency = (S.rainbowMode == "Контур") and 0 or 1
                                        h.Parent = c
                                end
                                hue = (hue + dt * 0.35) % 1
                                local col = Color3.fromHSV(hue, 1, 1)
                                if S.rainbowMode == "Контур" then
                                        h.OutlineColor = col
                                        h.OutlineTransparency = 0
                                        h.FillTransparency = 1
                                else
                                        h.FillColor = col
                                        h.FillTransparency = 0.35
                                        h.OutlineTransparency = 1
                                end
                        end)
                end)
        end

        -- 3) Ходьба во время эмоута: держим WalkSpeed при зажатых WASD
        function E.walkEmoteApply(on)
                if not on then return end
                task.spawn(function()
                        while S.walkEmote do
                                task.wait(0.1)
                                pcall(function()
                                        local c = LocalPlayer.Character
                                        local h = c and c:FindFirstChildOfClass("Humanoid")
                                        if not h or h.Health <= 0 then return end
                                        local pressing = UserInputService:IsKeyDown(Enum.KeyCode.W)
                                                or UserInputService:IsKeyDown(Enum.KeyCode.A)
                                                or UserInputService:IsKeyDown(Enum.KeyCode.S)
                                                or UserInputService:IsKeyDown(Enum.KeyCode.D)
                                                or UserInputService:IsKeyDown(Enum.KeyCode.Up)
                                                or UserInputService:IsKeyDown(Enum.KeyCode.Down)
                                        if pressing and h.WalkSpeed < 4 and h.MoveDirection.Magnitude == 0 then
                                                h.WalkSpeed = 16
                                        end
                                end)
                        end
                end)
        end

        -- 4) Стоп-анимация
        function E.stopAnim()
                pcall(function()
                        local c = LocalPlayer.Character
                        local h = c and c:FindFirstChildOfClass("Humanoid")
                        local an = h and h:FindFirstChildOfClass("Animator")
                        if an then
                                for _, tr in ipairs(an:GetPlayingAnimationTracks()) do
                                        tr:Stop(0)
                                end
                        end
                end)
                notify("Анимации", "Все анимации остановлены", "info")
        end

        -- 5) Без ослепления фонариком (гасим Blur-эффекты)
        local blindConns = {}
        function E.noBlindApply(on)
                for _, cn in ipairs(blindConns) do
                        pcall(function() cn:Disconnect() end)
                end
                blindConns = {}
                if not on then return end
                local function scan(root)
                        pcall(function()
                                for _, e in ipairs(root:GetDescendants()) do
                                        if e:IsA("BlurEffect") and e.Size > 0 then
                                                e.Size = 0
                                        end
                                end
                        end)
                end
                scan(Lighting)
                pcall(function() scan(workspace.CurrentCamera) end)
                table.insert(blindConns, Lighting.DescendantAdded:Connect(function(e)
                        if e:IsA("BlurEffect") then
                                task.wait()
                                pcall(function() e.Size = 0 end)
                        end
                end))
                pcall(function()
                        table.insert(blindConns, workspace.CurrentCamera.DescendantAdded:Connect(function(e)
                                if e:IsA("BlurEffect") then
                                        task.wait()
                                        pcall(function() e.Size = 0 end)
                                end
                        end))
                end)
        end

        -- 6) Блокировка взаимодействия с досками/окнами (ProximityPrompt off)
        local blockedPrompts = {}
        local blockConn = nil
        local function isMapInteract(inst)
                local n = inst.Name:lower()
                local ok = pcall(function()
                        local p = inst.Parent
                        while p and p ~= workspace do
                                local pn = p.Name:lower()
                                if pn:find("pallet") or pn:find("window") or pn:find("vault") then return true end
                                p = p.Parent
                        end
                end)
                if ok and inst:IsA("ProximityPrompt") then
                        if n:find("pallet") or n:find("vault") or n:find("window") or n:find("vaulttrigger") then return true end
                end
                return ok
        end
        function E.blockInteractApply(on)
                if blockConn then
                        pcall(function() blockConn:Disconnect() end)
                        blockConn = nil
                end
                if not on then
                        for _, pr in ipairs(blockedPrompts) do
                                pcall(function() pr.Enabled = true end)
                        end
                        blockedPrompts = {}
                        return
                end
                blockedPrompts = {}
                pcall(function()
                        local map = workspace:FindFirstChild("Map")
                        local roots = { workspace }
                        if map then table.insert(roots, 1, map) end
                        for _, root in ipairs(roots) do
                                for _, pr in ipairs(root:GetDescendants()) do
                                        if pr:IsA("ProximityPrompt") and pr.Enabled and isMapInteract(pr) then
                                                pr.Enabled = false
                                                table.insert(blockedPrompts, pr)
                                        end
                                end
                        end
                end)
                blockConn = workspace.DescendantAdded:Connect(function(pr)
                        task.wait()
                        pcall(function()
                                if S.blockInteract and pr:IsA("ProximityPrompt") and pr.Enabled and isMapInteract(pr) then
                                        pr.Enabled = false
                                        table.insert(blockedPrompts, pr)
                                end
                            end)
                end)
        end

        -- 7) Без замедления после посадки (атрибут Speed как у убийцы в VD)
        local landConn = nil
        function E.noLandSlowApply(on)
                if landConn then
                        pcall(function() landConn:Disconnect() end)
                        landConn = nil
                end
                if not on then return end
                landConn = RunService.Heartbeat:Connect(function()
                        pcall(function()
                                local c = LocalPlayer.Character
                                local h = c and c:FindFirstChildOfClass("Humanoid")
                                if h and h:GetState() == Enum.HumanoidStateType.Landed then
                                        if c:GetAttribute("Speed") and c:GetAttribute("Speed") < 16 then
                                                c:SetAttribute("Speed", 16)
                                        end
                                end
                        end)
                end)
        end

        -- 8) Скрытые моды (Hidden): Leap/M2 без кулдауна (клиентская копия контроллера)
        do
                local hiddenActive = false
                function E.hiddenLeap()
                        if not S.hiddenMods or hiddenActive then return end
                        local c = LocalPlayer.Character
                        local hrp = c and c:FindFirstChild("HumanoidRootPart")
                        local h = c and c:FindFirstChildOfClass("Humanoid")
                        if not hrp or not h or h.Health <= 0 then return end
                        hiddenActive = true
                        pcall(function()
                                local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                                local kill = remotes and remotes:FindFirstChild("Killers")
                                local hidden = kill and kill:FindFirstChild("Hidden")
                                local leap = hidden and hidden:FindFirstChild("Leap")
                                if leap then leap:FireServer(true) end
                                -- прыжок по взгляду (как doAimableArchJump в A0)
                                local cam = workspace.CurrentCamera
                                h:ChangeState(Enum.HumanoidStateType.Physics)
                                local look = cam.CFrame.LookVector
                                local pitch = math.asin(math.clamp(look.Y, -1, 1))
                                local flat = Vector3.new(look.X, 0, look.Z)
                                if flat.Magnitude <= 0 then
                                        flat = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
                                end
                                local jm = (S.jumpMult or 100) / 100
                                local dm = (S.jumpDistMult or 100) / 100
                                hrp.Velocity = flat.Unit * (math.cos(pitch) * 0.3 + 0.7) * 65 * dm
                                        + Vector3.new(0, (math.max(0, math.sin(pitch)) * 30 + 20) * 1.5 * jm, 0)
                                task.delay(0.8, function()
                                        pcall(function()
                                                h:ChangeState(Enum.HumanoidStateType.Landed)
                                                if c then c:SetAttribute("Speed", 18.7) end
                                                if leap then leap:FireServer(false) end
                                        end)
                                        hiddenActive = false
                                end)
                        end)
                        task.delay(3, function() hiddenActive = false end)
                end

                function E.hiddenM2()
                        if not S.hiddenMods then return end
                        pcall(function()
                                local c = LocalPlayer.Character
                                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                                if not hrp then return end
                                local remotes = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
                                local kill = remotes and remotes:FindFirstChild("Killers")
                                local hidden = kill and kill:FindFirstChild("Hidden")
                                if not hidden then
                                        notify("Скрытые моды", "Ремоуты Hidden не найдены (нужен этот убийца)", "warn")
                                        return
                                end
                                local prep = hidden:FindFirstChild("preparem2")
                                local m2 = hidden:FindFirstChild("M2")
                                if prep then prep:Fire() end
                                local hitbox = Instance.new("Part")
                                hitbox.Size = Vector3.new(1, 3, 2)
                                hitbox.Transparency = 1
                                hitbox.CanCollide = false
                                hitbox.Massless = true
                                hitbox.CFrame = hrp.CFrame * CFrame.new(0, 0.5, -2)
                                hitbox.Name = "RockUI_M2Hitbox"
                                hitbox.Parent = c
                                local targets, wall = {}, false
                                local done = false
                                local function finish()
                                        if done then return end
                                        done = true
                                        pcall(function() hitbox:Destroy() end)
                                        if m2 then m2:FireServer(targets, wall) end
                                        if #targets > 0 then
                                                notify("Скрытые моды", "M2 попадание: " .. #targets, "success")
                                        end
                                end
                                hitbox.Touched:Connect(function(hit)
                                        if not hit or not hit.Parent then return end
                                        if hit == workspace.Terrain or hit:IsDescendantOf(c) then return end
                                        if hit:FindFirstAncestorWhichIsA("Accessory") then return end
                                        local mdl = hit:FindFirstAncestorOfClass("Model")
                                        if mdl and mdl ~= c and mdl:FindFirstChildOfClass("Humanoid") then
                                                if not mdl:GetAttribute("Knocked") and not mdl:GetAttribute("IsHooked") then
                                                        table.insert(targets, mdl)
                                                        finish()
                                                end
                                                return
                                        end
                                        if hit.Name ~= "Hurtbox" and hit.Transparency < 0.05 then
                                                wall = true
                                                finish()
                                        end
                                end)
                                task.delay(0.5, finish)
                        end)
                end
        end

        -- 9) Траектория копья Veil (линия баллистики при заряде)
        do
                local trajLine = nil
                function E.spearTrajRender()
                        local show = S.spearTraj and E.myRole() == "Killer"
                        if not show then
                                if trajLine then trajLine.Visible = false end
                                return
                        end
                        local cam = workspace.CurrentCamera
                        local c = LocalPlayer.Character
                        local hrp = c and c:FindFirstChild("HumanoidRootPart")
                        if not cam or not hrp then
                                if trajLine then trajLine.Visible = false end
                                return
                        end
                        if not Drawing or not trajLine then
                                if Drawing then
                                        trajLine = Drawing.new("Line")
                                        trajLine.Thickness = 2
                                        trajLine.Color = Color3.fromRGB(0, 255, 255)
                                        trajLine.Transparency = 0.9
                                end
                        end
                        if not trajLine then return end
                        local ok, from, to = pcall(function()
                                local origin = cam.CFrame.Position + cam.CFrame.LookVector * 2
                                local vel = cam.CFrame.LookVector * (S.spearSpeed or 165)
                                local dt = 0.016
                                for i = 1, 60 do
                                        vel = vel + Vector3.new(0, -(S.spearGravity or 98) * dt, 0)
                                        origin = origin + vel * dt
                                end
                                return cam.CFrame.Position, origin
                        end)
                        if ok and from and to then
                                local sp, ep = cam:WorldToViewportPoint(from), cam:WorldToViewportPoint(to)
                                trajLine.From = Vector2.new(sp.X, sp.Y)
                                trajLine.To = Vector2.new(ep.X, ep.Y)
                                trajLine.Visible = true
                        else
                                trajLine.Visible = false
                        end
                end
                RunService.RenderStepped:Connect(function()
                        pcall(E.spearTrajRender)
                end)
        end

        -- 10) Режим производительности (FPS Boost)
        local perfState = nil
        function E.perfApply(on)
                pcall(function()
                        if on then
                                if not perfState then
                                        perfState = { gs = Lighting.GlobalShadows }
                                end
                                Lighting.GlobalShadows = false
                                pcall(function() settings().Rendering.QualityLevel = 1 end)
                                task.spawn(function()
                                        for _, d in ipairs(workspace:GetDescendants()) do
                                                if d:IsA("ParticleEmitter") and d.Enabled then
                                                        d.Enabled = false
                                                end
                                                if d:IsA("Decal") or d:IsA("Texture") then
                                                        d.Transparency = 1
                                                end
                                        end
                                end)
                        else
                                if perfState then
                                        Lighting.GlobalShadows = perfState.gs
                                        perfState = nil
                                end
                                pcall(function() settings().Rendering.QualityLevel = 21 end)
                        end
                end)
        end

        -- 11) Лимит FPS (setfpscap)
        function E.fpsCapApply()
                pcall(function()
                        if setfpscap then
                                local map = { ["60"] = 60, ["120"] = 120, ["144"] = 144, ["240"] = 240 }
                                local v = map[S.fpsCap]
                                if S.fpsCap == "Без лимита" then
                                        setfpscap(1000)
                                elseif v then
                                        setfpscap(v)
                                end
                        end
                end)
        end

        -- 12) RTX-бустер (ColorCorrection)
        function E.rtxApply()
                local old = Lighting:FindFirstChild("RockUI_RTX")
                if old then old:Destroy() end
                if not S.rtxBoost then return end
                pcall(function()
                        local cc = Instance.new("ColorCorrectionEffect")
                        cc.Name = "RockUI_RTX"
                        cc.Saturation = (S.rtxSat or 25) / 100
                        cc.Contrast = (S.rtxContrast or 12) / 100
                        cc.Brightness = 0.02
                        cc.Parent = Lighting
                        vfxAdd(cc)
                end)
        end

        -- 13) Кинематик DOF
        function E.dofApply()
                local old = Lighting:FindFirstChild("RockUI_DOF")
                if old then old:Destroy() end
                if not S.cineDof then return end
                pcall(function()
                        local dof = Instance.new("DepthOfFieldEffect")
                        dof.Name = "RockUI_DOF"
                        dof.FarIntensity = 0.35
                        dof.FocusDistance = 22
                        dof.InfocusRadius = 12
                        dof.NearIntensity = 0.6
                        dof.Parent = Lighting
                        vfxAdd(dof)
                end)
        end

        -- 14) Свой туман
        local fogState = nil
        function E.fogApply()
                pcall(function()
                        if S.customFog then
                                if not fogState then
                                        fogState = { fs = Lighting.FogStart, fe = Lighting.FogEnd, fc = Lighting.FogColor }
                                end
                                local col = S.fogColor or { 120, 160, 200 }
                                Lighting.FogStart = S.fogStart or 0
                                Lighting.FogEnd = S.fogEnd or 800
                                Lighting.FogColor = Color3.fromRGB(col[1] or 120, col[2] or 160, col[3] or 200)
                        elseif fogState then
                                Lighting.FogStart = fogState.fs
                                Lighting.FogEnd = fogState.fe
                                Lighting.FogColor = fogState.fc
                                fogState = nil
                        end
                end)
        end

        -- 15) Свой свет (ambient + яркость)
        local lightState = nil
        function E.lightApply()
                pcall(function()
                        if S.customLight then
                                if not lightState then
                                        lightState = { a = Lighting.Ambient, oa = Lighting.OutdoorAmbient, b = Lighting.Brightness }
                                end
                                local col = S.lightColor or { 255, 255, 255 }
                                local c = Color3.fromRGB(col[1] or 255, col[2] or 255, col[3] or 255)
                                Lighting.Ambient = c
                                Lighting.OutdoorAmbient = c
                                Lighting.Brightness = (S.lightBright or 20) / 10
                        elseif lightState then
                                Lighting.Ambient = lightState.a
                                Lighting.OutdoorAmbient = lightState.oa
                                Lighting.Brightness = lightState.b
                                lightState = nil
                        end
                end)
        end

        -- 16) Солнечные лучи
        function E.raysApply()
                local old = Lighting:FindFirstChild("RockUI_V2Rays")
                if old then old:Destroy() end
                if not S.sunRays then return end
                pcall(function()
                        local r = Instance.new("SunRaysEffect")
                        r.Name = "RockUI_V2Rays"
                        r.Intensity = (S.sunRaysInt or 10) / 100
                        r.Parent = Lighting
                        vfxAdd(r)
                end)
        end

        -- 17) Скайбокс (пресеты из A0)
        local SKY_PRESETS = {
                ["Space Galaxy"] = {
                        Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296",
                        Ft = "rbxassetid://159454293", Lf = "rbxassetid://159454286",
                        Rt = "rbxassetid://159454300", Up = "rbxassetid://159454288",
                },
                ["Purple Nebula"] = {
                        Bk = "rbxassetid://605519965", Dn = "rbxassetid://605520184",
                        Ft = "rbxassetid://605520478", Lf = "rbxassetid://605520779",
                        Rt = "rbxassetid://605521175", Up = "rbxassetid://605521363",
                },
        }
        local skySaved = {}
        function E.skyApply()
                pcall(function()
                        local my = Lighting:FindFirstChild("RockUI_Sky")
                        if my then my:Destroy() end
                        if S.skybox == "Из игры" then
                                for _, sk in ipairs(skySaved) do
                                        if not sk.Parent then sk.Parent = Lighting end
                                end
                                skySaved = {}
                                return
                        end
                        local preset = SKY_PRESETS[S.skybox]
                        if not preset then return end
                        for _, sk in ipairs(Lighting:GetChildren()) do
                                if sk:IsA("Sky") and sk.Name ~= "RockUI_Sky" then
                                        if not table.find(skySaved, sk) then
                                                table.insert(skySaved, sk)
                                        end
                                        sk.Parent = nil
                                end
                        end
                        local sky = Instance.new("Sky")
                        sky.Name = "RockUI_Sky"
                        sky.SkyboxBk = preset.Bk
                        sky.SkyboxDn = preset.Dn
                        sky.SkyboxFt = preset.Ft
                        sky.SkyboxLf = preset.Lf
                        sky.SkyboxRt = preset.Rt
                        sky.SkyboxUp = preset.Up
                        sky.CelestialBodiesShown = true
                        sky.Parent = Lighting
                end)
        end

        -- 18) Аура-частицы (Hellfire из A0)
        function E.auraApply()
                pcall(function()
                        local c = LocalPlayer.Character
                        local hrp = c and c:FindFirstChild("HumanoidRootPart")
                        local old = hrp and hrp:FindFirstChild("RockUI_Aura")
                        if old then old:Destroy() end
                        if not S.auraFx or not hrp then return end
                        local col = S.auraColor or { 255, 120, 40 }
                        local pe = Instance.new("ParticleEmitter")
                        pe.Name = "RockUI_Aura"
                        pe.Texture = "rbxassetid://258128463"
                        pe.Color = ColorSequence.new(Color3.fromRGB(col[1] or 255, col[2] or 120, col[3] or 40))
                        pe.LightEmission = 1
                        pe.LightInfluence = 0
                        pe.Lifetime = NumberRange.new(0.5, 1.2)
                        pe.Speed = NumberRange.new(3, 7)
                        pe.SpreadAngle = Vector2.new(45, 45)
                        pe.Acceleration = Vector3.new(0, 12, 0)
                        pe.Rate = S.auraRate or 25
                        pe.Size = NumberSequence.new((S.auraSize or 10) / 10)
                        pe.Parent = hrp
                end)
        end

        -- 19) Кастомный звук завершения генератора
        local genSoundConn = nil
        local function normAssetId(txt)
                txt = tostring(txt or ""):gsub("%s+", "")
                if txt == "" then return "rbxassetid://124429695332529" end
                if txt:find("^rbxassetid://") or txt:find("^http") then return txt end
                local num = txt:match("%d+")
                if num then return "rbxassetid://" .. num end
                return txt
        end
        function E.playPreviewSound()
                pcall(function()
                        local s = Instance.new("Sound")
                        s.SoundId = normAssetId(S.genSoundId)
                        s.Volume = 1
                        s.Parent = workspace.CurrentCamera or workspace
                        s:Play()
                        task.delay(4, function() s:Destroy() end)
                end)
                notify("Звук генератора", "Проигрываю превью", "info")
        end
        function E.genSoundApply(on)
                if genSoundConn then
                        pcall(function() genSoundConn:Disconnect() end)
                        genSoundConn = nil
                end
                if not on then return end
                genSoundConn = workspace.DescendantAdded:Connect(function(obj)
                        if not obj:IsA("Sound") or obj.Name ~= "Done" then return end
                        local hb = obj.Parent
                        local gen = hb and hb.Parent
                        if not gen then return end
                        task.wait()
                        pcall(function()
                                local s = Instance.new("Sound")
                                s.SoundId = normAssetId(S.genSoundId)
                                s.Volume = 1
                                s.Parent = gen
                                s:Play()
                                task.delay(6, function() s:Destroy() end)
                        end)
                end)
        end

        -- 20) DBD-звуки скил-чеков (загрузка через writefile + getcustomasset)
        do
                local DBD_URLS = {
                        warning = "https://litter.catbox.moe/ecl7cj.wav",
                        great = "https://litter.catbox.moe/ll5kn5.ogg",
                        confirm = "https://litter.catbox.moe/74xuuk.ogg",
                }
                local dbdSoundsCache = {}
                local dbdConn = nil
                local function loadDbd(name)
                        if dbdSoundsCache[name] then return dbdSoundsCache[name] end
                        local ok, asset = pcall(function()
                                local path = "RockUI_DBD_" .. name .. ".bin"
                                if writefile and isfile and isfile(path) then
                                        return getcustomasset and getcustomasset(path)
                                end
                                local data = game:HttpGet(DBD_URLS[name])
                                writefile(path, data)
                                return getcustomasset and getcustomasset(path)
                        end)
                        if ok and asset then
                                dbdSoundsCache[name] = asset
                        end
                        return dbdSoundsCache[name]
                end
                local function playDbd(name, vol)
                        pcall(function()
                                local asset = loadDbd(name)
                                if not asset then return end
                                local s = Instance.new("Sound")
                                s.SoundId = asset
                                s.Volume = (S.dbdVolume or 30) / 30
                                s.Parent = workspace.CurrentCamera or workspace
                                s:Play()
                                task.delay(4, function() s:Destroy() end)
                        end)
                end
                function E.dbdSoundsApply(on)
                        if dbdConn then
                                pcall(function() dbdConn:Disconnect() end)
                                dbdConn = nil
                        end
                        if not on then return end
                        task.spawn(function()
                                for n in pairs(DBD_URLS) do
                                        pcall(loadDbd, n)
                                end
                        end)
                        pcall(function()
                                local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
                                if not pg then return end
                                dbdConn = pg.ChildAdded:Connect(function(ch)
                                        if ch.Name == "SkillCheckPromptGui" or ch.Name == "SkillCheckPromptGui-con" then
                                                playDbd("warning")
                                        end
                                end)
                        end)
                end
                E.dbdPlay = playDbd
        end

        -- 21) Список наблюдателей
        do
                local specGui = nil
                function E.spectatorApply(on)
                        if specGui then
                                specGui:Destroy()
                                specGui = nil
                        end
                        if not on then return end
                        pcall(function()
                                local gui = Instance.new("ScreenGui")
                                gui.Name = "RockUI_Spectators"
                                gui.ResetOnSpawn = false
                                gui.IgnoreGuiInset = true
                                gui.DisplayOrder = 880
                                gui.Parent = E.guiParent or game:GetService("CoreGui")
                                local box = Instance.new("Frame")
                                box.BackgroundColor3 = Color3.fromRGB(10, 16, 12)
                                box.BackgroundTransparency = 0.25
                                box.Size = UDim2.fromOffset(170, 30)
                                box.Position = UDim2.new(1, -182, 0, 8)
                                box.Parent = gui
                                Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
                                local title = Instance.new("TextLabel")
                                title.BackgroundTransparency = 1
                                title.Text = "Наблюдатели"
                                title.Font = Enum.Font.GothamBold
                                title.TextSize = 11
                                title.TextColor3 = Color3.fromRGB(140, 255, 200)
                                title.Size = UDim2.new(1, -12, 0, 22)
                                title.Position = UDim2.fromOffset(10, 4)
                                title.TextXAlignment = Enum.TextXAlignment.Left
                                title.Parent = box
                                local list = Instance.new("TextLabel")
                                list.Name = "List"
                                list.BackgroundTransparency = 1
                                list.Text = "—"
                                list.Font = Enum.Font.Gotham
                                list.TextSize = 10
                                list.TextColor3 = Color3.fromRGB(225, 235, 230)
                                list.Position = UDim2.fromOffset(10, 24)
                                list.Size = UDim2.new(1, -20, 0, 16)
                                list.TextXAlignment = Enum.TextXAlignment.Left
                                list.Parent = box
                                specGui = gui
                                task.spawn(function()
                                        while S.spectators and gui.Parent do
                                                local names = {}
                                                pcall(function()
                                                        for _, pl in ipairs(Players:GetPlayers()) do
                                                                local tm = pl.Team and pl.Team.Name:lower() or ""
                                                                if tm:find("spectat") then
                                                                        table.insert(names, pl.DisplayName)
                                                                end
                                                        end
                                                end)
                                                pcall(function()
                                                        list.Text = (#names > 0) and table.concat(names, ", ") or "—"
                                                        box.Size = UDim2.fromOffset(170, 30 + math.max(1, #names) * 14)
                                                        list.Size = UDim2.new(1, -20, 0, math.max(1, #names) * 14 + 4)
                                                end)
                                                task.wait(1)
                                        end
                                        if gui then gui:Destroy() specGui = nil end
                                end)
                        end)
                end
        end
end

--────────────────── Слушатели боковых эффектов ───────────────────────
do
        local watchPrev = {}
        local watchers = {
                { key = "noclipVaults", fn = function(v) E.noclipVaultsApply(v) end },
                { key = "autoParry", fn = function(v) E.parrySetRunning(v) end },
                { key = "autoFarm", fn = function(v) if not v then E.farmStop() end end },
                { key = "silentAim", fn = function(v) if v then pcall(E.installBridge) end end },
                { key = "backdropStyle", fn = function() pcall(E.applyBackdrop) end },
                { key = "backdropIntensity", fn = function() pcall(E.applyBackdrop) end },
                { key = "backdropMotion", fn = function() pcall(E.applyBackdrop) end },
                -- V2 (A0-перенос)
                { key = "rainbowChar", fn = function(v) pcall(E.rainbowApply, v) end },
                { key = "rainbowMode", fn = function(v) if S.rainbowChar then pcall(E.rainbowApply, false) pcall(E.rainbowApply, true) end end },
                { key = "walkEmote", fn = function(v) pcall(E.walkEmoteApply, v) end },
                { key = "noBlind", fn = function(v) pcall(E.noBlindApply, v) end },
                { key = "blockInteract", fn = function(v) pcall(E.blockInteractApply, v) end },
                { key = "noLandSlow", fn = function(v) pcall(E.noLandSlowApply, v) end },
                { key = "perfMode", fn = function(v) pcall(E.perfApply, v) end },
                { key = "fpsCap", fn = function() pcall(E.fpsCapApply) end },
                { key = "rtxBoost", fn = function() pcall(E.rtxApply) end },
                { key = "rtxSat", fn = function() if S.rtxBoost then pcall(E.rtxApply) end end },
                { key = "rtxContrast", fn = function() if S.rtxBoost then pcall(E.rtxApply) end end },
                { key = "cineDof", fn = function() pcall(E.dofApply) end },
                { key = "customFog", fn = function() pcall(E.fogApply) end },
                { key = "fogStart", fn = function() if S.customFog then pcall(E.fogApply) end end },
                { key = "fogEnd", fn = function() if S.customFog then pcall(E.fogApply) end end },
                { key = "customLight", fn = function() pcall(E.lightApply) end },
                { key = "lightBright", fn = function() if S.customLight then pcall(E.lightApply) end end },
                { key = "sunRays", fn = function() pcall(E.raysApply) end },
                { key = "sunRaysInt", fn = function() if S.sunRays then pcall(E.raysApply) end end },
                { key = "skybox", fn = function() pcall(E.skyApply) end },
                { key = "auraFx", fn = function() pcall(E.auraApply) end },
                { key = "auraRate", fn = function() if S.auraFx then pcall(E.auraApply) end end },
                { key = "auraSize", fn = function() if S.auraFx then pcall(E.auraApply) end end },
                { key = "genSound", fn = function(v) pcall(E.genSoundApply, v) end },
                { key = "dbdSounds", fn = function(v) pcall(E.dbdSoundsApply, v) end },
                { key = "spectators", fn = function(v) pcall(E.spectatorApply, v) end },
        }
        task.spawn(function()
                while true do
                        task.wait(0.3)
                        for _, w in ipairs(watchers) do
                                local v = S[w.key] and true or false
                                if v == false and type(S[w.key]) == "string" then v = S[w.key] end
                                if watchPrev[w.key] ~= v then
                                        watchPrev[w.key] = v
                                        pcall(w.fn, v)
                                end
                        end
                end
        end)
end

--────────────────────────── Хоткеи функций ───────────────────────────
do
        local function toggleNotify(name, v)
                notify(name, v and "включено" or "выключено", v and "success" or "info")
        end
        local function mkToggle(key, name)
                return function()
                        S[key] = not S[key]
                        toggleNotify(name, S[key])
                        if E.refreshHotkeyOverlay then E.refreshHotkeyOverlay() end
                end
        end
        E.registerHotkey({ key = "keyESP", name = "ESP", toggle = mkToggle("esp", "ESP"), active = function() return S.esp end })
        E.registerHotkey({ key = "keyParry", name = "Авто-паррия", toggle = mkToggle("autoParry", "Авто-паррия"), active = function() return S.autoParry end })
        E.registerHotkey({ key = "keySkill", name = "Авто-скилчек", toggle = mkToggle("autoSkill", "Авто-скилчек"), active = function() return S.autoSkill end })
        E.registerHotkey({
                key = "keySpeed", name = "Слот скорости",
                toggle = function()
                        if not S.customSpeeds then
                                notify("Скорость", "Включите «Клавиши скорости» в разделе Выживший", "warn")
                                return
                        end
                        E.customSpeedSlot = (E.customSpeedSlot + 1) % 4
                        local names = { "обычный", tostring(S.cs1), tostring(S.cs2), tostring(S.cs3) }
                        notify("Скорость", "Слот: " .. names[E.customSpeedSlot + 1], "info")
                end,
                active = function() return S.customSpeeds and E.customSpeedSlot > 0 end,
        })
        E.registerHotkey({ key = "keyMoon", name = "Муунвок", toggle = mkToggle("moonwalk", "Муунвок"), active = function() return S.moonwalk end })
        E.registerHotkey({ key = "keyNoclip", name = "Ноклип", toggle = mkToggle("noclip", "Ноклип"), active = function() return S.noclip end })
        E.registerHotkey({ key = "keyFly", name = "Полёт", toggle = mkToggle("fly", "Полёт"), active = function() return S.fly end })
        E.registerHotkey({ key = "keyVaults", name = "Быстрое окно", toggle = mkToggle("vaultFast", "Быстрое окно"), active = function() return S.vaultFast end })
        E.registerHotkey({ key = "keyDrop", name = "Сброс досок", toggle = function() E.dropAllPallets() end, active = function() return false end })
        E.registerHotkey({ key = "keyDouble", name = "Двойной удар", toggle = mkToggle("doubleTap", "Двойной удар"), active = function() return S.doubleTap end })
        E.registerHotkey({ key = "keyNoclipV", name = "Ноклип окон", toggle = mkToggle("noclipVaults", "Ноклип окон"), active = function() return S.noclipVaults end })
        E.registerHotkey({ key = "keyFake", name = "Фейклаг", toggle = mkToggle("fakeLag", "Фейклаг"), active = function() return S.fakeLag end })
        -- V2 (A0-перенос)
        E.registerHotkey({ key = "keyHeal", name = "Мгнов. лечение", toggle = mkToggle("autoHeal", "Мгнов. лечение"), active = function() return S.autoHeal end })
        E.registerHotkey({ key = "keyTraj", name = "Траектория копья", toggle = mkToggle("spearTraj", "Траектория копья"), active = function() return S.spearTraj end })
        E.registerHotkey({ key = "keyPerf", name = "FPS Boost", toggle = mkToggle("perfMode", "FPS Boost"), active = function() return S.perfMode end })
        E.registerHotkey({ key = "keyStopAnim", name = "Стоп-анимация", toggle = function() E.stopAnim() end, active = function() return false end })
        E.registerHotkey({ key = "keyHiddenLeap", name = "Leap без КД", toggle = function() E.hiddenLeap() end, active = function() return S.hiddenMods end })
        E.registerHotkey({ key = "keyHiddenM2", name = "M2 без КД", toggle = function() E.hiddenM2() end, active = function() return S.hiddenMods end })
end

--────────────────────── Страницы вкладок ( cards ) ───────────────────
local PANEL_DATA = { profiles = nil }

PAGE_BUILD.aim = function(sf)
        local o = 1
        cardToggle(sf, {
                title = "Тихий аим", sub = "Правит направление выстрела (Twist of Fate / копьё)",
                featured = true, key = "silentAim", cw = 60,
                onSet = function(v)
                        if v then pcall(E.installBridge) end
                        notify("Тихий аим", v and "включён" or "выключен", v and "success" or "info")
                end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Радиус сайлента", sub = "Радиус захвата цели в пикселях", key = "silentFov", min = 20, max = 600 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Приоритет цели", key = "silentPriority", bw = 110,
                options = { "Ближайший", "Дальнейший", "Раненый", "Здоровый" },
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Цель", key = "silentTarget", bw = 110,
                options = { "Убийца", "Выжившие", "Обе команды" },
        }, o) o = o + 1
        cardToggle(sf, { title = "Предсказание", sub = "Баллистический расчёт попадания", key = "prediction", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость снаряда", key = "projSpeed", min = 100, max = 1500 }, o) o = o + 1
        cardToggle(sf, {
                title = "Аимбот револьвера", sub = "Наводит камеру на цель при зажатии клавиши",
                featured = true, key = "revAim", cw = 60,
                onSet = function(v) notify("Аимбот", v and "револьвер включён" or "револьвер выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Клавиша аимбота", key = "revKey", bw = 90,
                options = { "ПКМ", "ЛКМ", "СКМ" },
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Часть тела", key = "revPart", bw = 110,
                options = { "Голова", "Верх торса", "Торс", "Корневая" },
        }, o) o = o + 1
        cardSlider(sf, { title = "Плавность наводки", sub = "0 — мгновенно", key = "revSmooth", min = 0, max = 100 }, o) o = o + 1
        cardSlider(sf, { title = "Радиус аимбота", key = "revFov", min = 20, max = 600 }, o) o = o + 1
        cardSlider(sf, { title = "Смещение X", key = "revOffsetX", min = -50, max = 50 }, o) o = o + 1
        cardSlider(sf, { title = "Смещение Y", key = "revOffsetY", min = -50, max = 50 }, o) o = o + 1
        cardToggle(sf, { title = "Показывать FOV", key = "revShowFov", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Предсказание револьвера", key = "revPrediction", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость пули", key = "revBulletSpeed", min = 100, max = 1500 }, o) o = o + 1
        cardToggle(sf, {
                title = "Аимбот копья", sub = "Баллистика с учётом гравитации и упреждения",
                featured = true, key = "spearAim", cw = 60,
                onSet = function(v) notify("Копьё", v and "аимбот включён" or "аимбот выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Клавиша копья", key = "spearKey", bw = 90,
                options = { "ПКМ", "ЛКМ", "СКМ" },
        }, o) o = o + 1
        cardSlider(sf, { title = "Плавность копья", key = "spearSmooth", min = 0, max = 100 }, o) o = o + 1
        cardSlider(sf, { title = "Радиус копья", key = "spearFov", min = 20, max = 600 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость копья", key = "spearSpeed", min = 50, max = 165 }, o) o = o + 1
        cardSlider(sf, { title = "Гравитация", key = "spearGravity", min = 40, max = 140 }, o) o = o + 1
        cardSlider(sf, { title = "Упреждение %", key = "spearLead", min = 0, max = 100 }, o) o = o + 1
        cardSlider(sf, { title = "Прицел по высоте", key = "spearVertical", min = 0, max = 100 }, o) o = o + 1
end

PAGE_BUILD.esp = function(sf)
        local o = 1
        cardToggle(sf, {
                title = "ESP", sub = "Главный переключатель подсветки",
                featured = true, key = "esp", cw = 60,
                onSet = function(v) notify("ESP", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Убийцы", key = "espKiller", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Выжившие", key = "espSurvivor", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Боты", sub = "NPC-модели карты", key = "espBots", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Показывать себя", key = "espMe", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Аура", sub = "Подсветка сквозь стены", key = "espAura", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Имена", key = "espNames", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Дистанция", key = "espDistance", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Состояние", sub = "Здоров / ранен / нокнут / крюк", key = "espHealth", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Счётчик крюков", key = "espHooks", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Цензура ников", key = "espCensor", cw = 60 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Стиль", key = "espStyle", bw = 110,
                options = { "Стандарт", "Компакт", "Мини", "Аура" },
        }, o) o = o + 1
        cardSlider(sf, { title = "Размер текста", key = "espTextSize", min = 8, max = 20 }, o) o = o + 1
        cardSlider(sf, { title = "Заполнение %", key = "espFillT", min = 0, max = 90 }, o) o = o + 1
        cardSlider(sf, { title = "Контур %", key = "espOutlineT", min = 0, max = 90 }, o) o = o + 1
        cardToggle(sf, { title = "Затухание по дистанции", key = "espFade", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Начало затухания", key = "espFadeStart", min = 20, max = 300 }, o) o = o + 1
        cardSlider(sf, { title = "Полное затухание", key = "espFadeMax", min = 50, max = 500 }, o) o = o + 1
        cardSlider(sf, { title = "Дистанция ESP", key = "espRange", min = 50, max = 5000 }, o) o = o + 1
        -- объекты карты
        cardToggle(sf, { title = "Генераторы", sub = "Прогресс / ETA / тревога", key = "espGenerators", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Прогресс генераторов", key = "espGenProgress", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "ETA генераторов", key = "espGenEta", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Тревога генераторов", sub = "Отметка при пороге %", key = "espGenAlert", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Порог тревоги %", key = "espGenAlertAt", min = 50, max = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Крюки", key = "espHooksObj", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Доски", key = "espPallets", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Окна", key = "espVaults", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Выходы", key = "espGates", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Кровь", key = "espBlood", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "SCP", key = "espSCP", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Капканы", key = "espTraps", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Тыквы", key = "espPumpkins", cw = 60 }, o) o = o + 1
        -- трейсеры
        cardToggle(sf, { title = "Трейсеры", sub = "Линии к игрокам", key = "espTracers", cw = 60 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Цель трейсеров", key = "espTracerTarget", bw = 110,
                options = { "Все", "Убийцы", "Выжившие" },
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Начало трейсера", key = "espTracerOrigin", bw = 110,
                options = { "Снизу", "Центр", "Сверху" },
        }, o) o = o + 1
        -- цвета
        cardToggle(sf, { title = "Радар", sub = "Круглая миникарта сверху справа", key = "radar", cw = 60 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: убийца", key = "espColorKiller", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: выживший", key = "espColorSurv", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: раненый", key = "espColorInjured", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: нокнут", key = "espColorKnocked", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: я", key = "espColorMe", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: генератор", key = "espColorGen", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: крюк", key = "espColorHook", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: доска", key = "espColorPallet", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: окно", key = "espColorVault", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: выход", key = "espColorGate", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: кровь", key = "espColorBlood", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: SCP", key = "espColorSCP", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: капкан", key = "espColorTrap", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: тыква", key = "espColorPumpkin", cw = 52 }, o) o = o + 1
        cardColor(sf, { title = "Цвет: трейсер", key = "espColorTracer", cw = 52 }, o) o = o + 1
end

PAGE_BUILD.survivor = function(sf)
        local o = 1
        cardToggle(sf, {
                title = "Авто-паррия", sub = "Отбивает атаки убийцы кинжалом",
                featured = true, key = "autoParry", cw = 60,
                onSet = function(v) notify("Паррия", v and "включена" or "выключена", v and "success" or "info") end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Радиус паррии", key = "parryRange", min = 5, max = 30 }, o) o = o + 1
        cardToggle(sf, { title = "Компенсация пинга", key = "parryPingComp", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Проверка направления", key = "parryFacing", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Проверка стен", key = "parryWall", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Круг паррии", sub = "Визуальный радиус вокруг вас", key = "parryEsp", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Frenzy-паррия", key = "frenzyParry", cw = 60 }, o) o = o + 1
        cardToggle(sf, {
                title = "Авто-скил-чек", sub = "Идеальное попадание по зоне",
                featured = true, key = "autoSkill", cw = 60,
                onSet = function(v) notify("Скил-чек", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Мгновенный", sub = "Телепорт стрелки в зону", key = "instantSkill", cw = 60 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Режим", key = "skillMode", bw = 110,
                options = { "Идеально", "Обычно", "Микс" },
        }, o) o = o + 1
        cardSlider(sf, { title = "Шанс идеала %", sub = "Для режима «Микс»", key = "perfectRate", min = 0, max = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Без скил-чеков", sub = "Отключает проверку навыков", key = "noSkillChecks", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость чеков %", key = "skillSpeed", min = 20, max = 200 }, o) o = o + 1
        cardToggle(sf, {
                title = "Ускорение", sub = "Атрибут speedboost (как в A0)",
                featured = true, key = "speedBoost", cw = 60,
                onSet = function(v) notify("Ускорение", v and "включено" or "выключено", v and "success" or "info") end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Множитель %", sub = "1.30 = +30%", key = "boostMult", min = 0, max = 100 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Команда", key = "boostTeam", bw = 110,
                options = { "Обе", "Выжившие", "Убийца" },
        }, o) o = o + 1
        cardToggle(sf, { title = "Учитывать перки", key = "countPerks", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Клавиши скорости", sub = "Переключение слотов хоткеем", key = "customSpeeds", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Слот 1", key = "cs1", min = 1, max = 3, fmt = function(v) return string.format("x%.2f", v) end }, o) o = o + 1
        cardSlider(sf, { title = "Слот 2", key = "cs2", min = 1, max = 3, fmt = function(v) return string.format("x%.2f", v) end }, o) o = o + 1
        cardSlider(sf, { title = "Слот 3", key = "cs3", min = 1, max = 3, fmt = function(v) return string.format("x%.2f", v) end }, o) o = o + 1
        cardToggle(sf, { title = "Быстрое восстановление", key = "quickRecovery", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Идеальная посадка", key = "perfectLanding", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Быстрое окно", sub = "Vault fast=true (мост)", key = "vaultFast", cw = 60 }, o) o = o + 1
        cardToggle(sf, {
                title = "Авто-ферма", sub = "Путь к генераторам + пульс ремонта",
                featured = true, key = "autoFarm", cw = 60,
                onSet = function(v) notify("Ферма", v and "включена" or "выключена", v and "success" or "info") end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Бежать на ферме", key = "farmRun", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость бега", key = "farmRunSpeed", min = 16, max = 30 }, o) o = o + 1
        cardToggle(sf, { title = "Бегство от убийцы", key = "farmFlee", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Спасение напарников", key = "farmRescue", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Мгновенное лечение", sub = "Сбрасывает Knocked при нокауте", key = "autoHeal", cw = 60 }, o) o = o + 1
        cardButton(sf, { title = "Спастись с крючка", sub = "Анти-кемп заряд + SelfUnHook", label = "Пуск", accent = true, fn = function() E.selfUnhook() end, cw = 76 }, o) o = o + 1
        cardButton(sf, { title = "Сбросить все доски", sub = "PalletDropEvent по карте", label = "Сброс", fn = function() E.dropAllPallets() end, cw = 90 }, o) o = o + 1
        cardButton(sf, { title = "Телепорт к выходу", sub = "К ближайшему финишу", label = "ТП", fn = function() E.tpEscape() end, cw = 60 }, o) o = o + 1
        -- A0-перенос
        cardToggle(sf, {
                title = "Радуга персонажа", sub = "Плавающее подсвечивание (A0)",
                featured = true, key = "rainbowChar", cw = 60,
                onSet = function(v) notify("Радуга", v and "включена" or "выключена", v and "success" or "info") end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Режим радуги", key = "rainbowMode", bw = 110,
                options = { "Аура", "Контур" },
                onSet = function()
                        if S.rainbowChar then
                                pcall(E.rainbowApply, false)
                                pcall(E.rainbowApply, true)
                        end
                end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Ходьба во время эмоута", sub = "WASD работает под анимацией", key = "walkEmote", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Без ослепления", sub = "Гасит Blur от фонарика", key = "noBlind", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Блок досок/окон", sub = "Запрещает взаимодействие (маппер)", key = "blockInteract", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Без замедления после падения", sub = "Атрибут Speed не просаживается", key = "noLandSlow", cw = 60 }, o) o = o + 1
        cardButton(sf, { title = "Стоп-анимация", sub = "Сбрасывает все проигрываемые анимации", label = "Стоп", fn = function() E.stopAnim() end, cw = 76 }, o) o = o + 1
        -- Перк-лоадаут
        cardDropdown(sf, {
                title = "Перк слот 1", sub = "Применение через Remotes.Shop", key = "perk1", bw = 120,
                options = E.PERK_LIST,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Перк слот 2", key = "perk2", bw = 120,
                options = E.PERK_LIST,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Перк слот 3", key = "perk3", bw = 120,
                options = E.PERK_LIST,
        }, o) o = o + 1
        cardButton(sf, { title = "Применить перки", sub = "Требуется быть в раунде", label = "Экипировать", accent = true, fn = function() E.perkApply() end, cw = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Список наблюдателей", sub = "Кто смотрит за вами сверху справа", key = "spectators", cw = 60 }, o) o = o + 1
end

PAGE_BUILD.killer = function(sf)
        local o = 1
        cardToggle(sf, {
                title = "Аура убийства", sub = "Автоатака выживших в радиусе",
                featured = true, key = "killAura", cw = 60,
                onSet = function(v) notify("Аура", v and "включена" or "выключена", v and "success" or "info") end,
        }, o) o = o + 1
        cardToggle(sf, {
                title = "Бесконечный lunge", sub = "Рывок без ограничения",
                featured = true, key = "lungeInfinite", cw = 60,
                onSet = function(v) notify("Lunge", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Длительность lunge", sub = "999 = бесконечно", key = "lungeTime", min = 1, max = 999 }, o) o = o + 1
        cardToggle(sf, { title = "Двойной удар", sub = "Повторная атака (SlowAttack)", key = "doubleTap", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Быстрая атака", sub = "Обнуляет кулдаун контроллера", key = "fastAttack", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Мгновенный слом досок", sub = "breakspeed ×10", key = "breakFast", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Без оглушения", sub = "Удаляет стаб-хитбоксы рядом", key = "noStun", cw = 60 }, o) o = o + 1
        cardToggle(sf, {
                title = "Авто-ферма убийцы", sub = "Преследование и атака",
                featured = true, key = "farmKiller", cw = 60,
                onSet = function(v) notify("Ферма", v and "включена" or "выключена", v and "success" or "info") end,
        }, o) o = o + 1
        -- A0-перенос
        cardToggle(sf, {
                title = "Скрытые моды (Hidden)", sub = "Leap/M2 без кулдауна, свой прыжок",
                featured = true, key = "hiddenMods", cw = 60,
                onSet = function(v)
                        S.keyHiddenLeap = v and "Q" or "None"
                        S.keyHiddenM2 = v and "MB2" or "None"
                        notify("Скрытые моды", v and "включены: Q = leap, ПКМ = M2" or "выключены", v and "success" or "info")
                end,
        }, o) o = o + 1
        cardButton(sf, { title = "Leap без кулдауна", sub = "Прыжок по взгляду + атрибут Speed", label = "Q", fn = function() E.hiddenLeap() end, cw = 60 }, o) o = o + 1
        cardButton(sf, { title = "M2 без кулдауна", sub = "Хитбокс + Remotes.Killers.Hidden.M2", label = "M2", fn = function() E.hiddenM2() end, cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Траектория копья", sub = "Баллистическая линия Veil (только убийца)", key = "spearTraj", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость копья", key = "spearSpeed", min = 50, max = 165 }, o) o = o + 1
        cardSlider(sf, { title = "Гравитация копья", key = "spearGravity", min = 40, max = 140 }, o) o = o + 1
end

PAGE_BUILD.move = function(sf)
        local o = 1
        cardToggle(sf, {
                title = "Полёт", sub = "Свободное перемещение (Space/Shift)",
                featured = true, key = "fly", cw = 60,
                onSet = function(v) notify("Полёт", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Скорость полёта", key = "flySpeed", min = 4, max = 100 }, o) o = o + 1
        cardSlider(sf, { title = "Вертикальная скорость", key = "flyVertical", min = 10, max = 150 }, o) o = o + 1
        cardToggle(sf, {
                title = "Ноклип", sub = "Проход сквозь стены",
                key = "noclip", cw = 60,
                onSet = function(v) notify("Ноклип", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Бесконечный прыжок", key = "infJump", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Своя скорость", sub = "Фиксирует WalkSpeed", key = "walkSpeedOn", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Скорость ходьбы", key = "walkSpeed", min = 16, max = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Высота прыжка %", key = "jumpMult", min = 50, max = 300 }, o) o = o + 1
        cardSlider(sf, { title = "Дальность прыжка %", key = "jumpDistMult", min = 50, max = 300 }, o) o = o + 1
        cardToggle(sf, {
                title = "Муунвок", sub = "Разворот корпуса с покачиванием",
                featured = true, key = "moonwalk", cw = 60,
                onSet = function(v) notify("Муунвок", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Скорость качания", key = "moonSwaySpeed", min = 2, max = 40 }, o) o = o + 1
        cardSlider(sf, { title = "Амплитуда %", key = "moonSwayAmp", min = 0, max = 200 }, o) o = o + 1
        cardSlider(sf, { title = "Дрожь %", key = "moonShake", min = 0, max = 50 }, o) o = o + 1
        cardToggle(sf, { title = "Обратный", key = "moonReverse", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Не включать у окон", key = "moonNoVault", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Ноклип окон/досок", sub = "CanCollide=false у объектов", key = "noclipVaults", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Фейклаг", sub = "Задержка пакетов с отпусканием", key = "fakeLag", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Задержка мс", key = "fakeLagMs", min = 50, max = 1000 }, o) o = o + 1
        cardToggle(sf, { title = "Десинк", sub = "Постоянный якорь корпуса", key = "desync", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Бесконечный зум", key = "infZoom", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Фикс зума", key = "zoomLock", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Дистанция зума", key = "cameraZoom", min = 5, max = 50, fmt = function(v) return string.format("%.1f", v) end }, o) o = o + 1
end

PAGE_BUILD.visual = function(sf)
        local o = 1
        cardToggle(sf, {
                title = "Клиентская графика", sub = "Управление освещением и атмосферой",
                featured = true, key = "visuals", cw = 60,
                onSet = function(v)
                        applyVisuals()
                        notify("Графика", v and "эффекты применены" or "эффекты отключены", v and "success" or "info")
                end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Пресет графики", key = "visualPreset", options = PRESET_LIST, bw = 110,
                onSet = function(opt) applyVisuals() notify("Пресет", opt, "info") end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Время суток", key = "timeMode", options = TIME_LIST, bw = 96,
                onSet = function(opt) applyVisuals() notify("Время", opt, "info") end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Фуллбрайт", sub = "Максимальная яркость", key = "fullbright", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Без тумана", sub = "Убирает атмосферу и FogEnd", key = "noFog", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "FOV камеры", key = "fov", min = 60, max = 120, fmt = fmtDeg }, o) o = o + 1
        cardToggle(sf, {
                title = "Прицел", sub = "Кастомный crosshair по центру",
                featured = true, key = "crosshair", cw = 60,
                onSet = function(v) notify("Прицел", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Стиль прицела", key = "crossStyle", bw = 110,
                options = { "Классика", "Тактический", "Точка", "Круг", "Точка+Круг" },
        }, o) o = o + 1
        cardColor(sf, { title = "Цвет прицела", key = "crossColor", cw = 52 }, o) o = o + 1
        cardSlider(sf, { title = "Размер прицела", key = "crossSize", min = 4, max = 30 }, o) o = o + 1
        cardToggle(sf, {
                title = "Инфо-баннер", sub = "Карта / убийца / FPS / пинг",
                featured = true, key = "banner", cw = 60,
                onSet = function(v) notify("Баннер", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Показывать карту", key = "bannerMap", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Показывать убийцу", key = "bannerKiller", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Показывать FPS", key = "bannerFps", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Показывать пинг", key = "bannerPing", cw = 60 }, o) o = o + 1
        -- A0-перенос: производительность и графика
        cardToggle(sf, {
                title = "Режим производительности", sub = "FPS Boost: тени, частицы, декали (A0)",
                featured = true, key = "perfMode", cw = 60,
                onSet = function(v) notify("FPS Boost", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardDropdown(sf, {
                title = "Лимит FPS", sub = "setfpscap (если поддерживается)", key = "fpsCap", bw = 110,
                options = { "Без лимита", "60", "120", "144", "240" },
                onSet = function() pcall(E.fpsCapApply) end,
        }, o) o = o + 1
        cardToggle(sf, {
                title = "RTX-бустер", sub = "Насыщенность и контраст как в A0",
                featured = true, key = "rtxBoost", cw = 60,
                onSet = function(v) notify("RTX", v and "включён" or "выключен", v and "success" or "info") end,
        }, o) o = o + 1
        cardSlider(sf, { title = "Насыщенность %", key = "rtxSat", min = 0, max = 100 }, o) o = o + 1
        cardSlider(sf, { title = "Контраст %", key = "rtxContrast", min = 0, max = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Кинематик DOF", sub = "Глубина резкости (A0 Cinematic)", key = "cineDof", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Свой туман", sub = "FogStart / FogEnd / цвет", key = "customFog", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Туман: начало", key = "fogStart", min = 0, max = 300 }, o) o = o + 1
        cardSlider(sf, { title = "Туман: конец", key = "fogEnd", min = 100, max = 2000 }, o) o = o + 1
        cardColor(sf, { title = "Цвет тумана", key = "fogColor", cw = 52 }, o) o = o + 1
        cardToggle(sf, { title = "Свой свет", sub = "Ambient / OutdoorAmbient / яркость", key = "customLight", cw = 60 }, o) o = o + 1
        cardColor(sf, { title = "Цвет света", key = "lightColor", cw = 52 }, o) o = o + 1
        cardSlider(sf, { title = "Яркость ×10", key = "lightBright", min = 0, max = 50 }, o) o = o + 1
        cardToggle(sf, { title = "Солнечные лучи", sub = "God Rays (A0 SunRays)", key = "sunRays", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Сила лучей %", key = "sunRaysInt", min = 0, max = 100 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Скайбокс", sub = "Пресеты из A0", key = "skybox", bw = 110,
                options = { "Из игры", "Space Galaxy", "Purple Nebula" },
                onSet = function(opt)
                        pcall(E.skyApply)
                        if opt ~= "Из игры" then notify("Скайбокс", opt, "info") end
                end,
        }, o) o = o + 1
        -- A0-перенос: эффекты и звук
        cardToggle(sf, {
                title = "Аура-частицы", sub = "Hellfire вокруг персонажа (A0)",
                featured = true, key = "auraFx", cw = 60,
                onSet = function(v) notify("Аура", v and "включена" or "выключена", v and "success" or "info") end,
        }, o) o = o + 1
        cardColor(sf, { title = "Цвет ауры", key = "auraColor", cw = 52 }, o) o = o + 1
        cardSlider(sf, { title = "Плотность частиц", key = "auraRate", min = 5, max = 100 }, o) o = o + 1
        cardSlider(sf, { title = "Размер частиц ×10", key = "auraSize", min = 1, max = 50 }, o) o = o + 1
        cardToggle(sf, { title = "Звук генератора", sub = "Своя мелодия при завершении (A0)", key = "genSound", cw = 60 }, o) o = o + 1
        cardButton(sf, {
                title = "ID звука генератора", sub = "rbxassetid://…", label = "Задать",
                fn = function(holder)
                        openTextPopup(holder or sf, "ID звука генератора", S.genSoundId or "", function(txt)
                                S.genSoundId = txt
                                notify("Звук генератора", "ID сохранён", "success")
                        end)
                end, cw = 84,
        }, o) o = o + 1
        cardButton(sf, { title = "Прослушать звук", label = "▶", fn = function() E.playPreviewSound() end, cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "DBD-звуки чеков", sub = "Сигналы как в Dead by Daylight", key = "dbdSounds", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Громкость DBD", key = "dbdVolume", min = 0, max = 100 }, o) o = o + 1
end

PAGE_BUILD.configs = function(sf)
        local o = 1
        cardButton(sf, { title = "Сохранить конфиг", sub = "RockUI_Config.json", label = "Сохранить", accent = true, fn = saveConfig, cw = 100 }, o) o = o + 1
        cardButton(sf, { title = "Загрузить конфиг", label = "Загрузить", fn = function() loadConfig(false) end, cw = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Автозагрузка", key = "cfgAutoLoad", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Автосохранение", key = "autoSave", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Задержка автосейва, сек", key = "autoSaveDelay", min = 30, max = 600 }, o) o = o + 1
        cardButton(sf, {
                title = "Новый профиль", sub = "Сохранить настройки в файл", label = "Создать",
                fn = function(holder)
                        openTextPopup(holder or sf, "Имя нового профиля", "", function(name)
                                E.saveProfile(name)
                        end)
                end, cw = 90,
        }, o) o = o + 1
        local names = E.listProfiles()
        local chosen = { v = names[1] }
        cardDropdown(sf, {
                title = "Профиль", sub = (#names > 0) and (#names .. " профилей найдено") or "Профилей пока нет",
                key = "profileSel", options = (#names > 0) and names or { "—" }, bw = 110,
                onSet = function(opt) chosen.v = opt end,
        }, o) o = o + 1
        cardButton(sf, {
                title = "Загрузить профиль", label = "Загрузить",
                fn = function()
                        if chosen.v and chosen.v ~= "—" then E.loadProfile(chosen.v) else notify("Профили", "Выберите профиль", "warn") end
                end, cw = 100,
        }, o) o = o + 1
        cardButton(sf, {
                title = "Удалить профиль", label = "Удалить", red = true,
                fn = function()
                        if chosen.v and chosen.v ~= "—" then E.deleteProfile(chosen.v) else notify("Профили", "Выберите профиль", "warn") end
                end, cw = 90,
        }, o) o = o + 1
        cardButton(sf, {
                title = "Обновить список", label = "Обновить",
                fn = function()
                        if pages["configs"] then pages["configs"]:Destroy() pages["configs"] = nil end
                        selectTab("configs")
                end, cw = 100,
        }, o) o = o + 1
        cardButton(sf, {
                title = "Сброс настроек", sub = "Вернуть значения по умолчанию",
                label = "Сброс", red = true, fn = resetAll, cw = 76,
        }, o) o = o + 1
end

PAGE_BUILD.settings = function(sf)
        local o = 1
        cardKey(sf, { title = "Клавиша меню", sub = "Открытие и закрытие интерфейса", cw = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Уведомления", key = "notifyOn", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Звуки интерфейса", sub = "Клики и уведомления (SFX)", key = "clickSounds", cw = 60 }, o) o = o + 1
        cardSlider(sf, { title = "Громкость звуков", key = "sfxVolume", min = 0, max = 100 }, o) o = o + 1
        cardToggle(sf, { title = "Анимации", key = "animOn", cw = 60 }, o) o = o + 1
        cardDropdown(sf, {
                title = "Фон окна", sub = "Анимированные узоры как в A0",
                key = "backdropStyle", bw = 110,
                options = { "Чистый", "Пинстрип", "Диагональ", "Точки", "Сканлайнии", "Дождь" },
                onSet = function() pcall(E.applyBackdrop) end,
        }, o) o = o + 1
        cardSlider(sf, {
                title = "Интенсивность фона", key = "backdropIntensity", min = 0, max = 100,
                onLive = function() pcall(E.applyBackdrop) end,
        }, o) o = o + 1
        cardToggle(sf, { title = "Движение фона", key = "backdropMotion", cw = 60 }, o) o = o + 1
        cardToggle(sf, { title = "Оверлей хоткеев", sub = "Панель активных клавиш слева", key = "hotkeyOverlay", cw = 60 }, o) o = o + 1
        -- хоткеи функций
        cardKeyEx(sf, { title = "Хоткей: ESP", key = "keyESP", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Авто-паррия", key = "keyParry", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Авто-скилчек", key = "keySkill", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Слот скорости", key = "keySpeed", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Муунвок", key = "keyMoon", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Ноклип", key = "keyNoclip", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Полёт", key = "keyFly", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Быстрое окно", key = "keyVaults", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Сброс досок", key = "keyDrop", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Двойной удар", key = "keyDouble", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Ноклип окон", key = "keyNoclipV", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Фейклаг", key = "keyFake", cw = 100 }, o) o = o + 1
        -- V2 (A0-перенос)
        cardKeyEx(sf, { title = "Хоткей: Лечение", key = "keyHeal", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Траектория", key = "keyTraj", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: FPS Boost", key = "keyPerf", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Стоп-анимация", key = "keyStopAnim", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: Leap без КД", key = "keyHiddenLeap", cw = 100 }, o) o = o + 1
        cardKeyEx(sf, { title = "Хоткей: M2 без КД", key = "keyHiddenM2", cw = 100 }, o) o = o + 1
end

--────────────────── Правые панели (быстрые настройки) ────────────────
PANELS.aim = {
        title = "Быстрые настройки аима",
        rows = {
                { t = "slider", key = "silentFov", label = "Радиус сайлент", min = 20, max = 600, w = 128 },
                { t = "slider", key = "revSmooth", label = "Плавность рев.", min = 0, max = 100, w = 128 },
                { t = "toggle", key = "prediction", label = "Предсказание" },
                { t = "toggle", key = "revShowFov", label = "Показ FOV" },
        },
}
PANELS.esp = {
        title = "Быстрые настройки ESP",
        rows = {
                { t = "slider", key = "espRange", label = "Дистанция", min = 50, max = 5000, w = 128 },
                { t = "slider", key = "espFillT", label = "Заполнение %", min = 0, max = 90, w = 128 },
                { t = "toggle", key = "espAura", label = "Аура" },
                { t = "toggle", key = "espNames", label = "Имена" },
                { t = "toggle", key = "espDistance", label = "Дистанция" },
        },
}
PANELS.survivor = {
        title = "Быстрые настройки выжившего",
        rows = {
                { t = "slider", key = "parryRange", label = "Радиус паррии", min = 5, max = 30, w = 128 },
                { t = "slider", key = "boostMult", label = "Ускорение %", min = 0, max = 100, w = 128 },
                { t = "toggle", key = "parryFacing", label = "Направление" },
                { t = "toggle", key = "farmFlee", label = "Бегство" },
        },
}
PANELS.killer = {
        title = "Быстрые настройки убийцы",
        rows = {
                { t = "slider", key = "lungeTime", label = "Lunge, сек", min = 1, max = 999, w = 128 },
                { t = "toggle", key = "doubleTap", label = "Двойной удар" },
                { t = "toggle", key = "breakFast", label = "Слом досок" },
                { t = "toggle", key = "noStun", label = "Без оглушения" },
        },
}
PANELS.move = {
        title = "Быстрые настройки движения",
        rows = {
                { t = "slider", key = "flySpeed", label = "Скорость полёта", min = 4, max = 100, w = 128 },
                { t = "slider", key = "walkSpeed", label = "Скорость ходьбы", min = 16, max = 60, w = 128 },
                { t = "toggle", key = "noclip", label = "Ноклип" },
                { t = "toggle", key = "infJump", label = "Бескон. прыжок" },
        },
}
PANELS.visual = {
        title = "Быстрые настройки визуала",
        rows = {
                { t = "slider", key = "fov", label = "FOV камеры", min = 60, max = 120, w = 128 },
                { t = "slider", key = "crossSize", label = "Размер прицела", min = 4, max = 30, w = 128 },
                { t = "toggle", key = "fullbright", label = "Фуллбрайт" },
                { t = "toggle", key = "noFog", label = "Без тумана" },
                { t = "toggle", key = "perfMode", label = "FPS Boost" },
                { t = "toggle", key = "rtxBoost", label = "RTX-бустер" },
                { t = "toggle", key = "cineDof", label = "Кинематик DOF" },
        },
}
PANELS.configs = {
        title = "О конфигах",
        rows = {
                { t = "toggle", key = "autoSave", label = "Автосохранение" },
                { t = "slider", key = "autoSaveDelay", label = "Задержка, сек", min = 30, max = 600, w = 128 },
                { t = "static", label = "Файл", text = "RockUI_Config.json", bw = 128 },
        },
}
PANELS.settings = {
        title = "Интерфейс",
        rows = {
                { t = "slider", key = "winOpacity", label = "Прозрачность окна", min = 0, max = 60, w = 128, fmt = fmtPct, onLive = function() applyOpacity() end },
                { t = "slider", key = "sfxVolume", label = "Громкость SFX", min = 0, max = 100, w = 128 },
                { t = "toggle", key = "animOn", label = "Анимации" },
                { t = "static", label = "Горячие клавиши", text = "RightShift · Ctrl+K", bw = 128 },
        },
}

--────────────────── Цикл фермы и восстановление роли ─────────────────
task.spawn(function()
        while true do
                task.wait(0.25)
                pcall(E.farmTick)
        end
end)

--─────────────────────── Расширение публичного API ───────────────────
UI.Engine = E
UI.Pages = pages
UI.Ctrl = ctrlRefs
function UI.Go(id) selectTab(id) end
function UI:Set(key, value)
        local c = ctrlRefs[key]
        if c then c.set(value, false) else S[key] = value end
end
function UI:Get(key)
        return S[key]
end

--─────────────────────────── Автозапуск ──────────────────────────────
if S.silentAim then
        task.spawn(function()
                task.wait(1)
                pcall(E.installBridge)
        end)
end
selectTab("aim")
if S.cfgAutoLoad then
        pcall(function() loadConfig(true) end)
end
applyVisuals()
applyOpacity()
pcall(E.applyBackdrop)
if E.refreshHotkeyOverlay then pcall(E.refreshHotkeyOverlay) end
root.Visible = not (getgenv().ROCKUI_AUTOSTART == false)

return UI
