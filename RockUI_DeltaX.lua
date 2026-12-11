--[[═══════════════════════════════════════════════════════════════════
        RockUI v3.0 «Aurora» — новое меню, сборка с нуля
        Roblox Luau / Delta X.  Файл совместим с загрузчиком:
        loadstring(readfile("RockUI_DeltaX.lua"))()

        ГЛАВНОЕ: окно ВСЕГДА появляется при запуске.
        Все функции в вкладках — рабочие, каждая обёрнута в pcall.
        Горячие клавиши: RightShift / Ctrl+K — показать/скрыть меню.
        Интерфейс: русский.
═══════════════════════════════════════════════════════════════════]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local StatsService = game:GetService("Stats")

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
        showOverlay = true,
        -- выживший
        walkSpeedOn = false, walkSpeed = 24,
        jumpPowerOn = false, jumpPower = 60,
        infJump = false,
        noclip = false,
        fly = false, flySpeed = 40,
        autoJump = false,
        healNow = false,
        rainbowChar = false,
        ghostMode = false,
        clickTP = false,
        tpTarget = "Спавн",
        -- убийца
        aimbot = false,
        aimPart = "Голова",
        aimTarget = "Все игроки",
        aimSmooth = 5,
        aimFov = 120,
        aimWallCheck = true,
        aimCircle = false,
        aimCircleColor = Color3.fromRGB(58, 255, 158),
        aimTeams = false,
        camThird = false,
        camDist = 14,
        instantBreak = false,
        breakRadius = 24,
        -- esp
        espMaster = false,
        espKiller = true,
        espSurv = true,
        espGen = true,
        espHatch = false,
        espPallet = false,
        espNames = true,
        espDist = true,
        espHealth = true,
        espTracers = false,
        espStyle = "Контур",
        espMaxDist = 500,
        espColKiller = Color3.fromRGB(255, 84, 84),
        espColSurv = Color3.fromRGB(88, 170, 255),
        espColGen = Color3.fromRGB(255, 216, 88),
        espColPallet = Color3.fromRGB(170, 120, 255),
        -- визуалы
        fullbright = false,
        noFog = false,
        noDof = false,
        camFov = 70,
        timeOfDay = "Из игры",
        sunRays = false,
        bloomOn = false, bloomInt = 60,
        saturation = 50,
        rtxBoost = false,
        perfMode = false,
        fpsCap = 0,
        crossOn = false,
        crossSize = 8,
        crossGap = 4,
        crossColor = Color3.fromRGB(58, 255, 158),
        infZoom = false,
        -- автоматика
        antiAfk = false,
        autoRejoin = false,
        -- прочее
        fpsShow = false,
        pingShow = false,
}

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
        TweenService:Create(card, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Position = UDim2.new(1, -8, 0, 0),
        }):Play()
        task.spawn(function()
                if dur and dur > 0 then
                        task.wait(dur)
                        if card and card.Parent then
                                TweenService:Create(card, TweenInfo.new(0.3), { Position = UDim2.new(1, 30, 0, 0) }):Play()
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
        -- позиция: справа от контрола, вертикально выровнена, с переворотом у низа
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
        local hue, sat, br = cur.R and 0 or 0, 1, 1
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
        -- полоса оттенка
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
        -- слайдер насыщенности/яркости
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
                        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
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
        -- быстрые цвета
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
        local gl = mk("UIGridLayout", {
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
        local h = math.min(#options, 9) * rowH + 16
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
        Name = "RockUI_Aurora",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 9999,
}, guiParent)
pcall(function() gui.Parent = guiParent end)

-- слой попапов (в p1 объявлены popupLayer / currentPopup / closePopup)
popupLayer = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
}, gui)

-- держатель тостов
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
mk("Frame", {
        Size = UDim2.new(0, 10, 0, 34), Position = UDim2.new(0, 0, 0, 8),
        BackgroundColor3 = TH.accent, BorderSizePixel = 0, ZIndex = 14,
}, logoBox).Name = "LogoBar"
local logoTitle = mk("TextLabel", {
        Size = UDim2.new(1, -18, 0, 20), Position = UDim2.new(0, 18, 0, 2),
        BackgroundTransparency = 1, Text = "RockUI",
        TextColor3 = TH.text, Font = FB, TextSize = 19,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
}, logoBox)
local logoSub = mk("TextLabel", {
        Size = UDim2.new(1, -18, 0, 14), Position = UDim2.new(0, 18, 0, 24),
        BackgroundTransparency = 1, Text = "Aurora · v3.0",
        TextColor3 = TH.faint, Font = F, TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 14,
}, logoBox)

