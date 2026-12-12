--[[═══════════════════════════════════════════════════════════════════
        RockUI v4.0 «Aurora X» — ПОЛНАЯ реализация по мотивам сурса
        Roblox Luau / Delta X.  Совместим с загрузчиком:
            loadstring(readfile("RockUI_DeltaX.lua"))()

        • 10 вкладок, красивые карточки с иконками
        • ESP, Бой (парирование/револьвер/копьё), Убийца, Объекты
        • Автоматика (фарм, скил-чеки, защита), Визуалы (небо, сеть)
        • Колесо эмоций, телепорт, кастомизация персонажа
        • Горячие клавиши: RightShift / Ctrl+K
        • Интерфейс: русский.  Все функции в pcall.
═══════════════════════════════════════════════════════════════════]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StatsService = game:GetService("Stats")
local SoundService = game:GetService("SoundService")

local lp = Players.LocalPlayer
local camera = workspace.CurrentCamera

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
        if not guiParent then guiParent = lp:WaitForChild("PlayerGui") end
end

local IS_TOUCH = false
pcall(function() IS_TOUCH = UserInputService.TouchEnabled end)

--───────────────────────────── Тема ─────────────────────────────────
local TH = {
        bg      = Color3.fromRGB(11, 14, 20),
        bg2     = Color3.fromRGB(16, 21, 30),
        card    = Color3.fromRGB(21, 27, 38),
        cardHov = Color3.fromRGB(27, 34, 47),
        side    = Color3.fromRGB(13, 17, 24),
        line    = Color3.fromRGB(38, 46, 62),
        text    = Color3.fromRGB(235, 240, 248),
        dim     = Color3.fromRGB(140, 152, 172),
        faint   = Color3.fromRGB(96, 106, 124),
        accent  = Color3.fromRGB(58, 255, 158),
        accent2 = Color3.fromRGB(140, 255, 204),
        danger  = Color3.fromRGB(255, 92, 92),
        warn    = Color3.fromRGB(255, 191, 79),
        info    = Color3.fromRGB(88, 170, 255),
        white   = Color3.fromRGB(255, 255, 255),
        black   = Color3.fromRGB(0, 0, 0),
}

local F = Enum.Font.Gotham
local FM = Enum.Font.GothamMedium
local FB = Enum.Font.GothamBold

--───────────────────────────── Состояние ─────────────────────────────
local S = {
        -- интерфейс
        menuKey = Enum.KeyCode.RightShift,
        altKey = Enum.KeyCode.K,
        animOn = true,
        notifyOn = true,
        uiAccent = TH.accent,
        -- главная
        -- выживший: передвижение
        walkSpeedOn = false, walkSpeed = 24,
        jumpPowerOn = false, jumpPower = 60,
        infJump = false,
        noclip = false,
        fly = false, flySpeed = 40,
        autoJump = false,
        noTurnLoss = false,
        moonwalk = false,
        rainbowChar = false,
        rainbowMode = "Плавный",
        ghostMode = false,
        clickTP = false,
        tpTarget = "Спавн",
        -- ускорение / флоустейт
        sbOn = false, sbMult = 1.4, sbPerks = true, sbKey = Enum.KeyCode.LeftShift,
        flowOn = false, flowCd = 12, flowHide = false,
        instHeal = false,
        -- кастомизация
        cusTarget = "Себе",
        cusSkin = "", cusName = "", cusIcon = "",
        autoReapply = false,
        -- убийца: аимбот
        aimbot = false,
        aimPart = "Голова",
        aimTarget = "Все игроки",
        aimPrior = "По экрану",
        aimSmooth = 5,
        aimFov = 120,
        aimWallCheck = true,
        aimCircle = false,
        aimCircleColor = Color3.fromRGB(58, 255, 158),
        -- убийца: наводка цели
        ktOn = false, ktFov = 160, ktCircle = false,
        ktCircleColor = Color3.fromRGB(255, 92, 92),
        ktPrior = "По экрану",
        ktHighlight = true,
        ktHighlightColor = Color3.fromRGB(255, 92, 92),
        -- убийца: модификаторы
        camThird = false,
        camDist = 14,
        instantBreak = false,
        breakRadius = 24,
        noStun = false,
        dblTap = false,
        atkCdOn = false, atkCdTime = 1.5,
        lungeHold = 1.0,
        hmOn = false, hmLeap = 1.0, hmStab = 1.0,
        hmJumpH = 1.0, hmJumpD = 1.0, hmNoLand = false,
        stainColor = Color3.fromRGB(255, 60, 60),
        -- бой: парирование
        parryOn = false, parryDist = 12, parryWall = true,
        parryNoFrenzy = false, parryNoAbyss = false,
        parryHideCd = false,
        -- бой: револьвер (скил-чеки)
        scInstant = false,
        scMode = "Авто",
        scPerfect = 70, scKing = 50, scSpeed = 1.0,
        scNoChecks = false,
        -- бой: револьвер (аимбот)
        revAimOn = false, revKey = Enum.KeyCode.E,
        revPart = "Голова", revPrior = "По экрану",
        revSmooth = 6, revFov = 140,
        revOffX = 0, revOffY = 0,
        revPredict = true, revVel = 250,
        revSilent = false, revCircle = false,
        revCross = false, revCrossStyle = "Крест",
        -- бой: копьё Вейла
        veilTraj = false, veilTrajNoclip = false,
        veilTrajCol = Color3.fromRGB(140, 120, 255),
        veilAimOn = false, veilKey = Enum.KeyCode.Q,
        veilSilent = false, veilPart = "Голова",
        veilPrior = "По экрану", veilSmooth = 6,
        veilFov = 120, veilPredict = 0.12,
        -- бой: фонарик
        flashFx = "Выкл",
        -- ESP
        espMaster = false,
        espKiller = true, espSurv = true, espSelf = false,
        espGen = true, espHatch = false, espPallet = false,
        espStyle = "Контур",
        espMaxDist = 500,
        espNames = true, espCensor = false,
        espDist = true, espHealth = true, espHooks = false,
        espFadeOn = false, espFadeStart = 60, espFadeFull = 300,
        espFont = "Gotham",
        espTextSize = 13,
        espOutlineMode = "Авто",
        espOutlineCol = Color3.fromRGB(255, 255, 255),
        espOutlineTr = 0,
        espFillMode = "Авто",
        espFillCol = Color3.fromRGB(255, 255, 255),
        espFillTr = 55,
        espTracers = false,
        trTarget = "Голова",
        trStyle = "Тонкая",
        trOrigin = "Низ экрана",
        trColorMode = "Авто",
        trCustomCol = Color3.fromRGB(58, 255, 158),
        radarOn = false, radarRange = 120,
        espColKiller = Color3.fromRGB(255, 84, 84),
        espColSurvH = Color3.fromRGB(88, 170, 255),
        espColSurvI = Color3.fromRGB(255, 191, 79),
        espColSurvK = Color3.fromRGB(170, 120, 255),
        espColSelf = Color3.fromRGB(58, 255, 158),
        espColGen = Color3.fromRGB(255, 216, 88),
        espColHatch = Color3.fromRGB(120, 255, 120),
        espColPallet = Color3.fromRGB(170, 120, 255),
        -- объекты
        fastVault = false, vaultFactor = 1.6,
        ncVaults = false,
        -- автоматика
        farmOn = false,
        antiWiggle = false,
        autoDodge = false, dodgeDist = 14,
        autoCrouch = false, crouchDist = 10,
        infCorrupt = false,
        antiAfk = false,
        autoRejoin = false,
        -- визуалы: свет
        fullbright = false,
        noFog = false,
        noDof = false,
        camFov = 70,
        timeOfDay = "Из игры",
        ambColOn = false,
        ambCol = Color3.fromRGB(255, 255, 255),
        -- визуалы: туман
        fogColOn = false,
        fogCol = Color3.fromRGB(160, 170, 200),
        fogStart = 100, fogEnd = 900,
        atmosOn = false, atmosDens = 30,
        -- визуалы: кино
        sunRays = false, sunInt = 18,
        bloomOn = false, bloomInt = 60, bloomSize = 24, bloomThr = 90,
        contrast = 50,
        tintPreset = "Выкл",
        stylePreset = "Выкл",
        saturation = 50,
        rtxBoost = false,
        -- визуалы: камера
        infZoom = false,
        zoomKeys = false, zoomSpeed = 30,
        stiffOn = false, stiff = 25,
        arOn = false, arRatio = 169,
        -- визуалы: производительность
        perfMode = false,
        fpsCap = 0,
        -- прицел
        crossOn = false, crossStyle = "Классик",
        crossSize = 8, crossGap = 4,
        crossColor = Color3.fromRGB(58, 255, 158),
        -- сеть
        fakeLag = false, lagMs = 150,
        lagGhost = true, lagGhostVis = true,
        lagGhostTop = true, lagGhostTr = 45,
        lagGhostCol = Color3.fromRGB(88, 170, 255),
        desync = false,
        -- визуалы: прочее
        noFlashBlind = false,
        skyPreset = "Из игры",
        skySunMoon = true,
        skyMaster = "", skyUp = "", skyDown = "",
        hellOn = false, hellTarget = "Себе",
        hellRainbow = false, hellRate = 18, hellSize = 6,
        bgOn = false, bgAsset = "", bgTransp = 60,
        -- прочее
        dbdSounds = false, dbdVol = 50,
        hudIcons = false,
        emoteOn = false, emoteKey = Enum.KeyCode.B,
        emoteMode = "Радиальное", emoteLayout = 130,
        emoteWalk = true, emoteSel = "Слот 1",
        emoteNewName = "", emoteNewId = "",
        animId = "",
        dropKey = Enum.KeyCode.G,
        stalkMove = false,
        fpsShow = false,
        pingShow = false,
}

-- Колесо эмоций: 8 слотов {имя, id анимации}
S.emoteSlots = {}
for i = 1, 8 do
        S.emoteSlots[i] = { name = "Пусто", id = "" }
end

--───────────────────────────── Хелперы ───────────────────────────────
local function mk(class, props, parent)
        local o = Instance.new(class)
        if props then
                for k, v in pairs(props) do
                        if k ~= "Parent" then o[k] = v end
                end
        end
        if parent then o.Parent = parent end
        return o
end

local function corner(o, r)
        mk("UICorner", { CornerRadius = UDim.new(0, r or 10) }, o)
end

local function stroke(o, color, th, transparency)
        return mk("UIStroke", {
                Color = color or TH.line,
                Thickness = th or 1,
                Transparency = transparency or 0,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }, o)
end

-- градиент-заливка для красивых акцентов
local function grad(o, c1, c2)
        return mk("UIGradient", {
                Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, c1 or TH.accent),
                        ColorSequenceKeypoint.new(1, c2 or TH.accent2),
                }),
                Rotation = 90,
        }, o)
end

-- прямая ссылка на тосты для внутренних модулей
local E2 = {}
local notifyImpl

--──────────────────────── Тосты (уведомления) ────────────────────────
local toastHolder
local toastCount = 0

local function toastMake(title, text, kind, dur)
        if not toastHolder then return end
        local col = TH.info
        if kind == "success" then col = TH.accent end
        if kind == "warn" then col = TH.warn end
        if kind == "error" then col = TH.danger end
        toastCount = toastCount + 1
        local card = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 66),
                BackgroundColor3 = TH.bg2,
                BackgroundTransparency = 0.06,
                BorderSizePixel = 0,
                Parent = toastHolder,
        })
        corner(card, 12)
        mk("Frame", { Size = UDim2.new(0, 4, 1, -16), Position = UDim2.new(0, 10, 0, 8), BackgroundColor3 = col, BorderSizePixel = 0 }, card)
        mk("TextLabel", {
                Size = UDim2.new(1, -30, 0, 18), Position = UDim2.new(0, 24, 0, 10),
                BackgroundTransparency = 1, Text = tostring(title),
                TextColor3 = col, Font = FB, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        mk("TextLabel", {
                Size = UDim2.new(1, -30, 1, -36), Position = UDim2.new(0, 24, 0, 30),
                BackgroundTransparency = 1, Text = tostring(text),
                TextColor3 = TH.dim, Font = F, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                TextWrapped = true,
        }, card)
        card.Position = UDim2.new(1, 30, 0, 0)
        if S.animOn then
                TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Position = UDim2.new(1, -8, 0, 0),
                }):Play()
        else
                card.Position = UDim2.new(1, -8, 0, 0)
        end
        task.spawn(function()
                if dur and dur > 0 then
                        task.wait(dur)
                        if card and card.Parent then
                                pcall(function()
                                        TweenService:Create(card, TweenInfo.new(0.3), { Position = UDim2.new(1, 30, 0, 0) }):Play()
                                end)
                                task.wait(0.3)
                                pcall(function() card:Destroy() end)
                        end
                end
        end)
        return card
end

function notifyImpl(title, text, kind, dur)
        if not S.notifyOn then return end
        local ok, err = pcall(toastMake, title, text, kind or "info", dur or 3)
        if not ok then print("[RockUI] toast: " .. tostring(err)) end
end

function E2.toast(title, text, kind, dur)
        notifyImpl(title, text, kind, dur)
end

--────────────────────────── Попапы (синглтон) ────────────────────────
local popupLayer
local currentPopup = nil
local currentBlocker = nil

local function closePopup()
        if currentBlocker then
                pcall(function() currentBlocker:Destroy() end)
                currentBlocker = nil
        end
        if currentPopup then
                pcall(function() currentPopup:Destroy() end)
                currentPopup = nil
        end
end

local function openPopup(anchorGui, w, h)
        closePopup()
        local blocker = mk("TextButton", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 55,
                Parent = popupLayer,
        })
        blocker.MouseButton1Click:Connect(function()
                closePopup()
        end)
        currentBlocker = blocker
        local box = mk("Frame", {
                Size = UDim2.fromOffset(w, h),
                BackgroundColor3 = TH.bg2,
                BorderSizePixel = 0,
                ZIndex = 60,
                Parent = popupLayer,
        })
        corner(box, 12)
        stroke(box, TH.line, 1, 0.2)
        local okPos, ax, ay = pcall(function()
                local ap = anchorGui.AbsolutePosition
                local as = anchorGui.AbsoluteSize
                return ap, as
        end)
        if okPos then
                local px = ax.X + as.X + 8
                local py = ay.Y
                local viewH = popupLayer.AbsoluteSize.Y
                if py + h > viewH - 10 then py = viewH - h - 10 end
                if py < 10 then py = 10 end
                if px + w > popupLayer.AbsoluteSize.X - 10 then
                        px = ax.X - w - 8
                end
                box.Position = UDim2.fromOffset(px, py)
        else
                box.Position = UDim2.fromOffset(200, 120)
        end
        currentPopup = box
        return box
end

--──────────────────────── Выбор цвета (HSV) ──────────────────────────
local function openColorPopup(anchorGui, getColor, setColor)
        local w, h = 232, 210
        local box = openPopup(anchorGui, w, h)
        local cur = getColor()
        local hue, sat, br = 0, 1, 1
        pcall(function()
                local hh, ss, vv = cur:ToHSV()
                hue, sat, br = hh, ss, vv
        end)
        local preview = mk("Frame", {
                Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0, 10),
                BackgroundColor3 = cur, BorderSizePixel = 0,
        }, box)
        corner(preview, 8)
        local function upd()
                local c = Color3.fromHSV(hue, sat, br)
                preview.BackgroundColor3 = c
                setColor(c)
        end
        local hueStrip = mk("Frame", {
                Size = UDim2.new(1, -20, 0, 14), Position = UDim2.new(0, 10, 0, 46),
                BorderSizePixel = 0, BackgroundColor3 = TH.white,
        }, box)
        corner(hueStrip, 7)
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
        }, hueStrip)
        local hueKnob = mk("Frame", {
                Size = UDim2.new(0, 4, 1, 4), Position = UDim2.new(hue, -2, 0, -2),
                BackgroundColor3 = TH.white, BorderSizePixel = 0, ZIndex = 2,
        }, hueStrip)
        corner(hueKnob, 2)
        local function miniSlider(y, init, onMove)
                local track = mk("Frame", {
                        Size = UDim2.new(1, -20, 0, 12), Position = UDim2.new(0, 10, 0, y),
                        BackgroundColor3 = TH.card, BorderSizePixel = 0,
                }, box)
                corner(track, 6)
                local fill = mk("Frame", {
                        Size = UDim2.new(init, 0, 1, 0), BackgroundColor3 = TH.accent,
                        BorderSizePixel = 0,
                }, track)
                corner(fill, 6)
                local dragging = false
                local function setFromX(x)
                        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
                        fill.Size = UDim2.new(rel, 0, 1, 0)
                        onMove(rel)
                end
                track.InputBegan:Connect(function(io)
                        if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                                dragging = true
                                setFromX(io.Position.X)
                        end
                end)
                UserInputService.InputChanged:Connect(function(io)
                        if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch) then
                                setFromX(io.Position.X)
                        end
                end)
                UserInputService.InputEnded:Connect(function(io)
                        if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                                dragging = false
                        end
                end)
                return track
        end
        miniSlider(70, sat, function(v) sat = v; upd() end)
        miniSlider(92, br, function(v) br = v; upd() end)
        local presets = {
                Color3.fromRGB(255, 84, 84), Color3.fromRGB(255, 216, 88),
                Color3.fromRGB(88, 255, 128), Color3.fromRGB(88, 170, 255),
                Color3.fromRGB(170, 120, 255), Color3.fromRGB(255, 120, 220),
                Color3.fromRGB(255, 255, 255), Color3.fromRGB(0, 0, 0),
        }
        local grid = mk("Frame", {
                Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 0, 116),
                BackgroundTransparency = 1,
        }, box)
        mk("UIGridLayout", {
                CellSize = UDim2.new(0, 24, 0, 24), CellPadding = UDim2.new(0, 4, 0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder,
        }, grid)
        for i = 1, #presets do
                local sw = mk("TextButton", {
                        BackgroundColor3 = presets[i], Text = "", AutoButtonColor = false,
                        LayoutOrder = i,
                }, grid)
                corner(sw, 6)
                sw.MouseButton1Click:Connect(function()
                        setColor(presets[i])
                        preview.BackgroundColor3 = presets[i]
                        pcall(function()
                                local hh, ss, vv = presets[i]:ToHSV()
                                hue, sat, br = hh, ss, vv
                        end)
                end)
        end
        local done = mk("TextButton", {
                Size = UDim2.new(1, -20, 0, 30), Position = UDim2.new(0, 10, 0, 174),
                BackgroundColor3 = TH.accent, Text = "Готово",
                TextColor3 = TH.black, Font = FB, TextSize = 13, AutoButtonColor = true,
        }, box)
        corner(done, 8)
        done.MouseButton1Click:Connect(function()
                closePopup()
        end)
end

--────────────────────────── Назначение клавиши ───────────────────────
local function openKeyPopup(anchorGui, onKey)
        local w, h = 220, 70
        local box = openPopup(anchorGui, w, h)
        mk("TextLabel", {
                Size = UDim2.new(1, -20, 1, -20), Position = UDim2.new(0, 10, 0, 10),
                BackgroundTransparency = 1, Text = "Нажми любую клавишу...",
                TextColor3 = TH.text, Font = FM, TextSize = 13,
        }, box)
        local conn
        conn = UserInputService.InputBegan:Connect(function(io, gpe)
                if gpe then return end
                if io.UserInputType == Enum.UserInputType.Keyboard then
                        if io.KeyCode ~= Enum.KeyCode.Unknown then
                                pcall(function() conn:Disconnect() end)
                                closePopup()
                                pcall(onKey, io.KeyCode)
                        end
                end
        end)
end

--──────────────────────── Выпадающий список ──────────────────────────
local function openListPopup(anchorGui, options, current, onPick)
        local rowH = 30
        local w = 170
        local h = math.min(#options, 10) * rowH + 16
        local box = openPopup(anchorGui, w, h)
        local list = mk("ScrollingFrame", {
                Size = UDim2.new(1, -12, 1, -12), Position = UDim2.new(0, 6, 0, 6),
                BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 3, ScrollBarImageColor3 = TH.accent,
                CanvasSize = UDim2.new(0, 0, 0, #options * rowH),
                ZIndex = 62,
        }, box)
        mk("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, list)
        for i, opt in ipairs(options) do
                local isCur = (tostring(opt) == tostring(current))
                local btn = mk("TextButton", {
                        Size = UDim2.new(1, -6, 0, rowH - 4),
                        BackgroundColor3 = isCur and TH.cardHov or TH.card,
                        Text = tostring(opt),
                        TextColor3 = isCur and TH.accent or TH.text,
                        Font = isCur and FB or F, TextSize = 12,
                        AutoButtonColor = true, LayoutOrder = i, ZIndex = 63,
                }, list)
                corner(btn, 8)
                btn.MouseButton1Click:Connect(function()
                        closePopup()
                        pcall(onPick, opt)
                end)
        end
end

--═══════════════════════ ОКНО И КОНТРОЛЫ ═════════════════════════════

local gui = mk("ScreenGui", {
        Name = "RockUI_AuroraX",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 9999,
}, guiParent)
pcall(function() gui.Parent = guiParent end)

popupLayer = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
}, gui)

toastHolder = mk("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -14, 1, -14),
        Size = UDim2.new(0, 300, 0, 320),
        BackgroundTransparency = 1,
        ZIndex = 70,
}, gui)
mk("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
}, toastHolder)

--────────────────────────── Корневое окно ────────────────────────────
local WIN_W, WIN_H = 880, 560
local root = mk("Frame", {
        Name = "Root",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.fromOffset(WIN_W, WIN_H),
        BackgroundColor3 = TH.bg,
        BorderSizePixel = 0,
        ZIndex = 10,
}, gui)
corner(root, 16)
stroke(root, TH.line, 1, 0.35)

-- обои меню (кастомный фон из вкладки Визуалы)
local bgImage = mk("ImageLabel", {
        Name = "Wallpaper",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Image = "",
        ImageTransparency = 1 - (S.bgTransp / 100) * 0.9,
        ZIndex = 10,
        Visible = false,
}, root)
corner(bgImage, 16)

local uiScale = mk("UIScale", { Scale = 1 }, root)
do
        local function rescale()
                local vp = camera.ViewportSize
                local s = 1
                if IS_TOUCH then
                        s = math.min(0.85, vp.X / (WIN_W + 40), vp.Y / (WIN_H + 40))
                        if s < 0.4 then s = 0.4 end
                else
                        if vp.X < 920 or vp.Y < 600 then s = 0.85 end
                end
                uiScale.Scale = s
        end
        pcall(function()
                rescale()
                camera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
        end)
end

--──────────────────────────── Сайдбар ────────────────────────────────
local side = mk("Frame", {
        Size = UDim2.new(0, 186, 1, 0),
        BackgroundColor3 = TH.side,
        BorderSizePixel = 0,
        ZIndex = 12,
}, root)
corner(side, 16)

local logoBox = mk("Frame", {
        Size = UDim2.new(1, -20, 0, 56), Position = UDim2.new(0, 14, 0, 12),
        BackgroundTransparency = 1, ZIndex = 13,
}, side)
local logoBar = mk("Frame", {
        Size = UDim2.new(0, 10, 0, 34), Position = UDim2.new(0, 0, 0, 8),
        BackgroundColor3 = TH.accent, BorderSizePixel = 0, ZIndex = 14,
}, logoBox)
logoBar.Name = "LogoBar"
corner(logoBar, 3)
grad(logoBar)
local logoTitle = mk("TextLabel", {
        Size = UDim2.new(1, -18, 0, 20), Position = UDim2.new(0, 18, 0, 2),
        BackgroundTransparency = 1, Text = "RockUI",
        TextColor3 = TH.text, Font = FB, TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
}, logoBox)
local logoSub = mk("TextLabel", {
        Size = UDim2.new(1, -18, 0, 14), Position = UDim2.new(0, 18, 0, 24),
        BackgroundTransparency = 1, Text = "Aurora X · v4.0",
        TextColor3 = TH.faint, Font = F, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
}, logoBox)

local navList = mk("ScrollingFrame", {
        Size = UDim2.new(1, -14, 1, -110), Position = UDim2.new(0, 7, 0, 78),
        BackgroundTransparency = 1, ZIndex = 13,
        BorderSizePixel = 0, ScrollBarThickness = 2,
        ScrollBarImageColor3 = TH.line,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, side)
mk("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder }, navList)

local sideFooter = mk("TextLabel", {
        Size = UDim2.new(1, -24, 0, 26), Position = UDim2.new(0, 14, 1, -34),
        BackgroundTransparency = 1, Text = "Delta X · RightShift",
        TextColor3 = TH.faint, Font = F, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
}, side)

--────────────────────────── Шапка окна ───────────────────────────────
local header = mk("Frame", {
        Size = UDim2.new(1, -186, 0, 58), Position = UDim2.new(0, 186, 0, 0),
        BackgroundTransparency = 1, ZIndex = 12,
}, root)

local titleLbl = mk("TextLabel", {
        Size = UDim2.new(0, 300, 0, 22), Position = UDim2.new(0, 20, 0, 10),
        BackgroundTransparency = 1, Text = "Главная",
        TextColor3 = TH.text, Font = FB, TextSize = 17,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
}, header)
local subLbl = mk("TextLabel", {
        Size = UDim2.new(0, 400, 0, 16), Position = UDim2.new(0, 20, 0, 33),
        BackgroundTransparency = 1, Text = "",
        TextColor3 = TH.faint, Font = F, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
}, header)

local chipRow = mk("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -92, 0, 16),
        Size = UDim2.new(0, 300, 0, 26),
        BackgroundTransparency = 1, ZIndex = 13,
}, header)
mk("UIListLayout", {
        Padding = UDim.new(0, 6),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
}, chipRow)

local function makeChip(text)
        local chip = mk("Frame", {
                Size = UDim2.new(0, 74, 1, 0),
                BackgroundColor3 = TH.card, BorderSizePixel = 0, ZIndex = 14,
        }, chipRow)
        corner(chip, 8)
        local lbl = mk("TextLabel", {
                Size = UDim2.new(1, -10, 1, 0), Position = UDim2.new(0, 5, 0, 0),
                BackgroundTransparency = 1, Text = text,
                TextColor3 = TH.dim, Font = FM, TextSize = 11, ZIndex = 15,
        }, chip)
        return lbl
end
local chipFps = makeChip("FPS: --")
local chipPing = makeChip("Пинг: --")
local chipPlr = makeChip("Игроки: --")

local function updateChips(fps, ping, players)
        pcall(function()
                if fps then chipFps.Text = "FPS: " .. tostring(fps) end
                if ping then chipPing.Text = "Пинг: " .. tostring(ping) end
                if players then chipPlr.Text = "Игроки: " .. tostring(players) end
        end)
end

local btnHide = mk("TextButton", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 16),
        Size = UDim2.new(0, 34, 0, 26),
        BackgroundColor3 = TH.card, Text = "—",
        TextColor3 = TH.dim, Font = FB, TextSize = 14, ZIndex = 14,
}, header)
corner(btnHide, 8)