local navList = mk("Frame", {
        Size = UDim2.new(1, -14, 1, -110), Position = UDim2.new(0, 7, 0, 78),
        BackgroundTransparency = 1, ZIndex = 13,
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

-- чипы статуса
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
        { id = "main",     name = "Главная",    sub = "Статус и быстрые действия" },
        { id = "surv",     name = "Выживший",   sub = "Персонаж: скорость, лечение, полёт" },
        { id = "killer",   name = "Убийца",     sub = "Аимбот, камера, ломка палеток" },
        { id = "esp",      name = "ESP",        sub = "Подсветка игроков и объектов" },
        { id = "visual",   name = "Визуалы",    sub = "Свет, камера, прицел, FPS" },
        { id = "move",     name = "Движение",   sub = "Передвижение и телепорт" },
        { id = "auto",     name = "Автоматика", sub = "Анти-АФК и авто-действия" },
        { id = "misc",     name = "Прочее",     sub = "Оверлеи и утилиты" },
        { id = "settings", name = "Настройки",  sub = "Меню, клавиши, конфиг" },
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
        local isNav = true
        local btn = mk("TextButton", {
                Size = UDim2.new(1, -6, 0, 38),
                BackgroundColor3 = TH.side, Text = "",
                AutoButtonColor = false, LayoutOrder = ti, ZIndex = 14,
        }, navList)
        corner(btn, 10)
        local dot = mk("Frame", {
                Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 14, 0.5, -4),
                BackgroundColor3 = TH.faint, BorderSizePixel = 0, ZIndex = 15,
        }, btn)
        corner(dot, 4)
        local nameLbl = mk("TextLabel", {
                Size = UDim2.new(1, -40, 1, 0), Position = UDim2.new(0, 32, 0, 0),
                BackgroundTransparency = 1, Text = t.name,
                TextColor3 = TH.dim, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 15,
        }, btn)
        navBtns[t.id] = { btn = btn, dot = dot, lbl = nameLbl }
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
                        nav.btn.BackgroundColor3 = on and TH.card or TH.side
                end
        end
        for _, t in ipairs(TABS) do
                if t.id == id then
                        titleLbl.Text = t.name
                        subLbl.Text = t.sub
                end
        end
        closePopup()
end

--────────────────────── Применение акцента ───────────────────────────
local accentRefs = {}
local function regAccent(obj, prop)
        table.insert(accentRefs, { o = obj, p = prop })
        pcall(function() obj[prop] = S.uiAccent end)
end
local function applyAccent(c)
        S.uiAccent = c
        TH.accent = c
        for _, r in ipairs(accentRefs) do
                pcall(function() r.o[r.p] = c end)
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

local function rowBase(page, h, order)
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, h),
                BackgroundColor3 = TH.card, BorderSizePixel = 0,
                LayoutOrder = order or 0,
        }, page)
        corner(row, 12)
        return row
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
        mk("Frame", {
                Size = UDim2.new(0, 8, 0, 8), Position = UDim2.new(0, 4, 0.5, -4),
                BackgroundColor3 = TH.accent, BorderSizePixel = 0, ZIndex = 13,
        }, row).Name = "Dot"
        local lbl = mk("TextLabel", {
                Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 20, 0, 0),
                BackgroundTransparency = 1, Text = string.upper(text),
                TextColor3 = TH.dim, Font = FB, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        table.insert(accentRefs, { o = row:FindFirstChild("Dot"), p = "BackgroundColor3" })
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

local function toggleRow(page, name, desc, key, applyFn)
        orderSeq = orderSeq + 1
        local row = mk("TextButton", {
                Size = UDim2.new(1, 0, 0, desc and 52 or 44),
                BackgroundColor3 = TH.card, Text = "", AutoButtonColor = false,
                LayoutOrder = orderSeq,
        }, page)
        corner(row, 12)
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
                Position = UDim2.new(1, -14, 0.5, 0),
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
                TweenService:Create(knob, TweenInfo.new(S.animOn and 0.18 or 0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Position = UDim2.new(0, tx, 0.5, -9),
                }):Play()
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

local function sliderRow(page, name, key, minv, maxv, applyFn, fmt, suffix)
        orderSeq = orderSeq + 1
        local row = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 58), BackgroundColor3 = TH.card,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 12)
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
                Size = UDim2.new(1, -28, 0, 10), Position = UDim2.new(0, 14, 0, 36),
                BackgroundColor3 = TH.bg2, BorderSizePixel = 0, ZIndex = 13,
        }, row)
        corner(track, 5)
        local fill = mk("Frame", {
                Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = TH.accent,
                BorderSizePixel = 0, ZIndex = 14,
        }, track)
        corner(fill, 5)
        regAccent(fill, "BackgroundColor3")
        local function fmtVal(v)
                if fmt then return fmt(v) end
                local s = tostring(math.floor(v * 10 + 0.5) / 10)
                if suffix then s = s .. suffix end
                return s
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
                Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = TH.card,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 12)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local btn = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 30),
                BackgroundColor3 = TH.bg2, Text = "",
                TextColor3 = TH.text, Font = F, TextSize = 12,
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
                BackgroundTransparency = 1, Text = ">",
                TextColor3 = TH.faint, Font = FB, TextSize = 12, ZIndex = 14,
        }, btn)
        btn.MouseButton1Click:Connect(function()
                openListPopup(btn, options, S[key], function(opt)
                        S[key] = opt
                        curLbl.Text = tostring(opt)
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
                Size = UDim2.new(1, 0, 0, 38), BackgroundColor3 = col,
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
                Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = TH.card,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 12)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local sw = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 30),
                BackgroundColor3 = S[key], Text = "", AutoButtonColor = false, ZIndex = 13,
        }, row)
        corner(sw, 8)
        stroke(sw, TH.line, 1, 0.3)
        sw.MouseButton1Click:Connect(function()
                openColorPopup(sw, function() return S[key] end, function(c)
                        S[key] = c
                        sw.BackgroundColor3 = c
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
                Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = TH.card,
                BorderSizePixel = 0, LayoutOrder = orderSeq,
        }, page)
        corner(row, 12)
        mk("TextLabel", {
                Size = UDim2.new(1, -180, 1, 0), Position = UDim2.new(0, 14, 0, 0),
                BackgroundTransparency = 1, Text = name,
                TextColor3 = TH.text, Font = FM, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 13,
        }, row)
        local btn = mk("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.new(0, 158, 0, 30),
                BackgroundColor3 = TH.bg2, Text = tostring(S[key].Name or S[key]),
                TextColor3 = TH.text, Font = F, TextSize = 12,
                AutoButtonColor = true, ZIndex = 13,
        }, row)
        corner(btn, 8)
        stroke(btn, TH.line, 1, 0.4)
        btn.MouseButton1Click:Connect(function()
                openKeyPopup(btn, function(kc)
                        S[key] = kc
                        btn.Text = kc.Name
                        if applyFn then
                                task.spawn(function() pcall(applyFn, kc) end)
                        end
                end)
        end)
        return row