-- перетаскивание окна
do
        local dragging = false
        local dragStart = nil
        local startPos = nil
        header.InputBegan:Connect(function(io)
                if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        dragStart = io.Position
                        startPos = root.Position
                end
        end)
        UserInputService.InputChanged:Connect(function(io)
                if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch) then
                        local dx = io.Position.X - dragStart.X
                        local dy = io.Position.Y - dragStart.Y
                        root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + dx, startPos.Y.Scale, startPos.Y.Offset + dy)
                end
        end)
        UserInputService.InputEnded:Connect(function(io)
                if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                end
        end)
end

btnHide.MouseButton1Click:Connect(function()
        root.Visible = false
        E2.toast("RockUI", "Меню скрыто. RightShift — открыть", "info", 3)
end)

--────────────────────── Страницы (вкладки) ───────────────────────────
local TABS = {
        { id = "main",    name = "Главная",    ico = "◆", sub = "Статус и быстрые действия" },
        { id = "surv",    name = "Выживший",   ico = "♥", sub = "Персонаж, ускорение, кастомизация" },
        { id = "killer",  name = "Убийца",     ico = "▲", sub = "Аимбот, модификаторы, камера" },
        { id = "combat",  name = "Бой",        ico = "■", sub = "Парирование, револьвер, копьё" },
        { id = "esp",     name = "ESP",        ico = "●", sub = "Подсветка, трейсеры, радар" },
        { id = "objects", name = "Объекты",    ico = "◼", sub = "Хранилища и палетки" },
        { id = "auto",    name = "Автоматика", ico = "★", sub = "Фарм, скил-чеки, защита" },
        { id = "visual",  name = "Визуалы",    ico = "☾", sub = "Свет, небо, сеть, FPS" },
        { id = "misc",    name = "Прочее",     ico = "⚙", sub = "Эмоции, звуки, телепорт" },
        { id = "settings", name = "Настройки", ico = "✦", sub = "Меню, клавиши, конфиг" },
}

local pagesFolder = mk("Frame", {
        Size = UDim2.new(1, -186, 1, -58), Position = UDim2.new(0, 186, 0, 58),
        BackgroundTransparency = 1, ZIndex = 11,
}, root)

local pages = {}
local navBtns = {}

local function newPage(id)
        local pg = mk("ScrollingFrame", {
                Size = UDim2.new(1, -10, 1, -10), Position = UDim2.new(0, 5, 0, 5),
                BackgroundTransparency = 1, BorderSizePixel = 0,
                ScrollBarThickness = 4, ScrollBarImageColor3 = TH.accent,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Visible = false, ZIndex = 12,
        }, pagesFolder)
        mk("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, pg)
        mk("UIPadding", { PaddingRight = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16) }, pg)
        pages[id] = pg
        return pg
end

for ti, t in ipairs(TABS) do
        newPage(t.id)
        local btn = mk("TextButton", {
                Size = UDim2.new(1, -6, 0, 36),
                BackgroundColor3 = TH.side, Text = "",
                AutoButtonColor = false, LayoutOrder = ti, ZIndex = 14,
        }, navList)
        corner(btn, 10)
        local dot = mk("Frame", {
                Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 12, 0.5, -4),
                BackgroundColor3 = TH.faint, BorderSizePixel = 0, ZIndex = 15,
        }, btn)
        corner(dot, 4)
        local icoLbl = mk("TextLabel", {
                Size = UDim2.new(0, 16, 1, 0), Position = UDim2.new(0, 26, 0, 0),
                BackgroundTransparency = 1, Text = t.ico or "◆",
                TextColor3 = TH.faint, Font = FB, TextSize = 12, ZIndex = 15,
        }, btn)
        local nameLbl = mk("TextLabel", {
                Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 44, 0, 0),
                BackgroundTransparency = 1, Text = t.name,
                TextColor3 = TH.dim, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15,
        }, btn)
        navBtns[t.id] = { btn = btn, dot = dot, lbl = nameLbl, ico = icoLbl }
        btn.MouseButton1Click:Connect(function()
                selectTab(t.id)
        end)
end

local currentTab = nil
function selectTab(id)
        currentTab = id
        for _, t in ipairs(TABS) do
                local pg = pages[t.id]
                if pg then pg.Visible = (t.id == id) end
                local nav = navBtns[t.id]
                if nav then
                        local on = (t.id == id)
                        nav.dot.BackgroundColor3 = on and TH.accent or TH.faint
                        nav.lbl.TextColor3 = on and TH.text or TH.dim
                        nav.lbl.Font = on and FB or FM
                        nav.ico.TextColor3 = on and TH.accent or TH.faint
                        nav.btn.BackgroundColor3 = on and TH.card or TH.side
                end
        end
        for _, t in ipairs(TABS) do
                if t.id == id then
                        titleLbl.Text = (t.ico or "") .. "  " .. t.name
                        subLbl.Text = t.sub or ""
                end
        end
        closePopup()
end

--────────────────────── Применение акцента ───────────────────────────
local accentRefs = {}
local accentStrokeRefs = {}
local function regAccent(obj, prop)
        table.insert(accentRefs, { o = obj, p = prop })
        pcall(function() obj[prop] = S.uiAccent end)
end
local function regAccentStroke(obj)
        table.insert(accentStrokeRefs, obj)
        pcall(function() obj.Color = S.uiAccent end)
end
local function applyAccent(c)
        S.uiAccent = c
        TH.accent = c
        for _, r in ipairs(accentRefs) do
                pcall(function() r.o[r.p] = c end)
        end
        for _, s in ipairs(accentStrokeRefs) do
                pcall(function() s.Color = c end)
        end
        logoTitle.TextColor3 = c
end

--───────────────────────── Контролы (ряды) ───────────────────────────
-- реестр виджетов по ключу состояния: одна настройка в двух вкладках
-- всегда синхронизирована
local keyWidgets = {}
local applyByKey = {}
local function regKeyWidget(key, fn)
        if not keyWidgets[key] then keyWidgets[key] = {} end
        table.insert(keyWidgets[key], fn)
end
local function regApply(key, fn)
        if key and fn then applyByKey[key] = fn end
end
function syncKey(key)
        local list = keyWidgets[key]
        if list then
                for _, fn in ipairs(list) do
                        pcall(fn)
                end
        end
end

local orderSeq = 0
local function nextOrder()
        orderSeq = orderSeq + 1
        return orderSeq
end

local function sectionHeader(page, text)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1,
                LayoutOrder = orderSeq,
        }, page)
        local dot = mk("Frame", {
                Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 4, 0.5, -4),
                BackgroundColor3 = TH.accent, BorderSizePixel = 0, ZIndex = 13,
        }, row)
        corner(dot, 4)
        regAccent(dot, "BackgroundColor3")
        mk("TextLabel", {
                Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 20, 0, 0),
                BackgroundTransparency = 1, Text = string.upper(text),
                TextColor3 = TH.dim, Font = FB, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        return row
end

local function noteRow(page, text)
        orderSeq = orderSeq + 1
        local lbl = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
                Text = text, TextColor3 = TH.faint, Font = F, TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = orderSeq,
        }, page)
        return lbl
end

--═════════════════════ КАРТОЧКА (красивый блок) ══════════════════════
-- Возвращает body-контейнер, в который добавляются контролы.
local function card(page, title, ico, desc)
        orderSeq = orderSeq + 1
        local c = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundColor3 = TH.card, BorderSizePixel = 0,
                AutomaticSize = Enum.AutomaticSize.Y,
                LayoutOrder = orderSeq,
        }, page)
        corner(c, 14)
        local st = stroke(c, TH.line, 1, 0.55)
        -- тонкая акцентная полоска слева
        local bar = mk("Frame", {
                Size = UDim2.new(0, 3, 1, -24), Position = UDim2.new(0, 0, 0, 12),
                BackgroundColor3 = TH.accent, BorderSizePixel = 0, ZIndex = 13,
        }, c)
        corner(bar, 2)
        regAccent(bar, "BackgroundColor3")
        -- шапка карточки
        local headH = desc and 54 or 44
        local head = mk("Frame", {
                Size = UDim2.new(1, 0, 0, headH), BackgroundTransparency = 1, ZIndex = 13,
        }, c)
        local icoBox = mk("Frame", {
                Size = UDim2.new(0, 28, 0, 28), Position = UDim2.new(0, 12, 0, 8),
                BackgroundColor3 = TH.bg2, BorderSizePixel = 0, ZIndex = 14,
        }, head)
        corner(icoBox, 8)
        regAccentStroke(stroke(icoBox, TH.accent, 1.5, 0.35))
        mk("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                Text = ico or "◆", TextColor3 = TH.accent2, Font = FB, TextSize = 14, ZIndex = 15,
        }, icoBox)
        mk("TextLabel", {
                Size = UDim2.new(1, -60, 0, 18), Position = UDim2.new(0, 50, 0, desc and 8 or 13),
                BackgroundTransparency = 1, Text = title,
                TextColor3 = TH.text, Font = FB, TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
        }, head)
        if desc then
                mk("TextLabel", {
                        Size = UDim2.new(1, -60, 0, 14), Position = UDim2.new(0, 50, 0, 28),
                        BackgroundTransparency = 1, Text = desc,
                        TextColor3 = TH.faint, Font = F, TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
                }, head)
        end
        -- тело карточки
        local body = mk("Frame", {
                Position = UDim2.new(0, 0, 0, headH),
                Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y, ZIndex = 13,
        }, c)
        mk("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, body)
        mk("UIPadding", {
                PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10),
                PaddingTop = UDim.new(0, 0), PaddingBottom = UDim.new(0, 10),
        }, body)
        return body
end

-- ряд внутри карточки (чуть темнее карточки, аккуратный)
local function rowBase(page, h, order)
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, h),
                BackgroundColor3 = TH.bg2, BorderSizePixel = 0,
                LayoutOrder = order or 0,
        }, page)
        corner(row, 10)
        return row
end

-- пара кнопок в одном ряду
local function buttonPair(page, text1, cb1, mode1, text2, cb2, mode2)
        orderSeq = orderSeq + 1
        local holder = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1,
                LayoutOrder = orderSeq,
        }, page)
        mk("UIListLayout", {
                Padding = UDim.new(0, 8), FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
        }, holder)
        local function mkBtn(text, cb, mode)
                local col = TH.cardHov
                local txtCol = TH.text
                if mode == "accent" then col = TH.accent; txtCol = TH.black end
                if mode == "danger" then col = TH.danger; txtCol = TH.white end
                local b = mk("TextButton", {
                        Size = UDim2.new(0.5, -4, 1, 0), BackgroundColor3 = col,
                        Text = text, TextColor3 = txtCol, Font = FB, TextSize = 12,
                        AutoButtonColor = true, LayoutOrder = #holder:GetChildren(),
                }, holder)
                corner(b, 10)
                if mode == "accent" then
                        regAccent(b, "BackgroundColor3")
                        b.TextColor3 = TH.black
                end
                b.MouseButton1Click:Connect(function()
                        task.spawn(function()
                                local ok, err = pcall(cb)
                                if not ok then
                                        E2.toast("Ошибка", tostring(err), "error", 4)
                                end
                        end)
                end)
                return b
        end
        mkBtn(text1, cb1, mode1)
        mkBtn(text2, cb2, mode2)
        return holder
end

local function toggleRow(page, name, desc, key, applyFn)
        orderSeq = orderSeq + 1
        local row = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, desc and 52 or 42),
                BackgroundColor3 = TH.bg2, Text = "", AutoButtonColor = false,
                LayoutOrder = orderSeq,
        }, page)
        corner(row, 10)
        local title = mk("TextLabel", {
                Size = UDim2.new(1, -90, 0, 18), Position = UDim2.new(0, 14, 0, desc and 9 or 12),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        if desc then
                mk("TextLabel", {
                        Size = UDim2.new(1, -90, 0, 26), Position = UDim2.new(0, 14, 0, 26),
                        BackgroundTransparency = 1, Text = desc,
                        TextColor3 = TH.faint, Font = F, TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 13,
                }, row)
        end
        local sw = mk("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 42, 0, 24),
                BackgroundColor3 = TH.line, BorderSizePixel = 0, ZIndex = 13,
        }, row)
        corner(sw, 12)
        local knob = mk("Frame", {
                Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(0, 3, 0.5, -9),
                BackgroundColor3 = TH.dim, BorderSizePixel = 0, ZIndex = 14,
        }, sw)
        corner(knob, 9)
        local function render()
                local on = S[key] and true or false
                sw.BackgroundColor3 = on and TH.accent or TH.line
                knob.BackgroundColor3 = on and TH.black or TH.dim
                local tx = on and 21 or 3
                if S.animOn then
                        TweenService:Create(knob, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Position = UDim2.new(0, tx, 0.5, -9),
                        }):Play()
                else
                        knob.Position = UDim2.new(0, tx, 0.5, -9)
                end
        end
        row.MouseButton1Click:Connect(function()
                S[key] = not S[key]
                render()
                syncKey(key)
                task.spawn(function()
                        local ok, err = pcall(applyFn, S[key])
                        if not ok then
                                E2.toast("Ошибка: " .. name, tostring(err), "error", 4)
                        end
                end)
        end)
        render()
        regKeyWidget(key, render)
        regApply(key, applyFn)
        return row
end

-- плитка-переключатель (для сетки быстрых функций)
local function tileToggle(parent, name, key, applyFn, order)
        local tile = mk("TextButton", {
                BackgroundColor3 = TH.bg2, Text = "", AutoButtonColor = false,
                LayoutOrder = order or 0, ZIndex = 13,
        }, parent)
        corner(tile, 10)
        local lbl = mk("TextLabel", {
                Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
        }, tile)
        local sw = mk("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 36, 0, 20),
                BackgroundColor3 = TH.line, BorderSizePixel = 0, ZIndex = 14,
        }, tile)
        corner(sw, 10)
        local knob = mk("Frame", {
                Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = TH.dim, BorderSizePixel = 0, ZIndex = 15,
        }, sw)
        corner(knob, 7)
        local function render()
                local on = S[key] and true or false
                sw.BackgroundColor3 = on and TH.accent or TH.line
                local tx = on and 19 or 3
                if S.animOn then
                        TweenService:Create(knob, TweenInfo.new(0.15), { Position = UDim2.new(0, tx, 0.5, -7) }):Play()
                else
                        knob.Position = UDim2.new(0, tx, 0.5, -7)
                end
        end
        tile.MouseButton1Click:Connect(function()
                S[key] = not S[key]
                render()
                syncKey(key)
                task.spawn(function()
                        local ok, err = pcall(applyFn, S[key])
                        if not ok then
                                E2.toast("Ошибка: " .. name, tostring(err), "error", 4)
                        end
                end)
        end)
        render()
        regKeyWidget(key, render)
        regApply(key, applyFn)
        return tile
end

-- сетка плиток 2 колонки
local function tileGrid(page, items)
        orderSeq = orderSeq + 1
        local grid = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1,
                AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = orderSeq,
        }, page)
        mk("UIGridLayout", {
                CellSize = UDim2.new(0.5, -5, 0, 44),
                CellPadding = UDim2.new(0, 10, 0, 8),
                SortOrder = Enum.SortOrder.LayoutOrder,
        }, grid)
        mk("UIPadding", { PaddingBottom = UDim.new(0, 4) }, grid)
        for i, it in ipairs(items) do
                tileToggle(grid, it[1], it[2], it[3], i)
        end
        return grid
end

local function sliderRow(page, name, key, minv, maxv, applyFn, fmt, suffix, step)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = TH.bg2,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 10)
        mk("TextLabel", {
                Size = UDim2.new(1, -120, 0, 18), Position = UDim2.new(0, 14, 0, 8),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local valLbl = mk("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Size = UDim2.new(0, 100, 0, 18), Position = UDim2.new(1, -14, 0, 8),
                BackgroundTransparency = 1, Text = "",
                TextColor3 = TH.accent2, Font = FB, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 13,
        }, row)
        regAccent(valLbl, "TextColor3")
        local track = mk("Frame", {
                Size = UDim2.new(1, -28, 0, 8), Position = UDim2.new(0, 14, 0, 38),
                BackgroundColor3 = TH.card, BorderSizePixel = 0, ZIndex = 13,
        }, row)
        corner(track, 4)
        local fill = mk("Frame", {
                Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = TH.accent,
                BorderSizePixel = 0, ZIndex = 14,
        }, track)
        corner(fill, 4)
        regAccent(fill, "BackgroundColor3")
        grad(fill)
        local function fmtVal(v)
                if fmt then return fmt(v) end
                if step and step >= 1 then
                        return tostring(math.floor(v + 0.5)) .. (suffix or "")
                end
                local s = tostring(math.floor(v * 10 + 0.5) / 10)
                return s .. (suffix or "")
        end
        local function render()
                local v = S[key] or minv
                local rel = (v - minv) / (maxv - minv)
                if rel < 0 then rel = 0 end
                if rel > 1 then rel = 1 end
                fill.Size = UDim2.new(rel, 0, 1, 0)
                valLbl.Text = fmtVal(v)
        end
        local dragging = false
        local function setFromX(x)
                local rel = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
                if rel < 0 then rel = 0 end
                if rel > 1 then rel = 1 end
                local v = minv + (maxv - minv) * rel
                if step and step >= 1 then v = math.floor(v + 0.5) end
                S[key] = v
                render()
                syncKey(key)
                if applyFn then
                        pcall(applyFn, v)
                end
        end
        track.InputBegan:Connect(function(io)
                if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        setFromX(io.Position.X)
                end
        end)
        UserInputService.InputChanged:Connect(function(io)
                if dragging and (io.UserInputType == Enum.UserInputType.MouseMovement or io.UserInputType == Enum.UserInputType.Touch) then
                        setFromX(io.Position.X)
                end
        end)
        UserInputService.InputEnded:Connect(function(io)
                if io.UserInputType == Enum.UserInputType.MouseButton1 or io.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                end
        end)
        render()
        regApply(key, applyFn)
        return row
end

local function dropdownRow(page, name, options, key, applyFn)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = TH.bg2,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 10)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local btn = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 28),
                BackgroundColor3 = TH.card, Text = "",
                AutoButtonColor = true, ZIndex = 13,
        }, row)
        corner(btn, 8)
        stroke(btn, TH.line, 1, 0.4)
        local curLbl = mk("TextLabel", {
                Size = UDim2.new(1, -34, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1, Text = tostring(S[key]),
                TextColor3 = TH.text, Font = F, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 14,
        }, btn)
        mk("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Size = UDim2.new(0, 16, 1, 0), Position = UDim2.new(1, -8, 0.5, 0),
                BackgroundTransparency = 1, Text = "▾",
                TextColor3 = TH.faint, Font = FB, TextSize = 12, ZIndex = 14,
        }, btn)
        regKeyWidget(key, function()
                pcall(function() curLbl.Text = tostring(S[key]) end)
        end)
        btn.MouseButton1Click:Connect(function()
                local opts = options
                if type(options) == "function" then
                        local okG, got = pcall(options)
                        if okG and type(got) == "table" then opts = got end
                end
                openListPopup(btn, opts or {}, S[key], function(opt)
                        S[key] = opt
                        curLbl.Text = tostring(opt)
                        syncKey(key)
                        if applyFn then
                                task.spawn(function()
                                        local ok, err = pcall(applyFn, opt)
                                        if not ok then E2.toast("Ошибка: " .. name, tostring(err), "error", 4) end
                                end)
                        end
                end)
        end)
        regApply(key, applyFn)
        return row
end

local function buttonRow(page, text, callback, mode)
        orderSeq = orderSeq + 1
        local col = TH.cardHov
        local txtCol = TH.text
        if mode == "accent" then col = TH.accent; txtCol = TH.black end
        if mode == "danger" then col = TH.danger; txtCol = TH.white end
        local btn = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = col,
                Text = text, TextColor3 = txtCol, Font = FB, TextSize = 13,
                AutoButtonColor = true, LayoutOrder = orderSeq,
        }, page)
        corner(btn, 10)
        if mode == "accent" then
                regAccent(btn, "BackgroundColor3")
                btn.TextColor3 = TH.black
        end
        btn.MouseButton1Click:Connect(function()
                task.spawn(function()
                        local ok, err = pcall(callback)
                        if not ok then
                                E2.toast("Ошибка", tostring(err), "error", 4)
                        end
                end)
        end)
        return btn
end

local function colorRow(page, name, key, applyFn)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = TH.bg2,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 10)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local sw = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 28),
                BackgroundColor3 = S[key], Text = "", AutoButtonColor = false, ZIndex = 13,
        }, row)
        corner(sw, 8)
        stroke(sw, TH.line, 1, 0.3)
        regKeyWidget(key, function()
                pcall(function() sw.BackgroundColor3 = S[key] end)
        end)
        sw.MouseButton1Click:Connect(function()
                openColorPopup(sw, function() return S[key] end, function(c)
                        S[key] = c
                        sw.BackgroundColor3 = c
                        syncKey(key)
                        if applyFn then
                                task.spawn(function() pcall(applyFn, c) end)
                        end
                end)
        end)
        regApply(key, applyFn)
        return row
end

local function keyRow(page, name, key, applyFn)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = TH.bg2,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 10)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local btn = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 28),
                BackgroundColor3 = TH.card, Text = tostring(S[key].Name or S[key]),
                TextColor3 = TH.text, Font = F, TextSize = 12,
                AutoButtonColor = true, ZIndex = 13,
        }, row)
        corner(btn, 8)
        stroke(btn, TH.line, 1, 0.4)
        regKeyWidget(key, function()
                pcall(function()
                        if type(S[key]) == "userdata" or type(S[key]) == "table" then
                                btn.Text = tostring(S[key].Name or S[key])
                        end
                end)
        end)
        btn.MouseButton1Click:Connect(function()
                openKeyPopup(btn, function(kc)
                        S[key] = kc
                        btn.Text = kc.Name
                        syncKey(key)
                        if applyFn then
                                task.spawn(function() pcall(applyFn, kc) end)
                        end
                end)
        end)
        regApply(key, applyFn)
        return row
end

-- текстовый ввод (TextBox справа)
local function inputRow(page, name, key, placeholder, applyFn)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 42), BackgroundColor3 = TH.bg2,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 10)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local box = mk("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 28),
                BackgroundColor3 = TH.card, Text = tostring(S[key] or ""),
                PlaceholderText = placeholder or "...",
                TextColor3 = TH.text, Font = F, TextSize = 12,
                ClearTextOnFocus = false, ZIndex = 13,
        }, row)
        corner(box, 8)
        stroke(box, TH.line, 1, 0.4)
        box.FocusLost:Connect(function(enter)
                if not enter then return end
                S[key] = box.Text
                syncKey(key)
                if applyFn then
                        task.spawn(function()
                                local ok, err = pcall(applyFn, box.Text)
                                if not ok then E2.toast("Ошибка: " .. name, tostring(err), "error", 4) end
                        end)
                end
        end)
        regKeyWidget(key, function()
                pcall(function()
                        if box.Text ~= tostring(S[key] or "") and not box:IsFocused() then
                                box.Text = tostring(S[key] or "")
                        end
                end)
        end)
        regApply(key, applyFn)
        return row
end

--══════════════════════ ДВИЖОК ФУНКЦИЙ ═══════════════════════════════

local E = {}
E.time = 0
E.lastEsp = 0
E.lastScan = 0
E.lastStats = 0
E.lastRainbow = 0
E.lastCombat = 0
E.lastGhost = 0
E.espObjs = {}
E.objObjs = {}
E.tracers = {}
E.fx = {}
E.crossParts = {}
E.orig = {}
E.tpOptions = { "Спавн" }
E.binds = {}
E.ncSaved = {}
E.lockSaved = {}
E.ghostBuffer = {}
E.ghostPart = nil
E.ktTarget = nil
E.parryCd = 0
E.dodgeCd = 0
E.crouchCd = 0
E.farmThread = nil
E.emoteAnims = {}
E.hudRefs = nil
E.radarRefs = nil
E.radarDots = {}
E.letterTop = nil
E.letterBot = nil
E.flashTouched = {}
E.emoteWheel = nil
E.lastSkinDesc = nil
local mouse = nil
pcall(function() mouse = lp:GetMouse() end)
local fpsFrames = 0

--──────────────────────── Хелперы персонажа ──────────────────────────
local function getChar()
        return lp.Character
end

local function getHum()
        local c = lp.Character
        if not c then return nil end
        return c:FindFirstChildOfClass("Humanoid")
end

local function getRoot()
        local c = lp.Character
        if not c then return nil end
        return c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c.PrimaryPart
end

local function alive()
        local h = getHum()
        return h ~= nil and h.Health > 0
end

-- поиск модели по маскам имён
local function matchName(n, list)
        local ln = string.lower(tostring(n))
        for _, m in ipairs(list) do
                if string.find(ln, m, 1, true) then return true end
        end
        return false
end

local PALLET_MASK = { "pallet", "палет", "доска" }
local VAULT_MASK = { "vault", "window", "окно", "хранилищ" }
local GEN_MASK = { "generator", "генератор" }
local KILLER_MASK = { "kill", "murder", "манья" }

local function firePrompt(prompt, holdTime)
        if not prompt then return false end
        local done = false
        pcall(function()
                if fireproximityprompt then
                        fireproximityprompt(prompt)
                        done = true
                end
        end)
        if not done then
                pcall(function()
                        prompt:InputHoldBegin()
                        task.delay(holdTime or (prompt.HoldDuration or 0) + 0.05, function()
                                pcall(function() prompt:InputHoldEnd() end)
                        end)
                        done = true
                end)
        end
        return done
end

local function modelPrompts(m)
        local out = {}
        pcall(function()
                for _, d in ipairs(m:GetDescendants()) do
                        if d:IsA("ProximityPrompt") then
                                table.insert(out, d)
                        end
                end
        end)
        return out
end

local function basePartOf(m)
        local p = nil
        pcall(function()
                p = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
        end)
        return p
end

--──────────────────────── Определение роли ───────────────────────────
local function roleOf(pl)
        local ok, res = pcall(function()
                local t = pl.Team
                if t then
                        local n = string.lower(tostring(t.Name))
                        if string.find(n, "kill", 1, true) or string.find(n, "murder", 1, true) or string.find(n, "манья", 1, true) then
                                return "killer"
                        end
                        if string.find(n, "surv", 1, true) or string.find(n, "victim", 1, true) or string.find(n, "жертв", 1, true) or string.find(n, "выжив", 1, true) then
                                return "survivor"
                        end
                end
                local ch = pl.Character
                if ch then
                        local r = ch:GetAttribute("Role") or ch:GetAttribute("role") or ch:GetAttribute("Killer") or ch:GetAttribute("IsKiller")
                        if r ~= nil then
                                local n = string.lower(tostring(r))
                                if tostring(r) == "true" or string.find(n, "kill", 1, true) or string.find(n, "murder", 1, true) then
                                        return "killer"
                                end
                                if string.find(n, "surv", 1, true) or tostring(r) == "false" then
                                        return "survivor"
                                end
                        end
                        local hs = pl:FindFirstChild("leaderstats")
                        if hs then
                                local roles = hs:FindFirstChild("Role") or hs:FindFirstChild("Роль")
                                if roles and roles:IsA("StringValue") then
                                        local n2 = string.lower(roles.Value)
                                        if string.find(n2, "kill", 1, true) then return "killer" end
                                        if string.find(n2, "surv", 1, true) then return "survivor" end
                                end
                        end
                end
                return nil
        end)
        if ok and res then return res end
        return nil
end

local function myRole()
        local r = roleOf(lp)
        if r then return r end
        return "survivor"
end

--────────────────────────── Визуал-эффекты ───────────────────────────
local function addFx(className, props, name)
        E.removeFx(name)
        local inst = mk(className, props, Lighting)
        inst.Name = name
        table.insert(E.fx, { inst = inst, name = name })
        return inst
end

function E.removeFx(name)
        for i = #E.fx, 1, -1 do
                local f = E.fx[i]
                if f.name == name then
                        pcall(function() f.inst:Destroy() end)
                        table.remove(E.fx, i)
                end
        end
end

function E.applyFullbright(on)
        if on then
                if E.orig.bright == nil then
                        E.orig.bright = Lighting.Brightness
                        E.orig.ambient = Lighting.Ambient
                        E.orig.outdoor = Lighting.OutdoorAmbient
                end
                Lighting.Brightness = 2.2
                Lighting.Ambient = Color3.fromRGB(178, 178, 178)
                Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        else
                if E.orig.bright ~= nil then
                        Lighting.Brightness = E.orig.bright
                        Lighting.Ambient = E.orig.ambient
                        Lighting.OutdoorAmbient = E.orig.outdoor
                        E.orig.bright = nil
                end
        end
end

function E.applyNoFog(on)
        if on then
                if E.orig.fogEnd == nil then
                        E.orig.fogEnd = Lighting.FogEnd
                        E.orig.fogStart = Lighting.FogStart
                        E.orig.fogColor = Lighting.FogColor
                end
                Lighting.FogEnd = 100000
                Lighting.FogStart = 99999
                pcall(function()
                        if E.orig.atmo == nil then
                                E.orig.atmo = {}
                                for _, c in ipairs(Lighting:GetChildren()) do
                                        if c:IsA("Atmosphere") then
                                                table.insert(E.orig.atmo, c)
                                                c.Enabled = false
                                        end
                                end
                        end
                end)
        else
                if E.orig.fogEnd ~= nil then
                        Lighting.FogEnd = E.orig.fogEnd
                        Lighting.FogStart = E.orig.fogStart
                        Lighting.FogColor = E.orig.fogColor
                        E.orig.fogEnd = nil
                end
                if E.orig.atmo then
                        for _, a in ipairs(E.orig.atmo) do
                                pcall(function() a.Enabled = true end)
                        end
                        E.orig.atmo = nil
                end
        end
end

function E.applyNoDof(on)
        if on then
                E.orig.dof = {}
                pcall(function()
                        for _, c in ipairs(Lighting:GetChildren()) do
                                if c:IsA("DepthOfFieldEffect") then
                                        table.insert(E.orig.dof, c)
                                        c.Enabled = false
                                end
                        end
                end)
        else
                if E.orig.dof then
                        for _, d in ipairs(E.orig.dof) do
                                pcall(function() d.Enabled = true end)
                        end
                        E.orig.dof = nil
                end
        end
end

function E.applyTime(opt)
        if opt == "Утро" then Lighting.ClockTime = 7.5 end
        if opt == "День" then Lighting.ClockTime = 12 end
        if opt == "Закат" then Lighting.ClockTime = 17.5 end
        if opt == "Ночь" then Lighting.ClockTime = 0 end
end

function E.applySunRays(on)
        if on then
                addFx("SunRaysEffect", { Intensity = S.sunInt / 100, Spread = 1 }, "RK_SunRays")
        else
                E.removeFx("RK_SunRays")
        end
end

function E.applySunInt()
        for _, f in ipairs(E.fx) do
                if f.name == "RK_SunRays" then
                        pcall(function() f.inst.Intensity = S.sunInt / 100 end)
                end
        end
end

function E.applyBloom(on)
        if on then
                local b = addFx("BloomEffect", {
                        Intensity = S.bloomInt / 100 * 1.6,
                        Size = S.bloomSize,
                        Threshold = math.clamp(S.bloomThr / 100, 0.05, 1),
                }, "RK_Bloom")
                return b
        else
                E.removeFx("RK_Bloom")
        end
end

function E.applyBloomAll()
        for _, f in ipairs(E.fx) do
                if f.name == "RK_Bloom" then
                        pcall(function()
                                f.inst.Intensity = S.bloomInt / 100 * 1.6
                                f.inst.Size = S.bloomSize
                                f.inst.Threshold = math.clamp(S.bloomThr / 100, 0.05, 1)
                        end)
                end
        end
end

-- контраст (ColorCorrection)
function E.getCC(name)
        for _, f in ipairs(E.fx) do
                if f.name == name then return f.inst end
        end
        return nil
end

function E.applyContrast()
        if S.contrast == 50 then
                local cc = E.getCC("RK_Contrast")
                if cc then
                        pcall(function() cc.Contrast = 0 end)
                end
                return
        end
        local cc = E.getCC("RK_Contrast")
        if not cc then
                cc = addFx("ColorCorrectionEffect", { Contrast = 0 }, "RK_Contrast")
        end
        pcall(function() cc.Contrast = (S.contrast - 50) / 50 * 0.6 end)
end

-- цветовой тинт
local TINTS = {
        ["Тёплый"] = { Color3.fromRGB(255, 190, 140), 0.06 },
        ["Холодный"] = { Color3.fromRGB(150, 190, 255), 0.06 },
        ["Ночной"] = { Color3.fromRGB(90, 110, 180), 0.12 },
        ["Ужастик"] = { Color3.fromRGB(160, 255, 170), 0.14 },
        ["Фиолетовый"] = { Color3.fromRGB(200, 150, 255), 0.10 },
}
function E.applyTint(opt)
        E.removeFx("RK_Tint")
        local p = TINTS[opt]
        if p then
                addFx("ColorCorrectionEffect", { TintColor = p[1], Saturation = p[2] }, "RK_Tint")
        end
end

-- стиль-пресеты (комбинации эффектов)
local STYLES = {
        ["Кино"] = { sat = 0.12, con = 0.2, sun = 0.14, bloom = 0.3 },
        ["Неон"] = { sat = 0.35, con = 0.15, bloom = 0.7 },
        ["Ч/Б"] = { sat = -1, con = 0.15 },
        ["Ретро"] = { sat = -0.25, con = 0.12, tint = Color3.fromRGB(255, 220, 180) },
}
function E.applyStyle(opt)
        E.removeFx("RK_Style")
        local p = STYLES[opt]
        if p then
                local props = { Saturation = p.sat or 0, Contrast = p.con or 0 }
                if p.tint then props.TintColor = p.tint end
                addFx("ColorCorrectionEffect", props, "RK_Style")
                if p.bloom then
                        addFx("BloomEffect", { Intensity = p.bloom, Size = 20, Threshold = 0.9 }, "RK_StyleBloom")
                end
                if p.sun then
                        addFx("SunRaysEffect", { Intensity = p.sun, Spread = 0.9 }, "RK_StyleSun")
                end
        else
                E.removeFx("RK_StyleBloom")
                E.removeFx("RK_StyleSun")
        end
end

function E.applySaturation()
        if S.saturation == 50 then
                E.removeFx("RK_CC")
                return
        end
        local cc = E.getCC("RK_CC")
        if not cc then
                cc = addFx("ColorCorrectionEffect", { Saturation = 0 }, "RK_CC")
        end
        pcall(function() cc.Saturation = (S.saturation - 50) / 50 * 0.9 end)
end

-- атмосфера
function E.applyAtmos(on)
        if on then
                if not E.orig.atmoOwn then
                        E.orig.atmoOwn = {}
                        for _, c in ipairs(Lighting:GetChildren()) do
                                if c:IsA("Atmosphere") then table.insert(E.orig.atmoOwn, c) end
                        end
                end
                local a = nil
                for _, c in ipairs(Lighting:GetChildren()) do
                        if c:IsA("Atmosphere") and c.Name == "RK_Atmos" then a = c end
                end
                if not a then
                        a = mk("Atmosphere", { Name = "RK_Atmos" }, Lighting)
                        table.insert(E.fx, { inst = a, name = "RK_Atmos" })
                end
                pcall(function()
                        a.Density = math.clamp(S.atmosDens / 100, 0, 1)
                        a.Offset = 0.25
                end)
        else
                E.removeFx("RK_Atmos")
        end
end

function E.applyAtmosDens()
        local a = E.getCC("RK_Atmos")
        if a then
                pcall(function() a.Density = math.clamp(S.atmosDens / 100, 0, 1) end)
        end
end

-- свой ambient-цвет
function E.applyAmbCol(on)
        if on then
                if E.orig.ambCol == nil then
                        E.orig.ambCol = Lighting.Ambient
                        E.orig.outCol = Lighting.OutdoorAmbient
                end
                Lighting.Ambient = S.ambCol
                Lighting.OutdoorAmbient = S.ambCol
        else
                if E.orig.ambCol ~= nil then
                        Lighting.Ambient = E.orig.ambCol
                        Lighting.OutdoorAmbient = E.orig.outCol
                        E.orig.ambCol = nil
                end
        end
end

-- свой туман с цветом
function E.applyFogCustom(on)
        if on then
                if E.orig.fogC == nil then
                        E.orig.fogC = {
                                start = Lighting.FogStart,
                                endp = Lighting.FogEnd,
                                col = Lighting.FogColor,
                        }
                end
                Lighting.FogStart = S.fogStart
                Lighting.FogEnd = S.fogEnd
                Lighting.FogColor = S.fogCol
        else
                if E.orig.fogC ~= nil then
                        Lighting.FogStart = E.orig.fogC.start
                        Lighting.FogEnd = E.orig.fogC.endp
                        Lighting.FogColor = E.orig.fogC.col
                        E.orig.fogC = nil
                end
        end
end

function E.applyFogVals()
        if S.fogColOn then
                pcall(function()
                        Lighting.FogStart = S.fogStart
                        Lighting.FogEnd = S.fogEnd
                        Lighting.FogColor = S.fogCol
                end)
        end
end

-- леттербокс (соотношение сторон)
function E.applyLetterbox(on)
        local function kill(f)
                if f then pcall(function() f:Destroy() end) end
        end
        kill(E.letterTop)
        kill(E.letterBot)
        E.letterTop = nil
        E.letterBot = nil
        if not on then return end
        local ratio = S.arRatio / 100
        local vp = camera.ViewportSize
        local wantH = vp.X / ratio
        local extra = math.max(vp.Y - wantH, 0) / 2
        if extra < 1 then return end
        E.letterTop = mk("Frame", {
                Size = UDim2.new(1, 0, 0, extra), Position = UDim2.new(0, 0, 0, 0),
                BackgroundColor3 = TH.black, BorderSizePixel = 0, ZIndex = 44,
        }, gui)
        E.letterBot = mk("Frame", {
                Size = UDim2.new(1, 0, 0, extra), Position = UDim2.new(0, 0, 1, -extra),
                BackgroundColor3 = TH.black, BorderSizePixel = 0, ZIndex = 44,
        }, gui)
end

function E.applyPerf(on)
        pcall(function()
                if on then
                        E.orig.shadows = Lighting.GlobalShadows
                        Lighting.GlobalShadows = false
                        settings().Rendering.QualityLevel = 1
                else
                        if E.orig.shadows ~= nil then
                                Lighting.GlobalShadows = E.orig.shadows
                                E.orig.shadows = nil
                        end
                        settings().Rendering.QualityLevel = 3
                end
        end)
end

function E.applyFpsCap()
        if S.fpsCap > 0 and type(setfpscap) == "function" then
                pcall(setfpscap, S.fpsCap)
        end
end

function E.applyRtx(on)
        if on then
                addFx("BloomEffect", { Intensity = 0.55, Size = 18, Threshold = 0.95 }, "RK_RTX_Bloom")
                addFx("SunRaysEffect", { Intensity = 0.06, Spread = 0.8 }, "RK_RTX_Sun")
                local cc = addFx("ColorCorrectionEffect", { Saturation = 0.18, Contrast = 0.12, Brightness = 0.02 }, "RK_RTX_CC")
                return cc
        else
                E.removeFx("RK_RTX_Bloom")
                E.removeFx("RK_RTX_Sun")
                E.removeFx("RK_RTX_CC")
        end
end

--──────────────────────────── Небо ───────────────────────────────────
local SKY_PRESETS = {
        ["Тьма"] = { ct = 0, br = 1.0, out = Color3.fromRGB(20, 22, 30) },
        ["Кровавый закат"] = { ct = 17.9, br = 1.4, out = Color3.fromRGB(120, 60, 50), fog = Color3.fromRGB(190, 90, 70) },
        ["Неон"] = { ct = 14, br = 1.8, out = Color3.fromRGB(70, 90, 110) },
        ["Космос"] = { ct = 0, br = 0.7, out = Color3.fromRGB(12, 14, 26) },
}
function E.applySky(opt)
        -- вернуть оригинал
        if E.orig.sky == nil then
                E.orig.sky = {}
                pcall(function()
                        for _, c in ipairs(Lighting:GetChildren()) do
                                if c:IsA("Sky") then table.insert(E.orig.sky, c) end
                        end
                end)
        end
        E.removeFx("RK_Sky")
        if opt == "Из игры" then
                if E.orig.skySave then
                        pcall(function()
                                Lighting.ClockTime = E.orig.skySave.ct
                                Lighting.Brightness = E.orig.skySave.br
                                Lighting.OutdoorAmbient = E.orig.skySave.out
                        end)
                        E.orig.skySave = nil
                end
                return
        end
        if E.orig.skySave == nil then
                E.orig.skySave = {
                        ct = Lighting.ClockTime,
                        br = Lighting.Brightness,
                        out = Lighting.OutdoorAmbient,
                }
        end
        local p = SKY_PRESETS[opt]
        if p then
                Lighting.ClockTime = p.ct
                Lighting.Brightness = p.br
                Lighting.OutdoorAmbient = p.out
                if p.fog then Lighting.FogColor = p.fog end
        end
        -- пользовательские текстуры
        local id = tostring(S.skyMaster or "")
        if id ~= "" then
                local sky = mk("Sky", { Name = "RK_Sky" }, Lighting)
                table.insert(E.fx, { inst = sky, name = "RK_Sky" })
                pcall(function()
                        local master = "rbxassetid://" .. string.gsub(id, "[^%d]", "")
                        sky.SkyboxBk = master
                        sky.SkyboxFt = master
                        sky.SkyboxLf = master
                        sky.SkyboxRt = master
                        local up = tostring(S.skyUp or "")
                        if up ~= "" then sky.SkyboxUp = "rbxassetid://" .. string.gsub(up, "[^%d]", "") end
                        local dn = tostring(S.skyDown or "")
                        if dn ~= "" then sky.SkyboxDn = "rbxassetid://" .. string.gsub(dn, "[^%d]", "") end
                        sky.SunAngularSize = S.skySunMoon and 21 or 0
                        sky.MoonAngularSize = S.skySunMoon and 11 or 0
                        sky.StarCount = 3000
                end)
        end
end

function E.applySkyMoon()
        pcall(function()
                for _, c in ipairs(Lighting:GetChildren()) do
                        if c:IsA("Sky") then
                                c.SunAngularSize = S.skySunMoon and 21 or 0
                                c.MoonAngularSize = S.skySunMoon and 11 or 0
                        end
                end
        end)
end

--────────────────────── Обои меню (кастом-фон) ───────────────────────
function E.applyWallpaper()
        pcall(function()
                local id = tostring(S.bgAsset or "")
                bgImage.Visible = S.bgOn and id ~= ""
                if bgImage.Visible then
                        bgImage.Image = "rbxassetid://" .. string.gsub(id, "[^%d]", "")
                        bgImage.ImageTransparency = math.clamp(1 - (S.bgTransp / 100) * 0.9, 0.05, 1)
                end
        end)
end

--────────────────────── Частицы (адское пламя) ───────────────────────
function E.applyHell(on)
        -- снять старые
        for _, obj in ipairs(workspace:GetDescendants()) do
                if obj.Name == "RK_Hell" then
                        pcall(function() obj:Destroy() end)
                end
        end
        if not on then return end
        local targets = {}
        if S.hellTarget == "Себе" then
                local c = getChar()
                if c then table.insert(targets, c) end
        elseif S.hellTarget == "Убийца" then
                for _, pl in ipairs(Players:GetPlayers()) do
                        if roleOf(pl) == "killer" and pl.Character then
                                table.insert(targets, pl.Character)
                        end
                end
        else
                for _, pl in ipairs(Players:GetPlayers()) do
                        if pl.Character then table.insert(targets, pl.Character) end
                end
        end
        for _, ch in ipairs(targets) do
                local rootP = ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChildWhichIsA("BasePart")
                if rootP then
                        pcall(function()
                                local pe = mk("ParticleEmitter", {
                                        Name = "RK_Hell",
                                        Texture = "rbxasset://textures/particles/fire_main.dds",
                                        Color = ColorSequence.new(S.stainColor),
                                        Rate = S.hellRate,
                                        Size = NumberSequence.new(S.hellSize / 10),
                                        Lifetime = NumberRange.new(0.6, 1.2),
                                        Speed = NumberRange.new(2, 5),
                                        SpreadAngle = Vector2.new(180, 180),
                                        Transparency = NumberSequence.new(0.25, 1),
                                        Enabled = true,
                                }, rootP)
                        end)
                end
        end
end

function E.applyHellVals()
        if not S.hellOn then return end
        pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj.Name == "RK_Hell" and obj:IsA("ParticleEmitter") then
                                obj.Rate = S.hellRate
                                obj.Size = NumberSequence.new(S.hellSize / 10)
                                if not S.hellRainbow then
                                        obj.Color = ColorSequence.new(S.stainColor)
                                end
                        end
                end
        end)
end

--────────────────── Не ослеплять фонариком ───────────────────────────
function E.applyFlashClamp(on)
        if not on then
                for _, cc in ipairs(E.flashTouched) do
                        pcall(function() cc.Brightness = 1 end)
                end
                E.flashTouched = {}
                return
        end
        pcall(function()
                for _, c in ipairs(Lighting:GetChildren()) do
                        if c:IsA("ColorCorrectionEffect") and c.Brightness > 0.3 then
                                local known = false
                                for _, t in ipairs(E.flashTouched) do
                                        if t == c then known = true end
                                end
                                if not known then
                                        table.insert(E.flashTouched, c)
                                        c.Brightness = 0.15
                                end
                            end
                end
        end)
end

-- эффекты фонарика (дискотека и т.п.)
local flashConn = nil
function E.applyFlashFx(opt)
        if flashConn then
                pcall(function() flashConn:Disconnect() end)
                flashConn = nil
        end
        E.removeFx("RK_Flash_CC")
        if opt == "Выкл" then return end
        local cc = addFx("ColorCorrectionEffect", { Saturation = 0 }, "RK_Flash_CC")
        if opt == "Дискотека" then
                pcall(function()
                        local t0 = os.clock()
                        flashConn = RunService.RenderStepped:Connect(function()
                                local h = (os.clock() - t0) * 2 % 1
                                cc.TintColor = Color3.fromHSV(h, 0.5, 1)
                        end)
                end)
        elseif opt == "Ночной режим" then
                pcall(function() cc.TintColor = Color3.fromRGB(140, 160, 220) end)
                pcall(function() cc.Saturation = -0.2 end)
        elseif opt == "Тёплый" then
                pcall(function() cc.TintColor = Color3.fromRGB(255, 200, 150) end)
        end
end

--────────────────────────── Прицел и круг ────────────────────────────
function E.applyCross()
        for _, p in ipairs(E.crossParts) do
                pcall(function() p:Destroy() end)
        end
        E.crossParts = {}
        local holder = E.crossHolder
        if not holder or not holder.Parent then
                holder = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(0, 0),
                        BackgroundTransparency = 1,
                        ZIndex = 40,
                }, gui)
                E.crossHolder = holder
        end
        holder.Visible = S.crossOn
        if not S.crossOn then return end
        local cs = S.crossSize
        local gap = S.crossGap
        local col = S.crossColor
        local style = S.crossStyle
        local function bar(w, h, x, y)
                local b = mk("Frame", {
                        Size = UDim2.fromOffset(w, h),
                        Position = UDim2.fromOffset(x, y),
                        BackgroundColor3 = col,
                        BorderSizePixel = 0,
                        ZIndex = 41,
                }, holder)
                table.insert(E.crossParts, b)
                return b
        end
        local function ring(d)
                local r = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(d, d),
                        BackgroundTransparency = 1,
                        ZIndex = 41,
                }, holder)
                corner(r, 9999)
                mk("UIStroke", { Color = col, Thickness = 1.5, Transparency = 0.1 }, r)
                table.insert(E.crossParts, r)
                return r
        end
        if style == "Точка" then
                bar(4, 4, -2, -2)
        elseif style == "Кружок" then
                ring(math.max(gap * 2, 8))
                bar(4, 4, -2, -2)
        elseif style == "Крест в круге" then
                ring(math.max(gap * 2 + cs, 10))
                bar(cs, 2, -gap - cs, -1)
                bar(cs, 2, gap, -1)
                bar(2, cs, -1, -gap - cs)
                bar(2, cs, -1, gap)
        else
                bar(cs, 2, -gap - cs, -1)
                bar(cs, 2, gap, -1)
                bar(2, cs, -1, -gap - cs)
                bar(2, cs, -1, gap)
                bar(2, 2, -1, -1)
        end
end

function E.applyAimCircle()
        local ring = E.aimRing
        if not (S.aimbot and S.aimCircle) then
                if ring then pcall(function() ring:Destroy() end) end
                E.aimRing = nil
                return
        end
        if not ring or not ring.Parent then
                ring = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(S.aimFov * 2, S.aimFov * 2),
                        BackgroundTransparency = 1,
                        ZIndex = 39,
                }, gui)
                corner(ring, 9999)
                mk("UIStroke", { Color = S.aimCircleColor, Thickness = 2, Transparency = 0.15 }, ring)
                E.aimRing = ring
        end
        ring.Size = UDim2.fromOffset(S.aimFov * 2, S.aimFov * 2)
        ring.Visible = true
        local st = ring:FindFirstChildOfClass("UIStroke")
        if st then st.Color = S.aimCircleColor end
end

function E.applyRevCircle()
        local ring = E.revRing
        if not (S.revAimOn and S.revCircle) then
                if ring then pcall(function() ring:Destroy() end) end
                E.revRing = nil
                return
        end
        if not ring or not ring.Parent then
                ring = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(S.revFov * 2, S.revFov * 2),
                        BackgroundTransparency = 1,
                        ZIndex = 39,
                }, gui)
                corner(ring, 9999)
                mk("UIStroke", { Color = S.aimCircleColor, Thickness = 2, Transparency = 0.3 }, ring)
                E.revRing = ring
        end
        ring.Size = UDim2.fromOffset(S.revFov * 2, S.revFov * 2)
end

function E.applyKtCircle()
        local ring = E.ktRing
        if not (S.ktOn and S.ktCircle) then
                if ring then pcall(function() ring:Destroy() end) end
                E.ktRing = nil
                return
        end
        if not ring or not ring.Parent then
                ring = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(S.ktFov * 2, S.ktFov * 2),
                        BackgroundTransparency = 1,
                        ZIndex = 39,
                }, gui)
                corner(ring, 9999)
                mk("UIStroke", { Color = S.ktCircleColor, Thickness = 1.5, Transparency = 0.35 }, ring)
                E.ktRing = ring
        end
        ring.Size = UDim2.fromOffset(S.ktFov * 2, S.ktFov * 2)
end

--───────────────────────────── Оверлей ───────────────────────────────
local overlayFrame, overlayFps, overlayPing
function E.applyOverlay()
        if not overlayFrame then
                overlayFrame = mk("Frame", {
                        Position = UDim2.new(0, 12, 0, 12),
                        Size = UDim2.fromOffset(120, 46),
                        BackgroundColor3 = TH.bg,
                        BackgroundTransparency = 0.35,
                        BorderSizePixel = 0,
                        ZIndex = 45,
                }, gui)
                corner(overlayFrame, 10)
                stroke(overlayFrame, TH.line, 1, 0.5)
                overlayFps = mk("TextLabel", {
                        Size = UDim2.new(1, -12, 0, 20), Position = UDim2.new(0, 8, 0, 4),
                        BackgroundTransparency = 1, Text = "FPS: --",
                        TextColor3 = TH.accent2, Font = FB, TextSize = 13,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46,
                }, overlayFrame)
                overlayPing = mk("TextLabel", {
                        Size = UDim2.new(1, -12, 0, 16), Position = UDim2.new(0, 8, 0, 25),
                        BackgroundTransparency = 1, Text = "Пинг: --",
                        TextColor3 = TH.dim, Font = F, TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46,
                }, overlayFrame)
        end
        overlayFrame.Visible = S.fpsShow or S.pingShow
        overlayFps.Visible = S.fpsShow
        overlayPing.Visible = S.pingShow
end

-- HUD-панель: роль / крюки / генераторы
function E.applyHud(on)
        if not on then
                if E.hudRefs then pcall(function() E.hudRefs.frame:Destroy() end) end
                E.hudRefs = nil
                return
        end
        if not E.hudRefs or not E.hudRefs.frame.Parent then
                local f = mk("Frame", {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -12, 0, 12),
                        Size = UDim2.fromOffset(150, 84),
                        BackgroundColor3 = TH.bg,
                        BackgroundTransparency = 0.35,
                        BorderSizePixel = 0, ZIndex = 45,
                }, gui)
                corner(f, 10)
                stroke(f, TH.line, 1, 0.5)
                local l1 = mk("TextLabel", {
                        Size = UDim2.new(1, -12, 0, 22), Position = UDim2.new(0, 8, 0, 6),
                        BackgroundTransparency = 1, Text = "Роль: --",
                        TextColor3 = TH.text, Font = FB, TextSize = 13,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46,
                }, f)
                local l2 = mk("TextLabel", {
                        Size = UDim2.new(1, -12, 0, 18), Position = UDim2.new(0, 8, 0, 32),
                        BackgroundTransparency = 1, Text = "Крюки: --",
                        TextColor3 = TH.dim, Font = F, TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46,
                }, f)
                local l3 = mk("TextLabel", {
                        Size = UDim2.new(1, -12, 0, 18), Position = UDim2.new(0, 8, 0, 52),
                        BackgroundTransparency = 1, Text = "Генераторы: --",
                        TextColor3 = TH.dim, Font = F, TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 46,
                }, f)
                E.hudRefs = { frame = f, role = l1, hooks = l2, gens = l3 }
        end
        E.hudRefs.frame.Visible = true
end

function E.hudTick()
        local hr = E.hudRefs
        if not hr or not S.hudIcons then return end
        pcall(function()
                local r = myRole()
                if r == "killer" then
                        hr.role.Text = "Роль: Убийца"
                        hr.role.TextColor3 = TH.danger
                else
                        hr.role.Text = "Роль: Выживший"
                        hr.role.TextColor3 = TH.accent2
                end
                -- крюки: leaderstats/атрибуты
                local hooks = nil
                pcall(function()
                        local ls = lp:FindFirstChild("leaderstats")
                        if ls then
                                for _, hname in ipairs({ "Hooks", "Крюки", "Hook" }) do
                                        local v = ls:FindFirstChild(hname)
                                        if v and v.Value ~= nil then hooks = v.Value end
                                end
                        end
                        if hooks == nil then
                                local c = getChar()
                                if c then hooks = c:GetAttribute("Hooks") end
                        end
                end)
                hr.hooks.Text = "Крюки: " .. (hooks ~= nil and tostring(hooks) or "--")
                -- генераторы в мире
                local gens = 0
                pcall(function()
                        for _, obj in ipairs(workspace:GetDescendants()) do
                                if obj:IsA("Model") and matchName(obj.Name, GEN_MASK) then
                                        gens = gens + 1
                                        if gens >= 30 then break end
                                end
                        end
                end)
                hr.gens.Text = "Генераторы: " .. tostring(gens)
        end)