end

--══════════════════════ ДВИЖОК ФУНКЦИЙ ═══════════════════════════════

local E = {}
E.time = 0
E.lastEsp = 0
E.lastScan = 0
E.lastStats = 0
E.lastRainbow = 0
E.espObjs = {}
E.objObjs = {}
E.tracers = {}
E.fx = {}
E.crossParts = {}
E.orig = {}
E.tpOptions = { "Спавн" }
local mouse = nil
pcall(function() mouse = lp:GetMouse() end)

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
                end
                return nil
        end)
        if ok and res then return res end
        return nil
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
                local kids = {}
                pcall(function()
                        for _, c in ipairs(Lighting:GetChildren()) do
                                if c:IsA("Atmosphere") then
                                        table.insert(kids, c)
                                end
                        end
                end)
                for _, a in ipairs(kids) do
                        if E.orig.atmo == nil then E.orig.atmo = {} end
                        table.insert(E.orig.atmo, a)
                        pcall(function() a.Enabled = false end)
                end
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
                addFx("SunRaysEffect", { Intensity = 0.18, Spread = 1 }, "RK_SunRays")
        else
                E.removeFx("RK_SunRays")
        end
end

function E.applyBloom(on)
        if on then
                local b = addFx("BloomEffect", { Intensity = S.bloomInt / 100 * 1.6, Size = 24, Threshold = 0.92 }, "RK_Bloom")
                return b
        else
                E.removeFx("RK_Bloom")
        end
end

function E.applyBloomInt()
        for _, f in ipairs(E.fx) do
                if f.name == "RK_Bloom" then
                        pcall(function() f.inst.Intensity = S.bloomInt / 100 * 1.6 end)
                end
        end
end

function E.applySaturation()
        if S.saturation == 50 then
                E.removeFx("RK_CC")
                return
        end
        local cc = nil
        for _, f in ipairs(E.fx) do
                if f.name == "RK_CC" then cc = f.inst end
        end
        if not cc then
                cc = addFx("ColorCorrectionEffect", { Saturation = 0 }, "RK_CC")
        end
        pcall(function() cc.Saturation = (S.saturation - 50) / 50 * 0.9 end)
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
        bar(cs, 2, -gap - cs, -1)
        bar(cs, 2, gap, -1)
        bar(2, cs, -1, -gap - cs)
        bar(2, cs, -1, gap)
        bar(2, 2, -1, -1)
end

function E.applyAimCircle()
        local ring = E.aimRing
        if not S.aimCircle then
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

local fpsFrames = 0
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