end

--────────────────────────── Радар (миникарта) ────────────────────────
function E.applyRadar(on)
        if not on then
                if E.radarRefs then pcall(function() E.radarRefs.frame:Destroy() end) end
                E.radarRefs = nil
                E.radarDots = {}
                return
        end
        if not E.radarRefs or not E.radarRefs.frame.Parent then
                local f = mk("Frame", {
                        AnchorPoint = Vector2.new(1, 1),
                        Position = UDim2.new(1, -12, 1, -14),
                        Size = UDim2.fromOffset(130, 130),
                        BackgroundColor3 = TH.bg,
                        BackgroundTransparency = 0.25,
                        BorderSizePixel = 0, ZIndex = 45,
                }, gui)
                corner(f, 9999)
                stroke(f, TH.line, 1, 0.4)
                -- центр (я)
                local me = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(8, 8),
                        BackgroundColor3 = TH.white, BorderSizePixel = 0, ZIndex = 47,
                }, f)
                corner(me, 4)
                mk("UIStroke", { Color = TH.black, Thickness = 1, Transparency = 0.3 }, me)
                E.radarRefs = { frame = f, me = me }
        end
        E.radarRefs.frame.Visible = true
end

local fpsFrames2 = nil -- совместимость
function E.statsTick()
        local fps = math.floor(fpsFrames / 0.5 + 0.5)
        fpsFrames = 0
        local ping = nil
        pcall(function()
                local net = StatsService.Network
                local item = net:FindFirstChild("Data Ping")
                if item then ping = math.floor(item:GetValue() + 0.5) end
        end)
        updateChips(fps, ping, #Players:GetPlayers())
        if overlayFrame and overlayFrame.Visible then
                if S.fpsShow then overlayFps.Text = "FPS: " .. tostring(fps) end
                if S.pingShow and ping then overlayPing.Text = "Пинг: " .. tostring(ping) .. " мс" end
        end
end

function E.radarTick()
        local rr = E.radarRefs
        if not rr or not S.radarOn or not S.espMaster then return end
        pcall(function()
                local root = getRoot()
                if not root then return end
                -- очистить точки
                for _, d in ipairs(E.radarDots) do
                        pcall(function() d:Destroy() end)
                end
                E.radarDots = {}
                local camPos = camera.CFrame.Position
                local yaw = math.atan2(-camera.CFrame.LookVector.X, -camera.CFrame.LookVector.Z)
                local scale = 62 / math.max(S.radarRange, 10)
                for _, pl in ipairs(Players:GetPlayers()) do
                        if pl ~= lp and pl.Character then
                                local r2 = pl.Character:FindFirstChild("HumanoidRootPart") or pl.Character.PrimaryPart
                                if r2 then
                                        local role = roleOf(pl)
                                        if role == nil then role = "survivor" end
                                        local show = (role == "killer" and S.espKiller) or (role == "survivor" and S.espSurv)
                                        if show then
                                                local dx = r2.Position.X - root.Position.X
                                                local dz = r2.Position.Z - root.Position.Z
                                                local dist = math.sqrt(dx * dx + dz * dz)
                                                if dist <= S.radarRange then
                                                        -- поворот относительно камеры
                                                        local rx = dx * math.cos(yaw) - dz * math.sin(yaw)
                                                        local rz = dx * math.sin(yaw) + dz * math.cos(yaw)
                                                        local px = 65 + rx * scale
                                                        local py = 65 + rz * scale
                                                        if px < 8 then px = 8 end
                                                        if px > 122 then px = 122 end
                                                        if py < 8 then py = 8 end
                                                        if py > 122 then py = 122 end
                                                        local dot = mk("Frame", {
                                                                AnchorPoint = Vector2.new(0.5, 0.5),
                                                                Position = UDim2.fromOffset(px, py),
                                                                Size = UDim2.fromOffset(6, 6),
                                                                BackgroundColor3 = role == "killer" and S.espColKiller or S.espColSurvH,
                                                                BorderSizePixel = 0, ZIndex = 47,
                                                        }, rr.frame)
                                                        corner(dot, 3)
                                                        table.insert(E.radarDots, dot)
                                                end
                                        end
                                end
                        end
                end
        end)
end

--──────────────────────────── ESP v2 ────────────────────────────────
local ESP_FONTS = {
        Gotham = Enum.Font.Gotham,
        GothamMedium = Enum.Font.GothamMedium,
        GothamBold = Enum.Font.GothamBold,
}

local function espFont()
        return ESP_FONTS[S.espFont] or Enum.Font.Gotham
end

-- цензура ника: И·····й
local function censorName(nm)
        if #nm <= 3 then return string.rep("·", #nm) end
        local first = string.sub(nm, 1, 1)
        local last = string.sub(nm, -1)
        return first .. string.rep("·", math.max(#nm - 2, 2)) .. last
end

local function hooksOf(pl, ch)
        local v = nil
        pcall(function()
                local ls = pl:FindFirstChild("leaderstats")
                if ls then
                        for _, hn in ipairs({ "Hooks", "Крюки", "Hook" }) do
                                local h = ls:FindFirstChild(hn)
                                if h and h.Value ~= nil then v = h.Value end
                        end
                end
                if v == nil and ch then
                        v = ch:GetAttribute("Hooks") or ch:GetAttribute("HookCount")
                end
        end)
        return v
end

-- состояние здоровья: возвращает (ключ, текст)
local function healthState(pl, ch, hum)
        local downed = false
        pcall(function()
            if ch then
                if ch:GetAttribute("Downed") or ch:GetAttribute("Down") or ch:GetAttribute("Knocked") then
                    downed = true
                end
            end
        end)
        if hum then
                if hum.Health <= 0 or downed then
                        return "knocked", "Сбит"
                end
                if hum.Health < hum.MaxHealth * 0.999 then
                        return "injured", "Ранен"
                end
                return "healthy", "Здоров"
        end
        if downed then return "knocked", "Сбит" end
        return "healthy", "Здоров"
end

local function survColor(pl, ch, hum)
        local st = healthState(pl, ch, hum)
        if st == "knocked" then return S.espColSurvK, st end
        if st == "injured" then return S.espColSurvI, st end
        return S.espColSurvH, st
end

local function espClearOne(pl)
        local rec = E.espObjs[pl]
        if rec then
                if rec.hl then pcall(function() rec.hl:Destroy() end) end
                if rec.bb then pcall(function() rec.bb:Destroy() end) end
                if rec.tr then
                        pcall(function() rec.tr:Remove() end)
                end
                E.espObjs[pl] = nil
        end
end

function E.espClear()
        for pl, _ in pairs(E.espObjs) do
                espClearOne(pl)
        end
        for m, rec in pairs(E.objObjs) do
                if rec.hl then pcall(function() rec.hl:Destroy() end) end
                if rec.bb then pcall(function() rec.bb:Destroy() end) end
                E.objObjs[m] = nil
        end
        for _, t in pairs(E.tracers) do
                pcall(function() t:Remove() end)
        end
        E.tracers = {}
        E.espDirty = false
end

local function makeBillboard(ch, color)
        local head = ch:FindFirstChild("Head") or ch.PrimaryPart or ch:FindFirstChildWhichIsA("BasePart")
        if not head then return nil end
        local ts = math.clamp(S.espTextSize, 10, 22)
        local bb = mk("BillboardGui", {
                Name = "RK_BB",
                Adornee = head,
                Size = UDim2.new(0, 170, 0, 62),
                StudsOffset = Vector3.new(0, 3.4, 0),
                AlwaysOnTop = true,
                MaxDistance = 10000,
        }, ch)
        local inner = mk("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
        }, bb)
        local nameL = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, ts + 3), Position = UDim2.new(0, 0, 0, 0),
                BackgroundTransparency = 1, Text = "",
                TextColor3 = color, Font = espFont(), TextSize = ts,
                TextStrokeTransparency = 0.4,
                TextXAlignment = Enum.TextXAlignment.Center,
        }, inner)
        local stateL = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, ts - 1), Position = UDim2.new(0, 0, 0, ts + 2),
                BackgroundTransparency = 1, Text = "",
                TextColor3 = TH.white, Font = F, TextSize = math.max(ts - 2, 10),
                TextStrokeTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
        }, inner)
        local barBg = mk("Frame", {
                Size = UDim2.new(1, -30, 0, 4), Position = UDim2.new(0, 15, 0, ts + ts + 4),
                BackgroundColor3 = TH.black, BackgroundTransparency = 0.4,
                BorderSizePixel = 0, Visible = false,
        }, inner)
        corner(barBg, 2)
        local barFill = mk("Frame", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = TH.accent,
                BorderSizePixel = 0,
        }, barBg)
        corner(barFill, 2)
        local distL = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, ts - 2), Position = UDim2.new(0, 0, 1, -(ts - 1)),
                BackgroundTransparency = 1, Text = "",
                TextColor3 = TH.white, Font = F, TextSize = math.max(ts - 3, 9),
                TextStrokeTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
        }, inner)
        return {
                bb = bb,
                name = nameL,
                state = stateL,
                barBg = barBg,
                bar = barFill,
                dist = distL,
        }
end

-- прозрачность по дистанции
local function fadeTransp(d)
        if not S.espFadeOn then return nil end
        local a = S.espFadeStart
        local b = math.max(S.espFadeFull, S.espFadeStart + 1)
        local f = (d - a) / (b - a)
        if f < 0 then f = 0 end
        if f > 1 then f = 1 end
        return f * 0.9
end

local function ensureEspFor(pl)
        local ch = pl.Character
        if not ch then
                espClearOne(pl)
                return
        end
        local root = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
        if not root then
                espClearOne(pl)
                return
        end
        local role = roleOf(pl)
        if role == nil then role = "survivor" end
        local hum = ch:FindFirstChildOfClass("Humanoid")
        local color = nil
        local enabled = false
        if role == "killer" and S.espKiller then
                enabled = true
                color = S.espColKiller
        elseif role == "survivor" and S.espSurv then
                enabled = true
                color = select(1, survColor(pl, ch, hum))
        end
        if not enabled then
                espClearOne(pl)
                return
        end
        local d = (root.Position - camera.CFrame.Position).Magnitude
        if d > S.espMaxDist then
                espClearOne(pl)
                return
        end
        local rec = E.espObjs[pl]
        if not rec or rec.hl == nil or rec.hl.Parent ~= ch then
                espClearOne(pl)
                local hl = nil
                pcall(function()
                        hl = mk("Highlight", {
                                Name = "RK_HL",
                                FillColor = color,
                                OutlineColor = color,
                                FillTransparency = (S.espStyle == "Контур") and 1 or 0.55,
                                OutlineTransparency = 0,
                                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                        }, ch)
                end)
                local bb = nil
                if S.espNames or S.espDist or S.espHealth or S.espHooks then
                        bb = makeBillboard(ch, color)
                end
                rec = { hl = hl, bb = bb, role = role, tr = nil }
                E.espObjs[pl] = rec
        end
        -- обновление подсветки
        local outCol = color
        local fillCol = color
        if S.espOutlineMode == "Своя" then outCol = S.espOutlineCol end
        if S.espFillMode == "Своя" then fillCol = S.espFillCol end
        local ft = (S.espStyle == "Контур") and 1 or math.clamp(S.espFillTr / 100, 0, 1)
        local ot = math.clamp(S.espOutlineTr / 100, 0, 1)
        local fd = fadeTransp(d)
        if fd then
                ot = math.min(1, ot + fd)
                ft = math.min(1, ft + fd * 0.8)
        end
        if rec.hl then
                pcall(function()
                        rec.hl.FillColor = fillCol
                        rec.hl.OutlineColor = outCol
                        rec.hl.FillTransparency = ft
                        rec.hl.OutlineTransparency = ot
                end)
        end
        -- обновление билборда
        if rec.bb then
                local hide = d > S.espMaxDist
                pcall(function() rec.bb.Enabled = not hide end)
                if rec.bb.Enabled then
                        local nm = pl.DisplayName
                        if S.espCensor then nm = censorName(nm) end
                        if S.espNames then
                                rec.name.Text = nm
                                rec.name.TextColor3 = outCol
                        else
                                rec.name.Text = ""
                        end
                        -- состояние здоровья
                        if S.espHealth then
                                local stKey, stTxt = healthState(pl, ch, hum)
                                if role == "killer" then
                                        rec.state.Text = ""
                                else
                                        rec.state.Text = stTxt
                                        if stKey == "knocked" then
                                                rec.state.TextColor3 = S.espColSurvK
                                        elseif stKey == "injured" then
                                                rec.state.TextColor3 = S.espColSurvI
                                        else
                                                rec.state.TextColor3 = TH.white
                                        end
                                end
                        else
                                rec.state.Text = ""
                        end
                        -- крюки
                        if S.espHooks then
                                local hk = hooksOf(pl, ch)
                                if hk ~= nil then
                                        rec.state.Text = tostring(rec.state.Text ~= "" and (rec.state.Text .. " · ") or "") .. "Крюки: " .. tostring(hk)
                                end
                        end
                        -- дистанция
                        if S.espDist then
                                rec.dist.Text = tostring(math.floor(d)) .. " м"
                        else
                                rec.dist.Text = ""
                        end
                        -- полоска здоровья
                        rec.barBg.Visible = S.espHealth and hum ~= nil and role ~= "killer"
                        if hum and rec.barBg.Visible then
                                local rel = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                                rec.bar.Size = UDim2.new(rel, 0, 1, 0)
                                rec.bar.BackgroundColor3 = rel < 0.35 and TH.danger or TH.accent
                        end
                end
        end
        -- трейсер
        local tr = E.tracers[pl]
        if S.espTracers and Drawing then
                local targetPart = root
                if S.trTarget == "Голова" then
                        local h2 = ch:FindFirstChild("Head")
                        if h2 then targetPart = h2 end
                elseif S.trTarget == "Торс" then
                        local t2 = ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso")
                        if t2 then targetPart = t2 end
                end
                local sp, on = nil, nil
                pcall(function()
                        sp, on = camera:WorldToViewportPoint(targetPart.Position)
                end)
                if on then
                        if not tr then
                                local ok2, line = pcall(function()
                                        local l = Drawing.new("Line")
                                        l.Thickness = 1.5
                                        l.Transparency = 0.8
                                        return l
                                end)
                                if ok2 then
                                        tr = line
                                        E.tracers[pl] = line
                                end
                        end
                        if tr then
                                local vp = camera.ViewportSize
                                local fromX = vp.X / 2
                                local fromY = vp.Y
                                if S.trOrigin == "Мышь" and mouse then
                                        pcall(function()
                                                fromX = mouse.X
                                                fromY = mouse.Y
                                        end)
                                elseif S.trOrigin == "Центр" then
                                        fromY = vp.Y / 2
                                end
                                local tcol = color
                                if S.trColorMode == "Свой" then tcol = S.trCustomCol end
                                pcall(function()
                                        tr.From = Vector2.new(fromX, fromY)
                                        tr.To = Vector2.new(sp.X, sp.Y)
                                        tr.Color = tcol
                                        if S.trStyle == "Жирная" then
                                                tr.Thickness = 2.5
                                                tr.Transparency = 0.55
                                        else
                                                tr.Thickness = 1.5
                                                tr.Transparency = 0.8
                                        end
                                        tr.Visible = true
                                end)
                        end
                else
                        if tr then pcall(function() tr.Visible = false end) end
                end
        else
                if tr then pcall(function() tr.Visible = false end) end
        end
end

-- свой ESP (я сам)
local selfHl = nil
local function ensureSelfEsp()
        if not (S.espMaster and S.espSelf) then
                if selfHl then pcall(function() selfHl:Destroy() end) end
                selfHl = nil
                return
        end
        local ch = getChar()
        if not ch then return end
        if not selfHl or selfHl.Parent ~= ch then
                if selfHl then pcall(function() selfHl:Destroy() end) end
                pcall(function()
                        selfHl = mk("Highlight", {
                                Name = "RK_SelfHL",
                                FillColor = S.espColSelf,
                                OutlineColor = S.espColSelf,
                                FillTransparency = 0.85,
                                OutlineTransparency = 0.15,
                                DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                        }, ch)
                end)
        end
        if selfHl then
                pcall(function()
                        selfHl.FillColor = S.espColSelf
                        selfHl.OutlineColor = S.espColSelf
                end)
        end
end

function E.espTick()
        if not S.espMaster then
                if E.espDirty then E.espClear() end
                ensureSelfEsp()
                return
        end
        for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= lp then
                        pcall(ensureEspFor, pl)
                end
        end
        -- убираем вышедших
        for pl, _ in pairs(E.espObjs) do
                local found = false
                for _, p2 in ipairs(Players:GetPlayers()) do
                        if p2 == pl then found = true end
                end
                if not found then espClearOne(pl) end
        end
        ensureSelfEsp()
        E.radarTick()
end

--──────────────────── Объекты мира (генераторы и т.д.) ───────────────
local OBJ_RULES = {
        { key = "espGen",    match = GEN_MASK,    max = 40 },
        { key = "espHatch",  match = { "hatch", "люк", "выход" }, max = 10 },
        { key = "espPallet", match = PALLET_MASK, max = 80 },
}

function E.scanObjs()
        if not S.espMaster then return end
        local rules = {}
        for _, r in ipairs(OBJ_RULES) do
                if S[r.key] then
                        local rr = {}
                        rr.match = r.match
                        rr.max = r.max
                        if r.key == "espGen" then rr.color = S.espColGen end
                        if r.key == "espHatch" then rr.color = S.espColHatch end
                        if r.key == "espPallet" then rr.color = S.espColPallet end
                        table.insert(rules, rr)
                end
        end
        if #rules == 0 then
                for m, rec in pairs(E.objObjs) do
                        if rec.hl then pcall(function() rec.hl:Destroy() end) end
                        if rec.bb then pcall(function() rec.bb:Destroy() end) end
                        E.objObjs[m] = nil
                end
                return
        end
        local found = {}
        local counts = {}
        pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") then
                                local n = obj.Name
                                for _, r in ipairs(rules) do
                                        if matchName(n, r.match) then
                                                counts[r] = (counts[r] or 0)
                                                if counts[r] < r.max then
                                                        counts[r] = counts[r] + 1
                                                        found[obj] = r.color
                                                end
                                                break
                                        end
                                end
                        end
                end
        end)
        for m, rec in pairs(E.objObjs) do
                if not found[m] then
                        if rec.hl then pcall(function() rec.hl:Destroy() end) end
                        if rec.bb then pcall(function() rec.bb:Destroy() end) end
                        E.objObjs[m] = nil
                end
        end
        for m, col in pairs(found) do
                local rec = E.objObjs[m]
                if not rec or not rec.hl or rec.hl.Parent ~= m then
                        if rec and rec.hl then pcall(function() rec.hl:Destroy() end) end
                        if rec and rec.bb then pcall(function() rec.bb:Destroy() end) end
                        local hl = nil
                        pcall(function()
                                hl = mk("Highlight", {
                                        Name = "RK_OHL",
                                        FillColor = col,
                                        OutlineColor = col,
                                        FillTransparency = 0.72,
                                        OutlineTransparency = 0.1,
                                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                                }, m)
                        end)
                        local bb = nil
                        pcall(function()
                                local part = m.PrimaryPart or m:FindFirstChildWhichIsA("BasePart")
                                if part then
                                        bb = mk("BillboardGui", {
                                                Adornee = part,
                                                Size = UDim2.new(0, 130, 0, 20),
                                                StudsOffset = Vector3.new(0, 2.6, 0),
                                                AlwaysOnTop = true,
                                        }, m)
                                        local prog = m:GetAttribute("Progress") or m:GetAttribute("Progression")
                                        local txt = m.Name
                                        if prog ~= nil then
                                                txt = txt .. " (" .. tostring(math.floor(prog * 100 + 0.5)) .. "%)"
                                        end
                                        mk("TextLabel", {
                                                Size = UDim2.new(1, 0, 1, 0),
                                                BackgroundTransparency = 1,
                                                Text = txt,
                                                TextColor3 = col,
                                                Font = F, TextSize = 11,
                                                TextStrokeTransparency = 0.5,
                                        }, bb)
                                end
                        end)
                        E.objObjs[m] = { hl = hl, bb = bb }
                end
        end
end

--─────────────────────── Наводка убийцы (цель) ───────────────────────
local function clearKtHl()
        if E.ktHl then
                pcall(function() E.ktHl:Destroy() end)
                E.ktHl = nil
        end
        E.ktTarget = nil
end

function E.killerTargetTick()
        if not S.ktOn then
                clearKtHl()
                return
        end
        local mloc = nil
        pcall(function() mloc = UserInputService:GetMouseLocation() end)
        if not mloc then return end
        local best = nil
        local bestD = S.ktFov
        local myRoot = getRoot()
        for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= lp and roleOf(pl) == "killer" and pl.Character then
                        local ch = pl.Character
                        local part = ch:FindFirstChild("Head") or ch.PrimaryPart
                        if part then
                                local sp, on = nil, nil
                                pcall(function()
                                        sp, on = camera:WorldToViewportPoint(part.Position)
                                end)
                                if on then
                                        local d = math.sqrt((sp.X - mloc.X) ^ 2 + (sp.Y - mloc.Y) ^ 2)
                                        local score = d
                                        if S.ktPrior == "Ближайший" and myRoot then
                                                score = (part.Position - myRoot.Position).Magnitude
                                                bestD = 100000 -- по всему миру
                                        elseif S.ktPrior == "Меньше HP" then
                                                local h = ch:FindFirstChildOfClass("Humanoid")
                                                score = h and h.Health or 999999
                                                bestD = 100000
                                        end
                                        if score < bestD then
                                                bestD = score
                                                best = pl
                                        end
                                end
                        end
                end
        end
        if best ~= E.ktTarget then
                clearKtHl()
                if best and S.ktHighlight then
                        pcall(function()
                                E.ktHl = mk("Highlight", {
                                        Name = "RK_KT",
                                        FillColor = S.ktHighlightColor,
                                        OutlineColor = S.ktHighlightColor,
                                        FillTransparency = 0.6,
                                        OutlineTransparency = 0,
                                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                                }, best.Character)
                        end)
                        E.ktTarget = best
                end
        end
        if E.ktHl then
                pcall(function()
                        E.ktHl.FillColor = S.ktHighlightColor
                        E.ktHl.OutlineColor = S.ktHighlightColor
                end)
        end
end

--──────────────────────────── Аимботы ────────────────────────────────
local aimOptions = { "Все игроки", "Выжившие", "Убийцы" }
local PRIOR_OPTS = { "По экрану", "Ближайший", "Меньше HP" }

local function aimTargetOk(role)
        if S.aimTarget == "Все игроки" then return true end
        if S.aimTarget == "Выжившие" then return role == "survivor" end
        if S.aimTarget == "Убийцы" then return role == "killer" end
        return true
end

-- выбор лучшей цели (общая для всех аимботов)
-- opts = { part=, targetFilter=fn(role), fov=, wallCheck=, prior=, offX=, offY=, lead= }
local function pickTarget(opts)
        local myCh = getChar()
        if not myCh then return nil end
        local mloc = nil
        pcall(function() mloc = UserInputService:GetMouseLocation() end)
        if not mloc then return nil end
        local myRoot = getRoot()
        local bestPart = nil
        local bestPos = nil
        local bestScore = opts.fov
        if opts.prior == "Ближайший" or opts.prior == "Меньше HP" then
                bestScore = math.huge
        end
        for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= lp then
                        local role = roleOf(pl)
                        if role == nil then role = "survivor" end
                        local okRole = true
                        if opts.targetFilter then okRole = opts.targetFilter(role) end
                        if okRole then
                                local ch = pl.Character
                                if ch then
                                        local hum = ch:FindFirstChildOfClass("Humanoid")
                                        if hum and hum.Health > 0 then
                                                local part = ch:FindFirstChild(opts.part) or ch.PrimaryPart
                                                if part then
                                                        local oksp, sp, on = pcall(function()
                                                                return camera:WorldToViewportPoint(part.Position)
                                                        end)
                                                        if oksp and on then
                                                                local sx = sp.X + (opts.offX or 0)
                                                                local sy = sp.Y + (opts.offY or 0)
                                                                local blocked = false
                                                                if opts.wallCheck then
                                                                        pcall(function()
                                                                                local params = RaycastParams.new()
                                                                                params.FilterType = Enum.RaycastFilterType.Exclude
                                                                                params.FilterDescendantsInstances = { myCh, ch }
                                                                                local hit = workspace:Raycast(camera.CFrame.Position, part.Position - camera.CFrame.Position, params)
                                                                                if hit and hit.Instance and not hit.Instance:IsDescendantOf(ch) then
                                                                                        blocked = true
                                                                                end
                                                                        end)
                                                                end
                                                                if not blocked then
                                                                        local score = math.sqrt((sx - mloc.X) * (sx - mloc.X) + (sy - mloc.Y) * (sy - mloc.Y))
                                                                        if opts.prior == "Ближайший" and myRoot then
                                                                                score = (part.Position - myRoot.Position).Magnitude
                                                                        elseif opts.prior == "Меньше HP" then
                                                                                score = hum.Health
                                                                        end
                                                                        if score < bestScore then
                                                                                bestScore = score
                                                                                bestPart = part
                                                                                bestPos = part.Position
                                                                                if opts.lead then
                                                                                        pcall(function()
                                                                                                local v = part.AssemblyLinearVelocity
                                                                                                if v then
                                                                                                        bestPos = part.Position + v * opts.lead
                                                                                                end
                                                                                        end)
                                                                                end
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                end
        end
        return bestPart, bestPos
end

local function smoothAim(targetPos, smooth)
        if not targetPos then return end
        pcall(function()
                local targetCF = CFrame.new(camera.CFrame.Position, targetPos)
                local alpha = math.clamp(1 - smooth * 0.09, 0.06, 1)
                camera.CFrame = camera.CFrame:Lerp(targetCF, alpha)
        end)
end

function E.aimTick()
        if not (S.aimbot and alive()) then return end
        local partName = "Head"
        if S.aimPart == "Торс" then partName = "Torso" end
        if S.aimPart == "Корень" then partName = "HumanoidRootPart" end
        local part, pos = pickTarget({
                part = partName,
                targetFilter = aimTargetOk,
                fov = S.aimFov,
                wallCheck = S.aimWallCheck,
                prior = S.aimPrior,
        })
        smoothAim(pos, S.aimSmooth)
end

function E.revTick()
        local active = S.revAimOn and E.revHeld
        if not active then return end
        if not alive() then return end
        local partName = "Head"
        if S.revPart == "Торс" then partName = "Torso" end
        if S.revPart == "Корень" then partName = "HumanoidRootPart" end
        local lead = 0
        if S.revPredict and S.revVel > 0 then
                -- упреждение: дистанция / скорость пули
                pcall(function()
                        local mloc = UserInputService:GetMouseLocation()
                        local myRoot = getRoot()
                        if mloc and myRoot then
                                lead = math.min((camera.CFrame.Position - myRoot.Position).Magnitude / S.revVel, 0.8)
                        end
                end)
        end
        local part, pos = pickTarget({
                part = partName,
                targetFilter = function(role) return role ~= nil end,
                fov = S.revFov,
                wallCheck = true,
                prior = S.revPrior,
                offX = S.revOffX,
                offY = S.revOffY,
                lead = lead > 0 and lead or nil,
        })
        smoothAim(pos, S.revSmooth)
end

function E.veilTick()
        local active = S.veilAimOn and E.veilHeld
        if not active then return end
        if not alive() then return end
        local partName = "Head"
        if S.veilPart == "Торс" then partName = "Torso" end
        if S.veilPart == "Корень" then partName = "HumanoidRootPart" end
        local part, pos = pickTarget({
                part = partName,
                targetFilter = function(role) return role == "survivor" or role == nil end,
                fov = S.veilFov,
                wallCheck = true,
                prior = S.veilPrior,
                lead = S.veilPredict > 0 and S.veilPredict or nil,
        })
        smoothAim(pos, S.veilSmooth)
end

-- флаги тихого аима для совместимости с другими скриптами
function E.updateSilentAim()
        local ok = pcall(function()
                if S.revSilent or S.veilSilent then
                        getgenv().ROCKUI_SILENT_AIM = {
                                enabled = true,
                                part = S.revSilent and S.revPart or S.veilPart,
                                fov = S.revSilent and S.revFov or S.veilFov,
                        }
                else
                        getgenv().ROCKUI_SILENT_AIM = nil
                end
        end)
        return ok
end

--────────────────────── Движение и персонаж ──────────────────────────
-- виртуальный ввод (для скил-чеков / парирования / приседания)
local VIM = nil
pcall(function() VIM = game:GetService("VirtualInputManager") end)

local function sendSpace()
        if not VIM then return false end
        local ok = pcall(function()
                VIM:SendKeyEvent(true, Enum.KeyCode.Space, false, game)
                task.delay(0.06, function()
                        pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.Space, false, game) end)
                end)
        end)
        return ok
end

local function sendCtrlTap()
        if not VIM then return false end
        local ok = pcall(function()
                VIM:SendKeyEvent(true, Enum.KeyCode.LeftControl, false, game)
                task.delay(0.12, function()
                        pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.LeftControl, false, game) end)
                end)
        end)
        return ok
end

local function sendCenterClick()
        if not VIM then return false end
        local ok = pcall(function()
                local vp = camera.ViewportSize
                VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 1, true, game, 0)
                task.delay(0.05, function()
                        pcall(function() VIM:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 1, false, game, 0) end)
                end)
        end)
        return ok
end

function E.frameTick(dt)
        fpsFrames = fpsFrames + 1
        local hum = getHum()
        local char = getChar()
        -- FOV камеры
        pcall(function()
                if camera.FieldOfView ~= S.camFov then
                        camera.FieldOfView = S.camFov
                end
        end)
        -- бесконечный зум
        pcall(function()
                if S.infZoom then
                        if not E.orig.zoomSet then
                                E.orig.zoomVal = camera.CameraMaxZoomDistance
                                E.orig.zoomSet = true
                        end
                        if camera.CameraMaxZoomDistance < 400 then
                                camera.CameraMaxZoomDistance = 400
                        end
                elseif E.orig.zoomSet then
                        camera.CameraMaxZoomDistance = E.orig.zoomVal or 128
                        E.orig.zoomSet = false
                end
        end)
        -- зум на клавишах I/O
        pcall(function()
                if S.zoomKeys then
                        local zIn = UserInputService:IsKeyDown(Enum.KeyCode.I)
                        local zOut = UserInputService:IsKeyDown(Enum.KeyCode.O)
                        if zIn or zOut then
                                local root = getRoot()
                                if root then
                                        local step = math.max(S.zoomSpeed, 4) * dt * 3
                                        local offset = camera.CFrame.Position - root.Position
                                        local dist = offset.Magnitude
                                        if zIn then dist = dist - step else dist = dist + step end
                                        dist = math.clamp(dist, 6, 400)
                                        camera.CameraMinZoomDistance = math.min(camera.CameraMinZoomDistance, 6)
                                        local dir = offset.Magnitude > 0.01 and offset.Unit or camera.CFrame.LookVector
                                        camera.CFrame = CFrame.new(root.Position + dir * dist, root.Position)
                                end
                        end
                end
        end)
        if not char or not hum then return end
        -- базовая скорость: запоминаем «честную» скорость
        pcall(function()
                if not S.walkSpeedOn and not S.sbOn and not E.sbKeyHeld and not E.flowBoost and E.baseWalk == nil then
                        E.baseWalk = hum.WalkSpeed
                end
        end)
        -- скорость ходьбы
        if S.walkSpeedOn then
                pcall(function()
                        if E.orig.walk == nil then E.orig.walk = hum.WalkSpeed end
                        if hum.WalkSpeed ~= S.walkSpeed then hum.WalkSpeed = S.walkSpeed end
                end)
        end
        -- ускорение (спидбуст / клавиша / флоустейт)
        pcall(function()
                local boosting = S.sbOn or E.sbKeyHeld or E.flowBoost
                if boosting and not S.walkSpeedOn then
                        if E.baseWalk and E.baseWalk > 0 then
                                local want = E.baseWalk * S.sbMult
                                if hum.WalkSpeed ~= want then hum.WalkSpeed = want end
                        end
                elseif not S.walkSpeedOn then
                        if E.baseWalk and E.baseWalk > 0 and hum.WalkSpeed ~= E.baseWalk then
                                hum.WalkSpeed = E.baseWalk
                        end
                end
        end)
        -- флоустейт: окно ускорения и кулдаун
        pcall(function()
            if S.flowOn then
                if not E.flowActive then
                        E.flowActive = true
                        E.flowBoost = true
                        E.flowUntil = E.time + 3
                        task.delay(3, function()
                                E.flowBoost = false
                        end)
                        task.delay(3 + math.max(S.flowCd, 0), function()
                                E.flowActive = false
                        end)
                end
            else
                E.flowActive = false
                E.flowBoost = false
            end
        end)
        -- скрыть UI флоустейта
        pcall(function()
            if S.flowHide then
                for _, d in ipairs(lp.PlayerGui:GetDescendants()) do
                        if d:IsA("Frame") and string.find(string.lower(d.Name), "flow", 1, true) and d.Visible then
                                d.Visible = false
                        end
                end
            end
        end)
        -- сила прыжка
        if S.jumpPowerOn then
                pcall(function()
                        if E.orig.jump == nil then
                                E.orig.jump = hum.JumpPower
                                hum.UseJumpPower = true
                        end
                        if hum.JumpPower ~= S.jumpPower then hum.JumpPower = S.jumpPower end
                end)
        else
                pcall(function()
                    if S.hmOn and S.hmJumpH > 1.0 then
                        if E.orig.jumpHM == nil then
                                E.orig.jumpHM = hum.JumpPower
                                hum.UseJumpPower = true
                        end
                        local want = E.orig.jumpHM * S.hmJumpH
                        if hum.JumpPower ~= want then hum.JumpPower = want end
                    elseif E.orig.jumpHM ~= nil then
                        hum.JumpPower = E.orig.jumpHM
                        E.orig.jumpHM = nil
                    end
                end)
        end
        -- камера от 3-го лица
        if S.camThird then
                pcall(function()
                        hum.CameraOffset = Vector3.new(0, 2.2, S.camDist)
                end)
        else
                pcall(function()
                        if hum.CameraOffset.Magnitude > 0.01 then hum.CameraOffset = Vector3.new(0, 0, 0) end
                end)
        end
        -- ноклип
        if S.noclip then
                pcall(function()
                        for _, p in ipairs(char:GetDescendants()) do
                                if p:IsA("BasePart") then p.CanCollide = false end
                        end
                end)
        end
        -- локальная невидимость
        if S.ghostMode then
                pcall(function()
                        for _, p in ipairs(char:GetDescendants()) do
                                if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
                        end
                end)
        end
        -- не терять скорость поворота
        if S.noTurnLoss then
                pcall(function()
                        if not hum.AutoRotate then hum.AutoRotate = true end
                end)
        end
        -- лунная походка (обратная анимация ходьбы)
        if S.moonwalk then
                pcall(function()
                        local animator = hum:FindFirstChildOfClass("Animator")
                        if animator then
                                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                        local an = string.lower(tostring(tr.Animation and tr.Animation.Name or ""))
                                        if string.find(an, "walk", 1, true) or string.find(an, "run", 1, true) then
                                                if hum.MoveDirection.Magnitude > 0.1 and tr.Speed > 0 then
                                                        tr:AdjustSpeed(-1)
                                                end
                                        end
                                end
                        end
                end)
        end
        -- радуга
        if S.rainbowChar and E.time - E.lastRainbow > 0.12 then
                E.lastRainbow = E.time
                pcall(function()
                        local speed = (S.rainbowMode == "Быстрый") and 1.1 or 0.35
                        local hue = (E.time * speed) % 1
                        local col = Color3.fromHSV(hue, 0.75, 1)
                        for _, p in ipairs(char:GetDescendants()) do
                                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                                        p.Color = col
                                end
                        end
                end)
        end
        -- автопрыжок
        if S.autoJump and alive() then
                pcall(function()
                        local root = getRoot()
                        if root then
                                local params = RaycastParams.new()
                                params.FilterType = Enum.RaycastFilterType.Exclude
                                params.FilterDescendantsInstances = { char }
                                local look = root.CFrame.LookVector
                                local origin = root.Position + look * 2 + Vector3.new(0, -1.5, 0)
                                local hit = workspace:Raycast(origin, look * 3.4, params)
                                if hit and hit.Instance and hit.Instance.CanCollide then
                                        hum.Jump = true
                                end
                        end
                end)
        end
        -- анти-выкручивание (анти-виггл)
        if S.antiWiggle then
                pcall(function()
                        local carried = char:GetAttribute("Carried") or char:GetAttribute("BeingCarried") or hum.PlatformStand
                        if carried then
                                hum:Move(Vector3.new(0, 0, 0), false)
                        end
                end)
        end
        -- полёт
        if S.fly and alive() then
                pcall(function()
                        local root = getRoot()
                        if root then
                                local bv = root:FindFirstChild("RK_FlyBV")
                                local bg = root:FindFirstChild("RK_FlyBG")
                                if not bv then
                                        bv = mk("BodyVelocity", {
                                                Name = "RK_FlyBV",
                                                MaxForce = Vector3.new(1e9, 1e9, 1e9),
                                                Velocity = Vector3.new(0, 0, 0),
                                        }, root)
                                end
                                if not bg then
                                        bg = mk("BodyGyro", {
                                                Name = "RK_FlyBG",
                                                MaxTorque = Vector3.new(1e9, 1e9, 1e9),
                                                P = 9000,
                                                D = 500,
                                                CFrame = root.CFrame,
                                        }, root)
                                end
                                local dir = hum.MoveDirection
                                local vy = 0
                                local keyUp, keyDown = false, false
                                pcall(function()
                                        keyUp = UserInputService:IsKeyDown(Enum.KeyCode.Space)
                                        keyDown = UserInputService:IsKeyDown(Enum.KeyCode.C)
                                end)
                                if hum.Jump then keyUp = true end
                                if keyUp then vy = S.flySpeed end
                                if keyDown then vy = -S.flySpeed end
                                local move = Vector3.new(dir.X, 0, dir.Z)
                                if move.Magnitude < 0.05 then move = Vector3.new(0, 0, 0) end
                                bv.Velocity = move * S.flySpeed + Vector3.new(0, vy, 0)
                                bg.CFrame = CFrame.new(root.Position, root.Position + camera.CFrame.LookVector)
                        end
                end)
        else
                pcall(function()
                        local root = getRoot()
                        if root then
                                local bv = root:FindFirstChild("RK_FlyBV")
                                if bv then bv:Destroy() end
                                local bg = root:FindFirstChild("RK_FlyBG")
                                if bg then bg:Destroy() end
                        end
                end)
        end
        -- камера от 3-го лица: усилить дистанцию зума
        pcall(function()
                if S.camThird then
                        if camera.CameraMaxZoomDistance < S.camDist then
                                camera.CameraMaxZoomDistance = S.camDist + 6
                        end
                end
        end)
        -- мгновенная ломка палеток (локально)
        if S.instantBreak and alive() then
                pcall(function()
                        local root = getRoot()
                        if root then
                                for _, obj in ipairs(workspace:GetDescendants()) do
                                        if obj:IsA("Model") then
                                                local n = string.lower(obj.Name)
                                                if string.find(n, "pallet", 1, true) and not E.objObjs[obj] then
                                                        local pp = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                                                        if pp and (pp.Position - root.Position).Magnitude < S.breakRadius then
                                                                obj:Destroy()
                                                        end
                                                end
                                        end
                                end
                        end
                end)
        end
        -- no stun: вставать при сбивании
        if S.noStun and alive() then
                pcall(function()
                        local st = hum:GetState()
                        if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.PlatformStand then
                                hum:ChangeState(Enum.HumanoidStateType.GettingUp)
                        end
                end)
        end
        -- скрытые модификаторы: приземление
        if S.hmOn then
                pcall(function()
                        if S.hmNoLand then
                                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                        else
                                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                        end
                end)
        end
        -- ghost (фейк-лаг визуализация)
        if (S.fakeLag or S.desync) and S.lagGhost and alive() then
                pcall(function()
                        local root = getRoot()
                        if root then
                                if E.time - E.lastGhost > 0.05 then
                                        E.lastGhost = E.time
                                        table.insert(E.ghostBuffer, { cf = root.CFrame, t = E.time })
                                        local keep = math.clamp(math.ceil(S.lagMs / 50), 2, 20)
                                        while #E.ghostBuffer > keep do
                                                table.remove(E.ghostBuffer, 1)
                                        end
                                end
                                if #E.ghostBuffer > 0 and (not E.ghostPart or not E.ghostPart.Parent) then
                                        E.ghostPart = mk("Part", {
                                                Name = "RK_Ghost",
                                                Size = Vector3.new(2, 3, 2),
                                                Anchored = true,
                                                CanCollide = false,
                                                Transparency = 0.5,
                                                Color = S.lagGhostCol,
                                                Material = Enum.Material.ForceField,
                                        }, workspace)
                                        if S.lagGhostTop then
                                                mk("Highlight", {
                                                        Name = "RK_GhostHL",
                                                        FillTransparency = 1,
                                                        OutlineColor = S.lagGhostCol,
                                                        OutlineTransparency = 0.2,
                                                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                                                }, E.ghostPart)
                                        end
                                end
                                if E.ghostPart then
                                        local rec = E.ghostBuffer[1]
                                        if rec then
                                                E.ghostPart.CFrame = rec.cf
                                                E.ghostPart.Transparency = math.clamp(S.lagGhostTr / 100, 0, 0.95)
                                                E.ghostPart.Color = S.lagGhostCol
                                                E.ghostPart.Visible = S.lagGhostVis
                                        end
                                end
                        end
                end)
        else
                pcall(function()
                        if E.ghostPart then
                                E.ghostPart:Destroy()
                                E.ghostPart = nil
                        end
                        E.ghostBuffer = {}
                end)
        end
end

-- плавная камера (жёсткость)
local lastLook = nil
function E.stiffTick(dt)
        if not S.stiffOn then
                lastLook = nil
                return
        end
        pcall(function()
                local look = camera.CFrame.LookVector
                if lastLook then
                        local alpha = math.clamp(1 - (S.stiff / 100) * 0.5, 0.05, 1)
                        local dir = lastLook:Lerp(look, alpha)
                        if dir.Magnitude > 0.01 then
                                camera.CFrame = CFrame.new(camera.CFrame.Position, camera.CFrame.Position + dir.Unit)
                        end
                end
                lastLook = look
        end)
end

--──────────────────────────── Бой ────────────────────────────────────
function E.combatTick()
        if E.time - E.lastCombat < 0.1 then return end
        E.lastCombat = E.time
        -- парирование кинжалом
        if S.parryOn and alive() and E.time > E.parryCd then
                pcall(function()
                        local root = getRoot()
                        if root then
                                for _, pl in ipairs(Players:GetPlayers()) do
                                        if pl ~= lp and roleOf(pl) == "killer" and pl.Character then
                                                local kRoot = pl.Character:FindFirstChild("HumanoidRootPart") or pl.Character.PrimaryPart
                                                if kRoot then
                                                        local d = (kRoot.Position - root.Position).Magnitude
                                                        if d <= S.parryDist then
                                                                -- фильтры
                                                                if S.parryNoFrenzy and (pl.Character:GetAttribute("Frenzy") or false) then
                                                                        return
                                                                end
                                                                if S.parryNoAbyss and (pl.Character:GetAttribute("Abysswalker") or false) then
                                                                        return
                                                                end
                                                                -- проверка стены
                                                                if S.parryWall then
                                                                        local params = RaycastParams.new()
                                                                        params.FilterType = Enum.RaycastFilterType.Exclude
                                                                        params.FilterDescendantsInstances = { getChar(), pl.Character }
                                                                        local hit = workspace:Raycast(camera.CFrame.Position, kRoot.Position - camera.CFrame.Position, params)
                                                                        if hit and hit.Instance and not hit.Instance:IsDescendantOf(pl.Character) then
                                                                                return
                                                                        end
                                                                end
                                                                -- атакующая анимация?
                                                                local attacking = false
                                                                pcall(function()
                                                                        local hum2 = pl.Character:FindFirstChildOfClass("Humanoid")
                                                                        local an2 = hum2 and hum2:FindFirstChildOfClass("Animator")
                                                                        if an2 then
                                                                                for _, tr in ipairs(an2:GetPlayingAnimationTracks()) do
                                                                                        local an = string.lower(tostring(tr.Animation and tr.Animation.Name or ""))
                                                                                        if string.find(an, "lunge", 1, true) or string.find(an, "attack", 1, true) or string.find(an, "swing", 1, true) or string.find(an, "stab", 1, true) then
                                                                                                attacking = true
                                                                                        end
                                                                                end
                                                                        end
                                                                end)
                                                                if attacking then
                                                                        E.parryCd = E.time + 1.5
                                                                        local clicked = sendCenterClick()
                                                                        if not clicked then
                                                                                local hum = getHum()
                                                                                if hum then hum.Jump = true end
                                                                        end
                                                                        E2.toast("Парирование", "Атака убийцы парирована!", "success", 2)
                                                                end
                                                                return
                                                        end
                                                end
                                        end
                                end
                        end
                end)
        end
        -- авто-уворот
        if S.autoDodge and alive() and E.time > E.dodgeCd then
                pcall(function()
                        local root = getRoot()
                        local hum = getHum()
                        if root and hum then
                                for _, pl in ipairs(Players:GetPlayers()) do
                                        if pl ~= lp and roleOf(pl) == "killer" and pl.Character then
                                                local kRoot = pl.Character:FindFirstChild("HumanoidRootPart")
                                                if kRoot then
                                                        local d = (kRoot.Position - root.Position).Magnitude
                                                        if d <= S.dodgeDist then
                                                                local toMe = (root.Position - kRoot.Position).Unit
                                                                local vel = kRoot.AssemblyLinearVelocity
                                                                if vel and vel.Magnitude > 8 and vel.Unit:Dot(toMe) > 0.5 then
                                                                        E.dodgeCd = E.time + 1.2
                                                                        hum.Jump = true
                                                                        break
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                end)
        end
        -- авто-приседание
        if S.autoCrouch and alive() and E.time > E.crouchCd then
                pcall(function()
                        local root = getRoot()
                        if root then
                                for _, pl in ipairs(Players:GetPlayers()) do
                                        if pl ~= lp and roleOf(pl) == "killer" and pl.Character then
                                                local kRoot = pl.Character:FindFirstChild("HumanoidRootPart")
                                                if kRoot and (kRoot.Position - root.Position).Magnitude <= S.crouchDist then
                                                        E.crouchCd = E.time + 2.5
                                                        sendCtrlTap()
                                                        break
                                                end
                                        end
                                end
                        end
                end)
        end
        -- скрыть кулдаун парирования
        if S.parryHideCd then
                pcall(function()
                        for _, d in ipairs(lp.PlayerGui:GetDescendants()) do
                                local n = string.lower(d.Name)
                                if (d:IsA("Frame") or d:IsA("ImageLabel") or d:IsA("TextLabel")) and (string.find(n, "parry", 1, true) or string.find(n, "cooldown", 1, true)) then
                                        if d.Visible then d.Visible = false end
                                end
                        end
                end)
        end
        -- слепота от фонарика
        if S.noFlashBlind then
                E.applyFlashClamp(true)
        end
        -- тик радара/HUD
        pcall(E.hudTick)
end

--─────────────────────────── Объекты ─────────────────────────────────
function E.interactTick()
        if not alive() then return end
        local root = getRoot()
        if not root then return end
        -- ноклип хранилищ и палеток
        if S.ncVaults then
                pcall(function()
                        for _, obj in ipairs(workspace:GetDescendants()) do
                                if obj:IsA("BasePart") and not obj.Anchored then
                                        local pn = string.lower(obj.Name)
                                        local parName = obj.Parent and string.lower(obj.Parent.Name) or ""
                                        if matchName(pn, PALLET_MASK) or matchName(pn, VAULT_MASK) or matchName(parName, PALLET_MASK) or matchName(parName, VAULT_MASK) then
                                                if obj.CanCollide then
                                                        if not E.ncSaved[obj] then
                                                                E.ncSaved[obj] = obj.CanCollide
                                                        end
                                                        obj.CanCollide = false
                                                end
                                        end
                                end
                        end
                end)
        else
                if E.ncSaved then
                        for p, v in pairs(E.ncSaved) do
                                pcall(function()
                                        if p and p.Parent then p.CanCollide = v end
                                end)
                                E.ncSaved[p] = nil
                        end
                end
        end
        -- быстрое хранилище: ускорение рядом с vault/pallet
        pcall(function()
                local hum = getHum()
                if hum and S.fastVault then
                        local near = false
                        for _, obj in ipairs(workspace:GetDescendants()) do
                                if obj:IsA("Model") and (matchName(obj.Name, PALLET_MASK) or matchName(obj.Name, VAULT_MASK)) then
                                        local pp = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                                        if pp and (pp.Position - root.Position).Magnitude < 10 then
                                                near = true
                                                break
                                        end
                                end
                        end
                        if near and E.baseWalk and E.baseWalk > 0 then
                                local want = E.baseWalk * S.vaultFactor
                                if hum.WalkSpeed ~= want then hum.WalkSpeed = want end
                        end
                end
        end)
end

-- кнопки: бросить палетки
function E.doDropPallets(radius)
        local root = getRoot()
        if not root then
                E2.toast("Палетки", "Персонаж не найден", "warn", 3)
                return
        end
        local count = 0
        pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") and matchName(obj.Name, PALLET_MASK) then
                                local pp = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                                local okDist = true
                                if radius and radius > 0 and pp then
                                        okDist = (pp.Position - root.Position).Magnitude <= radius
                                end
                                if okDist and count < 60 then
                                        for _, pr in ipairs(modelPrompts(obj)) do
                                                if firePrompt(pr, 0) then
                                                        count = count + 1
                                                        break
                                                end
                                        end
                                end
                        end
                end
        end)
        E2.toast("Палетки", "Сброшено палеток: " .. tostring(count), count > 0 and "success" or "warn", 3)
end

function E.doDropNearestPallet()
        local root = getRoot()
        if not root then return end
        local best, bestD = nil, math.huge
        pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") and matchName(obj.Name, PALLET_MASK) then
                                local pp = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                                if pp then
                                        local d = (pp.Position - root.Position).Magnitude
                                        if d < bestD then
                                                bestD = d
                                                best = obj
                                        end
                                end
                        end
                end
        end)
        if best then
                local fired = false
                for _, pr in ipairs(modelPrompts(best)) do
                        if firePrompt(pr, 0) then
                                fired = true
                                break
                        end
                end
                E2.toast("Палетка", fired and "Ближайшая палетка сброшена" or "Промпт не найден", fired and "success" or "warn", 3)
        else
                E2.toast("Палетка", "Палеток поблизости нет", "warn", 3)
        end
end

-- блокировка / разблокировка палеток и хранилищ
function E.doSetObjLock(mask, lock, label)
        local count = 0
        pcall(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                        if obj:IsA("Model") and matchName(obj.Name, mask) then
                                local parts = {}
                                pcall(function()
                                        for _, d in ipairs(obj:GetDescendants()) do
                                                if d:IsA("BasePart") then table.insert(parts, d) end
                                        end
                                end)
                                for _, p in ipairs(parts) do
                                        if lock then
                                                if not E.lockSaved[p] then
                                                        E.lockSaved[p] = { can = p.CanCollide, anch = p.Anchored }
                                                end
                                                p.Anchored = true
                                                p.CanCollide = false
                                        else
                                                local sv = E.lockSaved[p]
                                                if sv then
                                                        p.Anchored = sv.anch
                                                        p.CanCollide = sv.can
                                                        E.lockSaved[p] = nil
                                                end
                                        end
                                end
                                count = count + 1
                        end
                end
        end)
        E2.toast(label, lock and ("Заблокировано: " .. tostring(count)) or ("Разблокировано: " .. tostring(count)), "success", 3)
end

--─────────────────────────── Автоматика ──────────────────────────────
-- авто-фарм выжившего: идёт к ближайшему генератору и взаимодействует
function E.startFarm()
        if E.farmThread then
                pcall(function()
                        task.cancel(E.farmThread)
                end)
                E.farmThread = nil
        end
        E.farmThread = task.spawn(function()
                while S.farmOn do
                        local ok = pcall(function()
                                local root = getRoot()
                                local hum = getHum()
                                if root and hum and hum.Health > 0 then
                                        local best, bestD = nil, math.huge
                                        for _, obj in ipairs(workspace:GetDescendants()) do
                                                if obj:IsA("Model") and matchName(obj.Name, GEN_MASK) then
                                                        local pp = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart")
                                                        if pp then
                                                                local d = (pp.Position - root.Position).Magnitude
                                                                if d < bestD then
                                                                        bestD = d
                                                                        best = obj
                                                                end
                                                        end
                                                end
                                        end
                                        if best then
                                                local pp = best.PrimaryPart or best:FindFirstChildWhichIsA("BasePart")
                                                if pp then
                                                        if bestD > 5 then
                                                                hum:MoveTo(pp.Position)
                                                        else
                                                                for _, pr in ipairs(modelPrompts(best)) do
                                                                        firePrompt(pr, 0.1)
                                                                        break
                                                                end
                                                        end
                                                end
                                        else
                                                task.wait(2)
                                        end
                                end
                        end)
                        task.wait(0.4)
                end
        end)
end

function E.stopFarm()
        S.farmOn = false
        if E.farmThread then
                pcall(function()
                        task.cancel(E.farmThread)
                end)
                E.farmThread = nil
        end
end