--──────────────────────────── ESP ────────────────────────────────────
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
        local bb = mk("BillboardGui", {
                Name = "RK_BB",
                Adornee = head,
                Size = UDim2.new(0, 150, 0, 44),
                StudsOffset = Vector3.new(0, 3.4, 0),
                AlwaysOnTop = true,
                MaxDistance = 10000,
        }, ch)
        local inner = mk("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
        }, bb)
        local nameL = mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, 16), Position = UDim2.new(0, 0, 0, 0),
                BackgroundTransparency = 1, Text = "",
                TextColor3 = color, Font = FB, TextSize = 13,
                TextStrokeTransparency = 0.4,
                TextXAlignment = Enum.TextXAlignment.Center,
        }, inner)
        local barBg = mk("Frame", {
                Size = UDim2.new(1, -20, 0, 4), Position = UDim2.new(0, 10, 0, 19),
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
                Size = UDim2.new(1, 0, 0, 14), Position = UDim2.new(0, 0, 0, 25),
                BackgroundTransparency = 1, Text = "",
                TextColor3 = TH.white, Font = F, TextSize = 11,
                TextStrokeTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
        }, inner)
        return {
                bb = bb,
                name = nameL,
                barBg = barBg,
                bar = barFill,
                dist = distL,
        }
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
        local enabled = false
        local color = nil
        if role == "killer" and S.espKiller then
                enabled = true
                color = S.espColKiller
        elseif role == "survivor" and S.espSurv then
                enabled = true
                color = S.espColSurv
        end
        if not enabled then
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
                if S.espNames or S.espDist or S.espHealth then
                        bb = makeBillboard(ch, color)
                end
                rec = { hl = hl, bb = bb, role = role }
                E.espObjs[pl] = rec
        end
        if rec.hl then
                pcall(function()
                        rec.hl.FillColor = color
                        rec.hl.OutlineColor = color
                        rec.hl.FillTransparency = (S.espStyle == "Контур") and 1 or 0.55
                end)
        end
        if rec.bb then
                local hum = ch:FindFirstChildOfClass("Humanoid")
                local d = (root.Position - camera.CFrame.Position).Magnitude
                local hide = d > S.espMaxDist
                pcall(function() rec.bb.Enabled = not hide end)
                if rec.bb.Enabled then
                        local nm = pl.DisplayName
                        if S.espNames then rec.name.Text = nm else rec.name.Text = "" end
                        if S.espDist then
                                rec.dist.Text = tostring(math.floor(d)) .. " м"
                        else
                                rec.dist.Text = ""
                        end
                        rec.barBg.Visible = S.espHealth and hum ~= nil
                        if hum then
                                local rel = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                                rec.bar.Size = UDim2.new(rel, 0, 1, 0)
                                rec.bar.BackgroundColor3 = TH.accent
                                if rel < 0.35 then rec.bar.BackgroundColor3 = TH.danger end
                        end
                end
        end
        -- трейсер
        if S.espTracers and Drawing then
                local headPos = root.Position
                local sp, on = camera:WorldToViewportPoint(headPos)
                local tr = E.tracers[pl]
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
                                pcall(function()
                                        tr.From = Vector2.new(vp.X / 2, vp.Y)
                                        tr.To = Vector2.new(sp.X, sp.Y)
                                        tr.Color = color
                                        tr.Visible = true
                                end)
                        end
                else
                        if tr then pcall(function() tr.Visible = false end) end
                end
        else
                local tr2 = E.tracers[pl]
                if tr2 then pcall(function() tr2.Visible = false end) end
        end
end

function E.espTick()
        if not S.espMaster then
                if E.espDirty then E.espClear() end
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
end

local OBJ_RULES = {
        { key = "espGen",    match = { "generator", "генератор" }, color = nil, max = 40 },
        { key = "espHatch",  match = { "hatch", "люк" },           color = nil, max = 10 },
        { key = "espPallet", match = { "pallet", "палет" },        color = nil, max = 80 },
}

local function matchName(n, list)
        local ln = string.lower(n)
        for _, m in ipairs(list) do
                if string.find(ln, m, 1, true) then return true end
        end
        return false
end