-- авто скил-чек
local function findSkillCheckUi()
        local found = nil
        pcall(function()
                for _, d in ipairs(lp.PlayerGui:GetDescendants()) do
                        if d:IsA("Frame") or d:IsA("ImageLabel") then
                                local n = string.lower(d.Name)
                                if string.find(n, "skillcheck", 1, true) or string.find(n, "skill_check", 1, true) or string.find(n, "skill", 1, true) then
                                        if d.Visible and d.AbsoluteSize.X > 10 then
                                                found = d
                                                break
                                        end
                                end
                        end
                end
            end)
        return found
end

function E.skillTick()
        pcall(function()
                if S.scNoChecks then
                        for _, d in ipairs(lp.PlayerGui:GetDescendants()) do
                                local n = string.lower(d.Name)
                                if (d:IsA("Frame") or d:IsA("ImageLabel")) and string.find(n, "skillcheck", 1, true) then
                                        if d.Visible then d.Visible = false end
                                end
                        end
                        return
                end
                if not (S.scInstant and alive()) then return end
                local ui = findSkillCheckUi()
                if ui and not E.scHandled then
                        E.scHandled = true
                        task.spawn(function()
                                -- задержка до нажатия: зависит от режима и шансов
                                local delay = 0.15
                                if S.scMode == "Идеал" then
                                        local rate = math.clamp(S.scPerfect / 100, 0.05, 1)
                                        -- чем выше rate, тем ближе к «идеальному» центру
                                        delay = 0.25 + (1 - rate) * 0.25
                                elseif S.scMode == "Король" then
                                        local rate = math.clamp(S.scKing / 100, 0.05, 1)
                                        delay = 0.2 + (1 - rate) * 0.3
                                end
                                delay = delay / math.max(S.scSpeed, 0.1)
                                task.wait(delay)
                                pcall(function()
                                        sendSpace()
                                end)
                                task.delay(1.2, function()
                                        E.scHandled = false
                                end)
                        end)
                end
        end)
end

--────────────────────── Здоровье и ускорение ─────────────────────────
function E.selfTick()
        pcall(function()
                local hum = getHum()
                if not hum then return end
                -- мгновенное лечение (локально)
                if S.instHeal and hum.Health < hum.MaxHealth then
                        hum.Health = hum.MaxHealth
                end
        end)
end

--──────────────────────── Звуки и сердцебиение ───────────────────────
local beepSound = nil
local lastBeat = 0

local DBD_SOUNDS = {
        "rbxasset://sounds/electronicpingshort.wav",
        "rbxasset://sounds/snap.mp3",
        "rbxasset://sounds/swordslash.wav",
        "rbxasset://sounds/impact_water.mp3",
        "rbxasset://sounds/victory.wav",
}

function E.miscTick()
        pcall(function()
                if not S.dbdSounds then return end
                local root = getRoot()
                if not root then return end
                -- расстояние до ближайшего убийцы
                local bestD = math.huge
                for _, pl in ipairs(Players:GetPlayers()) do
                        if pl ~= lp and roleOf(pl) == "killer" and pl.Character then
                                local kRoot = pl.Character:FindFirstChild("HumanoidRootPart")
                                if kRoot then
                                        local d = (kRoot.Position - root.Position).Magnitude
                                        if d < bestD then bestD = d end
                                end
                        end
                end
                if bestD == math.huge then return end
                -- интервал: чем ближе, тем чаще
                local interval = math.clamp(bestD / 45, 0.18, 1.4)
                if E.time - lastBeat >= interval then
                        lastBeat = E.time
                        if not beepSound or not beepSound.Parent then
                                beepSound = mk("Sound", {
                                        Name = "RK_Beep",
                                        SoundId = "rbxasset://sounds/electronicpingshort.wav",
                                        Volume = S.dbdVol / 100,
                                }, SoundService)
                        end
                        beepSound.Volume = math.clamp(S.dbdVol / 100 * (1 - bestD / 90), 0.02, 1)
                        beepSound:Play()
                end
        end)
end

function E.doPreviewSound()
        pcall(function()
                local snd = mk("Sound", {
                        Name = "RK_Preview",
                        SoundId = DBD_SOUNDS[math.random(1, #DBD_SOUNDS)],
                        Volume = S.dbdVol / 100,
                }, SoundService)
                snd:Play()
                task.delay(3, function()
                        pcall(function() snd:Destroy() end)
                end)
        end)
        E2.toast("Звуки", "Проверка случайного звука", "info", 2)
end

--────────────────────────── Сталкер ──────────────────────────────────
function E.doStalkAll()
        local count = 0
        pcall(function()
                for _, pl in ipairs(Players:GetPlayers()) do
                        if pl ~= lp and pl.Character then
                                local hl = mk("Highlight", {
                                        Name = "RK_Stalk",
                                        FillColor = Color3.fromRGB(255, 60, 60),
                                        OutlineColor = Color3.fromRGB(255, 60, 60),
                                        FillTransparency = 0.75,
                                        OutlineTransparency = 0.1,
                                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                                }, pl.Character)
                                count = count + 1
                                task.delay(1.5, function()
                                        pcall(function() hl:Destroy() end)
                                end)
                        end
                end
        end)
        E2.toast("Stalker", "Отслеживание всех: " .. tostring(count), "success", 3)
end

--────────────────────────── Анимации ─────────────────────────────────
function E.animFromId(id)
        local clean = string.gsub(tostring(id), "[^%d]", "")
        if clean == "" then return nil end
        local a = Instance.new("Animation")
        a.AnimationId = "rbxassetid://" .. clean
        return a
end

function E.doPlayAnim(id)
        local hum = getHum()
        if not hum then
                E2.toast("Анимация", "Персонаж не найден", "warn", 3)
                return
        end
        local aid = tostring(id or S.animId or "")
        if string.gsub(aid, "[^%d]", "") == "" then
                E2.toast("Анимация", "Введи ID анимации", "warn", 3)
                return
        end
        pcall(function()
                local animator = hum:FindFirstChildOfClass("Animator") or hum
                local a = E.animFromId(aid)
                local tr = animator:LoadAnimation(a)
                tr:Play()
                table.insert(E.emoteAnims, tr)
                E2.toast("Анимация", "Проигрывается: " .. string.gsub(aid, "[^%d]", ""), "success", 3)
        end)
end

function E.doStopAnims()
        local stopped = 0
        pcall(function()
                for _, tr in ipairs(E.emoteAnims) do
                        pcall(function() tr:Stop() end)
                        stopped = stopped + 1
                end
        end)
        E.emoteAnims = {}
        pcall(function()
                local hum = getHum()
                local animator = hum and hum:FindFirstChildOfClass("Animator")
                if animator then
                        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                pcall(function() tr:Stop(0.1) end)
                                stopped = stopped + 1
                        end
                end
        end)
        E2.toast("Анимации", "Остановлено: " .. tostring(stopped), "success", 2)
end

--────────────────────────── Колесо эмоций ────────────────────────────
local function playEmote(slotIdx)
        local slot = S.emoteSlots[slotIdx]
        if not slot or not slot.id or string.gsub(slot.id, "[^%d]", "") == "" then
                E2.toast("Эмоции", "Слот " .. tostring(slotIdx) .. " пуст — задай ID анимации", "warn", 3)
                return
        end
        E.doPlayAnim(slot.id)
        if not S.emoteWalk then
                E.emoteLockUntil = E.time + 2.5
        end
end

function E.emoteLockTick()
        pcall(function()
                if E.emoteLockUntil and E.time < E.emoteLockUntil then
                        local hum = getHum()
                        if hum then hum:Move(Vector3.new(0, 0, 0), false) end
                end
        end)
end

function E.buildEmoteWheel()
        if E.emoteWheel and E.emoteWheel.Parent then return E.emoteWheel end
        local holder = mk("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.fromOffset(280, 280),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 42,
        }, gui)
        local center = mk("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.fromOffset(56, 56),
                BackgroundColor3 = TH.bg,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0, ZIndex = 44,
        }, holder)
        corner(center, 9999)
        stroke(center, TH.line, 1, 0.3)
        mk("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
                Text = "ЭМОЦИИ", TextColor3 = TH.dim, Font = FB, TextSize = 11, ZIndex = 45,
        }, center)
        E.emoteWheel = holder
        E.emoteSlotsUi = {}
        return holder
end

function E.refreshEmoteWheel()
        local holder = E.buildEmoteWheel()
        if not holder then return end
        for _, b in ipairs(E.emoteSlotsUi or {}) do
                pcall(function() b:Destroy() end)
        end
        E.emoteSlotsUi = {}
        if S.emoteMode == "Список" then
                local list = mk("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(0.5, 0, 0.5, 0),
                        Size = UDim2.fromOffset(200, 8 * 34 + 8),
                        BackgroundColor3 = TH.bg2,
                        BackgroundTransparency = 0.05,
                        BorderSizePixel = 0, ZIndex = 44,
                }, holder)
                corner(list, 12)
                mk("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, list)
                mk("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6) }, list)
                for i = 1, 8 do
                        local slot = S.emoteSlots[i]
                        local b = mk("TextButton", {
                                Size = UDim2.new(1, 0, 0, 30),
                                BackgroundColor3 = TH.card,
                                Text = tostring(i) .. ". " .. tostring(slot.name),
                                TextColor3 = (slot.id ~= "" and slot.id ~= nil) and TH.accent2 or TH.faint,
                                Font = FM, TextSize = 12,
                                AutoButtonColor = true, LayoutOrder = i, ZIndex = 45,
                        }, list)
                        corner(b, 8)
                        b.MouseButton1Click:Connect(function()
                                playEmote(i)
                        end)
                        table.insert(E.emoteSlotsUi, b)
                end
        else
                local radius = math.clamp(S.emoteLayout, 90, 150)
                for i = 1, 8 do
                        local slot = S.emoteSlots[i]
                        local ang = math.rad((i - 1) * 45 - 90)
                        local px = 140 + math.cos(ang) * radius
                        local py = 140 + math.sin(ang) * radius
                        local b = mk("TextButton", {
                                AnchorPoint = Vector2.new(0.5, 0.5),
                                Position = UDim2.fromOffset(px, py),
                                Size = UDim2.fromOffset(74, 40),
                                BackgroundColor3 = TH.card,
                                Text = tostring(slot.name),
                                TextColor3 = (slot.id ~= "" and slot.id ~= nil) and TH.accent2 or TH.faint,
                                Font = FM, TextSize = 11,
                                TextWrapped = true,
                                AutoButtonColor = true, ZIndex = 45,
                        }, holder)
                        corner(b, 10)
                        stroke(b, TH.line, 1, 0.4)
                        b.MouseButton1Click:Connect(function()
                                playEmote(i)
                        end)
                        table.insert(E.emoteSlotsUi, b)
                end
        end
end

function E.openEmoteWheel()
        if not S.emoteOn then return end
        E.refreshEmoteWheel()
        if E.emoteWheel then
                E.emoteWheel.Visible = true
        end
end

function E.closeEmoteWheel()
        if E.emoteWheel then
                E.emoteWheel.Visible = false
        end
end

--────────────────────── Кастомизация персонажа ───────────────────────
local function targetPlayer()
        if S.cusTarget == "Себе" then return lp end
        for _, pl in ipairs(Players:GetPlayers()) do
                if pl.Name == S.cusTarget or pl.DisplayName == S.cusTarget then
                        return pl
                end
        end
        return lp
end

function E.doApplySkin()
        local pl = targetPlayer()
        if not pl then
                E2.toast("Скин", "Игрок не найден", "warn", 3)
                return
        end
        local idStr = tostring(S.cusSkin or "")
        task.spawn(function()
                local userId = nil
                if string.gsub(idStr, "[^%d]", "") == idStr and idStr ~= "" then
                        userId = tonumber(idStr)
                else
                        pcall(function()
                                userId = Players:GetUserIdFromNameAsync(idStr)
                        end)
                end
                if not userId then
                        E2.toast("Скин", "Не удалось найти игрока: " .. idStr, "error", 4)
                        return
                end
                local ok, desc = pcall(function()
                        return Players:GetHumanoidDescriptionFromUserId(userId)
                end)
                if not ok or not desc then
                        E2.toast("Скин", "Описание недоступно", "error", 4)
                        return
                end
                local hum = getHum()
                if not hum then return end
                if not E.lastSkinDesc then
                        pcall(function()
                                E.lastSkinDesc = hum:GetApplyDescription()
                        end)
                end
                local ok2, err2 = pcall(function()
                        hum:ApplyDescription(desc)
                end)
                if ok2 then
                        E.skinDesc = desc
                        E2.toast("Скин", "Скин применён: " .. idStr, "success", 3)
                else
                        E2.toast("Скин", "Ошибка применения: " .. tostring(err2), "error", 4)
                end
        end)
end

function E.doResetSkin()
        local hum = getHum()
        if not hum then return end
        local ok = pcall(function()
                if E.lastSkinDesc then
                        hum:ApplyDescription(E.lastSkinDesc)
                else
                        hum:ApplyDescription(Players:GetHumanoidDescriptionFromUserId(lp.UserId))
                end
        end)
        E.skinDesc = nil
        E2.toast("Скин", ok and "Скин сброшен" or "Не удалось сбросить", ok and "success" or "warn", 3)
end

function E.doApplyName()
        local hum = getHum()
        if not hum then return end
        local nm = tostring(S.cusName or "")
        if nm == "" then
                E2.toast("Имя", "Введи новое имя", "warn", 3)
                return
        end
        if not E.origDisplayName then E.origDisplayName = lp.DisplayName end
        pcall(function()
                hum.DisplayName = nm
                hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.Viewer
        end)
        E2.toast("Имя", "Отображаемое имя: " .. nm, "success", 3)
end

function E.doResetName()
        local hum = getHum()
        if not hum then return end
        pcall(function()
                hum.DisplayName = E.origDisplayName or lp.DisplayName
        end)
        E2.toast("Имя", "Имя сброшено", "success", 3)
end

function E.doApplyIcon()
        local ch = getChar()
        local idStr = tostring(S.cusIcon or "")
        local clean = string.gsub(idStr, "[^%d]", "")
        if clean == "" or not ch then
                E2.toast("Иконка", "Введи ID изображения", "warn", 3)
                return
        end
        local head = ch:FindFirstChild("Head") or ch.PrimaryPart
        if not head then return end
        E.doResetIcon()
        pcall(function()
                local bb = mk("BillboardGui", {
                        Name = "RK_TagIcon",
                        Adornee = head,
                        Size = UDim2.new(0, 42, 0, 42),
                        StudsOffset = Vector3.new(0, 2.6, 0),
                        AlwaysOnTop = true,
                }, ch)
                mk("ImageLabel", {
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://" .. clean,
                }, bb)
                E.iconGui = bb
        end)
        E2.toast("Иконка", "Иконка над головой установлена", "success", 3)
end

function E.doResetIcon()
        pcall(function()
                if E.iconGui then
                        E.iconGui:Destroy()
                        E.iconGui = nil
                end
                local ch = getChar()
                if ch then
                        local old = ch:FindFirstChild("RK_TagIcon")
                        if old then old:Destroy() end
                end
        end)
end

--────────────────────────── Действия (кнопки) ────────────────────────
function E.doHeal()
        local hum = getHum()
        if not hum then
                E2.toast("Лечение", "Персонаж не найден", "warn", 3)
                return
        end
        hum.Health = hum.MaxHealth
        E2.toast("Лечение", "Здоровье восстановлено (локально)", "success", 3)
end

function E.doBandage()
        local hum = getHum()
        if not hum then return end
        hum.Health = hum.MaxHealth
        E2.toast("Повязка", "Мгновенная повязка наложена", "success", 3)
end

function E.doRejoin()
        E2.toast("Реконнект", "Перезаходим на сервер...", "info", 3)
        task.delay(0.6, function()
                pcall(function()
                        TeleportService:Teleport(game.PlaceId, lp)
                end)
        end)
end

function E.doTpPlayer(name)
        if name == "Спавн" then
                local sp = nil
                pcall(function()
                        sp = workspace:FindFirstChildOfClass("SpawnLocation")
                end)
                if not sp then
                        pcall(function()
                                for _, o in ipairs(workspace:GetDescendants()) do
                                        if o:IsA("SpawnLocation") then sp = o break end
                                end
                        end)
                end
                local root = getRoot()
                if sp and root then
                        root.CFrame = CFrame.new(sp.Position + Vector3.new(0, 4, 0))
                        E2.toast("Телепорт", "Телепорт на спавн выполнен", "success", 3)
                else
                        E2.toast("Телепорт", "Спавн не найден", "warn", 3)
                end
                return
        end
        local target = nil
        for _, pl in ipairs(Players:GetPlayers()) do
                if pl.Name == name or pl.DisplayName == name then target = pl end
        end
        if not target then
                E2.toast("Телепорт", "Игрок не найден", "warn", 3)
                return
        end
        local ch = target.Character
        local root = getRoot()
        if ch and root then
                local tr = ch:FindFirstChild("HumanoidRootPart") or ch.PrimaryPart
                if tr then
                        root.CFrame = tr.CFrame + Vector3.new(0, 0, 3)
                        E2.toast("Телепорт", "Телепорт к " .. tostring(name), "success", 3)
                end
        else
                E2.toast("Телепорт", "Цель недоступна", "warn", 3)
        end
end

function E.doListAnims()
        local ch = getChar()
        if not ch then return end
        local animator = ch:FindFirstChildOfClass("Animator") or (getHum() and getHum():FindFirstChildOfClass("Animator"))
        if not animator then
                E2.toast("Анимации", "Animator не найден", "warn", 3)
                return
        end
        local tracks = animator:GetPlayingAnimationTracks()
        local names = {}
        for i, tr in ipairs(tracks) do
                if i <= 6 then
                        local nm = tostring(tr.Animation and tr.Animation.Name or "?")
                        table.insert(names, nm)
                end
        end
        if #names == 0 then
                E2.toast("Анимации", "Сейчас ничего не проигрывается", "info", 3)
        else
                E2.toast("Анимации (" .. tostring(#tracks) .. ")", table.concat(names, ", "), "info", 5)
        end
end

function E.doSimParry()
        pcall(function()
                local snd = mk("Sound", {
                        Name = "RK_Parry",
                        SoundId = "rbxasset://sounds/swordslash.wav",
                        Volume = 0.8,
                }, SoundService)
                snd:Play()
                task.delay(2, function()
                        pcall(function() snd:Destroy() end)
                end)
        end)
        E2.toast("Парирование", "Симуляция выполнена (звук + отработка)", "info", 3)
end

--──────────────────────────── Конфиг ─────────────────────────────────
function E.doConfigSave()
        local data = {}
        for k, v in pairs(S) do
                local tv = type(v)
                if tv == "boolean" or tv == "number" or tv == "string" then
                        data[k] = v
                else
                        -- Color3 (userdata в Roblox / таблица в тестах) и KeyCode
                        local okC, r, g, b = pcall(function() return v.R, v.G, v.B end)
                        if okC and r and g and b then
                                data[k] = { r = r, g = g, b = b }
                        else
                                pcall(function()
                                        if v.Name then data[k] = "KEY:" .. tostring(v.Name) end
                                end)
                        end
                end
        end
        -- слоты эмоций
        local slots = {}
        for i = 1, 8 do
                slots[i] = { name = S.emoteSlots[i].name, id = S.emoteSlots[i].id }
        end
        data.emoteSlots = slots
        local ok = pcall(function()
                if type(writefile) ~= "function" then error("нет writefile") end
                writefile("RockUI4_Config.json", HttpService:JSONEncode(data))
        end)
        if ok then
                E2.toast("Конфиг", "Сохранён в RockUI4_Config.json", "success", 3)
        else
                E2.toast("Конфиг", "Не удалось сохранить (нет writefile)", "warn", 3)
        end
end

function E.doConfigLoad()
        local ok = pcall(function()
                if type(readfile) ~= "function" then error("нет readfile") end
                if type(isfile) == "function" and not isfile("RockUI4_Config.json") then error("файла нет") end
                local raw = readfile("RockUI4_Config.json")
                local data = HttpService:JSONDecode(raw)
                for k, v in pairs(data) do
                        if k == "emoteSlots" then
                                if type(v) == "table" then
                                        for i = 1, 8 do
                                                if v[i] and type(v[i]) == "table" then
                                                        S.emoteSlots[i] = { name = tostring(v[i].name or "Пусто"), id = tostring(v[i].id or "") }
                                                end
                                        end
                                end
                        elseif type(v) == "table" and v.r and v.g and v.b then
                                S[k] = Color3.new(v.r, v.g, v.b)
                        elseif type(v) == "string" and string.sub(v, 1, 4) == "KEY:" then
                                pcall(function()
                                        S[k] = Enum[string.sub(v, 5)]
                                end)
                        elseif type(v) ~= "table" then
                                S[k] = v
                        end
                end
        end)
        if ok then
                E2.toast("Конфиг", "Загружен. Применяю настройки...", "success", 3)
                if E.applyLoaded then pcall(E.applyLoaded) end
                if E.refreshEmoteWheel then pcall(E.refreshEmoteWheel) end
        else
                E2.toast("Конфиг", "Конфиг не найден или повреждён", "warn", 3)
        end
end

function E.doResetDefaults()
        pcall(function()
                if isfile and isfile("RockUI4_Config.json") and delfile then
                        delfile("RockUI4_Config.json")
                end
        end)
        E2.toast("Сброс", "Файл конфига удалён. Перезайди для полного сброса", "info", 4)
end

--────────────────────────── Бинды клавиш ─────────────────────────────
function E.regBind(keyGetter, name, down, up)
        table.insert(E.binds, { get = keyGetter, name = name, down = down, up = up, held = false })
end

local function dispatchBinds(io, isDown)
        if io.UserInputType ~= Enum.UserInputType.Keyboard then return end
        for _, b in ipairs(E.binds) do
                local ok, k = pcall(b.get)
                if ok and k and io.KeyCode == k then
                        if isDown and not b.held then
                                b.held = true
                                if b.down then
                                        task.spawn(function()
                                                local ok2, err2 = pcall(b.down)
                                                if not ok2 then E2.toast("Клавиша: " .. tostring(b.name), tostring(err2), "error", 3) end
                                        end)
                                end
                        elseif not isDown and b.held then
                                b.held = false
                                if b.up then
                                        task.spawn(function()
                                                pcall(b.up)
                                        end)
                                end
                        end
                end
        end
end

--────────────────────── Разовые подключения ──────────────────────────
function E.startEngine()
        E.conns = {}
        E.ncSaved = {}
        E.lockSaved = {}
        local function conn(sig, fn)
                local ok, c = pcall(function() return sig:Connect(fn) end)
                if ok and c then table.insert(E.conns, c) end
                return c
        end
        -- бинды функций
        E.regBind(function() return S.sbKey end, "Клавиша ускорения", function()
                E.sbKeyHeld = true
        end, function()
                E.sbKeyHeld = false
        end)
        E.regBind(function() return S.revKey end, "Аимбот револьвера", function()
                E.revHeld = true
        end, function()
                E.revHeld = false
        end)
        E.regBind(function() return S.veilKey end, "Аимбот копья", function()
                E.veilHeld = true
        end, function()
                E.veilHeld = false
        end)
        E.regBind(function() return S.emoteKey end, "Колесо эмоций", function()
                if S.emoteOn then E.openEmoteWheel() end
        end, function()
                E.closeEmoteWheel()
        end)
        E.regBind(function() return S.dropKey end, "Сброс палетки", function()
                E.doDropNearestPallet()
        end, nil)
        -- бинды клавиш
        conn(UserInputService.InputBegan, function(io, gpe)
                if gpe then return end
                dispatchBinds(io, true)
        end)
        conn(UserInputService.InputEnded, function(io, gpe)
                dispatchBinds(io, false)
        end)
        -- бесконечный прыжок
        conn(UserInputService.JumpRequest, function()
                if S.infJump then
                        local hum = getHum()
                        if hum then
                                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
                        end
                end
        end)
        -- анти-АФК
        pcall(function()
                local VU = game:GetService("VirtualUser")
                conn(lp.Idled, function()
                        if S.antiAfk then
                                pcall(function()
                                        VU:CaptureController()
                                        VU:ClickButton2(Vector2.new())
                                end)
                        end
                end)
        end)
        -- клик-ТП (Ctrl+ЛКМ)
        conn(UserInputService.InputBegan, function(io, gpe)
                if gpe then return end
                if not S.clickTP then return end
                if io.UserInputType == Enum.UserInputType.MouseButton1 then
                        local ctrl = false
                        pcall(function() ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) end)
                        if ctrl and mouse and mouse.Hit and alive() then
                                local root = getRoot()
                                if root then
                                        local pos = mouse.Hit.Position + Vector3.new(0, 3, 0)
                                        root.CFrame = CFrame.new(pos)
                                        E2.toast("Клик-ТП", "Телепорт выполнен", "success", 2)
                                end
                        end
                end
        end)
        -- обновление списка игроков для ТП
        pcall(function()
                local function rebuild()
                        local list = { "Спавн" }
                        for _, pl in ipairs(Players:GetPlayers()) do
                                if pl ~= lp then
                                        table.insert(list, pl.DisplayName)
                                end
                        end
                        E.tpOptions = list
                end
                rebuild()
                conn(Players.PlayerAdded, rebuild)
                conn(Players.PlayerRemoving, rebuild)
        end)
        -- выход игрока — чистим ESP
        conn(Players.PlayerRemoving, function(pl)
                espClearOne(pl)
        end)
        -- респавн: восстановление и повторное применение скина
        conn(lp.CharacterAdded, function(ch)
                E.baseWalk = nil
                E.orig.walk = nil
                E.orig.jump = nil
                task.delay(1, function()
                        pcall(function()
                                if S.autoReapply and E.skinDesc then
                                        local hum = ch:FindFirstChildOfClass("Humanoid")
                                        if hum then hum:ApplyDescription(E.skinDesc) end
                                end
                        end)
                end)
        end)
        -- смерть: авто-реконнект (опционально)
        conn(lp.CharacterAdded, function(ch)
                local hum = ch:WaitForChild("Humanoid", 5)
                if hum then
                        hum.Died:Connect(function()
                                if S.autoRejoin then
                                        E2.toast("Авто-реконнект", "Перезаходим после смерти...", "info", 3)
                                        task.delay(1.5, function()
                                                E.doRejoin()
                                        end)
                                end
                        end)
                end
        end)
        -- главный цикл
        conn(RunService.Heartbeat, function(dt)
                if E.killed then return end
                E.time = E.time + dt
                pcall(E.frameTick, dt)
                if E.time - E.lastEsp > 0.12 then
                        E.lastEsp = E.time
                        pcall(E.espTick)
                end
                if E.time - E.lastScan > 2 then
                        E.lastScan = E.time
                        pcall(E.scanObjs)
                end
                if E.time - E.lastStats > 0.5 then
                        E.lastStats = E.time
                        pcall(E.statsTick)
                end
                pcall(E.combatTick)
                pcall(E.interactTick)
                pcall(E.skillTick)
                pcall(E.selfTick)
                pcall(E.miscTick)
                pcall(E.emoteLockTick)
        end)
        -- кадр рендера: аимботы + наводка + жёсткость
        conn(RunService.RenderStepped, function()
                if E.killed then return end
                pcall(E.aimTick)
                pcall(E.revTick)
                pcall(E.veilTick)
                pcall(E.killerTargetTick)
                pcall(E.stiffTick, 0.016)
        end)
        E.started = true
end

function E.stopEngine()
        E.killed = true
        pcall(E.stopFarm)
        if E.conns then
                for _, c in ipairs(E.conns) do
                        pcall(function() c:Disconnect() end)
                end
                E.conns = nil
        end
        pcall(E.espClear)
        pcall(clearKtHl)
        pcall(function()
                if E.ghostPart then E.ghostPart:Destroy() end
        end)
        pcall(function()
                if E.emoteWheel then E.emoteWheel:Destroy() end
        end)
        pcall(function()
                if beepSound then beepSound:Destroy() end
        end)
end

-- повторное применение всех активных фич (после загрузки конфига)
function E.applyLoaded()
        pcall(E.applyFullbright, S.fullbright)
        pcall(E.applyNoFog, S.noFog)
        pcall(E.applyNoDof, S.noDof)
        pcall(E.applyTime, S.timeOfDay)
        pcall(E.applyAmbCol, S.ambColOn)
        pcall(E.applyFogCustom, S.fogColOn)
        pcall(E.applyAtmos, S.atmosOn)
        pcall(E.applySunRays, S.sunRays)
        pcall(E.applyBloom, S.bloomOn)
        pcall(E.applyBloomAll)
        pcall(E.applyContrast)
        pcall(E.applyTint, S.tintPreset)
        pcall(E.applyStyle, S.stylePreset)
        pcall(E.applySaturation)
        pcall(E.applyRtx, S.rtxBoost)
        pcall(E.applyPerf, S.perfMode)
        pcall(E.applyFpsCap)
        pcall(E.applySky, S.skyPreset)
        pcall(E.applyLetterbox, S.arOn)
        pcall(E.applyWallpaper)
        pcall(E.applyHell, S.hellOn)
        pcall(E.applyFlashFx, S.flashFx)
        pcall(E.applyCross)
        pcall(E.applyAimCircle)
        pcall(E.applyRevCircle)
        pcall(E.applyKtCircle)
        pcall(E.applyOverlay)
        pcall(E.applyHud, S.hudIcons)
        pcall(E.applyRadar, S.radarOn)
        pcall(E.updateSilentAim)
        if S.farmOn then pcall(E.startFarm) end
        pcall(function() E.espDirty = true end)
end

--══════════════════════ СОДЕРЖИМОЕ ВКЛАДОК ══════════════════════════

-- применяемые функции ESP-флагов (пересборка объектов)
local function espFlagApply()
        E.espDirty = true
end

local espMasterApply = function(on)
        E.espDirty = true
        if on then
                E2.toast("ESP", "Включён — подсветка активна", "success", 2)
        else
                E2.toast("ESP", "Выключен — всё скрыто", "info", 2)
        end
end

--─────────────────────────── Главная ────────────────────────────────
do
        local pg = pages.main
        local execName = "Delta X"
        pcall(function()
                if type(identifyexecutor) == "function" then
                        local n = identifyexecutor()
                        if n and n ~= "" then execName = tostring(n) end
                end
        end)

        -- карточка статуса
        local st = card(pg, "Статус", "◆", "Всё о твоей сессии в одном месте")
        local hello = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
                Text = "Привет, " .. tostring(lp.DisplayName) .. "!",
                TextColor3 = TH.text, Font = FB, TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
        }, st)
        local info = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 66), BackgroundTransparency = 1,
                Text = "Исполнитель: " .. execName
                        .. "\nID места: " .. tostring(game.PlaceId)
                        .. "\nИгроков на сервере: " .. tostring(#Players:GetPlayers())
                        .. "\nВерсия: Aurora X 4.0 — полная сборка",
                TextColor3 = TH.dim, Font = F, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                LineHeight = 1.3,
        }, st)
        local roleLbl = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1,
                Text = "Роль: определяется...",
                TextColor3 = TH.accent2, Font = FM, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
        }, st)
        regAccent(roleLbl, "TextColor3")
        task.spawn(function()
                task.wait(1)
                for i = 1, 6 do
                        pcall(function()
                                local r = myRole()
                                if r == "killer" then
                                        roleLbl.Text = "Роль: Убийца"
                                        roleLbl.TextColor3 = TH.danger
                                else
                                        roleLbl.Text = "Роль: Выживший"
                                        roleLbl.TextColor3 = TH.accent2
                                end
                        end)
                        task.wait(5)
                end
        end)

        -- карточка быстрых функций (плитки 2 колонки)
        local qc = card(pg, "Быстрый доступ", "★", "Всё самое нужное в один клик")
        tileGrid(qc, {
                { "ESP подсветка", "espMaster", espMasterApply },
                { "Фуллбрайт", "fullbright", function(v) E.applyFullbright(v) end },
                { "Ноклип", "noclip", function(v)
                        if v then E2.toast("Ноклип", "Стены больше не мешают", "success", 2) end
                end },
                { "Полёт", "fly", function(v)
                        if v then E2.toast("Полёт", "WASD + Space/C", "success", 2) end
                end },
                { "Своя скорость", "walkSpeedOn", function(v)
                        if v then E2.toast("Скорость", "Активна: " .. tostring(math.floor(S.walkSpeed)), "success", 2) end
                end },
                { "Анти-АФК", "antiAfk", function(v)
                        if v then E2.toast("Анти-АФК", "Не выкинет за простой", "success", 2) end
                end },
                { "Свой прицел", "crossOn", function() E.applyCross() end },
                { "Автопрыжок", "autoJump", nil },
        })

        -- карточка действий
        local ac = card(pg, "Действия", "✦", "Моментальные команды")
        buttonPair(ac, "Вылечить себя", function() E.doHeal() end, "accent",
                "Мгновенная повязка", function() E.doBandage() end)
        buttonPair(ac, "Перезайти на сервер", function() E.doRejoin() end,
                "Список активных анимаций", function() E.doListAnims() end)
        buttonPair(ac, "Отметить всех (Stalker)", function() E.doStalkAll() end,
                "Бросить ближайшую палетку", function() E.doDropNearestPallet() end)
        noteRow(ac, "Меню: RightShift или Ctrl+K · Скрыть: кнопка —")
end

--─────────────────────────── Выживший ───────────────────────────────
do
        local pg = pages.surv

        local c1 = card(pg, "Передвижение", "▲", "Скорость, прыжок, автопрыжок")
        toggleRow(c1, "Своя скорость ходьбы", "Перебивает скорость игры", "walkSpeedOn", function(v)
                if v then E2.toast("Скорость", "Активна: " .. tostring(math.floor(S.walkSpeed)), "success", 2) end
        end)
        sliderRow(c1, "Скорость ходьбы", "walkSpeed", 4, 100, nil, nil, " сп", 1)
        toggleRow(c1, "Своя сила прыжка", "Выше стандартного прыжка", "jumpPowerOn", nil)
        sliderRow(c1, "Сила прыжка", "jumpPower", 20, 250, nil, nil, "", 1)
        toggleRow(c1, "Бесконечный прыжок", "Прыжок в воздухе без ограничений", "infJump", nil)
        toggleRow(c1, "Автопрыжок", "Сам прыгает перед препятствием", "autoJump", nil)
        toggleRow(c1, "Не терять скорость поворота", "Персонаж всегда поворачивается мгновенно", "noTurnLoss", nil)

        local c2 = card(pg, "Ноклип и полёт", "◆", "Свободное перемещение")
        toggleRow(c2, "Ноклип", "Проход сквозь стены и объекты", "noclip", function(v)
                if v then E2.toast("Ноклип", "Включён", "success", 2) end
        end)
        toggleRow(c2, "Полёт", "WASD + Space вверх / C вниз", "fly", function(v)
                if v then E2.toast("Полёт", "Включён", "success", 2) end
        end)
        sliderRow(c2, "Скорость полёта", "flySpeed", 10, 150, nil, nil, "", 1)
        toggleRow(c2, "Локальная невидимость", "Ты прозрачен только на твоём экране", "ghostMode", nil)
        toggleRow(c2, "Клик-ТП", "Ctrl + клик мышью — мгновенный телепорт", "clickTP", function(v)
                if v then E2.toast("Клик-ТП", "Ctrl+ЛКМ по миру = телепорт", "success", 3) end
        end)

        local c3 = card(pg, "Ускорение", "★", "Спидбуст как в сурсе: множитель и клавиша")
        toggleRow(c3, "Ускорение включено", "Постоянный множитель к скорости", "sbOn", function(v)
                if v then E2.toast("Ускорение", "Множитель: x" .. tostring(S.sbMult), "success", 2) end
        end)
        sliderRow(c3, "Множитель скорости", "sbMult", 1, 5, nil, nil, "x")
        toggleRow(c3, "Учитывать перки скорости", "Бонусы от перков и замедлений", "sbPerks", nil)
        keyRow(c3, "Клавиша ускорения (удерживать)", "sbKey", nil)

        local c4 = card(pg, "Флоустейт", "●", "Форс-включение перка с кулдауном")
        toggleRow(c4, "Форс-включить флоустейт", "Окно ускорения по кулдауну", "flowOn", function(v)
                if v then E2.toast("Флоустейт", "Активирован: 3с ускорение, кулдаун " .. tostring(S.flowCd) .. "с", "success", 3) end
        end)
        sliderRow(c4, "Кулдаун флоустейта", "flowCd", 2, 30, nil, nil, " с", 1)
        toggleRow(c4, "Скрыть UI флоустейта", "Прячет интерфейс перка в PlayerGui", "flowHide", nil)

        local c5 = card(pg, "Здоровье", "♥", "Лечение в один клик")
        toggleRow(c5, "Мгновенное лечение", "Здоровье всегда полное (локально)", "instHeal", function(v)
                if v then E2.toast("Лечение", "Авто-лечение включено", "success", 2) end
        end)
        buttonPair(c5, "Вылечить", function() E.doHeal() end, "accent",
                "Повязка", function() E.doBandage() end)

        local c6 = card(pg, "Внешний вид", "☾", "Радуга и лунная походка")
        toggleRow(c6, "Радуга персонажа", "Персонаж переливается цветами", "rainbowChar", nil)
        dropdownRow(c6, "Режим радуги", { "Плавный", "Быстрый" }, "rainbowMode", nil)
        toggleRow(c6, "Лунная походка", "Идёшь спиной вперёд (обратная анимация)", "moonwalk", nil)

        local c7 = card(pg, "Кастомизация персонажа", "✦", "Скин, имя и иконка как в сурсе")
        dropdownRow(c7, "Применять к", function()
                local list = { "Себе" }
                for _, pl in ipairs(Players:GetPlayers()) do
                        if pl ~= lp then table.insert(list, pl.DisplayName) end
                end
                return list
        end, "cusTarget", nil)
        inputRow(c7, "Скин (ник или User ID)", "cusSkin", "например: RobloxUser", nil)
        buttonPair(c7, "Применить скин", function() E.doApplySkin() end, "accent",
                "Сбросить скин", function() E.doResetSkin() end)
        toggleRow(c7, "Авто-возврат скина после смерти", "Скин восстанавливается сам", "autoReapply", nil)
        inputRow(c7, "Подменить отображаемое имя", "cusName", "новое имя", nil)
        buttonPair(c7, "Применить имя", function() E.doApplyName() end,
                "Сбросить имя", function() E.doResetName() end)
        inputRow(c7, "Своё ID-изображение (иконка)", "cusIcon", "ID картинки", nil)
        buttonPair(c7, "Поставить иконку", function() E.doApplyIcon() end,
                "Убрать иконку", function() E.doResetIcon() end)
        noteRow(c7, "Скин применяется через HumanoidDescription — работает локально")
end

--─────────────────────────── Убийца ─────────────────────────────────
do
        local pg = pages.killer

        local c1 = card(pg, "Аимбот", "▲", "Камера доводится до цели в круге")
        toggleRow(c1, "Аимбот", "Автонаводка по выбранной части тела", "aimbot", function(v)
                E.applyAimCircle()
                if v then E2.toast("Аимбот", "Включён. Радиус: " .. tostring(S.aimFov) .. " px", "success", 2) end
        end)
        dropdownRow(c1, "Часть тела", { "Голова", "Торс", "Корень" }, "aimPart", nil)
        dropdownRow(c1, "Кого атаковать", aimOptions, "aimTarget", nil)
        dropdownRow(c1, "Приоритет цели", PRIOR_OPTS, "aimPrior", nil)
        sliderRow(c1, "Плавность наводки", "aimSmooth", 1, 10, nil, nil, "", 1)
        sliderRow(c1, "Радиус FOV, px", "aimFov", 20, 400, function() E.applyAimCircle() end, nil, "", 1)
        toggleRow(c1, "Проверка стен", "Не наводится через препятствия", "aimWallCheck", nil)
        toggleRow(c1, "Показывать круг FOV", "Виден радиус наводки", "aimCircle", function() E.applyAimCircle() end)
        colorRow(c1, "Цвет круга", "aimCircleColor", function() E.applyAimCircle() end)

        local c2 = card(pg, "Наводка на цель", "●", "Подсветка жертвы в радиусе FOV")
        toggleRow(c2, "Наводка убийцы", "Ищет и подсвечивает лучшую цель", "ktOn", function()
                pcall(E.killerTargetTick)
        end)
        dropdownRow(c2, "Приоритет", PRIOR_OPTS, "ktPrior", nil)
        sliderRow(c2, "Радиус FOV цели", "ktFov", 50, 400, nil, nil, " px", 1)
        toggleRow(c2, "Показывать круг", "Кольцо радиуса наводки", "ktCircle", function() E.applyKtCircle() end)
        colorRow(c2, "Цвет круга", "ktCircleColor", function() E.applyKtCircle() end)
        toggleRow(c2, "Подсвечивать цель", "Контур на выбранной жертве", "ktHighlight", nil)
        colorRow(c2, "Цвет подсветки", "ktHighlightColor", nil)

        local c3 = card(pg, "Модификаторы убийцы", "■", "Удары, палетки, стан")
        toggleRow(c3, "Без стана", "Мгновенно встаёт после сбивания", "noStun", function(v)
                if v then E2.toast("Без стана", "Включено", "success", 2) end
        end)
        toggleRow(c3, "Мгновенная ломка палеток", "Убирает палетки рядом с тобой (локально)", "instantBreak", function(v)
                if v then E2.toast("Ломка палеток", "Радиус: " .. tostring(S.breakRadius) .. " м", "success", 2) end
        end)
        sliderRow(c3, "Радиус ломки", "breakRadius", 8, 64, nil, nil, " м", 1)
        toggleRow(c3, "Двойной удар (Double Tap)", "Экспериментально: флаг для доп. удара", "dblTap", function(v)
                pcall(function() getgenv().ROCKUI_DOUBLE_TAP = v end)
                E2.toast("Double Tap", v and "Флаг установлен" or "Флаг снят", "info", 2)
        end)
        toggleRow(c3, "Свой кулдаун атаки", "Управление скоростью ударов", "atkCdOn", function(v)
                pcall(function()
                        getgenv().ROCKUI_ATTACK_CD = v and S.atkCdTime or nil
                end)
                E2.toast("Кулдаун атаки", v and ("Длительность: " .. tostring(S.atkCdTime) .. "с") or "Выключен", "info", 2)
        end)
        sliderRow(c3, "Длительность кулдауна", "atkCdTime", 0.5, 5, function(v)
                pcall(function()
                        if S.atkCdOn then getgenv().ROCKUI_ATTACK_CD = v end
                end)
        end, nil, " с")
        sliderRow(c3, "Длительность рывка (lunge)", "lungeHold", 0.5, 3, nil, nil, " с")

        local c4 = card(pg, "Скрытые модификаторы", "◼", "Прыжок, рывок и приземление")
        toggleRow(c4, "Включить скрытые модификаторы", "Открывает доступ к множителям", "hmOn", function(v)
                pcall(function()
                        if v then
                                getgenv().ROCKUI_HIDDEN_MODS = {
                                        leap = S.hmLeap, stab = S.hmStab,
                                        jumpH = S.hmJumpH, jumpD = S.hmJumpD,
                                }
                            else
                                getgenv().ROCKUI_HIDDEN_MODS = nil
                        end
                end)
                E2.toast("Скрытые модификаторы", v and "Включены" or "Выключены", "info", 2)
        end)
        sliderRow(c4, "Кулдаун рывка (Leap)", "hmLeap", 0.5, 10, nil, nil, "x")
        sliderRow(c4, "Кулдаун удара (Stab)", "hmStab", 0.5, 10, nil, nil, "x")
        sliderRow(c4, "Высота прыжка", "hmJumpH", 1, 3, nil, nil, "x")
        sliderRow(c4, "Дальность прыжка", "hmJumpD", 1, 3, nil, nil, "x")
        toggleRow(c4, "Без замедления при посадке", "Мгновенно восстанавливает скорость", "hmNoLand", nil)

        local c5 = card(pg, "Камера и стиль", "☾", "Вид и цвет пятна")
        toggleRow(c5, "Вид от 3-го лица", "Камера за спиной, даже если игра запрещает", "camThird", function(v)
                if v then E2.toast("Камера", "Вид от 3-го лица включён", "success", 2) end
        end)
        sliderRow(c5, "Дистанция камеры", "camDist", 6, 40, nil, nil, " м", 1)
        colorRow(c5, "Цвет пятна / частиц", "stainColor", function()
                if S.hellOn then pcall(E.applyHellVals) end
        end)
end

--───────────────────────────── Бой ──────────────────────────────────
do
        local pg = pages.combat

        local c1 = card(pg, "Парирование (кинжал)", "■", "Авто-парирование атак убийцы")
        toggleRow(c1, "Включить парирование", "Автонажатие при атаке рядом", "parryOn", function(v)
                if v then E2.toast("Парирование", "Включено. Дистанция: " .. tostring(S.parryDist) .. " м", "success", 2) end
        end)
        sliderRow(c1, "Дистанция парирования", "parryDist", 4, 30, nil, nil, " м", 1)
        toggleRow(c1, "Проверка стен", "Не срабатывать через препятствия", "parryWall", nil)
        toggleRow(c1, "Игнорировать Frenzy", "Не парировать бешеного убийцу", "parryNoFrenzy", nil)
        toggleRow(c1, "Игнорировать Abysswalker", "Не парировать рывок abysswalker", "parryNoAbyss", nil)
        toggleRow(c1, "Скрыть кулдаун парирования", "Прячет UI отката в PlayerGui", "parryHideCd", nil)
        buttonRow(c1, "Симуляция парирования", function()
                E.doSimParry()
        end)

        local c2 = card(pg, "Револьвер · скил-чеки", "●", "Авто-нажатие и удаление проверок")
        toggleRow(c2, "Авто скил-чек", "Сам нажимает в нужный момент", "scInstant", function(v)
                if v then E2.toast("Скил-чеки", "Авто-режим включён", "success", 2) end
        end)
        dropdownRow(c2, "Режим", { "Авто", "Идеал", "Король" }, "scMode", nil)
        sliderRow(c2, "Точность (Идеал), %", "scPerfect", 10, 100, nil, nil, " %", 1)
        sliderRow(c2, "Точность (Король), %", "scKing", 10, 100, nil, nil, " %", 1)
        sliderRow(c2, "Скорость скил-чеков", "scSpeed", 0.5, 3, nil, nil, "x")
        toggleRow(c2, "Убрать скил-чеки", "Скрывает проверки полностью", "scNoChecks", function(v)
                E2.toast("Скил-чеки", v and "Проверки скрыты" or "Проверки видны", "info", 2)
        end)

        local c3 = card(pg, "Револьвер · аимбот", "▲", "Наводка при удержании клавиши")
        toggleRow(c3, "Включить аимбот револьвера", "Держи клавишу — камера наводится", "revAimOn", function()
                E.applyRevCircle()
        end)
        keyRow(c3, "Клавиша наводки", "revKey", nil)
        dropdownRow(c3, "Часть тела", { "Голова", "Торс", "Корень" }, "revPart", nil)
        dropdownRow(c3, "Приоритет", PRIOR_OPTS, "revPrior", nil)
        sliderRow(c3, "Плавность", "revSmooth", 1, 10, nil, nil, "", 1)
        sliderRow(c3, "Радиус FOV", "revFov", 30, 400, function() E.applyRevCircle() end, nil, " px", 1)
        sliderRow(c3, "Смещение X (калибровка)", "revOffX", -100, 100, nil, nil, " px", 1)
        sliderRow(c3, "Смещение Y (калибровка)", "revOffY", -100, 100, nil, nil, " px", 1)
        toggleRow(c3, "Упреждение (предсказание)", "Целишься с учётом скорости пули", "revPredict", nil)
        sliderRow(c3, "Скорость пули", "revVel", 50, 1000, nil, nil, "", 1)
        toggleRow(c3, "Тихий аим (Silent Aim)", "Флаг для совместимых скриптов", "revSilent", function()
                E.updateSilentAim()
        end)
        toggleRow(c3, "Круг FOV", "Показывать радиус", "revCircle", function() E.applyRevCircle() end)
        toggleRow(c3, "Свой прицел при наводке", "Крест поверх при стрельбе", "revCross", nil)
        dropdownRow(c3, "Стиль прицела", { "Крест", "Точка", "Кружок" }, "revCrossStyle", nil)

        local c4 = card(pg, "Копьё Вейла", "◆", "Траектория и аимбот копья")
        toggleRow(c4, "Траектория копья", "Показывает линию полёта", "veilTraj", function(v)
                E2.toast("Копьё Вейла", v and "Траектория включена" or "Траектория выключена", "info", 2)
        end)
        toggleRow(c4, "Ноклип траектории", "Линия сквозь стены", "veilTrajNoclip", nil)
        colorRow(c4, "Цвет траектории", "veilTrajCol", nil)
        toggleRow(c4, "Аимбот копья", "Наводка при удержании клавиши", "veilAimOn", function(v)
                if v then E2.toast("Аимбот копья", "Держи клавишу наводки", "success", 2) end
        end)
        keyRow(c4, "Клавиша наводки", "veilKey", nil)
        toggleRow(c4, "Тихий аим копья", "Флаг для совместимых скриптов", "veilSilent", function()
                E.updateSilentAim()
        end)
        dropdownRow(c4, "Часть тела", { "Голова", "Торс", "Корень" }, "veilPart", nil)
        dropdownRow(c4, "Приоритет", PRIOR_OPTS, "veilPrior", nil)
        sliderRow(c4, "Плавность", "veilSmooth", 1, 10, nil, nil, "", 1)
        sliderRow(c4, "Радиус FOV", "veilFov", 30, 400, nil, nil, " px", 1)
        sliderRow(c4, "Задержка предсказания", "veilPredict", 0, 0.5, nil, nil, " с")

        local c5 = card(pg, "Фонарик", "☾", "Эффекты света")
        dropdownRow(c5, "Эффект фонарика", { "Выкл", "Дискотека", "Ночной режим", "Тёплый" }, "flashFx", function(v)
                E.applyFlashFx(v)
        end)
end

--───────────────────────────── ESP ──────────────────────────────────
do
        local pg = pages.esp

        local c1 = card(pg, "Мастер", "●", "Главный выключатель подсветки")
        toggleRow(c1, "Включить ESP", "Подсветка игроков и объектов", "espMaster", espMasterApply)

        local c2 = card(pg, "Игроки", "♥", "Кого подсвечивать")
        toggleRow(c2, "Подсвечивать убийц", "Контур убийц своим цветом", "espKiller", espFlagApply)
        toggleRow(c2, "Подсвечивать выживших", "Цвет зависит от состояния здоровья", "espSurv", espFlagApply)
        toggleRow(c2, "Свой ESP (я)", "Подсветка собственного персонажа", "espSelf", espFlagApply)
        dropdownRow(c2, "Стиль подсветки", { "Контур", "Заливка" }, "espStyle", espFlagApply)
        sliderRow(c2, "Макс. дистанция ESP", "espMaxDist", 50, 2000, espFlagApply, nil, " м", 1)

        local c3 = card(pg, "Надписи", "◆", "Что писать над игроком")
        toggleRow(c3, "Имена", "Ник над персонажем", "espNames", espFlagApply)
        toggleRow(c3, "Цензура имён", "Скрывает ники: И·····й", "espCensor", espFlagApply)
        toggleRow(c3, "Дистанция", "Метры до игрока", "espDist", espFlagApply)
        toggleRow(c3, "Состояние здоровья", "Здоров / Ранен / Сбит + полоска", "espHealth", espFlagApply)
        toggleRow(c3, "Счётчик крюков", "Число крюков (из leaderstats/атрибутов)", "espHooks", espFlagApply)
        dropdownRow(c3, "Шрифт", { "Gotham", "GothamMedium", "GothamBold" }, "espFont", espFlagApply)
        sliderRow(c3, "Размер текста", "espTextSize", 10, 22, espFlagApply, nil, " px", 1)

        local c4 = card(pg, "Затухание по дистанции", "☾", "Дальше — прозрачнее")
        toggleRow(c4, "Включить затухание", "Прозрачность растёт с дистанцией", "espFadeOn", espFlagApply)
        sliderRow(c4, "Начало затухания", "espFadeStart", 10, 500, espFlagApply, nil, " м", 1)
        sliderRow(c4, "Полная прозрачность", "espFadeFull", 50, 1000, espFlagApply, nil, " м", 1)

        local c5 = card(pg, "Оформление", "✦", "Цвета и прозрачность контура")
        dropdownRow(c5, "Цвет контура", { "Авто", "Своя" }, "espOutlineMode", espFlagApply)
        colorRow(c5, "Свой цвет контура", "espOutlineCol", espFlagApply)
        sliderRow(c5, "Прозрачность контура", "espOutlineTr", 0, 100, espFlagApply, nil, " %", 1)
        dropdownRow(c5, "Цвет заливки", { "Авто", "Своя" }, "espFillMode", espFlagApply)
        colorRow(c5, "Свой цвет заливки", "espFillCol", espFlagApply)
        sliderRow(c5, "Прозрачность заливки", "espFillTr", 0, 100, espFlagApply, nil, " %", 1)

        local c6 = card(pg, "Трейсеры", "▲", "Линии к игрокам")
        toggleRow(c6, "Трейсеры", "Линии от точки отсчёта к игрокам", "espTracers", espFlagApply)
        dropdownRow(c6, "Точка прицеливания", { "Голова", "Торс", "Корень" }, "trTarget", espFlagApply)
        dropdownRow(c6, "Стиль линии", { "Тонкая", "Жирная" }, "trStyle", espFlagApply)
        dropdownRow(c6, "Начало линии", { "Низ экрана", "Мышь", "Центр" }, "trOrigin", espFlagApply)
        dropdownRow(c6, "Цвет линии", { "Авто", "Свой" }, "trColorMode", espFlagApply)
        colorRow(c6, "Свой цвет линии", "trCustomCol", espFlagApply)

        local c7 = card(pg, "Радар (миникарта)", "■", "Круглая карта в углу экрана")
        toggleRow(c7, "Радар", "Показывает игроков вокруг", "radarOn", function(v)
                E.applyRadar(v)
        end)
        sliderRow(c7, "Радиус радара", "radarRange", 30, 400, nil, nil, " м", 1)

        local c8 = card(pg, "Объекты мира", "◼", "Генераторы, люк, палетки")
        toggleRow(c8, "Генераторы", "Подсветка + прогресс из атрибутов", "espGen", espFlagApply)
        toggleRow(c8, "Люк / выход", "Подсветка выхода", "espHatch", espFlagApply)
        toggleRow(c8, "Палетки", "Подсветка палеток", "espPallet", espFlagApply)

        local c9 = card(pg, "Цвета", "★", "Настрой свои цвета")
        colorRow(c9, "Цвет убийц", "espColKiller", espFlagApply)
        colorRow(c9, "Здоровый выживший", "espColSurvH", espFlagApply)
        colorRow(c9, "Раненый выживший", "espColSurvI", espFlagApply)
        colorRow(c9, "Сбитый выживший", "espColSurvK", espFlagApply)
        colorRow(c9, "Мой цвет (Self)", "espColSelf", espFlagApply)
        colorRow(c9, "Цвет генераторов", "espColGen", espFlagApply)
        colorRow(c9, "Цвет люка", "espColHatch", espFlagApply)
        colorRow(c9, "Цвет палеток", "espColPallet", espFlagApply)
        noteRow(c9, "Ищем объекты по именам моделей (generator, hatch, pallet)")