function E.scanObjs()
        if not S.espMaster then return end
        local rules = {}
        for _, r in ipairs(OBJ_RULES) do
                if S[r.key] then
                        local rr = {}
                        rr.match = r.match
                        rr.max = r.max
                        if r.key == "espGen" then rr.color = S.espColGen end
                        if r.key == "espHatch" then rr.color = S.espColGen end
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
                                                Size = UDim2.new(0, 120, 0, 18),
                                                StudsOffset = Vector3.new(0, 2.6, 0),
                                                AlwaysOnTop = true,
                                        }, m)
                                        mk("TextLabel", {
                                                Size = UDim2.new(1, 0, 1, 0),
                                                BackgroundTransparency = 1,
                                                Text = m.Name,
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

--──────────────────────────── Аимбот ─────────────────────────────────
local aimOptions = { "Все игроки", "Выжившие", "Убийцы" }

local function aimTargetOk(role)
        if S.aimTarget == "Все игроки" then return true end
        if S.aimTarget == "Выжившие" then return role == "survivor" end
        if S.aimTarget == "Убийцы" then return role == "killer" end
        return true
end

function E.aimTick()
        if not S.aimbot or not alive() then return end
        local myCh = getChar()
        if not myCh then return end
        local mloc = nil
        pcall(function() mloc = UserInputService:GetMouseLocation() end)
        if not mloc then return end
        local partName = "Head"
        if S.aimPart == "Торс" then partName = "Torso" end
        if S.aimPart == "Корень" then partName = "HumanoidRootPart" end
        local bestPart = nil
        local bestD = S.aimFov
        for _, pl in ipairs(Players:GetPlayers()) do
                if pl ~= lp then
                        local role = roleOf(pl)
                        if role == nil then role = "survivor" end
                        if aimTargetOk(role) then
                                local ch = pl.Character
                                if ch then
                                        local hum = ch:FindFirstChildOfClass("Humanoid")
                                        if hum and hum.Health > 0 then
                                                local part = ch:FindFirstChild(partName) or ch.PrimaryPart
                                                if part then
                                                        local oksp, sp, on = pcall(function()
                                                                return camera:WorldToViewportPoint(part.Position)
                                                        end)
                                                        if oksp and on then
                                                                local d = math.sqrt((sp.X - mloc.X) * (sp.X - mloc.X) + (sp.Y - mloc.Y) * (sp.Y - mloc.Y))
                                                                if d < bestD then
                                                                        local blocked = false
                                                                        if S.aimWallCheck then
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
                                                                                bestD = d
                                                                                bestPart = part
                                                                        end
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                end
        end
        if bestPart then
                pcall(function()
                        local targetCF = CFrame.new(camera.CFrame.Position, bestPart.Position)
                        local alpha = math.clamp(1 - S.aimSmooth * 0.09, 0.06, 1)
                        camera.CFrame = camera.CFrame:Lerp(targetCF, alpha)
                end)
        end
end

--────────────────────── Движение и персонаж ──────────────────────────
function E.applyInfJumpConn()
        -- создаётся один раз при старте (ниже, в запуске движка)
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
        if not char or not hum then return end
        -- скорость ходьбы
        if S.walkSpeedOn then
                pcall(function()
                        if E.orig.walk == nil then E.orig.walk = hum.WalkSpeed end
                        if hum.WalkSpeed ~= S.walkSpeed then hum.WalkSpeed = S.walkSpeed end
                end)
        elseif E.orig.walk ~= nil then
                pcall(function() hum.WalkSpeed = E.orig.walk end)
                E.orig.walk = nil
        end
        -- сила прыжка
        if S.jumpPowerOn then
                pcall(function()
                        if E.orig.jump == nil then
                                E.orig.jump = hum.JumpPower
                                hum.UseJumpPower = true
                        end
                        if hum.JumpPower ~= S.jumpPower then hum.JumpPower = S.jumpPower end
                end)
        elseif E.orig.jump ~= nil then
                pcall(function() hum.JumpPower = E.orig.jump end)
                E.orig.jump = nil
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
        -- радуга
        if S.rainbowChar and E.time - E.lastRainbow > 0.12 then
                E.lastRainbow = E.time
                pcall(function()
                        local hue = (E.time * 0.35) % 1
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

function E.doConfigSave()
        local data = {}
        for k, v in pairs(S) do
                local tv = type(v)
                if tv == "boolean" or tv == "number" or tv == "string" then
                        data[k] = v
                elseif tv == "table" and tostring(v):find("Color3") then
                        pcall(function() data[k] = { r = v.R, g = v.G, b = v.B } end)
                end
        end
        local ok = pcall(function()
                if type(writefile) ~= "function" then error("нет writefile") end
                writefile("RockUI3_Config.json", HttpService:JSONEncode(data))
        end)
        if ok then
                E2.toast("Конфиг", "Сохранён в RockUI3_Config.json", "success", 3)
        else
                E2.toast("Конфиг", "Не удалось сохранить (нет writefile)", "warn", 3)
        end
end

function E.doConfigLoad()
        local ok = pcall(function()
                if type(readfile) ~= "function" then error("нет readfile") end
                if type(isfile) == "function" and not isfile("RockUI3_Config.json") then error("файла нет") end
                local raw = readfile("RockUI3_Config.json")
                local data = HttpService:JSONDecode(raw)
                for k, v in pairs(data) do
                        if type(v) == "table" and v.r and v.g and v.b then
                                S[k] = Color3.new(v.r, v.g, v.b)
                        else
                                S[k] = v
                        end
                end
        end)
        if ok then
                E2.toast("Конфиг", "Загружен. Открой настройки заново", "success", 3)
                if E.applyLoaded then pcall(E.applyLoaded) end
        else
                E2.toast("Конфиг", "Конфиг не найден или повреждён", "warn", 3)
        end
end

--────────────────────── Разовые подключения ──────────────────────────
function E.startEngine()
        E.conns = {}
        local function conn(sig, fn)
                local ok, c = pcall(function() return sig:Connect(fn) end)
                if ok and c then table.insert(E.conns, c) end
                return c
        end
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
        end)
        -- кадр рендера: аимбот
        conn(RunService.RenderStepped, function()
                if E.killed then return end
                pcall(E.aimTick)
        end)
        E.started = true
end

function E.stopEngine()
        E.killed = true
        if E.conns then
                for _, c in ipairs(E.conns) do
                        pcall(function() c:Disconnect() end)
                end
                E.conns = nil
        end
        pcall(E.espClear)
end

-- повторное применение всех активных фич (после загрузки конфига)
function E.applyLoaded()
        pcall(E.applyFullbright, S.fullbright)
        pcall(E.applyNoFog, S.noFog)
        pcall(E.applyNoDof, S.noDof)
        pcall(E.applyTime, S.timeOfDay)
        pcall(E.applySunRays, S.sunRays)
        pcall(E.applyBloom, S.bloomOn)
        pcall(E.applyBloomInt)
        pcall(E.applySaturation)
        pcall(E.applyRtx, S.rtxBoost)
        pcall(E.applyPerf, S.perfMode)
        pcall(E.applyFpsCap)
        pcall(E.applyCross)
        pcall(E.applyAimCircle)
        pcall(E.applyOverlay)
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
        local card = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 132),
                BackgroundColor3 = TH.card, BorderSizePixel = 0,
                LayoutOrder = 0,
        }, pg)
        corner(card, 12)
        mk("Frame", {
                Size = UDim2.new(0, 4, 1, -20), Position = UDim2.new(0, 12, 0, 10),
                BackgroundColor3 = TH.accent, BorderSizePixel = 0,
        }, card)
        mk("TextLabel", {
                Size = UDim2.new(1, -40, 0, 20), Position = UDim2.new(0, 28, 0, 12),
                BackgroundTransparency = 1,
                Text = "Привет, " .. tostring(lp.DisplayName) .. "!",
                TextColor3 = TH.text, Font = FB, TextSize = 15,
                TextXAlignment = Enum.TextXAlignment.Left,
        }, card)
        mk("TextLabel", {
                Size = UDim2.new(1, -40, 1, -44), Position = UDim2.new(0, 28, 0, 36),
                BackgroundTransparency = 1,
                Text = "Исполнитель: " .. execName
                        .. "\nИгроков на сервере: " .. tostring(#Players:GetPlayers())
                        .. "\nID места: " .. tostring(game.PlaceId)
                        .. "\nВсе функции работают из вкладок слева.",
                TextColor3 = TH.dim, Font = F, TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                LineHeight = 1.25,
        }, card)

        sectionHeader(pg, "Быстрые функции")
        toggleRow(pg, "ESP подсветка", "Игроки и объекты видны сквозь стены", "espMaster", espMasterApply)
        toggleRow(pg, "Фуллбрайт", "Максимальная яркость мира", "fullbright", function(v)
                E.applyFullbright(v)
        end)
        toggleRow(pg, "Ноклип", "Проход сквозь стены", "noclip", function(v)
                if v then E2.toast("Ноклип", "Включён — стены больше не мешают", "success", 2) end
        end)
        toggleRow(pg, "Полёт", "Свободный полёт (Space вверх, C вниз)", "fly", function(v)
                if v then E2.toast("Полёт", "Включён. WASD — движение", "success", 2) end
        end)

        sectionHeader(pg, "Действия")
        buttonRow(pg, "Перезайти на сервер", function()
                E.doRejoin()
        end, "accent")
        buttonRow(pg, "Список активных анимаций", function()
                E.doListAnims()
        end)
        noteRow(pg, "Открыть/скрыть меню: RightShift или Ctrl+K")
end

--─────────────────────────── Выживший ───────────────────────────────
do
        local pg = pages.surv
        sectionHeader(pg, "Персонаж")
        toggleRow(pg, "Своя скорость ходьбы", "Перебивает скорость игры", "walkSpeedOn", function(v)
                if v then E2.toast("Скорость", "Активна: " .. tostring(math.floor(S.walkSpeed)), "success", 2) end
        end)
        sliderRow(pg, "Скорость ходьбы", "walkSpeed", 4, 100, nil, nil, " сп")
        toggleRow(pg, "Своя сила прыжка", "Выше стандартного прыжка", "jumpPowerOn", nil)
        sliderRow(pg, "Сила прыжка", "jumpPower", 20, 250, nil, nil, "")
        toggleRow(pg, "Бесконечный прыжок", "Прыжок в воздухе без ограничений", "infJump", nil)
        toggleRow(pg, "Ноклип", "Проход сквозь стены и объекты", "noclip", function(v)
                if v then E2.toast("Ноклип", "Включён", "success", 2) end
        end)
        toggleRow(pg, "Полёт", "WASD + Space вверх / C вниз", "fly", function(v)
                if v then E2.toast("Полёт", "Включён", "success", 2) end
        end)
        sliderRow(pg, "Скорость полёта", "flySpeed", 10, 150, nil, nil, "")
        toggleRow(pg, "Автопрыжок", "Сам прыгает перед препятствием", "autoJump", nil)

        sectionHeader(pg, "Здоровье")
        buttonRow(pg, "Мгновенное лечение", function()
                E.doHeal()
        end, "accent")
        noteRow(pg, "Восстанавливает Humanoid.Health локально")

        sectionHeader(pg, "Внешний вид")
        toggleRow(pg, "Радуга персонажа", "Персонаж переливается цветами", "rainbowChar", nil)
        toggleRow(pg, "Локальная невидимость", "Ты прозрачен только на твоём экране", "ghostMode", nil)
end

--─────────────────────────── Убийца ─────────────────────────────────
do
        local pg = pages.killer
        sectionHeader(pg, "Аимбот")
        toggleRow(pg, "Аимбот", "Камера доводится до цели в круге", "aimbot", function(v)
                if v then E2.toast("Аимбот", "Включён. Радиус: " .. tostring(S.aimFov) .. " px", "success", 2) end
        end)
        dropdownRow(pg, "Часть тела", { "Голова", "Торс", "Корень" }, "aimPart", nil)
        dropdownRow(pg, "Кого атаковать", aimOptions, "aimTarget", nil)
        sliderRow(pg, "Плавность наводки", "aimSmooth", 1, 10, nil, nil, "")
        sliderRow(pg, "Радиус FOV, px", "aimFov", 20, 400, function()
                E.applyAimCircle()
        end, nil, "")
        toggleRow(pg, "Проверка стен", "Не наводится через препятствия", "aimWallCheck", nil)
        toggleRow(pg, "Показывать круг FOV", "Виден радиус наводки", "aimCircle", function()
                E.applyAimCircle()
        end)
        colorRow(pg, "Цвет круга", "aimCircleColor", function()
                E.applyAimCircle()
        end)

        sectionHeader(pg, "Камера")
        toggleRow(pg, "Вид от 3-го лица", "Камера за спиной, даже если игра запрещает", "camThird", function(v)
                if v then E2.toast("Камера", "Вид от 3-го лица включён", "success", 2) end
        end)
        sliderRow(pg, "Дистанция камеры", "camDist", 6, 40, nil, nil, " м")

        sectionHeader(pg, "Палетки")
        toggleRow(pg, "Мгновенная ломка палеток", "Убирает палетки рядом с тобой (локально)", "instantBreak", function(v)
                if v then E2.toast("Ломка палеток", "Включена — радиус " .. tostring(S.breakRadius) .. " м", "success", 2) end
        end)
        sliderRow(pg, "Радиус ломки", "breakRadius", 8, 64, nil, nil, " м")
        noteRow(pg, "Ломка видна только тебе — это локальная уборка моделей")
end

--──────────────────────────── ESP ───────────────────────────────────
do
        local pg = pages.esp
        sectionHeader(pg, "Мастер")
        toggleRow(pg, "Включить ESP", "Главный выключатель подсветки", "espMaster", espMasterApply)

        sectionHeader(pg, "Игроки")
        toggleRow(pg, "Подсвечивать убийц", "Красный контур убийц", "espKiller", espFlagApply)
        toggleRow(pg, "Подсвечивать выживших", "Синий контур выживших", "espSurv", espFlagApply)
        dropdownRow(pg, "Стиль подсветки", { "Контур", "Заливка" }, "espStyle", espFlagApply)
        toggleRow(pg, "Имена", "Ник над персонажем", "espNames", espFlagApply)
        toggleRow(pg, "Дистанция", "Метры до игрока", "espDist", espFlagApply)
        toggleRow(pg, "Полоска здоровья", "Здоровье над персонажем", "espHealth", espFlagApply)
        toggleRow(pg, "Трейсеры", "Линии от низа экрана к игрокам", "espTracers", espFlagApply)
        sliderRow(pg, "Макс. дистанция ESP", "espMaxDist", 50, 2000, espFlagApply, nil, " м")

        sectionHeader(pg, "Объекты мира")
        toggleRow(pg, "Генераторы", "Подсветка генераторов", "espGen", espFlagApply)
        toggleRow(pg, "Люк", "Подсветка выхода", "espHatch", espFlagApply)
        toggleRow(pg, "Палетки", "Подсветка палеток", "espPallet", espFlagApply)

        sectionHeader(pg, "Цвета")
        colorRow(pg, "Цвет убийц", "espColKiller", espFlagApply)
        colorRow(pg, "Цвет выживших", "espColSurv", espFlagApply)
        colorRow(pg, "Цвет генераторов", "espColGen", espFlagApply)
        colorRow(pg, "Цвет палеток", "espColPallet", espFlagApply)
        noteRow(pg, "Ищем объекты по именам моделей (generator, hatch, pallet)")
end

--─────────────────────────── Визуалы ────────────────────────────────
do
        local pg = pages.visual
        sectionHeader(pg, "Свет и мир")
        toggleRow(pg, "Фуллбрайт", "Яркий мир без темноты", "fullbright", function(v)
                E.applyFullbright(v)
        end)
        toggleRow(pg, "Убрать туман", "Видно далеко", "noFog", function(v)
                E.applyNoFog(v)
        end)
        toggleRow(pg, "Убрать размытие (DOF)", "Отключает глубину резкости", "noDof", function(v)
                E.applyNoDof(v)
        end)
        dropdownRow(pg, "Время суток", { "Из игры", "Утро", "День", "Закат", "Ночь" }, "timeOfDay", function(v)
                E.applyTime(v)
        end)

        sectionHeader(pg, "Камера")
        sliderRow(pg, "FOV камеры", "camFov", 60, 120, nil, nil, "")
        toggleRow(pg, "Бесконечный зум", "Отдаляй камеру сколько хочешь", "infZoom", nil)

        sectionHeader(pg, "Эффекты")
        toggleRow(pg, "Солнечные лучи", "God rays от солнца", "sunRays", function(v)
                E.applySunRays(v)
        end)
        toggleRow(pg, "Свечение (Bloom)", "Мягкое свечение ярких мест", "bloomOn", function(v)
                E.applyBloom(v)
        end)
        sliderRow(pg, "Интенсивность свечения", "bloomInt", 0, 100, function()
                E.applyBloomInt()
        end, nil, " %")
        sliderRow(pg, "Насыщенность", "saturation", 0, 100, function()
                E.applySaturation()
        end, nil, " %")
        toggleRow(pg, "RTX-бустер", "Контраст + свечение + лучи", "rtxBoost", function(v)
                E.applyRtx(v)
        end)
        toggleRow(pg, "FPS Boost", "Упрощает графику ради FPS", "perfMode", function(v)
                E.applyPerf(v)
        end)
        sliderRow(pg, "Лимит FPS", "fpsCap", 0, 240, function()
                E.applyFpsCap()
        end, function(v)
                if v == 0 then return "выкл" end
                return tostring(math.floor(v))
        end)

        sectionHeader(pg, "Прицел")
        toggleRow(pg, "Свой прицел", "Кастомный прицел в центре", "crossOn", function()
                E.applyCross()
        end)
        sliderRow(pg, "Длина прицела", "crossSize", 2, 24, function()
                E.applyCross()
        end, nil, " px")
        sliderRow(pg, "Отступ прицела", "crossGap", 0, 20, function()
                E.applyCross()
        end, nil, " px")
        colorRow(pg, "Цвет прицела", "crossColor", function()
                E.applyCross()
        end)
end

--─────────────────────────── Движение ───────────────────────────────
do
        local pg = pages.move
        sectionHeader(pg, "Телепорт")
        dropdownRow(pg, "К кому телепортироваться", E.tpOptions, "tpTarget", nil)
        buttonRow(pg, "Телепортироваться", function()
                E.doTpPlayer(S.tpTarget)
        end, "accent")
        noteRow(pg, "Список игроков обновляется автоматически")
        toggleRow(pg, "Клик-ТП", "Ctrl + клик мышью — мгновенный телепорт", "clickTP", function(v)
                if v then E2.toast("Клик-ТП", "Ctrl+ЛКМ по миру = телепорт", "success", 3) end
        end)

        sectionHeader(pg, "Быстрое передвижение")
        toggleRow(pg, "Ноклип", "Проход сквозь стены", "noclip", function(v)
                if v then E2.toast("Ноклип", "Включён", "success", 2) end
        end)
        toggleRow(pg, "Полёт", "WASD + Space/C", "fly", function(v)
                if v then E2.toast("Полёт", "Включён", "success", 2) end
        end)
        sliderRow(pg, "Скорость полёта", "flySpeed", 10, 150, nil, nil, "")
        toggleRow(pg, "Своя скорость ходьбы", "", "walkSpeedOn", function(v)
                if v then E2.toast("Скорость", "Активна", "success", 2) end
        end)
        sliderRow(pg, "Скорость ходьбы", "walkSpeed", 4, 100, nil, nil, " сп")
end

--─────────────────────────── Автоматика ─────────────────────────────
do
        local pg = pages.auto
        sectionHeader(pg, "Анти-выход")
        toggleRow(pg, "Анти-АФК", "Не выкинет за простой (20 мин)", "antiAfk", function(v)
                if v then E2.toast("Анти-АФК", "Включён", "success", 2) end
        end)
        buttonRow(pg, "Перезайти на сервер", function()
                E.doRejoin()
        end)

        sectionHeader(pg, "Авто-действия")
        toggleRow(pg, "Автопрыжок", "Автоматический прыжок у препятствий", "autoJump", nil)
        toggleRow(pg, "Бесконечный прыжок", "Прыгай в воздухе сколько нужно", "infJump", nil)
        toggleRow(pg, "Мгновенная ломка палеток", "Палетки исчезают рядом (локально)", "instantBreak", function(v)
                if v then E2.toast("Ломка палеток", "Включена", "success", 2) end
        end)
        sliderRow(pg, "Радиус ломки", "breakRadius", 8, 64, nil, nil, " м")
end

--──────────────────────────── Прочее ────────────────────────────────
do
        local pg = pages.misc
        sectionHeader(pg, "Оверлей на экране")
        toggleRow(pg, "Показывать FPS", "Счётчик кадров сверху слева", "fpsShow", function()
                E.applyOverlay()
        end)
        toggleRow(pg, "Показывать пинг", "Задержка сети сверху слева", "pingShow", function()
                E.applyOverlay()
        end)

        sectionHeader(pg, "Утилиты")
        toggleRow(pg, "Клик-ТП", "Ctrl+ЛКМ — телепорт", "clickTP", nil)
        buttonRow(pg, "Список активных анимаций", function()
                E.doListAnims()
        end)
        buttonRow(pg, "Перезайти на сервер", function()
                E.doRejoin()
        end, "accent")
end

--─────────────────────────── Настройки ──────────────────────────────
do
        local pg = pages.settings
        sectionHeader(pg, "Меню")
        keyRow(pg, "Клавиша меню", "menuKey", nil)
        noteRow(pg, "Вторая комбинация: Ctrl+K — работает всегда")

        sectionHeader(pg, "Внешний вид")
        colorRow(pg, "Акцентный цвет меню", "uiAccent", function(c)
                applyAccent(c)
        end)
        toggleRow(pg, "Анимации", "Плавные переходы интерфейса", "animOn", nil)
        toggleRow(pg, "Уведомления", "Тосты о включении функций", "notifyOn", nil)

        sectionHeader(pg, "Конфиг")
        buttonRow(pg, "Сохранить конфиг", function()
                E.doConfigSave()
        end, "accent")
        buttonRow(pg, "Загрузить конфиг", function()
                E.doConfigLoad()
        end)
        noteRow(pg, "Файл: RockUI3_Config.json (нужна поддержка writefile)")

        sectionHeader(pg, "Прочее")
        buttonRow(pg, "Выгрузить меню", function()
                pcall(function()
                        E.stopEngine()
                end)
                pcall(function()
                        E.applyFullbright(false)
                        E.applyNoFog(false)
                        E.applyNoDof(false)
                        E.applySunRays(false)
                        E.applyBloom(false)
                        E.applyRtx(false)
                end)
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
UI.Version = "3.0 Aurora"
UI.Engine = E
UI.State = S
UI.Window = root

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

-- ОКНО ВСЕГДА ПОЯВЛЯЕТСЯ — никакие глобальные переменные его не прячут
root.Visible = true

task.delay(0.8, function()
        E2.toast("RockUI v3 Aurora", "Меню готово. RightShift — скрыть/показать", "success", 4)
end)

return UI