end

--──────────────────────────── Объекты ───────────────────────────────
do
        local pg = pages.objects

        local c1 = card(pg, "Хранилища и окна", "◆", "Быстрые перепрыгивания")
        toggleRow(c1, "Всегда быстрое хранилище", "Ускоряет рядом с vault/окнами", "fastVault", function(v)
                if v then E2.toast("Хранилища", "Ускорение включено: x" .. tostring(S.vaultFactor), "success", 2) end
        end)
        sliderRow(c1, "Фактор скорости хранилища", "vaultFactor", 1, 3, nil, nil, "x")
        toggleRow(c1, "Ноклип палеток и хранилищ", "Проходишь сквозь них", "ncVaults", function(v)
                E2.toast("Объекты", v and "Ноклип объектов включён" or "Ноклип объектов выключен", "info", 2)
        end)

        local c2 = card(pg, "Палетки", "◼", "Сброс палеток в один клик")
        buttonPair(c2, "Сбросить ВСЕ палетки", function() E.doDropPallets(0) end, "accent",
                "Сбросить в радиусе", function() E.doDropPallets(S.breakRadius * 2) end)
        buttonRow(c2, "Сбросить ближайшую палетку", function()
                E.doDropNearestPallet()
        end)
        keyRow(c2, "Клавиша сброса ближайшей", "dropKey", nil)
        noteRow(c2, "Нажимает ProximityPrompt у палеток (fireproximityprompt)")

        local c3 = card(pg, "Блокировка объектов", "▲", "Заморозка палеток и хранилищ")
        buttonPair(c3, "Заблокировать всё", function()
                E.doSetObjLock(PALLET_MASK, true, "Блок палеток")
                E.doSetObjLock(VAULT_MASK, true, "Блок хранилищ")
        end, "danger",
                "Разблокировать всё", function()
                        E.doSetObjLock(PALLET_MASK, false, "Разблок палеток")
                        E.doSetObjLock(VAULT_MASK, false, "Разблок хранилищ")
                end)
        buttonPair(c3, "Блок палеток", function()
                E.doSetObjLock(PALLET_MASK, true, "Блок палеток")
        end,
                "Блок хранилищ", function()
                        E.doSetObjLock(VAULT_MASK, true, "Блок хранилищ")
                end)
        buttonPair(c3, "Разблок палеток", function()
                E.doSetObjLock(PALLET_MASK, false, "Разблок палеток")
        end,
                "Разблок хранилищ", function()
                        E.doSetObjLock(VAULT_MASK, false, "Разблок хранилищ")
                end)
        noteRow(c3, "Блокировка якорит детали — палетку нельзя уронить (локально)")
end

--─────────────────────────── Автоматика ─────────────────────────────
do
        local pg = pages.auto

        local c1 = card(pg, "Фарм выжившего", "★", "Авто-поход к генераторам")
        toggleRow(c1, "Авто-фарм", "Идёт к ближайшему генератору и чинит", "farmOn", function(v)
                if v then
                        E.startFarm()
                        E2.toast("Фарм", "Авто-фарм запущен", "success", 3)
                else
                        E.stopFarm()
                        E2.toast("Фарм", "Авто-фарм остановлен", "info", 2)
                end
        end)
        noteRow(c1, "Работает через MoveTo и ProximityPrompt генераторов")

        local c2 = card(pg, "Скил-чеки", "●", "Дублирующая настройка (см. вкладку Бой)")
        toggleRow(c2, "Авто скил-чек", "Сам нажимает пробел", "scInstant", function(v)
                if v then E2.toast("Скил-чеки", "Авто-режим включён", "success", 2) end
        end)
        dropdownRow(c2, "Режим", { "Авто", "Идеал", "Король" }, "scMode", nil)
        toggleRow(c2, "Убрать скил-чеки", "Скрывает проверки", "scNoChecks", nil)

        local c3 = card(pg, "Защита", "♥", "Увороты и приседания")
        toggleRow(c3, "Анти-выкручивание", "Не даёт выкрутиться из рук убийцы", "antiWiggle", function(v)
                if v then E2.toast("Анти-виггл", "Включён", "success", 2) end
        end)
        toggleRow(c3, "Авто-уворот", "Прыгает при рывке убийцы", "autoDodge", function(v)
                if v then E2.toast("Авто-уворот", "Дистанция: " .. tostring(S.dodgeDist) .. " м", "success", 2) end
        end)
        sliderRow(c3, "Дистанция уворота", "dodgeDist", 6, 30, nil, nil, " м", 1)
        toggleRow(c3, "Авто-приседание", "Приседает рядом с убийцей", "autoCrouch", function(v)
                if v then E2.toast("Авто-приседание", "Дистанция: " .. tostring(S.crouchDist) .. " м", "success", 2) end
        end)
        sliderRow(c3, "Дистанция приседания", "crouchDist", 4, 20, nil, nil, " м", 1)
        toggleRow(c3, "Бесконечная порча (Corrupt)", "Флаг для совместимых скриптов", "infCorrupt", function(v)
                pcall(function() getgenv().ROCKUI_INF_CORRUPT = v end)
                E2.toast("Corrupt", v and "Флаг установлен" or "Флаг снят", "info", 2)
        end)

        local c4 = card(pg, "Анти-выход", "◆", "Кик и реконнект")
        toggleRow(c4, "Анти-АФК", "Не выкинет за простой (20 мин)", "antiAfk", function(v)
                if v then E2.toast("Анти-АФК", "Включён", "success", 2) end
        end)
        toggleRow(c4, "Авто-реконнект после смерти", "Сам перезаходит", "autoRejoin", function(v)
                if v then E2.toast("Авто-реконнект", "Активен", "success", 2) end
        end)
        buttonRow(c4, "Перезайти сейчас", function()
                E.doRejoin()
        end, "accent")

        local c5 = card(pg, "Общее", "▲", "Прыжки")
        toggleRow(c5, "Автопрыжок", "Прыгает перед препятствием", "autoJump", nil)
        toggleRow(c5, "Бесконечный прыжок", "Прыгай в воздухе", "infJump", nil)
end

--──────────────────────────── Визуалы ───────────────────────────────
do
        local pg = pages.visual

        local c1 = card(pg, "Свет", "☾", "Яркость и время суток")
        toggleRow(c1, "Фуллбрайт", "Яркий мир без темноты", "fullbright", function(v)
                E.applyFullbright(v)
        end)
        toggleRow(c1, "Убрать туман", "Видно далеко", "noFog", function(v)
                E.applyNoFog(v)
        end)
        toggleRow(c1, "Убрать размытие (DOF)", "Отключает глубину резкости", "noDof", function(v)
                E.applyNoDof(v)
        end)
        dropdownRow(c1, "Время суток", { "Из игры", "Утро", "День", "Закат", "Ночь" }, "timeOfDay", function(v)
                E.applyTime(v)
        end)
        toggleRow(c1, "Свой ambient-цвет", "Общий свет по своему цвету", "ambColOn", function(v)
                E.applyAmbCol(v)
        end)
        colorRow(c1, "Цвет ambient", "ambCol", function(c)
                if S.ambColOn then Lighting.Ambient = c end
        end)

        local c2 = card(pg, "Туман и атмосфера", "◆", "Плотность и цвет тумана")
        toggleRow(c2, "Свой туман", "Цветной туман с дистанцией", "fogColOn", function(v)
                E.applyFogCustom(v)
        end)
        colorRow(c2, "Цвет тумана", "fogCol", function() E.applyFogVals() end)
        sliderRow(c2, "Начало тумана", "fogStart", 0, 500, function() E.applyFogVals() end, nil, " м", 1)
        sliderRow(c2, "Конец тумана", "fogEnd", 100, 2000, function() E.applyFogVals() end, nil, " м", 1)
        toggleRow(c2, "Атмосфера", "Объёмная дымка (Atmosphere)", "atmosOn", function(v)
                E.applyAtmos(v)
        end)
        sliderRow(c2, "Плотность атмосферы", "atmosDens", 0, 100, function() E.applyAtmosDens() end, nil, " %", 1)

        local c3 = card(pg, "Кино-эффекты", "★", "Блум, лучи, пресеты")
        toggleRow(c3, "Солнечные лучи", "God rays от солнца", "sunRays", function(v)
                E.applySunRays(v)
        end)
        sliderRow(c3, "Интенсивность лучей", "sunInt", 0, 100, function() E.applySunInt() end, nil, " %", 1)
        toggleRow(c3, "Свечение (Bloom)", "Мягкое свечение ярких мест", "bloomOn", function(v)
                E.applyBloom(v)
        end)
        sliderRow(c3, "Интенсивность свечения", "bloomInt", 0, 100, function() E.applyBloomAll() end, nil, " %", 1)
        sliderRow(c3, "Размер свечения", "bloomSize", 5, 64, function() E.applyBloomAll() end, nil, "", 1)
        sliderRow(c3, "Порог свечения", "bloomThr", 50, 100, function() E.applyBloomAll() end, nil, " %", 1)
        sliderRow(c3, "Контраст", "contrast", 0, 100, function() E.applyContrast() end, nil, " %", 1)
        dropdownRow(c3, "Цветовой тинт", { "Выкл", "Тёплый", "Холодный", "Ночной", "Ужастик", "Фиолетовый" }, "tintPreset", function(v)
                E.applyTint(v)
        end)
        dropdownRow(c3, "Стиль-пресет", { "Выкл", "Кино", "Неон", "Ч/Б", "Ретро" }, "stylePreset", function(v)
                E.applyStyle(v)
        end)
        sliderRow(c3, "Насыщенность", "saturation", 0, 100, function() E.applySaturation() end, nil, " %", 1)
        toggleRow(c3, "RTX-бустер", "Контраст + свечение + лучи", "rtxBoost", function(v)
                E.applyRtx(v)
        end)

        local c4 = card(pg, "Камера", "▲", "FOV, зум, жёсткость, кадр")
        sliderRow(c4, "FOV камеры", "camFov", 60, 120, nil, nil, "", 1)
        toggleRow(c4, "Бесконечный зум", "Отдаляй камеру сколько хочешь", "infZoom", nil)
        toggleRow(c4, "Зум на клавишах I/O", "Приближение и отдаление вручную", "zoomKeys", nil)
        sliderRow(c4, "Скорость зума", "zoomSpeed", 5, 100, nil, nil, "", 1)
        toggleRow(c4, "Жёсткая камера", "Сглаживает повороты", "stiffOn", nil)
        sliderRow(c4, "Жёсткость", "stiff", 5, 100, nil, nil, " %", 1)
        toggleRow(c4, "Кинематографичный кадр", "Чёрные полосы сверху и снизу", "arOn", function(v)
                E.applyLetterbox(v)
        end)
        sliderRow(c4, "Соотношение сторон", "arRatio", 130, 240, function() 
                if S.arOn then E.applyLetterbox(true) end
        end, function(v)
                return (math.floor(v * 10 + 0.5) / 10) .. ":1"
        end)

        local c5 = card(pg, "Производительность", "◼", "FPS-буст")
        toggleRow(c5, "FPS Boost", "Упрощает графику ради FPS", "perfMode", function(v)
                E.applyPerf(v)
        end)
        sliderRow(c5, "Лимит FPS", "fpsCap", 0, 240, function() E.applyFpsCap() end, function(v)
                if v == 0 then return "выкл" end
                return tostring(math.floor(v))
        end, nil, 1)

        local c6 = card(pg, "Прицел", "✦", "Кастомный прицел")
        toggleRow(c6, "Свой прицел", "Кастомный прицел в центре", "crossOn", function()
                E.applyCross()
        end)
        dropdownRow(c6, "Стиль прицела", { "Классик", "Точка", "Кружок", "Крест в круге" }, "crossStyle", function()
                E.applyCross()
        end)
        sliderRow(c6, "Длина прицела", "crossSize", 2, 24, function() E.applyCross() end, nil, " px", 1)
        sliderRow(c6, "Отступ прицела", "crossGap", 0, 20, function() E.applyCross() end, nil, " px", 1)
        colorRow(c6, "Цвет прицела", "crossColor", function() E.applyCross() end)

        local c7 = card(pg, "Сеть", "●", "Фейк-лаг и десинхрон")
        toggleRow(c7, "Фейк-лаг", "Визуальный лаг с призраком", "fakeLag", function(v)
                E2.toast("Фейк-лаг", v and ("Задержка: " .. tostring(S.lagMs) .. " мс") or "Выключен", "info", 2)
        end)
        sliderRow(c7, "Задержка (мс)", "lagMs", 50, 500, nil, nil, " мс", 1)
        toggleRow(c7, "Показывать призрака", "Маркер твоей прошлой позиции", "lagGhost", nil)
        toggleRow(c7, "Призрак видим", "Включает/выключает отображение", "lagGhostVis", nil)
        toggleRow(c7, "Призрак сквозь стены", "Контур виден всегда", "lagGhostTop", nil)
        sliderRow(c7, "Прозрачность призрака", "lagGhostTr", 0, 95, nil, nil, " %", 1)
        colorRow(c7, "Цвет призрака", "lagGhostCol", nil)
        toggleRow(c7, "Десинхрон сети", "Экспериментальный режим", "desync", function(v)
                E2.toast("Десинхрон", v and "Включён (визуальный)" or "Выключен", "warn", 2)
        end)

        local c8 = card(pg, "Небо", "☾", "Пресеты и свои текстуры")
        dropdownRow(c8, "Пресет неба", { "Из игры", "Тьма", "Кровавый закат", "Неон", "Космос" }, "skyPreset", function(v)
                E.applySky(v)
        end)
        toggleRow(c8, "Показывать солнце и луну", "Небесные тела включены", "skySunMoon", function()
                E.applySkyMoon()
        end)
        inputRow(c8, "Своя текстура неба (Master)", "skyMaster", "ID текстуры", nil)
        inputRow(c8, "Текстура верх (необяз.)", "skyUp", "ID текстуры", nil)
        inputRow(c8, "Текстура низ (необяз.)", "skyDown", "ID текстуры", nil)
        buttonRow(c8, "Применить своё небо", function()
                E.applySky(S.skyPreset)
                E2.toast("Небо", "Небо применено по текущим настройкам", "success", 3)
        end, "accent")

        local c9 = card(pg, "Пламя (частицы)", "■", "Адское пламя на персонаже")
        toggleRow(c9, "Включить пламя", "Частицы огня на выбранной цели", "hellOn", function(v)
                E.applyHell(v)
        end)
        dropdownRow(c9, "Применять к", { "Себе", "Убийца", "Всем" }, "hellTarget", function()
                if S.hellOn then E.applyHell(true) end
        end)
        toggleRow(c9, "Радужный сдвиг цвета", "Пламя меняет цвет", "hellRainbow", nil)
        sliderRow(c9, "Частота частиц", "hellRate", 1, 60, function() E.applyHellVals() end, nil, "", 1)
        sliderRow(c9, "Размер частиц", "hellSize", 2, 20, function() E.applyHellVals() end, nil, "", 1)

        local c10 = card(pg, "Обои меню", "◆", "Своя картинка внутри меню")
        toggleRow(c10, "Включить обои", "Фон-картинка в меню", "bgOn", function()
                E.applyWallpaper()
        end)
        inputRow(c10, "ID изображения", "bgAsset", "ID картинки", function()
                E.applyWallpaper()
        end)
        sliderRow(c10, "Прозрачность обоев", "bgTransp", 10, 100, function() E.applyWallpaper() end, nil, " %", 1)
end

--──────────────────────────── Прочее ────────────────────────────────
do
        local pg = pages.misc

        local c1 = card(pg, "Оверлей на экране", "◆", "Показатели в углу экрана")
        toggleRow(c1, "Показывать FPS", "Счётчик кадров сверху слева", "fpsShow", function()
                E.applyOverlay()
        end)
        toggleRow(c1, "Показывать пинг", "Задержка сети сверху слева", "pingShow", function()
                E.applyOverlay()
        end)
        toggleRow(c1, "HUD-панель", "Роль, крюки и генераторы справа", "hudIcons", function(v)
                E.applyHud(v)
        end)

        local c2 = card(pg, "Звуки DBD", "●", "Сигнал опасности при приближении убийцы")
        toggleRow(c2, "Звуки опасности", "Пинг учащается, когда убийца рядом", "dbdSounds", function(v)
                if v then E2.toast("Звуки", "Сигнал опасности включён", "success", 2) end
        end)
        sliderRow(c2, "Громкость", "dbdVol", 0, 100, nil, nil, " %", 1)
        buttonRow(c2, "Проверить случайный звук", function()
                E.doPreviewSound()
        end)

        local c3 = card(pg, "Колесо эмоций", "★", "8 слотов, быстрый доступ к анимациям")
        toggleRow(c3, "Включить колесо эмоций", "Открывается по удержанию клавиши", "emoteOn", function(v)
                if v then
                        E2.toast("Эмоции", "Держи клавишу колеса для открытия", "success", 3)
                else
                        E.closeEmoteWheel()
                end
        end)
        keyRow(c3, "Клавиша колеса (удерживать)", "emoteKey", nil)
        dropdownRow(c3, "Режим", { "Радиальное", "Список" }, "emoteMode", function()
                E.refreshEmoteWheel()
        end)
        sliderRow(c3, "Радиус колеса", "emoteLayout", 90, 150, function()
                if S.emoteOn and E.emoteWheel and E.emoteWheel.Visible then
                        E.refreshEmoteWheel()
                end
        end, nil, " px", 1)
        toggleRow(c3, "Ходить во время эмоции", "Не блокирует передвижение", "emoteWalk", nil)
        dropdownRow(c3, "Выбранный слот", { "Слот 1", "Слот 2", "Слот 3", "Слот 4", "Слот 5", "Слот 6", "Слот 7", "Слот 8" }, "emoteSel", nil)
        inputRow(c3, "Название эмоции", "emoteNewName", "например: Привет", nil)
        inputRow(c3, "ID анимации", "emoteNewId", "rbxassetid без префикса", nil)
        buttonPair(c3, "Добавить в слот", function()
                local idx = 1
                local n = tonumber(string.match(tostring(S.emoteSel), "%d+"))
                if n and n >= 1 and n <= 8 then idx = n end
                local nm = tostring(S.emoteNewName or "")
                if nm == "" then nm = "Эмоция " .. tostring(idx) end
                S.emoteSlots[idx] = { name = nm, id = tostring(S.emoteNewId or "") }
                E.refreshEmoteWheel()
                E2.toast("Эмоции", "Слот " .. tostring(idx) .. ": " .. nm, "success", 3)
        end, "accent",
                "Открыть колесо", function()
                        S.emoteOn = true
                        syncKey("emoteOn")
                        E.openEmoteWheel()
                end)
        buttonRow(c3, "Остановить анимации", function()
                E.doStopAnims()
        end)

        local c4 = card(pg, "Анимации", "✦", "Проигрывание своих анимаций")
        inputRow(c4, "ID анимации", "animId", "rbxassetid без префикса", nil)
        buttonPair(c4, "Проиграть", function()
                E.doPlayAnim(S.animId)
        end, "accent",
                "Остановить", function()
                        E.doStopAnims()
                end)
        buttonRow(c4, "Список активных анимаций", function()
                E.doListAnims()
        end)

        local c5 = card(pg, "Телепорт", "▲", "К игрокам и на спавн")
        dropdownRow(c5, "К кому телепортироваться", function()
                return E.tpOptions
        end, "tpTarget", nil)
        buttonRow(c5, "Телепортироваться", function()
                E.doTpPlayer(S.tpTarget)
        end, "accent")
        toggleRow(c5, "Клик-ТП", "Ctrl + клик мышью — мгновенный телепорт", "clickTP", function(v)
                if v then E2.toast("Клик-ТП", "Ctrl+ЛКМ по миру = телепорт", "success", 3) end
        end)
        noteRow(c5, "Список игроков обновляется автоматически")

        local c6 = card(pg, "Stalker", "◼", "Отслеживание игроков")
        toggleRow(c6, "Stalk во время движения", "Флаг stalk-механики", "stalkMove", function(v)
                pcall(function()
                        local ch = getChar()
                        if ch then ch:SetAttribute("Stalking", v) end
                end)
                E2.toast("Stalker", v and "Stalk включён" or "Stalk выключен", "info", 2)
        end)
        buttonRow(c6, "Отметить всех (разово)", function()
                E.doStalkAll()
        end, "accent")
end

--─────────────────────────── Настройки ──────────────────────────────
do
        local pg = pages.settings

        local c1 = card(pg, "Меню", "◆", "Клавиши открытия")
        keyRow(c1, "Клавиша меню", "menuKey", nil)
        noteRow(c1, "Вторая комбинация: Ctrl+K — работает всегда")

        local c2 = card(pg, "Внешний вид", "★", "Акцент и анимации")
        colorRow(c2, "Акцентный цвет меню", "uiAccent", function(c)
                applyAccent(c)
        end)
        toggleRow(c2, "Анимации", "Плавные переходы интерфейса", "animOn", nil)
        toggleRow(c2, "Уведомления", "Тосты о включении функций", "notifyOn", nil)

        local c3 = card(pg, "Конфиг", "⚙", "Сохранение всех настроек")
        buttonPair(c3, "Сохранить конфиг", function()
                E.doConfigSave()
        end, "accent",
                "Загрузить конфиг", function()
                        E.doConfigLoad()
                end)
        buttonRow(c3, "Сбросить конфиг (удалить файл)", function()
                E.doResetDefaults()
        end)
        noteRow(c3, "Файл: RockUI4_Config.json (нужна поддержка writefile)")

        local c4 = card(pg, "Информация", "✦", "О сборке")
        local ver = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1,
                Text = "RockUI Aurora X 4.0\nПолная сборка: ESP, бой, объекты, автоматика, визуалы, эмоции",
                TextColor3 = TH.dim, Font = F, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                LineHeight = 1.3,
        }, c4)

        local c5 = card(pg, "Опасная зона", "▲", "Полная выгрузка меню")
        buttonRow(c5, "Выгрузить меню (удалить всё)", function()
                pcall(E.stopEngine)
                pcall(function() E.applyFullbright(false) end)
                pcall(function() E.applyNoFog(false) end)
                pcall(function() E.applyNoDof(false) end)
                pcall(function() E.applySunRays(false) end)
                pcall(function() E.applyBloom(false) end)
                pcall(function() E.applyRtx(false) end)
                pcall(function() E.applyPerf(false) end)
                pcall(function() E.applyTint("Выкл") end)
                pcall(function() E.applyStyle("Выкл") end)
                pcall(function() E.applySky("Из игры") end)
                pcall(function() E.applyLetterbox(false) end)
                pcall(function() E.applyHell(false) end)
                pcall(function() E.applyFlashFx("Выкл") end)
                pcall(function() E.applyAtmos(false) end)
                pcall(function() E.applyAmbCol(false) end)
                pcall(function() E.applyFogCustom(false) end)
                pcall(E.doSetObjLock, PALLET_MASK, false, "Разблок палеток")
                pcall(E.doSetObjLock, VAULT_MASK, false, "Разблок хранилищ")
                pcall(function() gui:Destroy() end)
        end, "danger")
end

--══════════════════════ ХОТКЕИ И ЗАПУСК ═════════════════════════════

local onOpenFns = {}

local function toggleMenu()
        root.Visible = not root.Visible
        if root.Visible then
                closePopup()
                for _, fn in ipairs(onOpenFns) do
                        task.spawn(function() pcall(fn) end)
                end
        end
end

pcall(function()
        UserInputService.InputBegan:Connect(function(io, gpe)
                if gpe then return end
                if io.UserInputType ~= Enum.UserInputType.Keyboard then return end
                local kc = io.KeyCode
                if S.menuKey and kc == S.menuKey then
                        toggleMenu()
                        return
                end
                if kc == Enum.KeyCode.K then
                        local ctrl = false
                        pcall(function() ctrl = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) end)
                        if ctrl then
                                toggleMenu()
                        end
                end
        end)
end)

-- открытый публичный API
local UI = {}
UI.Version = "4.0 Aurora X"
UI.Engine = E
UI.State = S
UI.Window = root
UI.Gui = gui

-- совместимо и с точкой, и с двоеточием: UI.Notify(...) / UI:Notify(...)
function UI.Notify(a, b, c, d, e)
        local title, text, kind, dur
        if type(a) == "table" then
                title, text, kind, dur = b, c, d, e
        else
                title, text, kind, dur = a, b, c, d
        end
        E2.toast(tostring(title or "Уведомление"), tostring(text or ""), kind or "info", dur or 3)
end

function UI.Set(key, value)
        S[key] = value
        syncKey(key)
        local fn = applyByKey[key]
        if fn then
                task.spawn(function()
                        pcall(fn, value)
                end)
        end
end

function UI.Get(key)
        return S[key]
end

function UI.Go(id)
        if type(id) == "table" then id = id.id end
        if pages[id] then
                selectTab(id)
        end
end

function UI.OnOpen(fn)
        if type(fn) == "function" then
                table.insert(onOpenFns, fn)
        end
end

function UI.Toggle()
        toggleMenu()
end

function UI.Show()
        root.Visible = true
end

function UI.Hide()
        root.Visible = false
end

function UI.Destroy()
        pcall(E.stopEngine)
        pcall(function()
                E.applyFullbright(false)
                E.applyNoFog(false)
                E.applyNoDof(false)
                E.applySunRays(false)
                E.applyBloom(false)
                E.applyRtx(false)
                E.applyPerf(false)
                E.applyTint("Выкл")
                E.applyStyle("Выкл")
                E.applySky("Из игры")
                E.applyLetterbox(false)
                E.applyHell(false)
                E.applyFlashFx("Выкл")
        end)
        pcall(function() gui:Destroy() end)
end

getgenv().RockUI = UI

--──────────────────────────── Старт ─────────────────────────────────
selectTab("main")
pcall(function() E.startEngine() end)
pcall(function() E.applyOverlay() end)
pcall(function() E.applyCross() end)
pcall(function() E.applyAimCircle() end)
pcall(function() E.applyRevCircle() end)
pcall(function() E.applyKtCircle() end)

-- ОКНО ВСЕГДА ПОЯВЛЯЕТСЯ — никакие глобальные переменные его не прячут
root.Visible = true

task.delay(0.8, function()
        E2.toast("RockUI v4 Aurora X", "Полная сборка готова. RightShift — скрыть/показать", "success", 4)
end)

return UI
