local NCTHUB = (function()
    local TweenService = game:GetService("TweenService")
    local UserInputService = game:GetService("UserInputService")
    local GuiService = game:GetService("GuiService")
    local RunService = game:GetService("RunService")
    local HttpService = game:GetService("HttpService")
    local PlayersService = game:GetService("Players")
    local TeleportService = game:GetService("TeleportService")
    local MarketplaceService = game:GetService("MarketplaceService")
    local Stats = game:GetService("Stats")
    local LocalPlayer = PlayersService.LocalPlayer
    local function getServerPlayerCounts()
        local current, maximum = 0, 0
        pcall(function()
            current = #PlayersService:GetPlayers()
        end)
        pcall(function()
            maximum = tonumber(PlayersService.MaxPlayers) or 0
        end)
        return tostring(current) .. "/" .. tostring(maximum)
    end
    local Library = {}
    Library.Flags = {}
    Library.Windows = {}
    local function resolveOptions(m, n)
        local o = {}
        if type(m) == "string" then
            o.Name = m
        elseif type(m) == "table" then
            for p, q in pairs(m) do
                o[p] = q
            end
        end
        for p, q in pairs(n or {}) do
            if o[q] == nil and o[p] ~= nil then
                o[q] = o[p]
            end
        end
        if o.Range then
            o.Min = o.Min or o.Range[1]
            o.Max = o.Max or o.Range[2]
        end
        return o
    end
    local function registerElement(n, o, p, q, r)
        p._type = r
        p._frame = q
        p._window = n and n.Window
        p._listeners = p._listeners or {}
        local s = n and n.Window
        local t = o.Name or o.Text or o.Title
        p._searchName = type(t) == "string" and t or ""
        p._searchKey = string.lower(p._searchName)
        if n and n._items then
            table.insert(n._items, p)
        end
        if o.Flag then
            Library.Flags[o.Flag] = p
            if s then
                s:_flagCreated(o.Flag, p)
            end
        end
        p._userVisible = o.Visible ~= false
        function p:IsVisible()
            return p._userVisible
        end
        function p:_isShown()
            return p._userVisible and not p._dependHidden and not (n and n._userVisible == false)
        end
        function p:SetVisible(u)
            u = u and true or false
            if u == p._userVisible or p._destroyed then
                return
            end
            p._userVisible = u
            if not u then
                if p._onHide then
                    p._onHide()
                end
                if p.Open and type(p.SetOpen) == "function" then
                    p:SetOpen(false)
                end
            end
            if q then
                q.Visible = u and not p._dependHidden
            end
            if s then
                s._controlsDirty = true
            end
        end
        if q and not p._userVisible then
            q.Visible = false
        end
        function p:SetDisabled(u)
            Library._setDisabled(p, q, u)
        end
        function p:IsDisabled()
            return p.Disabled == true
        end
        if o.Disabled == true then
            p:SetDisabled(true)
        end
        function p:SetDependsOn(u, v)
            p._dependsOn = u
            p._dependsMode = v or p._dependsMode
            p._dependsMet = nil
            if u == nil then
                Library._applyDepends(p, true)
            elseif s then
                Library._watchDepends(s, p)
            end
        end
        if o.DependsOn ~= nil then
            p._dependsMode = o.DependsMode
            p:SetDependsOn(o.DependsOn)
        end
        function p:SetTooltip(u)
            p._tooltip = u
            if q and s and not p._tooltipBound then
                p._tooltipBound = true
                s:_attachTooltip(p, q)
            end
        end
        function p:GetTooltip()
            return p._tooltip
        end
        if o.Tooltip ~= nil and o.Tooltip ~= false then
            p:SetTooltip(o.Tooltip)
        end
        function p:Destroy()
            if p._destroyed then
                return
            end
            p._destroyed = true
            if s and s._tipOwner == p then
                s:_hideTooltip()
            end
            for u, v in ipairs(p._listeners) do
                v()
            end
            p._listeners = {}
            if n and n._items then
                local u = table.find(n._items, p)
                if u then
                    table.remove(n._items, u)
                end
            end
            if o.Flag and Library.Flags[o.Flag] == p then
                Library.Flags[o.Flag] = nil
            end
            if s then
                s._controlsDirty = true
            end
            if q then
                q:Destroy()
            end
        end
        return p
    end
    Library.Theme = {
        Background = Color3.fromRGB(15, 15, 15),
        Surface = Color3.fromRGB(20, 20, 20),
        Surface2 = Color3.fromRGB(25, 25, 25),
        Surface3 = Color3.fromRGB(50, 50, 50),
        Stroke = Color3.fromRGB(40, 40, 40),
        StrokeHover = Color3.fromRGB(70, 70, 70),
        Accent = Color3.fromRGB(128, 160, 246),
        AccentDark = Color3.fromRGB(12, 12, 12),
        Text = Color3.fromRGB(255, 255, 255),
        Muted = Color3.fromRGB(140, 140, 140),
        Warning = Color3.fromRGB(240, 176, 108),
        Success = Color3.fromRGB(150, 220, 170),
        Error = Color3.fromRGB(240, 120, 120),
    }
    local ThemeKeys = {
        "Accent",
        "AccentDark",
        "Background",
        "Surface",
        "Surface2",
        "Surface3",
        "Stroke",
        "StrokeHover",
        "Text",
        "Muted",
        "Warning",
        "Success",
        "Error",
    }
    local function rgb(p, q, r)
        return Color3.fromRGB(p, q, r)
    end
    local function makeThemePreset(q, r, s, t, u, v, w, x, y, z)
        return {
            Background = rgb(table.unpack(q)),
            Surface = rgb(table.unpack(r)),
            Surface2 = rgb(table.unpack(s)),
            Surface3 = rgb(table.unpack(t)),
            Stroke = rgb(table.unpack(u)),
            StrokeHover = rgb(table.unpack(v)),
            Accent = rgb(table.unpack(w)),
            AccentDark = rgb(table.unpack(x)),
            Text = rgb(table.unpack(y)),
            Muted = rgb(table.unpack(z)),
        }
    end
    Library.ThemePresets = {
        Midnight = makeThemePreset(
            { 15, 18, 26 },
            { 18, 22, 31 },
            { 22, 26, 37 },
            { 37, 44, 60 },
            { 34, 40, 55 },
            { 70, 84, 112 },
            { 128, 160, 246 },
            { 14, 18, 30 },
            { 228, 232, 242 },
            { 116, 126, 148 }
        ),
        Ocean = makeThemePreset(
            { 12, 20, 24 },
            { 15, 24, 29 },
            { 18, 29, 35 },
            { 31, 48, 56 },
            { 29, 44, 52 },
            { 58, 92, 104 },
            { 110, 214, 222 },
            { 10, 24, 28 },
            { 226, 238, 240 },
            { 108, 134, 140 }
        ),
        Rose = makeThemePreset(
            { 22, 15, 18 },
            { 27, 18, 22 },
            { 32, 21, 26 },
            { 48, 34, 40 },
            { 45, 30, 37 },
            { 98, 64, 78 },
            { 246, 160, 186 },
            { 30, 14, 20 },
            { 240, 228, 232 },
            { 138, 112, 120 }
        ),
        Emerald = makeThemePreset(
            { 13, 20, 17 },
            { 16, 24, 20 },
            { 20, 29, 24 },
            { 33, 47, 40 },
            { 30, 44, 37 },
            { 62, 96, 78 },
            { 132, 226, 170 },
            { 12, 26, 18 },
            { 228, 240, 233 },
            { 110, 136, 122 }
        ),
        Amber = makeThemePreset(
            { 22, 18, 13 },
            { 27, 22, 16 },
            { 32, 26, 19 },
            { 49, 41, 31 },
            { 46, 38, 28 },
            { 100, 82, 58 },
            { 246, 196, 120 },
            { 30, 22, 10 },
            { 242, 236, 226 },
            { 140, 126, 106 }
        ),
        Mono = makeThemePreset(
            { 16, 16, 17 },
            { 20, 20, 21 },
            { 25, 25, 26 },
            { 40, 40, 42 },
            { 38, 38, 40 },
            { 84, 84, 88 },
            { 236, 236, 240 },
            { 20, 20, 22 },
            { 234, 234, 236 },
            { 122, 122, 128 }
        ),
        Nebula = makeThemePreset(
            { 14, 12, 28 },
            { 18, 15, 35 },
            { 23, 19, 43 },
            { 39, 32, 68 },
            { 35, 29, 62 },
            { 84, 68, 140 },
            { 199, 125, 255 },
            { 22, 10, 40 },
            { 236, 230, 252 },
            { 124, 114, 160 }
        ),
        Synthwave = makeThemePreset(
            { 20, 12, 30 },
            { 25, 15, 37 },
            { 31, 18, 45 },
            { 52, 30, 72 },
            { 47, 27, 66 },
            { 110, 58, 150 },
            { 255, 94, 198 },
            { 38, 8, 30 },
            { 250, 232, 246 },
            { 150, 118, 160 }
        ),
        Sakura = makeThemePreset(
            { 24, 14, 20 },
            { 29, 17, 24 },
            { 35, 20, 29 },
            { 54, 32, 45 },
            { 50, 29, 41 },
            { 112, 66, 92 },
            { 255, 158, 200 },
            { 36, 12, 24 },
            { 248, 232, 240 },
            { 150, 112, 132 }
        ),
        Velvet = makeThemePreset(
            { 20, 10, 16 },
            { 25, 12, 20 },
            { 31, 15, 25 },
            { 50, 25, 40 },
            { 46, 23, 37 },
            { 104, 52, 82 },
            { 222, 110, 170 },
            { 30, 8, 20 },
            { 244, 228, 238 },
            { 142, 106, 126 }
        ),
        Crimson = makeThemePreset(
            { 18, 10, 12 },
            { 23, 12, 15 },
            { 28, 14, 18 },
            { 46, 24, 29 },
            { 42, 22, 27 },
            { 104, 46, 56 },
            { 244, 74, 94 },
            { 32, 8, 12 },
            { 244, 230, 232 },
            { 142, 106, 112 }
        ),
        Sunset = makeThemePreset(
            { 22, 13, 14 },
            { 27, 16, 17 },
            { 33, 19, 21 },
            { 52, 31, 32 },
            { 48, 28, 30 },
            { 112, 62, 58 },
            { 255, 138, 92 },
            { 34, 14, 8 },
            { 248, 234, 228 },
            { 150, 118, 110 }
        ),
        Gold = makeThemePreset(
            { 14, 13, 11 },
            { 18, 17, 14 },
            { 23, 21, 17 },
            { 38, 35, 28 },
            { 35, 32, 26 },
            { 92, 80, 54 },
            { 232, 196, 122 },
            { 30, 22, 8 },
            { 240, 234, 222 },
            { 136, 126, 106 }
        ),
        Cyber = makeThemePreset(
            { 13, 13, 15 },
            { 17, 17, 19 },
            { 21, 21, 24 },
            { 36, 36, 40 },
            { 33, 33, 37 },
            { 86, 84, 70 },
            { 250, 226, 72 },
            { 30, 26, 4 },
            { 240, 240, 232 },
            { 126, 124, 118 }
        ),
        Toxic = makeThemePreset(
            { 11, 14, 11 },
            { 14, 18, 14 },
            { 18, 23, 18 },
            { 31, 39, 30 },
            { 28, 36, 28 },
            { 74, 98, 60 },
            { 184, 255, 74 },
            { 18, 30, 6 },
            { 232, 242, 228 },
            { 116, 134, 110 }
        ),
        Matcha = makeThemePreset(
            { 16, 19, 14 },
            { 20, 23, 17 },
            { 24, 28, 21 },
            { 40, 46, 34 },
            { 37, 42, 31 },
            { 84, 98, 70 },
            { 176, 214, 140 },
            { 18, 26, 10 },
            { 236, 240, 228 },
            { 128, 136, 116 }
        ),
        Aurora = makeThemePreset(
            { 10, 20, 22 },
            { 12, 25, 27 },
            { 15, 30, 33 },
            { 26, 50, 53 },
            { 24, 45, 48 },
            { 50, 104, 104 },
            { 94, 240, 180 },
            { 6, 30, 22 },
            { 224, 246, 240 },
            { 102, 142, 134 }
        ),
        Frost = makeThemePreset(
            { 13, 17, 23 },
            { 16, 21, 28 },
            { 20, 26, 34 },
            { 34, 43, 56 },
            { 31, 40, 52 },
            { 72, 92, 118 },
            { 164, 214, 255 },
            { 12, 22, 34 },
            { 230, 238, 246 },
            { 114, 128, 146 }
        ),
        Abyss = makeThemePreset(
            { 7, 11, 22 },
            { 9, 14, 28 },
            { 12, 18, 35 },
            { 22, 31, 58 },
            { 20, 28, 52 },
            { 44, 64, 120 },
            { 72, 148, 255 },
            { 6, 14, 34 },
            { 226, 234, 250 },
            { 100, 116, 152 }
        ),
        Halloween = makeThemePreset(
            { 18, 12, 20 },
            { 23, 15, 25 },
            { 28, 18, 30 },
            { 46, 30, 48 },
            { 43, 28, 44 },
            { 104, 62, 40 },
            { 255, 138, 36 },
            { 36, 16, 4 },
            { 246, 234, 224 },
            { 146, 120, 128 }
        ),
        Haunted = makeThemePreset(
            { 14, 12, 20 },
            { 18, 15, 26 },
            { 22, 18, 32 },
            { 38, 31, 54 },
            { 35, 29, 50 },
            { 70, 96, 64 },
            { 156, 255, 110 },
            { 14, 30, 8 },
            { 232, 240, 228 },
            { 120, 116, 140 }
        ),
        Christmas = makeThemePreset(
            { 12, 20, 15 },
            { 15, 25, 19 },
            { 19, 30, 23 },
            { 32, 50, 38 },
            { 30, 46, 35 },
            { 100, 54, 56 },
            { 236, 72, 80 },
            { 34, 8, 10 },
            { 240, 244, 236 },
            { 120, 142, 128 }
        ),
        Valentine = makeThemePreset(
            { 24, 12, 17 },
            { 30, 14, 21 },
            { 36, 17, 25 },
            { 58, 27, 40 },
            { 54, 25, 37 },
            { 130, 56, 84 },
            { 255, 92, 140 },
            { 40, 8, 20 },
            { 252, 232, 240 },
            { 160, 112, 132 }
        ),
        Lunar = makeThemePreset(
            { 22, 10, 10 },
            { 28, 12, 12 },
            { 34, 15, 14 },
            { 54, 24, 22 },
            { 50, 22, 20 },
            { 130, 92, 40 },
            { 246, 196, 84 },
            { 38, 16, 6 },
            { 250, 236, 222 },
            { 160, 120, 108 }
        ),
        Tropical = makeThemePreset(
            { 10, 22, 24 },
            { 12, 27, 30 },
            { 15, 33, 36 },
            { 26, 54, 58 },
            { 24, 50, 54 },
            { 44, 110, 110 },
            { 255, 170, 90 },
            { 36, 18, 6 },
            { 232, 246, 244 },
            { 104, 144, 142 }
        ),
        Dracula = makeThemePreset(
            { 24, 25, 33 },
            { 29, 30, 40 },
            { 34, 36, 47 },
            { 52, 55, 70 },
            { 48, 50, 64 },
            { 98, 114, 164 },
            { 189, 147, 249 },
            { 26, 18, 44 },
            { 246, 246, 238 },
            { 126, 132, 168 }
        ),
        Coffee = makeThemePreset(
            { 20, 16, 13 },
            { 25, 20, 16 },
            { 30, 24, 19 },
            { 48, 39, 31 },
            { 45, 36, 29 },
            { 104, 82, 62 },
            { 214, 170, 124 },
            { 32, 22, 12 },
            { 240, 230, 218 },
            { 142, 124, 108 }
        ),
    }
    Library.ThemeName = "Midnight"
    Library.Assets =
        { Shadow = "rbxassetid://6014261993", Glow = "rbxassetid://8992230677", Logo = "rbxassetid://103859712365480" }
    local ICONS_URL = [[https://raw.githubusercontent.com/Footagesus/Icons/refs/heads/main/lucide/dist/Icons.lua]]
    local iconsCache = nil
    local function loadLucideIcons()
        if iconsCache ~= nil then
            return iconsCache
        end
        local t, u = pcall(function()
            local t = game:HttpGet(ICONS_URL)
            return loadstring(t)()
        end)
        if t and type(u) == "table" then
            iconsCache = u
        else
            iconsCache = false
            warn("[NCT.HUB] lucide icons unavailable: " .. tostring(u))
        end
        return iconsCache
    end
    local FONT_SOURCES = {
        ValleySans = {
            Regular = [[https://raw.githubusercontent.com/HelsinkiTypeStudio/valley-sans/main/fonts/ttf/ValleySans-Regular.ttf]],
            Medium = [[https://raw.githubusercontent.com/HelsinkiTypeStudio/valley-sans/main/fonts/ttf/ValleySans-Medium.ttf]],
            SemiBold = [[https://raw.githubusercontent.com/HelsinkiTypeStudio/valley-sans/main/fonts/ttf/ValleySans-SemiBold.ttf]],
        },
    }
    local FONT_WEIGHTS = {
        Regular = { 400, Enum.FontWeight.Regular },
        Medium = { 500, Enum.FontWeight.Medium },
        SemiBold = { 600, Enum.FontWeight.SemiBold },
        Bold = { 700, Enum.FontWeight.Bold },
    }
    function Library:LoadFont(v)
        v = resolveOptions(v, {})
        if type(writefile) ~= "function" or type(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
            warn([[[NCT.HUB] custom fonts need writefile, isfile and getcustomasset]])
            return false
        end
        local w = v.Name or "CustomFont"
        local x = v.Weights or FONT_SOURCES[w]
        if type(x) ~= "table" then
            warn("[NCT.HUB] no font weights for " .. w)
            return false
        end
        local y = v.Folder or "NCT.HUB_Fonts"
        pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(y) then
                makefolder(y)
            end
        end)
        local z = {}
        for A, B in pairs(x) do
            local C = FONT_WEIGHTS[A]
            if C then
                local D = y .. "/" .. w .. "-" .. A .. ".ttf"
                local E = true
                if not isfile(D) then
                    E = pcall(function()
                        writefile(D, game:HttpGet(B))
                    end)
                end
                if E then
                    table.insert(z, { name = A, weight = C[1], style = "normal", assetId = getcustomasset(D) })
                else
                    warn("[NCT.HUB] could not download " .. A .. " weight of " .. w)
                end
            end
        end
        if #z == 0 then
            return false
        end
        local A = y .. "/" .. w .. ".json"
        local B = pcall(function()
            writefile(A, HttpService:JSONEncode({ name = w, faces = z }))
        end)
        if not B then
            return false
        end
        local C = getcustomasset(A)
        local function D(E, F)
            local G = FONT_WEIGHTS[E]
            if G and x[E] then
                return Font.new(C, G[2])
            end
            return F
        end
        Library.Fonts.Regular = D("Regular", Library.Fonts.Regular)
        Library.Fonts.Medium = D("Medium", D("Regular", Library.Fonts.Medium))
        Library.Fonts.Bold = D("SemiBold", D("Bold", Library.Fonts.Bold))
        return true
    end
    function Library:PreloadIcons()
        return loadLucideIcons() ~= false
    end
    local function resolveAssetId(w)
        if type(w) == "number" then
            return "rbxassetid://" .. string.format("%.0f", w)
        end
        if type(w) == "string" then
            if w:match("^%d+$") then
                return "rbxassetid://" .. w
            end
            if w:find("^rbxassetid://") or w:find("^rbxasset://") or w:find("^rbxthumb://") or w:find("^http") then
                return w
            end
        end
        return nil
    end
    local function resolveIconImage(x)
        if typeof(x) == "table" then
            return resolveAssetId(x.Image) or x.Image, x.RectOffset, x.RectSize, true, x.Tint == true
        end
        local y = resolveAssetId(x)
        if y then
            return y, nil, nil, true, false
        end
        if type(x) ~= "string" then
            return nil
        end
        local z = x:gsub("^lucide:", "")
        if z == "home" then
            z = "house"
        end
        local A = loadLucideIcons()
        if not A then
            return nil
        end
        local B = (A.Icons and A.Icons[z]) or A[z]
        if type(B) == "table" then
            local C = B.Image
            if type(C) == "number" then
                C = "rbxassetid://" .. tostring(C)
            end
            local D = (A.Spritesheets and A.Spritesheets[tostring(C)]) or C
            return D, B.ImageRectPosition, B.ImageRectSize
        elseif type(B) == "string" then
            return B
        end
        warn("[NCT.HUB] unknown lucide icon: " .. z)
        return nil
    end
    local DEFAULT_TAB_ICON = "chevron-right"
    local DEFAULT_FONT_JSON = "rbxasset://fonts/families/BuilderSans.json"
    Library.Fonts = {
        Regular = Font.new(DEFAULT_FONT_JSON, Enum.FontWeight.Regular),
        Medium = Font.new(DEFAULT_FONT_JSON, Enum.FontWeight.Medium),
        Bold = Font.new(DEFAULT_FONT_JSON, Enum.FontWeight.SemiBold),
    }
    local Theme = Library.Theme
    local Assets = Library.Assets
    local LOGO_PNG_BASE64 =
        [[iVBORw0KGgoAAAANSUhEUgAAAQAAAAEACAYAAABccqhmAAAlyElEQVR42u2debRkRX3HP3W732NmYEAGQRZZVJbggiAKQY0mIRoJwd141Ii4L1GPHg1xj9GoMZrFRKMnLsGQ5CQxalATNBAwEXGDIJqIGlwAByFsAgPMvNfdlT+qKq+86eUuVffWvf37ndNnZt6816/vvfX7/vbvT2mtERERWU7J5BaIiAgAiIiICACIiIgIAIiIiAgAiIiICACIiIgIAIiIiAgAiIiICACIiIgIAIiIiAgAiIiICACIiIgIAIiIiHRDhnILForK/V0t+B6R+aK9P3XuayICAK0quv9yB3Qy5fCKhL/3We6+a7nfDdz4JeUD8A8cwHjOYVPAFmB34B7AVmAzsMkC6Ir92sD7t/u7+zOzQDLO/V5dwJtQc76efy9fadQU4PJ/ZmxfLhTMv9fEAz/lfU/+d2WeIXHXOLKvdfs19/dbgVvsn7cBNwK3A3fNuPcD730FDAQAgig93sH35R7AQcCRwGH2z/3t1/cG9gL2AFbl2NSWCbAG3AncBGwHrga+A1wBfBO4UsBAACCU0ucPzWbgAcARwAOBk4CjgLsviOcnM9xTPcVi6zkxsFrw75Dxtgocu5fJfSjvM6hc8lnNSULfCXwbuBj4LHCR9Rr80HUsQCAAUMbSHwD8LHAy8MvA4VN+duwpuZrhgqsIilTke1VLAKALJkiLJlM185OByoZR/nv/CDgP+BhwIbDT8wrEIxAA+CnF95X+IOCxwBOA44FtM5Q9m5HhV5EOV+o3XQdQ+Lq/3+UhMgsITq4APgp8BLhBPAIBgLzirwCPBp4GnJJT+pF3qLIS5b+QitSFG64TK3VqzzsYel7BB4A/94BgMCO/I9JDAMgr/t7AU4EXA8d437eeizvL1v6XDQB04n0Nrjqxm/33duA9wPts7kDCgp4DQF7xDwGeDZyByd47S69bUvpFCcC2LLkq8f0qwUYsPeWzjj0g+CbwcuDz4g30FwD8h7of8FLgJcA+9mtrVukHLcWyOrG4vwgA6ClKplrosqwDqg4IRtYT+D3gOgGB/gCAb/WHwAuA1wL39BR/MKdVlxYUPoTy16kC6IYUs6nfoQuEBg78twNnAn9jvyZdhR0GAB/FHw38Dqacl1f8NpJVugHFTxkAVI3fFet6Rl5Y8AbgbZ5hmIjKdwcAfKu/L/AW4EVsJPayOW2zKQCAbqAMpwv+XyzFTBEA8BR9BfgwJjG8LiFBdwDAf1BPsTHdvS26M6OE1wflD2219RJ6AOR6PVaBCzCJ4qttCDkS1U8XANwD2gb8EXC65+4PE1b60Fa/TBigIiiSKvg9uoH8QhGPSC8ICa4GnoWpEggIJAgAylr+EaZr72zgaOu6+e29KsEOuTL/ryr0C+gF4U4Ma6oaSP7VUex5Xo+aAgKrmBbiM4C/k+RgWoxALkkzshb/Qqv8LsnXpvIXnU3XkYCmrQOqI9/PNrzKVeBvMYlk1yw0EA+gfRCaWOV+B/BbXrdX1pC7r2kuL6AquP96ARNRrHi6TW+raH5BlWhkcuAzBP4eeC6wY5lDgrYBwCn/FsyAx5Mbdvl1Q++nSybryrq9qof9/0VzDKpCJ6PzBi4DngN83XoCetlKhVnLmf4JhnDjc1b5fZdfdUz5mwqTYl2LmvI72r5HscKqoT1rxwH/BryQjenQoQBAc2W+AzGEDw+fkeXvMoFoyPdRDbvqqueEpO4MrmHo3D5gQ4JDrXeQLQtjdhshgHP7Dwb+Gbj/FOVXHYv1VYkwQEX4XKqjihjic6sCz0UvICaZ2JDgOkwO6i+XhXAka0n5DwTObVD5Q2eeq4QnQh3efEVAz8iv6Cnl5zUMB+RHMWXCozySkYF4AGGUX2MSfhcAJ+SUX0WyMG2O4BKRKqzr+wl0Ax5Alc/kvIHbMGQjf+BNFvbOG2gKAJQHAJ8AHhdJ+XXHEla6Ykutrpgr6PviFh2QdMTRkF0DvAw4p488A1nDSb/3dUz5Nf0ZLY4R1vQ11HHndQ2Tq/pH4EMYYtlxn0KCJjwA12TxKuDdDbj9RG6L1QHLcbpCA4xuoCcgJWvc9nVMvHO8HXglhp24FyFBbABwSPqr1oXKb8ZRHYq7iTB6qysokQ48HCQAUOz+jbylMG/DcA2orl9rTABwGf+jgS9jturowMqv6XYjkI4ILqplhdE9zDO4qsCqDQle0PXrzSLHkwPgg8CeXr9/CsovIlLlrLkGoV3A84C/mtFBufQA4Jh83gA8jA0Gnybj/S5smQ29ejylw6h6CgJuN8Eu4OkWBMrSzvc6BHBx/8Mx9X6mZE1Vh7Plfemga0LZ++6lObKR9wCv6OJUYWgAcNZnK/A1zPLNUYCxXk2aIcIiqm29hLX4ZQMBRzv2NAzXQKf6BDLiJP7eZZV/LcDvaDIJNs8NV9L2G32BaJtTlqrGmRkDf4pZTDPp0iBRFsH1f6RNkKwHcP11i/H4vDhdSW//QuYk3WFvRpX4f5fvurs1fLpLZyNUCODflIuBEwsCQAxa66rvoRDOgTaZfVJMVOoS59dxCfwihni0E6FARljX/4lW+Ucllb8rWftlVF4Vwavqelgzr0P0zC6BfwgPwB2SzcB/2Nh/Xr90Gwky3YA1KMoLmAe4OvGzCjAmOy2sCdHY05XKgFqwJ7HsGdGYSdfLuuAFDAPW/J8PHGld/+GCh68T5JYLMc6qp0yVaW9T8TBxS7jufdZsSUIZHbCF2VUEnmkBoPcegLtxWzHrmQ9ekAXVidXRdQSLNfaYZ/Ne0A7gfzDz5dcBtwJ32K/vwuy3v8O+x8h7+WHWyPsdbjPuuv1T5eba8+CXAZust7YVk7g6EjgGONx+zQeDumFiV1uEVUmvL58HuBpDdnN76uXgYYDM/wj4deCQGYm/Ljx4VZNMxCncwBsY0cD3gUuBrwKXA9+zin9ngtd/KPAg4BeAU4D7eIBWdQRW96xasuh6MqsPhwA/h6G8y1IOA+p4AO5G7GHdnXtPmfZLXfF1zTBh4g2HuH9/3j74LwDfstZ9FnjGXO1VxsrlD+juwC9jtug8BkOOURUImqwChOqUVCUWtDJjatB1Bw76CgCu7fHl9mJ969+lMUldkzoK4EY2SCO+MsUqZIlXOfJJQP/APhDDiHO6BYK1kn3vXQSAqtflmoJWgC9aLyBpPajrAQyt9b+vZ/3pYblnWqIH6+J/GMMi+6McyeSE7pY0fQo3l0t4CGal1in237sKhpDLBgCORPRa4H7AT1LOA1QFAOfWPAbD7jtqSflnlRRVBOV3yK6A6zGbi9+PIY+kx5tlMs+yYT2B38UkfNdJqytSJ0SIMmGjHJilei7qKu0zc7RJbTxsXWNcmBJTX2677Hsw24vfaZV/6ClIH9dKTTzvLrPezonARywgDnMhQ9uUZCqRezYE9ku9CSqjet3/AODUlnjTy/ABlN29Ny3JtxsmuXeSTexst9fsNhovQ+fixKt0/BizWPOZwM0WHEe5RiK1pENRvhd46JQlrlkfAADg8cBeuQcfYs127H7usi5/BrwdeBSmlOdb/GVsWR57eY6/Ah6BKXPuxpJu2J1z5vadkTxOZvVYVtESKODXaljsOmCgA6zHLuryX4NJer3ec4NHMqvwf6XDIfBfmAGYs+09m3Q8ARpSVnP/3gvTIDRJBQgyqg39HGETHItmn0Mfgia4ARzLyxcwrEb/4mW7J4jk71WG6V48HVMlGE7JCyBDVYDhxrwQ+GvMZmI/rOoMAIBZ7rFlgfsfo/e+7FBLmc/lrNpumETXyZiWzoFY/UIe4QB4sw0Nf+zlBXSkXoUuyI4pHsEWDJfgl20IdbQXVmWpA4D7oI8L4HqrgOW6kDvh3g08iw0iU7FkxUOCAWb/w0nAeRZMy3hOfUkcOr26Mqcn+2HmMNxynGdgGsde53nXw1QBwDWGHGbdF11j6Cf2BmBdUflfC/yml+EXl7+8gRgAV2Faid9k/72ywBvIK77qKOWayvXJ/DD3/wfkrnUXpu36bTY0OMbj0lApAgAYmu8tXhNI2QekEuvsc8r/OuD3LAJPxOWvBQLurLzVhlLfsN7AsERYoDq+9fh7wBW5M/nA3L/dWduFaRv+ovU+x015Q1kFxXpkQ2SLTcSFrq33vcA7vOSVKH/9vIDrD7kQ0zj0eswo9G4l7nPKIcGsz+ZyIn+NaRwbeOXRk6ZUr1xL/Zo1rGfZszhpAvzKtgKvYFh/7l+h/VcHpAVXNVZtkSv1fQZ4rBeDifITZU8EwIGYRqoXYjLi2INPRbdXJ8YZMPbKx8cCt3jn6nBMW/DmOcxD/nTp2Zhmq/WYrcRZye+7F2ZOXNegUK7qUhWx9qqk2/9t63IhdevojUNDzIDMmZhW6rdhqiyr9jXwRo4ngWjcmgQCZ1B2Ac/GdEj6Sv5cG++PFujZwL7HMzFbiDfF5FUo6gEMPeKPsy1qDypk8VUCCzedoo8wdf5Lu7bMgW7Xw/3Kyt7AaZilGicA23LPaVTQAOiWrkV7Lv8QU/48A9M7knnG5jDrOe+Zu555n9/1o3waeFKuwaq1MuAJgQkim0oATqNvPtMqvzSt0Hi50PEj3oLpuTjFhpVPxkxYXmEVYMVa1RWPYk3nKNPGFTpLq3IzaG84auxVOIY25j/RKv8g977vtWA3XrB4xn+tWE/gNPvz4xgNQ0U9AId2F2Aoo9aaLFUE3FDj+vv/AXhKF3e59dQjyI9Rr9qY+WjMTP0DMNyFBwH7FJhc1FO8TlUhrtc5PsU8qet1wGcxnBAX5Yyq+9n3Ay/ydKZKZ+oq8GrgD0J7q0UAwCn/XhiKqwO9DkDVIWIP17dwi7U21yO1/hTBgBkHPMOQmN7HutSHWUA4AsNNcA8MPd0q5SsWRSsOOzC1/UsxtG8XYNigfMXPvFr+h72mskHNJrUM+BXPwxg3BQDulx2HWfjJgiagVBc4OOvvkFSsf3f29ekFB36AmbzbG0PIeRCm6eaewN3s1/fBZOA3eW770Jv4HFlFdezMN9uY/kbgu8B3MEnjq3PnZpBLBIJJlr/XKux6ANd97CVRH+SBzqRJAHiSdZ3XGm5XDLE+zNWkr8SUZ3ZK1r+zAzXZFOadSQkeS1dxcK/NFgR2WuV3ILC24H18/kT3+zdjsv1vxLT9htQVFwq48DWIF1CG0+0+BTffNL0GvMwBer1F94G4/nR1xn4854zmKwU650aPSnh9ygObbEoFyZdDMWvxnm/zFuRifgJR+K9hEqVPBf4uBAgMS9z4+1fg21MRh3fKdvudh6mryoBPf8GhygzKvCUx887JEZiu2FMxfAh+Y1MWacTXNQS9C/gchpKuFuHosESS5OCK47qqZT4Al2V+Z0eXVIrEHymf9bUM0557ACb5fTSmn/94THVii/cza95YdEgPWE1ZPHIw8Br7quUFLMoB+DTHl9qLn9UCrBNcEe2s/yWYGq2QeogsOu+rNoZ/KGZV2r6Y6sPuU877aEZeIqRxm5X3ugNTHr2mTjWraCZ/d8/F6aIFPasAe5GIiLKW/DPAg+3rEExyb2T/zyUKJ14iUTX8GcdWH19e18su6gEciFn+uW1ON1MRFNOBlzUu+t4MUzK5H3BD6osaRUiFzGNivd3PW+M3i/m6ifBWzQmtb8Pk5q6t6gVkBZVpH0yTRR2ijyb4/KYNoXzCKv9AlF+E4pz+lwPPC1jG04Hp0UaYHoeX1fECigLAXpha6aTh8p4KMOfwSUn8iVC+5j4EPo5ZBLNas3KkI3kqGjOgt+cCz7x2DmCT5z7rDmx+0fYBbgcu7unKLhEaoTd7E6YTcCXQGZo1iFQ2rHYVgYMwfBZUKT2WAQAqcu7FWPihCkycgRnQuF3cf5EaVvt2TLlNBWh0iyVPr1rhKhoCbJ6i+LplK1/ke85d0hVVImG9gE/aV5VQoMiQ2jRvQJUIAx6O6Q0oXenKSm440RWSHCqwUhd1/+/CkCyK+y8SwhN4oz1Tg4SWmypMSXIr8OgqHB9ZYhcTwrtw5b/vsUHLLO6/CDWqAhlmBdonS3TeNZ0vO7VKGJCVIHYMQfetSizz1DUR+9veXLYAgEgIY/Yn3pkKnfWvWkJ3OnwiplpXqlJXFAC2tjD2WTVkcDfrMun9FwmYCwCzxeeihjgkdcmegAMwi0VKefZVqwCLJqvqop8K8LPfEvdfhLD05gB/U4BXUNWcaCz7fq4H4KFlf39WYh9A6jzt+VZOif9FQucCwHAA3mp1InRVrG7D3MPK5gGyim65KpDwaErx9JQE4F2YPmkRkdDJwGswq+Pn9d43sRl7GpficZiuwMJ5gLJJwLIfTs94xeytzjDkjTvEAxCJtEjnc4ktLHETggcA9y7zGaoAgGqw429Wo8Qi/v+d1gsQEYkRBlzsNQnphkBAF6BKG2CYioIDwErHHtSdAgAiEcPN7wI/ygFAU1uvFnnRx8T0AFTD5Q5d8b12ssHWIiGASOjV3zuAHyR6vu5bJhGYlayD6pZqnqrCNhURESKWA68owHupWqDMP6wMOUgWaS5ftdQUgecBSBOQSEz5QYtnTM3pFTgA0xFY6LNlkUdzQyp9mSqCDP+IxLa632sQAKZtR1Yzzv0+GI6AoABQBiBUAtZXQgCR2HJjAwN1VUqBqxgW40YBYF5bbhtAsC7nU6QBopBRAaJZRXOkOe5zHETEcWBdMUxQDd6YdckBiESWmzDl5hSp5vctev6HFYCijlKVAYE6FN6SAxCJ7QHsZGOBqKYdarxZsn8sPoC2NsLSchVCRIQppfFJgpwFYNaiFwKmrGcKpRNLzIj0GwBGCRlAX9n3Dg0Amm4tfhxKF6AI8ecCUq027RMaAOgQbZOEACJNAcB6y4ZGzwGA3YpsDEoxBAgxOiwAINIEAIwb0oWyq8S3sEHl3ykPQCf2PiIibQJA1fO9ygaVPyHKgOOElX1eGVC2AYu0YZ3b1pVVNkb45+rAsMG6um6BuEFEpAnF1Il5Jqs2B0AqZUDd0VBCRKRLuSZn7TcB21ICAAQAREQaAwDlUfmrZSkDSggg0rSRGSfsjazEYATqiuUXABBpMgmoEkwqbkqpDKga/j0SAoh0rQpQd3Q+n5AMWgaMCQI6Im+biEhqoWYVI6UrGNOgOQDVMe9AhoFEmlD+SQsJ7SKLeArnAIb0K1uvO5azEOlHJ6COeOZVRQ9gENJSatLqjKInSUuRfjQCpfiZtob0AAY145Gmb54MA4nQwJ7AsgtzVMXzr2JVAYY13QmdqLJJElCEBpLag4SNUVAACLm+S0Skb/wTKW0JLmUEYwwDpeAVSCOQSJulbRUhZI4SBseaBtSRWX8XXbSUAUWaULAsYAmvlTB4GDlhp1tyhYZyPkVYrupAng5vdZnHgcUDEEGqFGmNAzcJApKYFFlW9qBSOps1PLSgJQkoskRVgDaH1KJ3AqYMAuIBiKQY8zeZC1ttIlZOteNOOgFFUnPrVcMgFJQQJAt8YbohVmARERpin07NE1FtJAFVyzdDpgFFxDMhfLlMl1T8tkBAGIFElr3SpMp8zmEDzCfSByAiINCcwqsYIYCuGb8rmQYUEUkPnOokAVMGAQkBREQacJVTVTRJAoqkMAyUvAwjA0Vqe9NFRPoGALXG77OI03W6BomCkiSgiABAEIOnYpYBy3L9a+kEFJHloOmE90Ut+1rAC9eI+y6ClAEbAgAdejdgF6yreAAifTtnRUNjHcMDqLvMAOkDEFniceBkQSfkLEBKi0HEAxBJ+ZyVBY9Y3xuEO69N4kNkGlCkg8pPAu3yQUKAVJMgIzmfIh0ElJAU4pOQANA1l1o6AUW62AegUm0FHnasLCM5AJEUAUB1dRZAdcwzkL0AIilWAXRXacEnHWvUWZWmIhFpBAoHAF2LqVfkbIokWglIqVxeyQNQHXggAgAiqfebxAaC8TJPzUkIIEID3aaDhI3iJLXVYKS2FEFEpCYADBNOQkZbDdYFq7qbd21SEhSJFT4PG1Z2VYKBO2uSFjy1mGwP+xIRiXXGdgc2Rc4hRB84ymomMGIAQ533dTdrT/sSD0AkFgDsb43MuMKwTmjFjk4JljX0wXSg5IcPACIiMWRvqxeThDZjRaMFb2oTcF10VBaRB8DB4gGIRPQA7jmn/VxFGA5qNQQYdygX4BD5XgIAIhHl8Mg6oSu+v47hAUw6iNDHSS+ASEQDc2TApTkxQmMdkhW4i+O1x9qLF3IQkZDGZYIp/x01I+7XLbUX538+aCPQqEMTWK4762eAA+3NkT0BIiG9y0OAw6Ys5dCBlDufC1MVwCBoK/DOjj2kEaYK8BDJA4hEAIBjgS32nIVeSa8DJeDHfZwGLNoj4NyfU+XMikSQkyv0w6gUafGyHnLs+S7/ozEdW2PxAkQCWP+xtfyPClzum9XmW6cpLqgHsKOjD+sQGwYoyQOIUL9kroATMSXAUeQ+Gl3z+9Zj5ABUB4lBHyelQJGA3uUTPQNTJ2ldpuFNz3nNkl0hAMD9gjs6CADu2p5gw4CJhAEiNT3KuwGPt3oxiFjqC2GwdnXdA6g7bKSsG3Qo8FQpB4oEMCZPwrQArxec5GszGXhzSAC4q0VG1bqThxp4NYYjQIsXIFKx+WcFeGkB5W57IEiFBACndDdiVoQP6BabambR+mjgKfZByuJQkbJnSFvrf6w9T4MF2fs2l4m633F7iPXg7odvAW4NfAG64ZVLb8TMb0suQKTs2VkFXteRZLI727eGDAFus15AU4qrI3gBR1oXbiK5ABGK8/5NgGcBD8CU/gYJrPya5XW4PNdO4LpQHoDCZBSvawgAdARgyDBZ3DMxvQECAiJFzswE2Bd4c8OeY53SobLx/40hAMD/nmsTGK9VNR/m3sDbpSIgUuLMvAMzVDbuwJlxunmDlwOoHQI4pftuAwCgI7tz68AzgF+q4c6JLIfrPwJOA57rJf6aNFqqQlnR6c92D7BqewDuDa7o+DIR7Q0KvQ/YS0IBkTnh4t3tOani+jddDsxPJH6/KPiUAYAfeK6zbnkasGxrpPaud4RJCP5FInVbEZJb+a2AszC8kuPcjol5ZyaVs/SNGABwFXBTD9zmAaan4QnA73skoiIizvV/O2aUfG3B+q8yfQAhw+O8wXN/Du3fLy8aUhcFAGUTC9+PGKvX6fSbdjOKgMCrMCWeEbJQdNllaM/Bk4DX5OJ+lTAfhs6VAK9nI183CdUH4G7E1xMjCdU1Y70R8F7gwfaBD0UPllr5jwc+4rn9KbT1FvUynE5+G/gJBWnFyybAPh8JEXVgRdcF+dk0pjvwExiSx5GAwNIq/zHAZzBUcjrh3JBaoCNfzhntoLTgF2G6AldytMOqBumBrjEEtAgddcEuwYOB8zC93gICy6f8D7XPf397HrIWjFyI/AXAhbH2AijgGuAyb0JK9aTss2ZB4HzgYQICSyEr9jk/EvgssF9u0CfWXEEML8DxE9wIXBqDFtxHmC/MQBgdqUkipCs2y6NwScF9gHMxXIIOBKRESO9Kfa4p7FHAp4CtNZt92pgJUFM89EsxlToV2gPwFfzcwGO1TdVUdcFOwT1sLPg8CwJayoT0qcynMUm+F3nKP0ow41+lAeiCMvF/WQBwLv9XgG9Z6zgJiG6x6qllyEQyj+zxg5hOMMcqLN5At63+0D7HA4CPAe/HjPnmG326mstYs4arVJWurAcwsDfsn2b8olAKrBIggFgHXgJcDDxCvIHOW/0R8IvAl4An2+erEyn3haDBv8QaZhULAHxX45M1lSH1FlzXEroLUx46H/gdDCe8sxgyQ5C+4vtknu8G/gXDEbkWMdnXVi/Mx8u6/wBKa11VOS4GTpiRPNElY5emyyaqRNbWDQwNMD3Wb7Sxo88VPxZ9Swq4J975Od0+s8Ptc+qTF+f6Fe4E7odp189iegB4YcBfdGAseJqnoSqGBGvWGzgH+LQNCyae8g8kR9Bq2OYn+LR1988HPmqVf62HC2JcXu78KspfxwMAM077nxiyhMmM2mQVD0BX6H5qKpcw8WrI2FzIn1jXMl8unchCkugtspmn8ACbgcdiZvgf5W3IUT1I9M06jwPgVzDVuUFZb7QKAMBGB9UfAq+06DoMBADkugzreAwq4tahzLvmizFVg3MwBKq+Zcoovs1FZPYz9D25/CE/EjPdeTpwX356n2WWSHI5hvJnmMm/E7wkNU0AgHM1jsIMCK3mOPd1Qasca6VyUw/bLR11HsE11iv4FPA1NnjZpsWpsrZ88fPUM1zazMa8J1vr91BMudbfiTdIqLIU6+wNLeid7RnlRgDAzwWchRmpXfPmkYsoo46QDNEtPfCJRx+Nx6F4KabsdAlwJWZU807R79Ln7G7Afax1P9G+7u8Br/Z6+LOeK75v/b9v78OuqjpVBwCca3u0Pegrc3qeVYt7AaoASZ2fd17Bau7/bsdwKmy34HAjZmxzF4bG+S77YCcFQoZZ5BCzFMD/HlVwN51e0N9Rx+vSU1pz3T3bhmnJ3mbzTAdj+vT3n/Ieo1w1hh4rv86FQENMn8r7q1r/ugDgewEfxLTOFu2n1om6nCETitpT5kwIR4JYvXHB5h3V49BIe9b/GG9tn24DAJwXcG9MjXy3BrefNl1yVAHjWmZ4SVWtapGkqU5YOXSB5J8qOOTS97yKs/7PBz5UJfMfEgB8L+CtwBsKegE6wEFRCVv/ZT2ctNC4pZfo/rqy3zcxLFajupWlEADgkHl36wUcWmCJgm4p268rViIEANJeBrMsW5+d9T8NM/gzqNuFmgVMTtyOIVNcNIwQ2v0vWmOv2ivQxYWoy6b8y3BvHT/Fx0MpfygPIB8KfMoi1KxQQDfssuuCjCpNWWzxAsInW/t+byfekt5jMf0mKgQ5bxahTPFqYEfFBSIhOuVEwZZH+VmiCsgAeC1wdZWe/yYAwDUnfBd40xwXRSV4AFSDLrsWBRfQKBn3rwD/Cvy5t7I8zM0LGALkQ4FzMIMZVcaFQyYDdYKHRnWo3TnGNWux/qWm/W7C9PtfFcr1J+KiTxcKvNDGKsMIi0TKLEwg4YYO3SDdWduTe316fk2dD+dVvxj4YUjXPyYAuA99HXBGrrVV4so4IYGWmJ4+Zv1XMLM2H/c4DUkdAPx65QXAm+2FjOVQtgIkTYKvWPVw+rOK4dt4hcd7EP6BRcgB5Ic8RmyUBtdaomNKvVSkInYsNnntovThMv7XAz+P2fWXxdrHGRMA/FmBrZjtKydhpt9k606cKoQSz6oXSb8dmOU0XwnV8NN0CJC/oNuAxwHfwQwMjSUR1KtyoTy7sJN+z7DKP4wdOmcNujQ3AE8EfuwtZJCDJMojspHxH9qY/zN1ZvxTAwCX1BhgFhechqlrrsy4wGXzDIoSo6ZWFhTPLbzyvwZ4T1PKT8MUya4ycKkFgZutJzCSM9C58EGUPqzbP8SQ676zSeVvIgnIHEbhEzD8+vsxnVV4mdpoVeDrVKLgyYOy9jpnfwP4s6aVn5aWJLixxq9iMp1Xl/AE5GCK8tOTOv/Avl7QlvLT4pYUBwKXY2qdly05CFTdG1B361HMdewi062/6/C7A3gahk9z2FYonLXc6jgAfoDZ4nK+BQHZqCNCj9t7VzGEnicDf9um8pPAnjTnCt0EPAZ4l70hIZofdMdcddXyDkWR+Jn+VeA84GFs1PlHbS9VTCEeciOOZ1q36BavTKgLrotKhSZKl3C11ZR/Nw0CovzNGLkh8EeYTUbXeW3y7VqhFqoAi1Y7jzHLRj6EWfk08W5i2SyrSnDmQAVWaiXKn3x9fzsm03+OB/gTElmrnNINc70CVwC/gKmLam+aUEd2qWOTXhB4UahieTgUumb13fLYT1uX/5zc5mgEAGYnSjJMb8BrMHvev2RBYLBgC2rXDvWybbZZBsXHKv61wLMxrFhXeXmtpHJTGWlPRQ2AfwceDrzU5gZW7f+NO6zcRSywEi7CZK5tkcc28dz9iQ1fT8CQeWQx5/n7lANgAccgwL2A38ZMSw29/EAWae14io06def7Vc+UXUXO98xbdDvxWnnBjLy/xXqspJDl7wMAMOVmHo+hH3+ql1AZeVtmdc+n/7QAQCPXpAt4qGDWv/8+8DHPaHWin6VLAOCvgXYewSOAVwGneNt317yKQl9Hf5cVAJrM/egZWX1/y/OXgT8G/iHHcTHpyg3tGgDkcxfuRh8HPAd4CnAPNpKJYy8Gq5u974uiCQCUZ+YlZ2DOBT4AfC431DPu2g3tKgDMAoL9LQg8HTjROxhjD6GzCltn+6RgqoeJPhWhHE3O2l9lLf1ZGLJOuubu9xEAZoUGYPgHTwMej2ks8mXdSxxlBcg0y3gNXVAwJQAwtSdjkDMQNwAXYmi5z8UswPXPW+fnVvoCANO6CZ2sYkoyj8H0FDwA2IP/X7+deKCQzyyrigDQ98WVqmJOQkfiQ8g/N790p3Pvn83oLr0G+Dfgn6zyX5+z9rpLMf6yAQC5h6WmlGEOAx5sPYTjgaNs6MCCGm/Zzr2mlF8tyIzrmoQkqoDiVklK6ho5mCI9FEW6Hu/CTOZ9A8NPcYn9+21TvMteTqn2GQDyXoGaUZPdGzgSs3b5KOBQ4CBgG3A3YE8Mk7FIN2UNuNW671cBV2Jazb8F/Lf92niK8WAZRtOXAQBm5QvUgtbMzcAWTFVhmw0bNlnA2MNLEGmvJjz0Wpbd+/vVCPc9Q/tzIy9BqT2WGO193V+ykuVClJHnzqpc5tpvS82HMirXobbufUZylZNJ7j4p71oGU6zsJPfycy1+gm0wpzc+77Zn3n1Zt9c98u6ve91lFX2Xfe0EfoIZN78LuHOBt6iXjY9iGQFgnoeQzwKL9PdZhxzKEgDocYIrJO2WCK1QrLfJD0Hq7bUi8w+THBqRXsfDIiIiAgAiIiICACIiIgIAIiIiAgAiIiICACIiIgIAIiIiAgAiIiICACIiIgIAIiIiAgAiIiICACIiIgIAIiIiHZD/BWb/VmzfnxN3AAAAAElFTkSuQmCC]]
    local function base64Decode(D)
        local E = {}
        local F = [[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/]]
        for G = 1, #F do
            E[F:byte(G)] = G - 1
        end
        local G = {}
        for H = 1, #D, 4 do
            local I, J, K, L = D:byte(H, H + 3)
            local M = E[I] * 262144 + E[J] * 4096 + (E[K] or 0) * 64 + (E[L] or 0)
            local N, O, P = M // 65536, M // 256 % 256, M % 256
            if L ~= 61 then
                G[#G + 1] = string.char(N, O, P)
            elseif K ~= 61 then
                G[#G + 1] = string.char(N, O)
            else
                G[#G + 1] = string.char(N)
            end
        end
        return table.concat(G)
    end
    pcall(function()
        if type(writefile) ~= "function" or typeof(getcustomasset) ~= "function" then
            return
        end
        local D = "NCT.HUB_Assets"
        if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder(D) then
            makefolder(D)
        end
        local E = D .. "/OuroFlowLogo.png"
        local F = base64Decode(LOGO_PNG_BASE64)
        local G = type(isfile) == "function" and type(readfile) == "function" and isfile(E) and readfile(E) == F
        if not G then
            writefile(E, F)
        end
        local H = getcustomasset(E)
        if type(H) == "string" and H ~= "" then
            Assets.Logo = H
        end
    end)
    local Fonts = Library.Fonts
    local IsTouch = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
    Library.Touch = IsTouch
    local F = 188
    local G = 62
    local H = 34
    local I = IsTouch and 54 or 48
    local J = IsTouch and 70 or 64
    local K = IsTouch and 40 or 34
    local L = IsTouch and 34 or 28
    local M = 64
    local N = 176
    local O = 440
    local CardMetrics = {
        Card = {
            Compact = false,
            Height = I,
            DescHeight = J,
            Chip = L,
            Option = K,
            TextSize = 14,
            DescSize = 13,
            TitleHeight = 18,
            DescGap = 20,
            DescLine = 17,
            Slider = J,
        },
        Row = {
            Compact = true,
            Height = IsTouch and 40 or 32,
            DescHeight = IsTouch and 54 or 46,
            Chip = IsTouch and 30 or 24,
            Option = IsTouch and 34 or 28,
            TextSize = 13,
            DescSize = 12,
            TitleHeight = 16,
            DescGap = 17,
            DescLine = 15,
            Slider = IsTouch and 54 or 46,
        },
    }
    local Q = {}
    local R = {}
    local S = {}
    local T = {}
    local U = {}
    local V = 0
    local W = 4000
    local function X(Y, Z)
        for _ in pairs(Y) do
            if _.Parent == nil then
                if U[_] then
                    Y[_] = nil
                    U[_] = nil
                    if Z then
                        V -= 1
                    end
                else
                    U[_] = true
                end
            else
                U[_] = nil
            end
        end
    end
    local function Y()
        X(R, true)
        X(S, false)
        W = math.max(4000, V * 2)
    end
    local function Z(_)
        return math.floor(_.R * 255 + 0.5) .. "," .. math.floor(_.G * 255 + 0.5) .. "," .. math.floor(_.B * 255 + 0.5)
    end
    local function _()
        table.clear(T)
        for aa = #ThemeKeys, 1, -1 do
            local ab = ThemeKeys[aa]
            local ac = Library.Theme[ab]
            if typeof(ac) == "Color3" then
                T[Z(ac)] = ab
            end
        end
    end
    _()
    local function aa(ab, ac)
        for ad, ae in pairs(ac) do
            if typeof(ae) == "Color3" then
                local af = T[Z(ae)]
                local ag = R[ab]
                if af then
                    if not ag then
                        ag = {}
                        R[ab] = ag
                        V += 1
                        if V >= W then
                            Y()
                        end
                    end
                    ag[ad] = af
                elseif ag then
                    ag[ad] = nil
                end
            end
        end
    end
    local themeSnapshot = table.clone(Library.Theme)
    local themeConnection = nil
    local function applyColorProps(ae, af, ag)
        for ah, ai in pairs(af) do
            local aj = ag[ai]
            if aj then
                ae[ah] = aj
            end
        end
    end
    local function applyThemeToRegistries(af)
        for ag, ah in pairs(R) do
            pcall(applyColorProps, ag, ah, af)
        end
    end
    local function stopThemeAnimation(ag)
        if themeConnection then
            themeConnection:Disconnect()
            themeConnection = nil
        end
        local ah, ai = {}, {}
        for aj, ak in ipairs(ThemeKeys) do
            local al = Library.Theme[ak]
            local am = themeSnapshot[ak] or al
            if am ~= al then
                ah[ak] = am
                ai[ak] = am
            end
        end
        local function aj()
            for ak, al in ipairs(ThemeKeys) do
                ai[al] = Library.Theme[al]
                themeSnapshot[al] = Library.Theme[al]
            end
            applyThemeToRegistries(ai)
        end
        if ag <= 0 or next(ah) == nil then
            aj()
            return
        end
        local ak = 0
        themeConnection = RunService.Heartbeat:Connect(function(al)
            ak += al
            if ak >= ag then
                themeConnection:Disconnect()
                themeConnection = nil
                aj()
                return
            end
            local am = 1 - (1 - ak / ag) ^ 5
            for an, ao in pairs(ah) do
                local ap = ao:Lerp(Library.Theme[an], am)
                ai[an] = ap
                themeSnapshot[an] = ap
            end
            applyThemeToRegistries(ai)
        end)
    end
    local function ag(ah, ai)
        S[ah] = ai
        ai()
    end
    local function tween(ai, aj, ak, al, am, an)
        ak = ak or 0.2
        if not an then
            aa(ai, aj)
        end
        if ak <= 0 then
            for ao, ap in pairs(aj) do
                ai[ao] = ap
            end
            return nil
        end
        al = al or Enum.EasingStyle.Quart
        am = am or Enum.EasingDirection.Out
        local ao = ak .. al.Name .. am.Name
        local ap = Q[ao]
        if not ap then
            ap = TweenInfo.new(ak, al, am)
            Q[ao] = ap
        end
        local aq = TweenService:Create(ai, ap, aj)
        aq:Play()
        return aq
    end
    local function Create(aj, ak, al)
        local am = Instance.new(aj)
        for an, ao in pairs(ak) do
            if an ~= "Parent" then
                am[an] = ao
            end
        end
        aa(am, ak)
        if al then
            for an, ao in ipairs(al) do
                ao.Parent = am
            end
        end
        if ak.Parent then
            am.Parent = ak.Parent
        end
        return am
    end
    Library.Roundness = 1
    Library._cornerBases = {}
    local function AddCorner(ak, al)
        al = al or UDim.new(0, 8)
        local am = Create(
            "UICorner",
            {
                CornerRadius = al.Scale == 0 and UDim.new(0, math.floor(al.Offset * Library.Roundness + 0.5)) or al,
                Parent = ak,
            }
        )
        if al.Scale == 0 then
            Library._cornerBases[am] = al.Offset
        end
        return am
    end
    function Library._fixedCorner(ak, al)
        return Create("UICorner", { CornerRadius = al, Parent = ak })
    end
    function Library._radius(ak)
        return math.floor(ak * Library.Roundness + 0.5)
    end
    local function AddStroke(al, am, an, ao)
        return Create("UIStroke", {
            Color = am or Theme.Stroke,
            Transparency = an or 0,
            Thickness = ao or 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = al,
        })
    end
    local function AddPadding(am, an, ao, ap, aq)
        return Create("UIPadding", {
            PaddingLeft = UDim.new(0, an or 0),
            PaddingRight = UDim.new(0, ao or 0),
            PaddingTop = UDim.new(0, ap or 0),
            PaddingBottom = UDim.new(0, aq or 0),
            Parent = am,
        })
    end
    local function CreateLabel(an)
        local ao = {
            BackgroundTransparency = 1,
            TextColor3 = Theme.Text,
            TextSize = 14,
            FontFace = Fonts.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }
        for ap, aq in pairs(an) do
            ao[ap] = aq
        end
        return Create("TextLabel", ao)
    end
    local function CreateImage(ao, ap, aq, ar, as)
        local at = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = aq,
            Size = ap,
            BackgroundTransparency = 1,
            Image = Assets.Glow,
            ImageColor3 = Color3.fromRGB(226, 218, 230),
            ImageTransparency = 1,
            Visible = false,
            ZIndex = 0,
            Parent = ao,
        })
        local au = Create("UIGradient", { Rotation = as or 90, Parent = at })
        ag(au, function()
            au.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Theme.Accent)
        end)
        return at
    end
    local function CreateFrame(ap)
        return Create("Frame", {
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = ap,
        })
    end
    local ap = 1.35
    local function applyIcon(ar, as, at)
        local au, av, aw, ax, ay = resolveIconImage(as)
        if not au then
            return
        end
        ar.Image = au
        ar.ImageRectOffset = av or Vector2.zero
        ar.ImageRectSize = aw or Vector2.zero
        if as == Assets.Logo then
            ay = true
        end
        local az = ax and not ay
        ar:SetAttribute("CustomIcon", az or nil)
        if az then
            tween(ar, { ImageColor3 = Color3.new(1, 1, 1) }, 0)
        end
        local aA = ax and not at and as ~= Assets.Logo and (typeof(as) == "table" and tonumber(as.Scale) or ap) or 1
        local aB = ar:FindFirstChild("CustomIconScale")
        if aA ~= 1 then
            aB = aB or Create("UIScale", { Name = "CustomIconScale", Parent = ar })
            aB.Scale = aA
        elseif aB then
            aB:Destroy()
        end
    end
    local function ar(as, at, au, av)
        if as:GetAttribute("CustomIcon") then
            tween(as, { ImageTransparency = au and 0 or 0.4 }, av)
        else
            tween(as, { ImageColor3 = at }, av)
        end
    end
    local function getHiddenUIRoot()
        local at
        pcall(function()
            if typeof(gethui) == "function" then
                at = gethui()
            end
        end)
        if typeof(at) == "Instance" then
            return at
        end
        local au
        pcall(function()
            au = game:GetService("CoreGui")
            local av = Instance.new("Folder")
            av.Parent = au
            av:Destroy()
        end)
        if au then
            return au
        end
        return j:WaitForChild("PlayerGui")
    end
    local lastMouseTime, lastMousePos = nil, Vector2.zero
    local function getMousePosition()
        local aw = time()
        if lastMouseTime ~= aw then
            lastMouseTime = aw
            lastMousePos = GuiService:GetGuiInset()
        end
        return UserInputService:GetMouseLocation() - lastMousePos
    end
    local function isMouseButton(ax)
        return ax.UserInputType == Enum.UserInputType.MouseButton1 or ax.UserInputType == Enum.UserInputType.Touch
    end
    local function isLastInputTouch()
        return UserInputService:GetLastInputType() == Enum.UserInputType.Touch
    end
    local function setupDragging(az, aA)
        local aB
        az.InputBegan:Connect(function(aC)
            if isMouseButton(aC) then
                local aD = aA()
                aB = aD and aD.CanvasPosition
            end
        end)
        return function()
            local aC = aA()
            return not (aB and aC and (aC.CanvasPosition - aB).Magnitude > 4)
        end
    end
    local function getAbsoluteBounds(aA, aB)
        local aC, aD = aB.AbsolutePosition, aB.AbsoluteSize
        return aA.X >= aC.X and aA.X <= aC.X + aD.X and aA.Y >= aC.Y and aA.Y <= aC.Y + aD.Y
    end
    local function isMouseMovement(aB)
        return aB.UserInputType == Enum.UserInputType.MouseMovement or aB.UserInputType == Enum.UserInputType.Touch
    end
    local function aB(aC, aD, aE, aF)
        local aG = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = aF,
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            Parent = aC,
        })
        local aH = Create(
            "ImageLabel",
            {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                ImageColor3 = aE,
                ScaleType = Enum.ScaleType.Fit,
                Parent = aG,
            }
        )
        applyIcon(aH, aD)
        return aG, aH
    end
    local function aC(aD, aE, aF)
        local aG = Create("Frame", {
            AnchorPoint = Vector2.new(aE, 0.5),
            Position = UDim2.new(aE, aF, 0.5, 0),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Parent = aD,
        })
        local aH = {}
        local aI = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            Parent = aG,
        })
        applyIcon(aI, "chevron-down")
        if aI.Image ~= "" then
            function aH:Set(aJ)
                tween(
                    aI,
                    { Rotation = aJ and 180 or 0, ImageColor3 = aJ and Theme.Accent or Theme.Muted },
                    0.3,
                    Enum.EasingStyle.Quint
                )
            end
            return aH
        end
        aI:Destroy()
        local function aJ(aK, aL)
            return CreateLabel({
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(18, 18),
                Text = "\u{203a}",
                TextSize = 22,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextColor3 = Theme.Muted,
                TextTransparency = aL,
                Rotation = aK,
                Parent = aG,
            })
        end
        local aK = aJ(90, 0)
        local aL = aJ(270, 1)
        function aH:Set(aM)
            tween(aK, { TextTransparency = aM and 1 or 0 }, 0.2)
            tween(aL, { TextTransparency = aM and 0 or 1, TextColor3 = aM and Theme.Accent or Theme.Muted }, 0.2)
        end
        return aH
    end
    local KEYCODE_NAMES = {}
    local function aE(aF)
        local aG = getMousePosition()
        local aH = math.max(aF.AbsoluteSize.X, aF.AbsoluteSize.Y) * 2.2
        local aI = table.remove(KEYCODE_NAMES)
        if aI and not pcall(function()
            aI.Parent = nil
        end) then
            aI = nil
        end
        if not aI then
            aI = Create(
                "Frame",
                { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0 }
            )
            AddCorner(aI, UDim.new(1, 0))
        end
        aI.Position = UDim2.fromOffset(aG.X - aF.AbsolutePosition.X, aG.Y - aF.AbsolutePosition.Y)
        aI.Size = UDim2.fromOffset(0, 0)
        aI.BackgroundColor3 = Theme.Accent
        aI.BackgroundTransparency = 0.82
        aI.ZIndex = aF.ZIndex + 1
        aI.Parent = aF
        tween(aI, { Size = UDim2.fromOffset(aH, aH), BackgroundTransparency = 1 }, 0.55)
        task.delay(0.55, function()
            if aI.Parent ~= aF or not aF.Parent then
                pcall(aI.Destroy, aI)
                return
            end
            aI.Parent = nil
            if #KEYCODE_NAMES < 4 then
                table.insert(KEYCODE_NAMES, aI)
            else
                aI:Destroy()
            end
        end)
    end
    local function aF(aG)
        if not aG or aG:GetAttribute("Hidden") then
            return
        end
        tween(aG, { Color = Theme.Accent, Transparency = 0.2 }, 0.08)
        task.delay(0.12, function()
            tween(aG, { Color = Theme.Stroke, Transparency = 0 }, 0.35)
        end)
    end
    local function aG(aH, aI)
        aH.MouseEnter:Connect(function()
            tween(aI, { Color = Theme.StrokeHover }, 0.12)
        end)
        aH.MouseLeave:Connect(function()
            tween(aI, { Color = Theme.Stroke }, 0.25)
        end)
    end
    local aH = {
        [Enum.KeyCode.LeftControl] = "LCtrl",
        [Enum.KeyCode.RightControl] = "RCtrl",
        [Enum.KeyCode.LeftShift] = "LShift",
        [Enum.KeyCode.RightShift] = "RShift",
        [Enum.KeyCode.LeftAlt] = "LAlt",
        [Enum.KeyCode.RightAlt] = "RAlt",
        [Enum.KeyCode.Return] = "Enter",
        [Enum.KeyCode.Escape] = "Esc",
        [Enum.KeyCode.Backspace] = "Backspace",
    }
    local function keycodeToName(aJ)
        if aJ == nil then
            return "None"
        end
        return aH[aJ] or aJ.Name
    end
    local function wrapCallback(aK, ...)
        if type(aK) ~= "function" then
            return
        end
        local aL, aM = pcall(aK, ...)
        if not aL then
            warn("[NCT.HUB] callback error: " .. tostring(aM))
        end
    end
    local function aK(aL)
        local aM = nil
        task.spawn(function()
            aM = table.pack(pcall(aL))
        end)
        while aM == nil do
            task.wait()
        end
        return table.unpack(aM, 1, aM.n)
    end
    local function aL(aM, aN, aO)
        local aP = 0
        local aQ = tostring(aO)
        local aR = aQ:find("%.")
        if aR then
            aP = #aQ - aR
        end
        local aS = "%." .. aP .. "f"
        return {
            snap = function(aT)
                aT = math.floor(aT / aO + 0.5) * aO
                return math.clamp(aT, aM, aN)
            end,
            format = function(aT)
                return string.format(aS, aT)
            end,
        }
    end
    local function getCardMetrics(aN)
        return aN._metrics or CardMetrics.Card
    end
    local function aN(aO, aP)
        local aQ = aO.AbsoluteSize.X / aP.Scale.Scale
        return math.clamp(math.floor(aQ * 0.48), 90, 220)
    end
    local function aO(aP, aQ, aR, aS)
        local aT = getCardMetrics(aP).Compact
        local aU = {
            Size = UDim2.new(1, 0, 0, aR),
            BackgroundColor3 = Theme.Surface2,
            BackgroundTransparency = aT and 1 or 0,
            BorderSizePixel = 0,
            LayoutOrder = aP:_nextOrder(),
            Parent = aP.List,
        }
        if aQ == "TextButton" then
            aU.AutoButtonColor = false
            aU.Text = ""
        end
        local aV = Create(aQ, aU)
        aV:SetAttribute("NoDrag", true)
        AddCorner(aV)
        local aW = AddStroke(aV, Theme.Stroke, aT and 1 or 0)
        if aT then
            aW:SetAttribute("Hidden", true)
        end
        return aV, aW
    end
    local function aP(aQ, aR, aS, aT, aU)
        aU = aU or CardMetrics.Card
        local aV, aW
        if aS then
            local aX = math.floor((aU.DescHeight - (aU.DescGap + aU.DescLine)) / 2)
            aV = CreateLabel({
                Position = UDim2.fromOffset(14, aX),
                Size = UDim2.new(1, -(14 + aT), 0, aU.TitleHeight),
                Text = aR,
                TextSize = aU.TextSize,
                Parent = aQ,
            })
            aW = CreateLabel({
                Position = UDim2.fromOffset(14, aX + aU.DescGap),
                Size = UDim2.new(1, -(14 + aT), 0, aU.DescLine),
                Text = aS,
                TextSize = aU.DescSize,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                Parent = aQ,
            })
        else
            aV = CreateLabel({
                Position = UDim2.fromOffset(14, 0),
                Size = UDim2.new(1, -(14 + aT), 1, 0),
                Text = aR,
                TextSize = aU.TextSize,
                Parent = aQ,
            })
        end
        return aV, aW
    end
    local function aQ(aR, aS, aT, aU, aV, aW)
        aS = resolveOptions(aS, aT)
        local aX = getCardMetrics(aR)
        local aY = aS.Desc and aX.DescHeight or aX.Height
        local aZ, a_ = aO(aR, aU or "Frame", aY, aS)
        aG(aZ, a_)
        local a0, a1
        if aV then
            a0, a1 = aP(aZ, aS.Name or aW, aS.Desc, aV, aX)
        end
        return aS, aZ, a_, aY, a0, a1
    end
    local function aR(aS, aT, aU)
        if aS then
            aS.Size = UDim2.new(1, -(14 + aU), aS.Size.Y.Scale, aS.Size.Y.Offset)
        end
        if aT then
            aT.Size = UDim2.new(1, -(14 + aU), 0, aT.Size.Y.Offset)
        end
    end
    local ElementBase = {}
    ElementBase.__index = ElementBase
    function ElementBase:_nextOrder()
        self._order = self._order + 1
        return self._order
    end
    function ElementBase:Section(aT)
        local aU = not (type(aT) == "table" and aT.Visible == false)
        if type(aT) == "table" then
            aT = aT.Name or aT.Title or ""
        end
        local aV = getCardMetrics(self).Compact and 14 or 2
        local aW = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                LayoutOrder = self:_nextOrder(),
                Parent = self.List,
            }
        )
        local aX = CreateLabel({
            Position = UDim2.fromOffset(aV, 8),
            Size = UDim2.new(0, 0, 0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = string.upper(aT),
            TextSize = 12,
            TextColor3 = Theme.Muted,
            TextTruncate = Enum.TextTruncate.None,
            Parent = aW,
        })
        local aY = aV == 2 and 0 or aV
        local aZ = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -aY, 0, 16),
            Size = UDim2.new(1, -12, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            Parent = aW,
        })
        local function a_()
            aZ.Size = UDim2.new(1, -(aX.AbsoluteSize.X / self.Window.Scale.Scale + aV + 12 + aY), 0, 1)
        end
        aX:GetPropertyChangedSignal("AbsoluteSize"):Connect(a_)
        task.defer(a_)
        return registerElement(self, { Visible = aU }, {
            Set = function(a0, a1)
                aX.Text = string.upper(a1)
            end,
        }, aW, "Section")
    end
    function ElementBase:Divider(aT)
        local aU = type(aT) == "table" and (aT.Text or aT.Name) or type(aT) == "string" and aT or nil
        if aU then
            local aV = getCardMetrics(self).Compact and 14 or 2
            local aW = Create(
                "Frame",
                {
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1,
                    LayoutOrder = self:_nextOrder(),
                    Parent = self.List,
                }
            )
            local aX = CreateLabel({
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(0, 0, 0, 14),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = aU,
                TextSize = 11,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextTruncate = Enum.TextTruncate.None,
                Parent = aW,
            })
            AddPadding(aX, 8, 8)
            local aY = {}
            for aZ, a_ in ipairs({ 0, 1 }) do
                aY[aZ] = Create("Frame", {
                    AnchorPoint = Vector2.new(a_, 0.5),
                    Position = UDim2.new(a_, a_ == 0 and aV or -aV, 0.5, 0),
                    Size = UDim2.new(0.5, -aV, 0, 1),
                    BackgroundColor3 = Theme.Stroke,
                    BorderSizePixel = 0,
                    Parent = aW,
                })
            end
            local function aZ()
                local a_ = aX.AbsoluteSize.X / self.Window.Scale.Scale / 2
                for a0, a1 in ipairs(aY) do
                    a1.Size = UDim2.new(0.5, -(aV + a_), 0, 1)
                end
            end
            aX:GetPropertyChangedSignal("AbsoluteSize"):Connect(aZ)
            task.defer(aZ)
            return registerElement(self, { Visible = not (type(aT) == "table" and aT.Visible == false) }, {
                Set = function(a_, a0)
                    aX.Text = tostring(a0)
                end,
            }, aW, "Divider")
        end
        local aV = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            LayoutOrder = self:_nextOrder(),
            Parent = self.List,
        })
        if getCardMetrics(self).Compact then
            aV.BackgroundTransparency = 1
            aV.Size = UDim2.new(1, 0, 0, 9)
            Create("Frame", {
                Position = UDim2.fromOffset(14, 4),
                Size = UDim2.new(1, -28, 0, 1),
                BackgroundColor3 = Theme.Stroke,
                BorderSizePixel = 0,
                Parent = aV,
            })
        end
        return registerElement(self, { Visible = not (type(aT) == "table" and aT.Visible == false) }, {}, aV, "Divider")
    end
    function ElementBase:Label(aT)
        aT = resolveOptions(aT, { Name = "Text", Title = "Text" })
        local aU = CreateLabel({
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Library._rich(aT.Text or ""),
            TextSize = 14,
            FontFace = Fonts.Regular,
            TextColor3 = Library._color(aT.Color) or Theme.Text,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            RichText = true,
            LayoutOrder = self:_nextOrder(),
            Parent = self.List,
        })
        if getCardMetrics(self).Compact then
            AddPadding(aU, 14, 14)
        else
            AddPadding(aU, 2, 2)
        end
        local aV = {
            Set = function(aV, aW)
                aU.Text = Library._rich(aW)
            end,
            Get = function()
                return aU.Text
            end,
            SetColor = function(aV, aW)
                tween(aU, { TextColor3 = Library._color(aW) or Theme.Text }, 0.25)
            end,
        }
        if type(aT.Update) == "function" then
            local aW = math.max(tonumber(aT.UpdateRate) or 1, 0.05)
            local aX = true
            aV._listeners = aV._listeners or {}
            table.insert(aV._listeners, function()
                aX = false
            end)
            task.spawn(function()
                while aX and aU.Parent do
                    local aY, aZ = aK(aT.Update)
                    if aY and aZ ~= nil then
                        aU.Text = Library._rich(aZ)
                    elseif not aY then
                        warn("[NCT.HUB] label update error: " .. tostring(aZ))
                    end
                    task.wait(aW)
                end
            end)
            function aV:SetUpdateRate(aY)
                aW = math.max(tonumber(aY) or aW, 0.05)
            end
        end
        return registerElement(self, aT, aV, aU, "Label")
    end
    function ElementBase:Paragraph(aT)
        aT = resolveOptions(aT, { Title = "Name" })
        local aU = aO(self, "Frame", 0, aT)
        aU.AutomaticSize = Enum.AutomaticSize.Y
        if getCardMetrics(self).Compact then
            AddPadding(aU, 14, 14, 6, 8)
        else
            AddPadding(aU, 14, 14, 11, 12)
        end
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = aU })
        CreateLabel({ Size = UDim2.new(1, 0, 0, 14), Text = aT.Name or "", LayoutOrder = 1, Parent = aU })
        local aV = CreateLabel({
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Library._rich(aT.Content or ""),
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            TextYAlignment = Enum.TextYAlignment.Top,
            RichText = true,
            LayoutOrder = 2,
            Parent = aU,
        })
        return registerElement(self, aT, {
            Set = function(aW, aX)
                aV.Text = Library._rich(aX)
            end,
        }, aU, "Paragraph")
    end
    local function aT(aU, aV)
        local aW = aV.Style == "Primary"
        local aX = IsTouch and 34 or 28
        local aY = aX + 6 + (aV.Desc and 16 or 0)
        local aZ = aO(aU, "TextButton", aY, aV)
        local a_ = Create("Frame", {
            Position = UDim2.fromOffset(14, 3),
            Size = UDim2.new(1, -28, 0, aX),
            BackgroundColor3 = aW and Theme.Accent or Theme.Surface3,
            BackgroundTransparency = aW and 0.12 or 0.45,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = aZ,
        })
        AddCorner(a_, UDim.new(0, 6))
        local a0 = AddStroke(a_, aW and Theme.Accent or Theme.Stroke, aW and 0.4 or 0)
        local a1 = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Parent = a_,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = a1,
        })
        local a2 = aW and Theme.AccentDark or Theme.Text
        if aV.Icon then
            local a3 = Create("ImageLabel", {
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = aW and Theme.AccentDark or Theme.Accent,
                ScaleType = Enum.ScaleType.Fit,
                LayoutOrder = 1,
                Parent = a1,
            })
            applyIcon(a3, aV.Icon)
        end
        local a3 = CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = aV.Name or "Button",
            TextSize = 13,
            TextColor3 = a2,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = a1,
        })
        if aV.Desc then
            CreateLabel({
                Position = UDim2.fromOffset(14, aX + 6),
                Size = UDim2.new(1, -28, 0, 14),
                Text = aV.Desc,
                TextSize = 12,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                Parent = aZ,
            })
        end
        local a4 = aW and 0.12 or 0.45
        aZ.MouseEnter:Connect(function()
            tween(a_, { BackgroundTransparency = aW and 0 or 0.2 }, 0.12)
            tween(a0, aW and { Transparency = 0 } or { Color = Theme.StrokeHover }, 0.12)
        end)
        aZ.MouseLeave:Connect(function()
            tween(a_, { BackgroundTransparency = a4 }, 0.25)
            tween(a0, aW and { Transparency = 0.4 } or { Color = Theme.Stroke }, 0.25)
        end)
        aZ.MouseButton1Click:Connect(function()
            aE(a_)
            wrapCallback(aV.Callback)
        end)
        return registerElement(aU, aV, {
            _title = a3,
            _titleColor = a2,
            _fillHost = a_,
            SetText = function(a5, a6)
                a3.Text = a6
            end,
        }, aZ, "Button")
    end
    function ElementBase:Button(aU)
        aU = resolveOptions(aU, { Title = "Name", Description = "Desc" })
        if (aU.Confirm or aU.HoldToConfirm) and not aU._gated then
            return Library._gateButton(self, aU)
        end
        if getCardMetrics(self).Compact then
            return aT(self, aU)
        end
        local aV = aU.Style == "Primary"
        local aW = aU.Desc and J or I
        local aX, aY = aO(self, "TextButton", aW, aU)
        aX.ClipsDescendants = true
        if aV then
            tween(aX, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.12 }, 0)
            tween(aY, { Color = Theme.Accent }, 0)
            aY.Transparency = 0.4
            aX.MouseEnter:Connect(function()
                tween(aX, { BackgroundTransparency = 0 }, 0.12)
                tween(aY, { Transparency = 0 }, 0.12)
            end)
            aX.MouseLeave:Connect(function()
                tween(aX, { BackgroundTransparency = 0.12 }, 0.25)
                tween(aY, { Transparency = 0.4 }, 0.25)
            end)
        else
            aG(aX, aY)
        end
        local aZ = aV and Theme.AccentDark or Theme.Text
        local a_ = 0
        if aU.Icon then
            aB(aX, aU.Icon, aV and Theme.AccentDark or Theme.Accent, UDim2.new(0, 14, 0.5, 0))
            a_ = 26
        end
        local a0 = aP(aX, aU.Name or "Button", aU.Desc, 30)
        if a_ > 0 then
            for a1, a2 in ipairs(aX:GetChildren()) do
                if a2:IsA("TextLabel") then
                    a2.Position = a2.Position + UDim2.fromOffset(a_, 0)
                    a2.Size = a2.Size - UDim2.fromOffset(a_, 0)
                end
            end
        end
        if aV then
            for a1, a2 in ipairs(aX:GetChildren()) do
                if a2:IsA("TextLabel") then
                    tween(a2, { TextColor3 = aZ }, 0)
                end
            end
        end
        aB(aX, DEFAULT_TAB_ICON, aV and Theme.AccentDark or Theme.Muted, UDim2.new(1, -30, 0.5, 0))
        aX.MouseButton1Click:Connect(function()
            aE(aX)
            wrapCallback(aU.Callback)
        end)
        return registerElement(self, aU, {
            _title = a0,
            _titleColor = aZ,
            _fillHost = aX,
            SetText = function(a1, a2)
                a0.Text = a2
            end,
        }, aX, "Button")
    end
    function ElementBase:Toggle(aU)
        local aV, aW
        aU, aV, aW = aQ(
            self,
            aU,
            { Title = "Name", Description = "Desc", CurrentValue = "Default", Value = "Default" },
            "TextButton",
            56,
            "Toggle"
        )
        local aX = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0.5, 0),
            Size = IsTouch and UDim2.fromOffset(44, 24) or UDim2.fromOffset(36, 20),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Parent = aV,
        })
        AddCorner(aX, UDim.new(1, 0))
        AddStroke(aX, Theme.Stroke)
        local aY = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 3, 0.5, 0),
            Size = IsTouch and UDim2.fromOffset(18, 18) or UDim2.fromOffset(14, 14),
            BackgroundColor3 = Theme.Muted,
            BorderSizePixel = 0,
            Parent = aX,
        })
        AddCorner(aY, UDim.new(1, 0))
        local aZ = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, 24, 1, 24),
            BackgroundTransparency = 1,
            Image = Assets.Glow,
            ImageColor3 = Theme.Accent,
            ImageTransparency = 1,
            ZIndex = 0,
            Parent = aX,
        })
        local a_ = { Value = aU.Default == true }
        local function a0(a1)
            local a2 = a_.Value
            local a3 = a1 and 0.25 or 0
            tween(aX, { BackgroundColor3 = a2 and Theme.Accent or Theme.Surface3 }, a3)
            tween(aZ, { ImageTransparency = a2 and 0.75 or 1 }, a3)
            local a4 = IsTouch and 18 or 14
            tween(aY, {
                Position = a2 and UDim2.new(0, (IsTouch and 44 or 36) - 3 - a4, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                BackgroundColor3 = a2 and Theme.AccentDark or Theme.Muted,
            }, a3, Enum.EasingStyle.Back)
            if a1 then
                tween(aY, { Size = UDim2.fromOffset(a4 + 4, a4 - 2) }, 0.08)
                task.delay(0.08, function()
                    tween(aY, { Size = UDim2.fromOffset(a4, a4) }, 0.2, Enum.EasingStyle.Back)
                end)
            end
        end
        local a1 = false
        function a_:Set(a2, a3)
            a2 = a2 == true
            if a2 == a_.Value then
                return
            end
            a_.Value = a2
            a0(true)
            if not a1 then
                aF(aW)
            end
            if not a3 then
                wrapCallback(aU.Callback, a2)
            end
        end
        function a_:Get()
            return a_.Value
        end
        a0(false)
        aV.MouseButton1Click:Connect(function()
            a1 = true
            a_:Set(not a_.Value)
            a1 = false
        end)
        local a2 = registerElement(self, aU, a_, aV, "Toggle")
        if a_.Value then
            wrapCallback(aU.Callback, true)
        end
        return a2
    end
    function ElementBase:Slider(aU)
        aU = resolveOptions(
            aU,
            { Title = "Name", Description = "Desc", CurrentValue = "Default", Value = "Default", Increment = "Step" }
        )
        local aV = aU.Min or 0
        local aW = aU.Max or 100
        local aX = aU.Step or 1
        local aY = aU.Suffix or ""
        local aZ = aL(aV, aW, aX)
        local a_ = getCardMetrics(self)
        local a0 = a_.Compact
        local a1 = a_.Slider
        local a2, a3 = aO(self, "Frame", a1, aU)
        aG(a2, a3)
        CreateLabel({
            Position = UDim2.fromOffset(14, a0 and 5 or 12),
            Size = UDim2.new(1, -120, 0, 18),
            Text = aU.Name or "Slider",
            TextSize = a_.TextSize,
            Parent = a2,
        })
        local a4 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, a0 and -14 or -10, 0, a0 and 2 or 9),
            Size = UDim2.fromOffset(40, 24),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = a2,
        })
        AddCorner(a4, UDim.new(0, 6))
        local a5 = AddStroke(a4)
        local a6 = CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 13,
            TextColor3 = Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.None,
            Parent = a4,
        })
        local a7 = Create("TextBox", {
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = "",
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Medium,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            Visible = false,
            Parent = a4,
        })
        Create("UISizeConstraint", { MinSize = Vector2.new(14, 0), Parent = a7 })
        local a8 = CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = aY,
            TextSize = 13,
            TextColor3 = Theme.Accent,
            TextTruncate = Enum.TextTruncate.None,
            Visible = false,
            Parent = a4,
        })
        local a9 = Create(
            "TextButton",
            {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = a4,
            }
        )
        local ba = false
        local function bb(bc)
            local bd
            if ba then
                bd = 9 + a7.AbsoluteSize.X / self.Window.Scale.Scale + a8.TextBounds.X + 9
                a8.Position = UDim2.fromOffset(9 + a7.AbsoluteSize.X / self.Window.Scale.Scale, 0)
            else
                bd = a6.TextBounds.X + 18
            end
            bd = math.max(bd, 36)
            if bc then
                a4.Size = UDim2.fromOffset(bd, 24)
            else
                tween(a4, { Size = UDim2.fromOffset(bd, 24) }, 0.2)
            end
        end
        a6:GetPropertyChangedSignal("TextBounds"):Connect(function()
            if not ba then
                bb(false)
            end
        end)
        a7:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if ba then
                bb(false)
            end
        end)
        local bc = Create("Frame", {
            Position = UDim2.new(0, 14, 0, a1 - (a0 and 13 or 18)),
            Size = UDim2.new(1, -28, 0, 5),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Parent = a2,
        })
        AddCorner(bc, UDim.new(1, 0))
        local bd = Create(
            "Frame",
            { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = bc }
        )
        AddCorner(bd, UDim.new(1, 0))
        local be = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(28, 28),
            BackgroundTransparency = 1,
            Image = Assets.Glow,
            ImageColor3 = Theme.Accent,
            ImageTransparency = 0.85,
            ZIndex = 2,
            Parent = bc,
        })
        local bf = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 3,
            Parent = bc,
        })
        AddCorner(bf, UDim.new(1, 0))
        local bg = Create("TextButton", {
            Position = UDim2.new(0, 8, 0, a1 - (a0 and 13 or 18) - (IsTouch and 19 or 13)),
            Size = UDim2.new(1, -16, 0, IsTouch and 40 or 28),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 4,
            Parent = a2,
        })
        local bh = { Value = math.clamp(aU.Default or aV, aV, aW) }
        local bi = false
        a9.MouseEnter:Connect(function()
            tween(a5, { Color = Theme.StrokeHover }, 0.12)
        end)
        a9.MouseLeave:Connect(function()
            if not a7:IsFocused() then
                tween(a5, { Color = Theme.Stroke }, 0.2)
            end
        end)
        a9.MouseButton1Click:Connect(function()
            ba = true
            a7.Text = aZ.format(bh.Value)
            a6.Visible = false
            a7.Visible = true
            a8.Visible = aY ~= ""
            a9.Visible = false
            tween(a5, { Color = Theme.StrokeHover }, 0.12)
            a7:CaptureFocus()
            task.defer(bb, false)
        end)
        a7.FocusLost:Connect(function()
            local bj = tonumber(a7.Text)
            ba = false
            a7.Visible = false
            a8.Visible = false
            a6.Visible = true
            a9.Visible = true
            tween(a5, { Color = Theme.Stroke }, 0.2)
            if bj then
                bh:Set(bj)
            end
            bb(false)
        end)
        bg.MouseEnter:Connect(function()
            if not bi then
                tween(be, { ImageTransparency = 0.78, Size = UDim2.fromOffset(34, 34) }, 0.15)
            end
        end)
        bg.MouseLeave:Connect(function()
            if not bi then
                tween(be, { ImageTransparency = 0.85, Size = UDim2.fromOffset(28, 28) }, 0.2)
            end
        end)
        local bj = aZ.snap
        local function bk()
            return (aW - aV) == 0 and 0 or (bh.Value - aV) / (aW - aV)
        end
        local function bl(bm, bn, bo)
            bo = bo or Enum.EasingStyle.Linear
            tween(bd, { Size = UDim2.new(bm, 0, 1, 0) }, bn, bo)
            tween(bf, { Position = UDim2.new(bm, 0, 0.5, 0) }, bn, bo)
            tween(be, { Position = UDim2.new(bm, 0, 0.5, 0) }, bn, bo)
        end
        local function bm(bn, bo)
            bl(bk(), bn, bo)
            a6.Text = aZ.format(bh.Value) .. aY
        end
        local function bn(bo)
            local bp = bk()
            local bq = math.max(bc.AbsoluteSize.X, 1)
            local br = (bp >= bo and 1 or -1) * (5 / bq)
            bl(math.clamp(bp + br, 0, 1), 0.22, Enum.EasingStyle.Quint)
            task.delay(0.22, function()
                if not bi then
                    bl(bk(), 0.18, Enum.EasingStyle.Quint)
                end
            end)
            a6.Text = aZ.format(bh.Value) .. aY
        end
        local function bo()
            tween(bf, { Size = UDim2.fromOffset(14, 12) }, 0.08)
            tween(be, { Size = UDim2.fromOffset(32, 32), ImageTransparency = 0.78 }, 0.12)
            task.delay(0.1, function()
                tween(bf, { Size = UDim2.fromOffset(12, 12) }, 0.25, Enum.EasingStyle.Quint)
                tween(be, { Size = UDim2.fromOffset(28, 28), ImageTransparency = 0.85 }, 0.25)
            end)
        end
        function bh:Set(bp, bq)
            bp = bj(tonumber(bp) or aV)
            if bp == bh.Value then
                return
            end
            local br = bk()
            bh.Value = bp
            if bi then
                bm(0.05)
            else
                bn(br)
                bo()
                aF(a3)
            end
            if not bq then
                wrapCallback(aU.Callback, bp)
            end
        end
        function bh:Get()
            return bh.Value
        end
        local function bp(bq)
            local br = math.clamp((bq - bc.AbsolutePosition.X) / bc.AbsoluteSize.X, 0, 1)
            bh:Set(aV + (aW - aV) * br)
        end
        bg.InputBegan:Connect(function(bq)
            if isMouseButton(bq) then
                bi = true
                bh.Dragging = true
                tween(bf, { Size = UDim2.fromOffset(16, 16) }, 0.15, Enum.EasingStyle.Back)
                tween(be, { Size = UDim2.fromOffset(44, 44), ImageTransparency = 0.7 }, 0.15)
                bp(getMousePosition().X)
            end
        end)
        self.Window:_listen("Changed", function(bq)
            if bi and isMouseMovement(bq) then
                bp(getMousePosition().X)
            end
        end, bh)
        self.Window:_listen("Ended", function(bq)
            if bi and isMouseButton(bq) then
                bi = false
                bh.Dragging = false
                tween(bf, { Size = UDim2.fromOffset(12, 12) }, 0.2)
                tween(be, { Size = UDim2.fromOffset(28, 28), ImageTransparency = 0.85 }, 0.2)
                wrapCallback(aU.OnRelease, bh.Value)
            end
        end, bh)
        bh.Value = bj(bh.Value)
        bm(0)
        task.defer(bb, true)
        return registerElement(self, aU, bh, a2, "Slider")
    end
    function ElementBase:Dropdown(aU)
        aU = resolveOptions(aU, {
            Title = "Name",
            Description = "Desc",
            CurrentOption = "Default",
            Value = "Default",
            MultipleOptions = "Multi",
            Values = "Options",
        })
        if aU.Multi and type(aU.Default) ~= "table" and aU.Default ~= nil then
            aU.Default = { aU.Default }
        elseif not aU.Multi and type(aU.Default) == "table" then
            aU.Default = aU.Default[1]
        end
        local aV = aU.Multi == true
        local aW = aU.Options or {}
        local aX, aY, aZ
        aU, aX, aY, aZ = aQ(self, aU, {}, "Frame")
        local a_ = getCardMetrics(self)
        local a0 = a_.Compact
        local a1 = a_.Chip
        local a2 = self.Window
        local a3 = IsTouch and 40 or 30
        local a4 = aU.MaxRows or 6
        local a5 = a0 and aU.Stacked == true
        local a6 = 2
        if a5 then
            a6 = (aU.Name or "") ~= "" and 20 or 2
            a1 = IsTouch and 34 or 30
            aZ = a6 + a1 + 4
            aX.Size = UDim2.new(1, 0, 0, aZ)
        end
        local a7 = Create(
            "TextButton",
            {
                Size = UDim2.new(1, 0, 0, aZ),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = aX,
            }
        )
        local a8, a9
        if not a5 then
            a8, a9 = aP(a7, aU.Name or "Dropdown", aU.Desc, 180, a_)
        elseif a6 > 2 then
            a8 = CreateLabel({
                Position = UDim2.fromOffset(14, 1),
                Size = UDim2.new(1, -28, 0, 16),
                Text = aU.Name,
                TextSize = a_.TextSize,
                Parent = a7,
            })
        end
        local ba = Create("Frame", {
            AnchorPoint = a5 and Vector2.zero or Vector2.new(1, 0.5),
            Position = a5 and UDim2.fromOffset(14, a6) or UDim2.new(1, a0 and -14 or -10, 0.5, 0),
            Size = UDim2.fromOffset(60, a1),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = a7,
        })
        AddCorner(ba, UDim.new(0, 6))
        local bb = AddStroke(ba)
        local bc = CreateLabel({
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -34, 1, 0),
            TextColor3 = Theme.Muted,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.None,
            ClipsDescendants = true,
            Parent = ba,
        })
        local bd = aC(ba, 1, -6)
        local be = CreateLabel({
            Size = UDim2.fromOffset(0, a1),
            AutomaticSize = Enum.AutomaticSize.X,
            TextSize = 13,
            Visible = false,
            Parent = ba,
        })
        local bf = ""
        local function bg()
            local bh = (a5 and aX.AbsoluteSize.X / a2.Scale.Scale - 28 or a0 and aN(aX, a2) or 190) - 10 - 34
            be.Text = bf
            if be.TextBounds.X <= bh then
                return bf
            end
            local bi = bf
            while #bi > 1 do
                bi = bi:sub(1, -2)
                be.Text = bi .. ".."
                if be.TextBounds.X <= bh then
                    return bi .. ".."
                end
            end
            return ".."
        end
        local function bh(bi)
            if a5 then
                ba.Size = UDim2.new(1, -28, 0, a1)
                return
            end
            local bj
            if a0 then
                bj = aN(aX, a2)
            else
                bj = math.clamp(bc.TextBounds.X + 10 + 34, 60, 190)
            end
            aR(a8, a9, bj + (a0 and 24 or 20))
            if bi then
                ba.Size = UDim2.fromOffset(bj, a1)
            else
                tween(ba, { Size = UDim2.fromOffset(bj, a1) }, 0.2)
            end
        end
        bc:GetPropertyChangedSignal("TextBounds"):Connect(function()
            if not a0 then
                bh(false)
            end
        end)
        if a0 then
            local bi, bj = 0, false
            aX:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                local bk = aX.AbsoluteSize.X
                if bk == bi then
                    return
                end
                bi = bk
                bh(true)
                if not bj then
                    bj = true
                    task.delay(0.12, function()
                        bj = false
                        bc.Text = bg()
                    end)
                end
            end)
        end
        local bi = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.fromOffset(220, 0),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 45,
            Parent = a2.Body,
        })
        bi:SetAttribute("NoDrag", true)
        local bj = Create("ImageLabel", {
            Position = UDim2.fromOffset(-18, -12),
            Size = UDim2.new(1, 36, 1, 36),
            BackgroundTransparency = 1,
            Image = Assets.Shadow,
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            Parent = bi,
        })
        local bk = Create(
            "Frame",
            {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Theme.Background,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = bi,
            }
        )
        AddCorner(bk, UDim.new(0, 10))
        local bl = AddStroke(bk, Theme.Stroke, 1)
        CreateFrame(bk)
        local bm = Create("Frame", { Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1, Parent = bk })
        AddPadding(bm, 8, 8, 8, 8)
        local bn = Create(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Parent = bm }
        )
        AddCorner(bn, UDim.new(0, 7))
        local bo = AddStroke(bn)
        local bp, bq = aB(bn, "search", Theme.Muted, UDim2.new(0, 10, 0.5, 0))
        bp.Size = UDim2.fromOffset(14, 14)
        local br = Create("TextBox", {
            Position = UDim2.fromOffset(32, 0),
            Size = UDim2.new(1, -40, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = aU.SearchPlaceholder or "Search",
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            Parent = bn,
        })
        br.Focused:Connect(function()
            tween(bo, { Color = Theme.StrokeHover }, 0.15)
            tween(bq, { ImageColor3 = Theme.Accent }, 0.15)
        end)
        br.FocusLost:Connect(function()
            tween(bo, { Color = Theme.Stroke }, 0.2)
            tween(bq, { ImageColor3 = Theme.Muted }, 0.2)
        end)
        local bs =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Visible = aV, Parent = bm })
        local function bt(bu, bv)
            local bw = Create("TextButton", {
                Position = bv,
                Size = UDim2.new(0.5, -3, 1, 0),
                BackgroundColor3 = Theme.Surface3,
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                Parent = bs,
            })
            AddCorner(bw, UDim.new(0, 6))
            local bx = AddStroke(bw)
            CreateLabel({
                Size = UDim2.fromScale(1, 1),
                Text = bu,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = bw,
            })
            bw.MouseEnter:Connect(function()
                tween(bw, { BackgroundTransparency = 0.05 }, 0.15)
                tween(bx, { Color = Theme.StrokeHover }, 0.15)
            end)
            bw.MouseLeave:Connect(function()
                tween(bw, { BackgroundTransparency = 0.35 }, 0.25)
                tween(bx, { Color = Theme.Stroke }, 0.25)
            end)
            bw.MouseButton1Click:Connect(function()
                aE(bw)
            end)
            return bw
        end
        local bu = bt(aU.SelectAllText or "Select all", UDim2.fromOffset(0, 0))
        local bv = bt(aU.ClearAllText or "Clear all", UDim2.new(0.5, 3, 0, 0))
        local bw = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 0, 100),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = IsTouch and 4 or 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(),
            Parent = bm,
        })
        local bx = CreateLabel({
            Size = UDim2.new(1, 0, 0, a3),
            Text = aU.NoResultsText or "No results",
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            LayoutOrder = 0,
            Visible = false,
            Parent = bw,
        })
        local by = { Open = false }
        local bz = {}
        local bA = ""
        local bB = {}
        local bC = {}
        local bD = {}
        local bE = a3 + 2
        local function bF(bG)
            local bH = bD[bG]
            if bH == nil then
                bH = string.lower(tostring(bG))
                bD[bG] = bH
            end
            return bH
        end
        local function bG(bH)
            return bA == "" or string.find(bF(bH), bA, 1, true) ~= nil
        end
        local function bH(bI)
            return (bI:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
        end
        local function bI(bJ)
            local bK = tostring(bJ)
            local bL = bA ~= "" and string.find(string.lower(bK), bA, 1, true)
            if not bL then
                return bH(bK)
            end
            local bM = bL + #bA - 1
            return bH(bK:sub(1, bL - 1))
                .. '<font color="#'
                .. (Theme and Theme.Accent or Color3.fromRGB(128, 160, 246)):ToHex()
                .. '"><b>'
                .. bH(bK:sub(bL, bM))
                .. "</b></font>"
                .. bH(bK:sub(bM + 1))
        end
        if aV then
            for bJ, bK in ipairs(aU.Default or {}) do
                bz[bK] = true
            end
        elseif aU.Default ~= nil then
            bz[aU.Default] = true
        end
        local function bJ()
            if aV then
                local bK = {}
                for bL, bM in ipairs(aW) do
                    if bz[bM] then
                        table.insert(bK, bM)
                    end
                end
                return bK
            end
            for bK, bL in ipairs(aW) do
                if bz[bL] then
                    return bL
                end
            end
            return nil
        end
        local function bK(bL, bM)
            local bN, bO = bL.On == true, bL.Hover == true
            tween(bL.Frame, {
                BackgroundColor3 = bN and Theme.Accent or Theme.Surface3,
                BackgroundTransparency = bN and (bO and 0.8 or 0.88) or (bO and 0.55 or 1),
            }, bM)
            tween(bL.Label, { TextColor3 = (bN or bO) and Theme.Text or Theme.Muted }, bM)
        end
        local function bL(bM, bN)
            local bO = bz[bM.Option] == true
            if bM.On == bO and bN then
                return
            end
            bM.On = bO
            local bP = bN and 0.18 or 0
            bK(bM, bP)
            if aV then
                tween(bM.Box, { BackgroundColor3 = bO and Theme.Accent or Theme.Surface2 }, bP)
                tween(bM.BoxStroke, { Color = bO and Theme.Accent or Theme.Stroke }, bP)
            else
                tween(
                    bM.Bar,
                    { BackgroundTransparency = bO and 0 or 1, Size = UDim2.fromOffset(3, bO and a3 - 14 or 4) },
                    bN and 0.3 or 0,
                    Enum.EasingStyle.Quint
                )
            end
            tween(bM.Check, { ImageTransparency = bO and 0 or 1 }, bP)
            if bN and bO then
                bM.CheckScale.Scale = 0.5
                tween(bM.CheckScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Back)
            else
                bM.CheckScale.Scale = 1
            end
        end
        local function bM(bN)
            local bO = bJ()
            if #aW == 0 then
                bf = aU.EmptyText or "None"
            elseif aV then
                if #bO > 2 then
                    bf = tostring(bO[1]) .. ", " .. tostring(bO[2]) .. "  +" .. (#bO - 2)
                else
                    bf = #bO > 0 and table.concat(bO, ", ") or (aU.NoneText or "None")
                end
            else
                bf = bO ~= nil and tostring(bO) or (aU.NoneText or "None")
            end
            bc.Text = bg()
            local bP = #aW > 0 and (if aV then #bO > 0 else bO ~= nil)
            tween(bc, { TextColor3 = bP and Theme.Text or Theme.Muted }, bN and 0.15 or 0)
            for bQ, bR in ipairs(bB) do
                if bR.Option ~= nil then
                    bL(bR, bN)
                end
            end
        end
        local bN
        local function bO()
            return #bC
        end
        local bP = true
        local bQ = Vector2.new(220, 120)
        local bR = false
        local function bS(bT)
            bP = aU.Searchable ~= false and #aW > (aU.SearchAfter or 0)
            bn.Visible = bP
            local bU = 0
            if bP then
                bU += 38
            end
            bs.Position = UDim2.fromOffset(0, bU)
            if aV and #aW > 0 then
                bs.Visible = true
                bU += 34
            else
                bs.Visible = false
            end
            local bV = bO()
            bx.Visible = bV == 0
            local bW = math.clamp(bV, 1, a4)
            local bX = bW * a3 + (bW - 1) * 2
            bw.CanvasSize = UDim2.fromOffset(0, math.max(bV, 1) * (a3 + 2) - 2)
            local bY = a2.Scale.Scale
            local bZ = a2:_popupHost(aX)
            local b_ = bZ.AbsoluteSize.Y / bY
            local b0 = (ba.AbsolutePosition.Y - bZ.AbsolutePosition.Y) / bY
            local b1 = math.max(b_ - (b0 + ba.AbsoluteSize.Y / bY) - 14, b0 - 14) - bU - 16
            if b1 >= a3 then
                bX = math.min(bX, b1)
            end
            bw.Position = UDim2.fromOffset(0, bU)
            bw.Size = UDim2.new(1, 0, 0, bX)
            bN()
            local b2 = math.max(math.floor(ba.AbsoluteSize.X / bY), aU.PopupWidth or 210)
            local b3 = bZ.AbsoluteSize.X / bY
            b2 = math.min(b2, math.max(b3 - 16, 120))
            bQ = Vector2.new(b2, bU + bX + 16)
            bm.Size = UDim2.new(1, 0, 0, bQ.Y)
            if not bR then
                return
            end
            if bT then
                bi.Size = UDim2.fromOffset(bQ.X, bQ.Y)
            else
                tween(bi, { Size = UDim2.fromOffset(bQ.X, bQ.Y) }, 0.22, Enum.EasingStyle.Quint)
            end
        end
        local function bT()
            if bA == "" then
                bC = aW
            else
                bC = {}
                for bU, bV in ipairs(aW) do
                    if bG(bV) then
                        table.insert(bC, bV)
                    end
                end
            end
            bN()
        end
        local bU = nil
        local function bV()
            local bW = a2:_popupHost(aX)
            local bX = a2.Scale.Scale
            if bU then
                local bY = ba.AbsolutePosition + ba.AbsoluteSize / 2
                if not getAbsoluteBounds(bY, bU) then
                    by:SetOpen(false)
                    return
                end
            end
            local bY = bW.AbsoluteSize / bX
            local bZ = (ba.AbsolutePosition - bW.AbsolutePosition) / bX
            local b_ = ba.AbsoluteSize / bX
            local b0 = math.clamp(bZ.X + b_.X, bQ.X + 8, math.max(bY.X - 8, bQ.X + 8))
            local b1 = bZ.Y + b_.Y + 6
            if b1 + bQ.Y > bY.Y - 8 and bZ.Y - 6 - bQ.Y >= 8 then
                bi.AnchorPoint = Vector2.new(1, 1)
                bi.Position = UDim2.fromOffset(b0, bZ.Y - 6)
                bm.AnchorPoint = Vector2.new(0, 1)
                bm.Position = UDim2.fromScale(0, 1)
            else
                bi.AnchorPoint = Vector2.new(1, 0)
                bi.Position = UDim2.fromOffset(b0, b1)
                bm.AnchorPoint = Vector2.zero
                bm.Position = UDim2.fromScale(0, 0)
            end
        end
        local bW = nil
        local bX = 0
        local bY = nil
        local function bZ()
            if bY then
                bY.ScrollingEnabled = true
                bY = nil
            end
        end
        local function b_()
            bw.CanvasPosition = Vector2.zero
            if aV then
                return
            end
            local b0 = bJ()
            if b0 == nil then
                return
            end
            local b1 = table.find(bC, b0)
            if b1 then
                bw.CanvasPosition = Vector2.new(0, math.max(0, (b1 - 2) * bE))
            end
        end
        local function b0(b1)
            if b1 == by.Open then
                return
            end
            by.Open = b1
            bd:Set(b1)
            tween(bb, { Color = b1 and Theme.Accent or Theme.Stroke, Transparency = b1 and 0.35 or 0 }, 0.2)
            tween(ba, { BackgroundColor3 = b1 and Theme.Surface2 or Theme.Surface }, 0.2)
            bX += 1
            if b1 then
                if a2._closePopup and a2._closePopup ~= by._close then
                    a2._closePopup()
                end
                a2._closePopup = by._close
                bU = aX:FindFirstAncestorWhichIsA("ScrollingFrame")
                if bU and bU.ScrollingEnabled then
                    bY = bU
                    bU.ScrollingEnabled = false
                end
                bi.Parent = a2:_popupHost(aX)
                bA = ""
                br.Text = ""
                br.PlaceholderText = aU.SearchPlaceholder or (#aW > 6 and ("Search " .. #aW .. " options") or "Search")
                bT()
                bS(true)
                bM(false)
                b_()
                bR = true
                bi.Size = UDim2.fromOffset(bQ.X, 0)
                bV()
                bi.Visible = true
                tween(bi, { Size = UDim2.fromOffset(bQ.X, bQ.Y) }, 0.3, Enum.EasingStyle.Quint)
                tween(bl, { Transparency = 0 }, 0.12)
                tween(bj, { ImageTransparency = 0.4 }, 0.3)
                if not bW then
                    bW = a2:_listen("Render", bV)
                end
            else
                if a2._closePopup == by._close then
                    a2._closePopup = nil
                end
                bZ()
                if br:IsFocused() then
                    br:ReleaseFocus()
                end
                bR = false
                tween(bi, { Size = UDim2.fromOffset(bQ.X, 0) }, 0.2, Enum.EasingStyle.Quint)
                tween(bj, { ImageTransparency = 1 }, 0.16)
                local b2 = bX
                task.delay(0.14, function()
                    if bX == b2 and not by.Open then
                        tween(bl, { Transparency = 1 }, 0.06)
                    end
                end)
                task.delay(0.21, function()
                    if bX == b2 and not by.Open then
                        bi.Visible = false
                        if bW then
                            bW()
                            bW = nil
                        end
                    end
                end)
            end
        end
        by._close = function()
            b0(false)
        end
        local function b1()
            bM(true)
            wrapCallback(aU.Callback, bJ())
        end
        local function b2()
            local b3 = Create("TextButton", {
                Size = UDim2.new(1, -6, 0, a3),
                BackgroundColor3 = Theme.Surface3,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Visible = false,
                Parent = bw,
            })
            AddCorner(b3, UDim.new(0, 7))
            local b4, b5, b6, b7
            if aV then
                b4 = Create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 8, 0.5, 0),
                    Size = UDim2.fromOffset(18, 18),
                    BackgroundColor3 = Theme.Surface2,
                    BorderSizePixel = 0,
                    Parent = b3,
                })
                AddCorner(b4, UDim.new(0, 5))
                b5 = AddStroke(b4, Theme.Stroke)
                b7 = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundTransparency = 1,
                    ImageColor3 = Theme.AccentDark,
                    ImageTransparency = 1,
                    ScaleType = Enum.ScaleType.Fit,
                    Parent = b4,
                })
            else
                b6 = Create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 3, 0.5, 0),
                    Size = UDim2.fromOffset(3, 4),
                    BackgroundColor3 = Theme.Accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Parent = b3,
                })
                AddCorner(b6, UDim.new(1, 0))
                b7 = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -10, 0.5, 0),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundTransparency = 1,
                    ImageColor3 = Theme.Accent,
                    ImageTransparency = 1,
                    ScaleType = Enum.ScaleType.Fit,
                    Parent = b3,
                })
            end
            applyIcon(b7, "check")
            local b8 = Create("UIScale", { Parent = b7 })
            local b9 = CreateLabel({
                Position = UDim2.fromOffset(aV and 36 or 14, 0),
                Size = UDim2.new(1, aV and -44 or -46, 1, 0),
                Text = "",
                TextSize = 13,
                TextColor3 = Theme.Muted,
                RichText = true,
                Parent = b3,
            })
            local ca = {
                Option = nil,
                Frame = b3,
                Box = b4,
                BoxStroke = b5,
                Bar = b6,
                Check = b7,
                CheckScale = b8,
                Label = b9,
                On = nil,
                Hover = false,
            }
            local cb = setupDragging(b3, function()
                return bw
            end)
            b3.MouseEnter:Connect(function()
                if isLastInputTouch() then
                    return
                end
                ca.Hover = true
                bK(ca, 0.15)
                if b5 and not bz[ca.Option] then
                    tween(b5, { Color = Theme.StrokeHover }, 0.15)
                end
            end)
            b3.MouseLeave:Connect(function()
                ca.Hover = false
                bK(ca, 0.25)
                if b5 and not bz[ca.Option] then
                    tween(b5, { Color = Theme.Stroke }, 0.25)
                end
            end)
            b3.MouseButton1Click:Connect(function()
                local cc = ca.Option
                if cc == nil or not cb() then
                    return
                end
                if bz[cc] then
                    if not aV and aU.AllowNone == false then
                        b0(false)
                        return
                    end
                    bz[cc] = nil
                else
                    if not aV then
                        bz = {}
                    end
                    bz[cc] = true
                end
                b1()
                if not aV then
                    b0(false)
                end
            end)
            return ca
        end
        bN = function()
            if not by.Open then
                return
            end
            local b3 = math.max(math.floor(bw.CanvasPosition.Y / bE), 0) + 1
            local b4 = math.ceil(bw.Size.Y.Offset / bE) + 1
            for b5 = 1, math.max(b4, #bB) do
                local b6 = b3 + b5 - 1
                local b7 = b5 <= b4 and bC[b6] or nil
                local b8 = bB[b5]
                if b7 == nil then
                    if b8 then
                        b8.Frame.Visible = false
                        b8.Option = nil
                    end
                else
                    if not b8 then
                        b8 = b2()
                        bB[b5] = b8
                    end
                    b8.Frame.Position = UDim2.fromOffset(0, (b6 - 1) * bE)
                    local b9 = bI(b7)
                    local ca = b8.Option ~= b7
                    if ca or b8.Text ~= b9 then
                        b8.Text = b9
                        b8.Label.Text = b9
                    end
                    if ca then
                        b8.Option = b7
                        b8.On = nil
                        bL(b8, false)
                    end
                    b8.Frame.Visible = true
                end
            end
        end
        bw:GetPropertyChangedSignal("CanvasPosition"):Connect(bN)
        local function b3()
            table.clear(bD)
            for b4, b5 in ipairs(bB) do
                b5.Option = nil
            end
            bT()
            if by.Open then
                bS(false)
            end
        end
        bu.MouseButton1Click:Connect(function()
            for b4, b5 in ipairs(bC) do
                bz[b5] = true
            end
            b1()
        end)
        bv.MouseButton1Click:Connect(function()
            bz = {}
            b1()
        end)
        function by:Set(b4, b5)
            bz = {}
            if aV then
                for b6, b7 in ipairs(type(b4) == "table" and b4 or { b4 }) do
                    bz[b7] = true
                end
            elseif b4 ~= nil then
                bz[b4] = true
            end
            bM(by.Open)
            aF(aY)
            if not b5 then
                wrapCallback(aU.Callback, bJ())
            end
        end
        function by:Get()
            return bJ()
        end
        local function b4(b5, b6)
            if type(b5) ~= "table" or type(b6) ~= "table" then
                return b5 == b6
            end
            if #b5 ~= #b6 then
                return false
            end
            for b7, b8 in ipairs(b5) do
                if b6[b7] ~= b8 then
                    return false
                end
            end
            return true
        end
        function by:Refresh(b5, b6, b7)
            local b8 = bJ()
            aW = b5 or {}
            if not b6 then
                bz = {}
            end
            b3()
            bM(false)
            if not b7 and not b4(b8, bJ()) then
                wrapCallback(aU.Callback, bJ())
            end
        end
        function by:SetOptions(b5, b6)
            local b7, b8 = true, false
            if type(b6) == "boolean" then
                b7 = b6
            elseif type(b6) == "table" then
                local b9 = b6.KeepSelection
                if b9 == nil then
                    b9 = b6.keepSelection
                end
                if b9 ~= nil then
                    b7 = b9 ~= false
                end
                b8 = b6.Silent == true or b6.silent == true
            end
            by:Refresh(b5, b7, b8)
        end
        function by:GetOptions()
            return table.clone(aW)
        end
        function by:_saveValue()
            local b5 = bJ()
            if aV then
                local b6 = {}
                for b7, b8 in ipairs(b5) do
                    b6[b8] = true
                end
                for b7 in pairs(bz) do
                    if not b6[b7] then
                        table.insert(b5, b7)
                    end
                end
                return b5
            end
            if b5 == nil then
                b5 = next(bz)
            end
            return b5
        end
        function by:SetOpen(b5)
            b0(b5 == true)
        end
        local b5 = setupDragging(a7, function()
            return aX:FindFirstAncestorWhichIsA("ScrollingFrame")
        end)
        a7.MouseButton1Click:Connect(function()
            if b5() then
                b0(not by.Open)
            end
        end)
        a7.MouseEnter:Connect(function()
            if not by.Open and not isLastInputTouch() then
                tween(bb, { Color = Theme.StrokeHover }, 0.15)
                tween(ba, { BackgroundColor3 = Theme.Surface2 }, 0.15)
            end
        end)
        a7.MouseLeave:Connect(function()
            if not by.Open then
                tween(bb, { Color = Theme.Stroke }, 0.25)
                tween(ba, { BackgroundColor3 = Theme.Surface }, 0.25)
            end
        end)
        br:GetPropertyChangedSignal("Text"):Connect(function()
            bA = string.lower(br.Text)
            bw.CanvasPosition = Vector2.zero
            bT()
            if by.Open then
                bS(false)
            end
        end)
        by._listeners = {
            function()
                b0(false)
                bZ()
                if bW then
                    bW()
                    bW = nil
                end
                bi:Destroy()
            end,
        }
        a2:_listen("Began", function(b6)
            if not by.Open then
                return
            end
            if b6.KeyCode == Enum.KeyCode.Escape then
                b0(false)
            elseif isMouseButton(b6) then
                local b7 = getMousePosition()
                if not getAbsoluteBounds(b7, bi) and not getAbsoluteBounds(b7, a7) then
                    b0(false)
                end
            end
        end, by)
        b3()
        bM(false)
        task.defer(bh, true)
        return registerElement(self, aU, by, aX, "Dropdown")
    end
    Library._amountSuffixes =
        { Library = 1e3, registerElement = 1e6, UserInputService = 1e9, FONT_SOURCES = 1e12, qa = 1e15, qi = 1e18 }
    function Library._parseAmount(aU)
        aU = string.lower(tostring(aU)):gsub("[%s,_%$]", "")
        aU = aU:gsub("kg$", ""):gsub("/s$", "")
        local aV = tonumber(aU)
        if aV then
            return aV
        end
        local aW, aX = aU:match("^(.-)(%a+)$")
        local aY = aX and Library._amountSuffixes[aX]
        aV = aW and tonumber(aW)
        if aV and aY then
            return aV * aY
        end
        return nil
    end
    function ElementBase:Input(aU)
        local aV, aW, aX, aY, aZ
        aU, aV, aW, aX, aY, aZ = aQ(
            self,
            aU,
            {
                Title = "Name",
                Description = "Desc",
                PlaceholderText = "Placeholder",
                CurrentValue = "Default",
                Value = "Default",
            },
            "Frame",
            160,
            "Input"
        )
        local a_ = getCardMetrics(self).Compact
        local a0 = a_ and getCardMetrics(self).Chip + 2 or 30
        local a1 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, a_ and -14 or -10, 0.5, 0),
            Size = UDim2.fromOffset(170, a0),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Parent = aV,
        })
        AddCorner(a1, UDim.new(0, 6))
        local a2 = AddStroke(a1)
        local a3 = aU.Icon
        if a3 then
            aB(a1, a3, Theme.Muted, UDim2.new(0, 8, 0.5, 0))
        end
        local a4 = Create("TextBox", {
            Position = UDim2.fromOffset(a3 and 30 or 8, 0),
            Size = UDim2.new(1, a3 and -38 or -16, 1, 0),
            BackgroundTransparency = 1,
            Text = aU.Default or "",
            PlaceholderText = aU.Placeholder or "",
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = a_ and 13 or 14,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            TextTruncate = Enum.TextTruncate.None,
            ClipsDescendants = true,
            Parent = a1,
        })
        a1.ClipsDescendants = true
        local a5 = a4.Text
        local a6 = aU.Numeric and Library._parseAmount(a5) or nil
        if aU.Numeric and not a6 then
            a5 = ""
        end
        local a7 = false
        local a8 = (a3 and 30 or 8) + 8
        local function a9(ba)
            local bb
            if a_ then
                bb = aN(aV, self.Window)
            else
                local bc = aV.AbsoluteSize.X / self.Window.Scale.Scale
                local bd = math.clamp(bc - 14 - 110 - 20, 100, 200)
                local be = a4.TextBounds.X
                if #a4.Text == 0 then
                    be = math.min(a4.TextBounds.X, 90)
                end
                bb = math.clamp(be + a8 + 12, 90, bd) + (a7 and 8 or 0)
                bb = math.min(bb, bd + 8)
            end
            aR(aY, aZ, bb + (a_ and 24 or 20))
            if ba then
                a1.Size = UDim2.fromOffset(bb, a0)
            else
                tween(a1, { Size = UDim2.fromOffset(bb, a0) }, 0.18)
            end
        end
        local ba = 0
        aV:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if aV.AbsoluteSize.X ~= ba then
                ba = aV.AbsoluteSize.X
                a9(true)
            end
        end)
        a4:GetPropertyChangedSignal("Text"):Connect(function()
            a9(false)
        end)
        a4:GetPropertyChangedSignal("TextBounds"):Connect(function()
            a9(false)
        end)
        task.defer(a9, true)
        a4.Focused:Connect(function()
            a7 = true
            tween(a2, { Color = Theme.StrokeHover }, 0.15)
            a9(false)
        end)
        a4.FocusLost:Connect(function(bb)
            a7 = false
            tween(a2, { Color = Theme.Stroke }, 0.15)
            a9(false)
            if aU.Numeric then
                local bc = Library._parseAmount(a4.Text)
                if not bc then
                    a4.Text = a5
                    return
                end
                a5, a6 = a4.Text, bc
                wrapCallback(aU.Callback, bc, bb)
                return
            end
            wrapCallback(aU.Callback, a4.Text, bb)
        end)
        return registerElement(self, aU, {
            Set = function(bb, bc, bd)
                local be = a4.Text
                a4.Text = tostring(bc == nil and "" or bc)
                if aU.Numeric then
                    local bf = Library._parseAmount(a4.Text)
                    if bf then
                        a5, a6 = a4.Text, bf
                    else
                        a4.Text = a5
                        return
                    end
                end
                aF(aW)
                if not bd and a4.Text ~= be then
                    wrapCallback(aU.Callback, aU.Numeric and a6 or a4.Text, false)
                end
            end,
            Get = function()
                if aU.Numeric then
                    return a6
                end
                return a4.Text
            end,
            _saveValue = aU.Numeric and function()
                return a5
            end or nil,
        }, aV, "Input")
    end
    function ElementBase:Keybind(aU)
        local aV, aW, aX, aY, aZ
        aU, aV, aW, aX, aY, aZ = aQ(
            self,
            aU,
            { Title = "Name", Description = "Desc", CurrentKeybind = "Default", Value = "Default" },
            "Frame",
            110,
            "Keybind"
        )
        if type(aU.Default) == "string" then
            aU.Default = Enum.KeyCode[aU.Default]
        end
        local a_ = getCardMetrics(self).Compact
        local a0 = getCardMetrics(self).Chip
        local a1 = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, a_ and -14 or -10, 0.5, 0),
            Size = UDim2.fromOffset(44, a0),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Parent = aV,
        })
        AddCorner(a1, UDim.new(0, 6))
        local a2 = AddStroke(a1)
        local a3 = CreateLabel({
            Size = UDim2.new(1, 0, 1, 0),
            TextSize = 13,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.None,
            Parent = a1,
        })
        local a4 = { Value = aU.Default, Listening = false }
        local function a5(a6)
            local a7 = math.max(a3.TextBounds.X + 20, IsTouch and 44 or 36)
            aR(aY, aZ, a7 + (a_ and 24 or 20))
            if a6 then
                a1.Size = UDim2.fromOffset(a7, a0)
            else
                tween(a1, { Size = UDim2.fromOffset(a7, a0) }, 0.2)
            end
        end
        a3:GetPropertyChangedSignal("TextBounds"):Connect(function()
            a5(false)
        end)
        local function a6()
            a3.Text = a4.Listening and "..." or keycodeToName(a4.Value)
            tween(a2, { Color = a4.Listening and Theme.StrokeHover or Theme.Stroke }, 0.15)
            tween(a3, { TextColor3 = a4.Listening and Theme.Accent or Theme.Muted }, 0.15)
        end
        function a4:Set(a7, a8)
            local a9 = a4.Listening
            a4.Value = a7
            a4.Listening = false
            a6()
            if not a9 then
                aF(aW)
            end
            if not a8 then
                wrapCallback(aU.OnChanged, a7)
            end
        end
        a1.MouseButton1Click:Connect(function()
            a4.Listening = not a4.Listening
            a6()
        end)
        self.Window:_listen("Began", function(a7, a8)
            if a7.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            if a4.Listening then
                self.Window._consumedKey = a7.KeyCode
                self.Window._consumedAt = os.clock()
                if a7.KeyCode == Enum.KeyCode.Escape then
                    a4.Listening = false
                    a6()
                else
                    a4:Set(a7.KeyCode)
                end
                return
            end
            if not a8 and a4.Value ~= nil and a7.KeyCode == a4.Value then
                wrapCallback(aU.Callback, a7.KeyCode)
            end
        end, a4)
        a6()
        task.defer(a5, true)
        function a4:Get()
            return a4.Value
        end
        a4._onHide = function()
            if a4.Listening then
                a4.Listening = false
                a6()
            end
        end
        return registerElement(self, aU, a4, aV, "Keybind")
    end
    function ElementBase:ColorPicker(aU)
        local aV = 194
        local aW, aX, aY
        aU, aW, aX, aY = aQ(
            self,
            aU,
            { Title = "Name", Description = "Desc", Color = "Default", CurrentValue = "Default", Value = "Default" },
            "Frame"
        )
        aW.ClipsDescendants = true
        local aZ = getCardMetrics(self)
        local a_ = aZ.Compact
        local a0 = Create(
            "TextButton",
            {
                Size = UDim2.new(1, 0, 0, aY),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = aW,
            }
        )
        aP(a0, aU.Name or "Color", aU.Desc, 140, aZ)
        local a1 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, a_ and -38 or -34, 0.5, 0),
            Size = UDim2.fromOffset(22, 22),
            BorderSizePixel = 0,
            Parent = a0,
        })
        AddCorner(a1, UDim.new(0, 6))
        AddStroke(a1, Theme.Stroke)
        local a2 = CreateLabel({
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, a_ and -68 or -64, 0.5, 0),
            Size = UDim2.fromOffset(64, 16),
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = a0,
        })
        local a3 = aC(a0, 1, a_ and -14 or -12)
        local a4 = Create("Frame", {
            Position = UDim2.fromOffset(14, aY + 2),
            Size = UDim2.new(1, -28, 0, aV - 12),
            BackgroundTransparency = 1,
            Visible = false,
            Parent = aW,
        })
        local a5 = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 118),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = a4,
        })
        AddCorner(a5, UDim.new(0, 8))
        AddStroke(a5, Theme.Stroke)
        local a6 =
            Create("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(1, 0, 0)), Parent = a5 })
        local a7 = Create(
            "Frame",
            { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, Parent = a5 }
        )
        AddCorner(a7, UDim.new(0, 8))
        Create("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
            Rotation = 90,
            Parent = a7,
        })
        local function a8(a9, ba)
            local bb = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Size = UDim2.fromOffset(ba, ba),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = a9,
            })
            AddCorner(bb, UDim.new(1, 0))
            AddStroke(bb, Color3.new(0, 0, 0), 0.7)
            local bc = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -4, 1, -4),
                BorderSizePixel = 0,
                ZIndex = 3,
                Parent = bb,
            })
            AddCorner(bc, UDim.new(1, 0))
            return bb, bc
        end
        local a9, ba = a8(a5, 14)
        local bb = Create("TextButton", {
            Position = UDim2.fromOffset(0, 132),
            Size = UDim2.new(1, 0, 0, 10),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = a4,
        })
        AddCorner(bb, UDim.new(1, 0))
        Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
            }),
            Parent = bb,
        })
        local bc, bd = a8(bb, 16)
        bc.Position = UDim2.fromScale(0, 0.5)
        local be = Create("Frame", {
            Position = UDim2.fromOffset(0, 154),
            Size = UDim2.fromOffset(a_ and 110 or 124, 28),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Parent = a4,
        })
        AddCorner(be, UDim.new(0, 7))
        local bf = AddStroke(be)
        local bg = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 6, 0.5, 0),
            Size = UDim2.fromOffset(16, 16),
            BorderSizePixel = 0,
            Parent = be,
        })
        AddCorner(bg, UDim.new(0, 4))
        AddStroke(bg, Theme.Stroke)
        local bh = Create("TextBox", {
            Position = UDim2.fromOffset(30, 0),
            Size = UDim2.new(1, -38, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            TextTruncate = Enum.TextTruncate.None,
            ClipsDescendants = false,
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            Parent = be,
        })
        local bi = CreateLabel({
            Position = UDim2.fromOffset(a_ and 118 or 134, 154),
            Size = UDim2.new(1, a_ and -118 or -134, 0, 28),
            TextXAlignment = Enum.TextXAlignment.Right,
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = a4,
        })
        local bj = { Open = false }
        local bk, bl, bm = Color3.toHSV(aU.Default or Theme.Accent)
        local bn = nil
        local function bo(bp)
            return string.format(
                "#%02X%02X%02X",
                math.floor(bp.R * 255 + 0.5),
                math.floor(bp.G * 255 + 0.5),
                math.floor(bp.B * 255 + 0.5)
            )
        end
        local function bp(bq)
            local br = Color3.fromHSV(bk, bl, bm)
            bj.Value = br
            a1.BackgroundColor3 = br
            bg.BackgroundColor3 = br
            ba.BackgroundColor3 = br
            bd.BackgroundColor3 = Color3.fromHSV(bk, 1, 1)
            a2.Text = bo(br)
            a6.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(bk, 1, 1))
            tween(a9, { Position = UDim2.fromScale(bl, 1 - bm) }, bq, Enum.EasingStyle.Quint)
            tween(bc, { Position = UDim2.fromScale(bk, 0.5) }, bq, Enum.EasingStyle.Quint)
            if not bh:IsFocused() then
                bh.Text = bo(br)
            end
            bi.Text = string.format(
                "%d  %d  %d",
                math.floor(br.R * 255 + 0.5),
                math.floor(br.G * 255 + 0.5),
                math.floor(br.B * 255 + 0.5)
            )
        end
        local function bq(br, bs)
            bp(br)
            if not bs then
                wrapCallback(aU.Callback, bj.Value)
            end
        end
        function bj:Set(br, bs)
            bk, bl, bm = Color3.toHSV(br)
            bq(0.25, bs)
            aF(aX)
        end
        function bj:Get()
            return bj.Value
        end
        local function br(bs)
            bj.Open = bs
            tween(aW, { Size = UDim2.new(1, 0, 0, bs and (aY + aV) or aY) }, 0.35, Enum.EasingStyle.Quint)
            a3:Set(bs)
            if bs then
                a4.Visible = true
            else
                task.delay(0.35, function()
                    if not bj.Open then
                        a4.Visible = false
                    end
                end)
            end
        end
        function bj:SetOpen(bs)
            br(bs == true)
        end
        a0.MouseButton1Click:Connect(function()
            br(not bj.Open)
        end)
        local function bs(bt)
            bl = math.clamp((bt.X - a5.AbsolutePosition.X) / a5.AbsoluteSize.X, 0, 1)
            bm = 1 - math.clamp((bt.Y - a5.AbsolutePosition.Y) / a5.AbsoluteSize.Y, 0, 1)
            bq(0.04)
        end
        local function bt(bu)
            bk = math.clamp((bu.X - bb.AbsolutePosition.X) / bb.AbsoluteSize.X, 0, 0.999)
            bq(0.04)
        end
        a5.InputBegan:Connect(function(bu)
            if isMouseButton(bu) then
                bn = "sv"
                tween(a9, { Size = UDim2.fromOffset(18, 18) }, 0.2, Enum.EasingStyle.Quint)
                bs(getMousePosition())
            end
        end)
        bb.InputBegan:Connect(function(bu)
            if isMouseButton(bu) then
                bn = "hue"
                tween(bc, { Size = UDim2.fromOffset(20, 20) }, 0.2, Enum.EasingStyle.Quint)
                bt(getMousePosition())
            end
        end)
        self.Window:_listen("Changed", function(bu)
            if not bn or not isMouseMovement(bu) then
                return
            end
            local bv = getMousePosition()
            if bn == "sv" then
                bs(bv)
            else
                bt(bv)
            end
        end, bj)
        self.Window:_listen("Ended", function(bu)
            if bn and isMouseButton(bu) then
                bn = nil
                tween(a9, { Size = UDim2.fromOffset(14, 14) }, 0.25, Enum.EasingStyle.Quint)
                tween(bc, { Size = UDim2.fromOffset(16, 16) }, 0.25, Enum.EasingStyle.Quint)
            end
        end, bj)
        bh.Focused:Connect(function()
            tween(bf, { Color = Theme.StrokeHover }, 0.15)
        end)
        bh.FocusLost:Connect(function()
            tween(bf, { Color = Theme.Stroke }, 0.15)
            local bu, bv, bw = bh.Text:match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
            if bu then
                bj:Set(Color3.fromRGB(tonumber(bu, 16), tonumber(bv, 16), tonumber(bw, 16)))
            else
                bh.Text = bo(bj.Value)
            end
        end)
        bp(0)
        return registerElement(self, aU, bj, aW, "ColorPicker")
    end
    function ElementBase:Stepper(aU)
        local aV, aW, aX, aY, aZ
        aU, aV, aW, aX, aY, aZ = aQ(
            self,
            aU,
            { Title = "Name", Description = "Desc", CurrentValue = "Default", Value = "Default", Increment = "Step" },
            "Frame",
            150,
            "Stepper"
        )
        local a_ = aU.Min or 0
        local a0 = aU.Max or 100
        local a1 = aU.Step or 1
        local a2 = aU.Suffix or ""
        local a3 = aL(a_, a0, a1)
        local a4 = getCardMetrics(self).Compact
        local a5 = getCardMetrics(self).Chip
        local a6 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, a4 and -14 or -10, 0.5, 0),
            Size = UDim2.fromOffset(0, a5),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Parent = aV,
        })
        AddCorner(a6, UDim.new(0, 6))
        local a7 = AddStroke(a6)
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = a6,
        })
        local function a8(a9, ba)
            local bb = Create("TextButton", {
                Size = UDim2.fromOffset(a5, a5),
                BackgroundTransparency = 1,
                Text = a9,
                TextColor3 = Theme.Muted,
                TextSize = 18,
                FontFace = Fonts.Medium,
                AutoButtonColor = false,
                LayoutOrder = ba,
                Parent = a6,
            })
            bb.MouseEnter:Connect(function()
                tween(bb, { TextColor3 = Theme.Accent }, 0.12)
            end)
            bb.MouseLeave:Connect(function()
                tween(bb, { TextColor3 = Theme.Muted }, 0.2)
            end)
            return bb
        end
        local a9 = a8("\u{2212}", 1)
        local ba = CreateLabel({
            Size = UDim2.new(0, 30, 1, 0),
            TextSize = 13,
            TextColor3 = Theme.Accent,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = a6,
        })
        local bb = a8("+", 3)
        local function bc(bd)
            local be = math.max(ba.TextBounds.X + 12, 30)
            if bd then
                ba.Size = UDim2.new(0, be, 1, 0)
            else
                tween(ba, { Size = UDim2.new(0, be, 1, 0) }, 0.2)
            end
        end
        ba:GetPropertyChangedSignal("TextBounds"):Connect(function()
            bc(false)
        end)
        a6:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            aR(aY, aZ, a6.AbsoluteSize.X / self.Window.Scale.Scale + (a4 and 24 or 20))
        end)
        local bd = { Value = math.clamp(aU.Default or a_, a_, a0) }
        local be = a3.snap
        local bf = false
        local function bg()
            ba.Text = a3.format(bd.Value) .. a2
            tween(a9, { TextTransparency = bd.Value <= a_ and 0.6 or 0 }, 0.15)
            tween(bb, { TextTransparency = bd.Value >= a0 and 0.6 or 0 }, 0.15)
        end
        function bd:Set(bh, bi)
            bh = be(tonumber(bh) or a_)
            if bh == bd.Value then
                return
            end
            bd.Value = bh
            bg()
            if not bf then
                aF(aW)
            end
            if not bi then
                wrapCallback(aU.Callback, bh)
            end
        end
        function bd:Get()
            return bd.Value
        end
        local function bh(bi)
            bf = true
            bd:Set(bd.Value + bi * a1)
            bf = false
            tween(a7, { Color = Theme.StrokeHover }, 0.08)
            task.delay(0.12, function()
                tween(a7, { Color = Theme.Stroke }, 0.2)
            end)
        end
        local function bi(bj, bk)
            local bl = false
            bj.InputBegan:Connect(function(bm)
                if not isMouseButton(bm) then
                    return
                end
                bl = true
                bh(bk)
                task.delay(0.4, function()
                    while bl do
                        bh(bk)
                        task.wait(0.07)
                    end
                end)
            end)
            bj.InputEnded:Connect(function(bm)
                if isMouseButton(bm) then
                    bl = false
                end
            end)
            bj.MouseLeave:Connect(function()
                bl = false
            end)
        end
        bi(a9, -1)
        bi(bb, 1)
        bg()
        task.defer(bc, true)
        return registerElement(self, aU, bd, aV, "Stepper")
    end
    function ElementBase:Progress(aU)
        aU = resolveOptions(aU, { Title = "Name", Description = "Desc", CurrentValue = "Default", Value = "Default" })
        local aV = getCardMetrics(self)
        local aW = aV.Compact
        local aX = aW and 6 or 10
        local aY, aZ = aO(self, "Frame", (aU.Desc and aV.DescHeight or aV.Height) + aX, aU)
        aG(aY, aZ)
        local a_
        if aU.Desc then
            a_ = math.floor((aV.DescHeight - (aV.DescGap + aV.DescLine)) / 2) - 2
        else
            a_ = aW and 5 or 12
        end
        am({
            Position = UDim2.fromOffset(14, a_),
            Size = UDim2.new(1, -110, 0, 18),
            Text = aU.Name or "Progress",
            TextSize = aV.TextSize,
            Parent = aY,
        })
        if aU.Desc then
            am({
                Position = UDim2.fromOffset(14, a_ + aV.DescGap),
                Size = UDim2.new(1, -110, 0, aV.DescLine),
                Text = aU.Desc,
                TextSize = aV.DescSize,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                Parent = aY,
            })
        end
        local a0 = am({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, a_),
            Size = UDim2.fromOffset(90, 18),
            TextXAlignment = Enum.TextXAlignment.Right,
            TextSize = 13,
            TextColor3 = Library._color(aU.TextColor) or Theme.Accent,
            RichText = true,
            Parent = aY,
        })
        local a1 = Create("Frame", {
            Position = UDim2.new(0, 14, 1, aW and -12 or -16),
            Size = UDim2.new(1, -28, 0, 5),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Parent = aY,
        })
        AddCorner(a1, UDim.new(1, 0))
        local a2 = Create(
            "Frame",
            {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = Library._color(aU.Color) or Theme.Accent,
                BorderSizePixel = 0,
                Parent = a1,
            }
        )
        AddCorner(a2, UDim.new(1, 0))
        local a3 = { Value = math.clamp(aU.Default or 0, 0, 1) }
        local a4 = aU.Format
        local function a5(a6)
            local a7 = a3.Value
            tween(a2, { Size = UDim2.new(a7, 0, 1, 0) }, a6, Enum.EasingStyle.Quint)
            if type(a4) == "function" then
                a0.Text = Library._rich(a4(a7))
            else
                a0.Text = string.format("%d%%", math.floor(a7 * 100 + 0.5))
            end
        end
        function a3:Set(a6, a7)
            a6 = math.clamp(tonumber(a6) or 0, 0, 1)
            if a6 == a3.Value then
                return
            end
            a3.Value = a6
            a5(0.35)
            if not a7 then
                wrapCallback(aU.Callback, a6)
            end
        end
        function a3:Get()
            return a3.Value
        end
        function a3:SetColor(a6)
            tween(a2, { BackgroundColor3 = Library._color(a6) or Theme.Accent }, 0.25)
        end
        function a3:SetTextColor(a6)
            tween(a0, { TextColor3 = Library._color(a6) or Theme.Accent }, 0.25)
        end
        ag(a0, function()
            a5(0)
        end)
        return registerElement(self, aU, a3, aY, "Progress")
    end
    function ElementBase:OrderList(aU)
        aU = resolveOptions(aU, { Title = "Name", Description = "Desc", Options = "Items", Values = "Items" })
        local aV = getCardMetrics(self)
        local aW = aV.Compact
        local aX = self.Window
        local aY = IsTouch and 40 or 32
        local aZ = 4
        local a_ = aY + aZ
        local a0 = IsTouch and 34 or 26
        local a1 = IsTouch and 30 or 22
        local a2 = math.max(math.floor(tonumber(aU.MaxRows) or 6), 1)
        local a3 = aU.Numbered ~= false
        local a4 = aU.Arrows ~= false
        local a5 = aO(self, "Frame", 0, aU)
        a5.AutomaticSize = Enum.AutomaticSize.Y
        if aW then
            AddPadding(a5, 14, 14, 6, 8)
        else
            AddPadding(a5, 14, 14, 11, 12)
        end
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = a5 })
        local a6 = tostring(aU.Name or "")
        CreateLabel({
            Size = UDim2.new(1, 0, 0, 18),
            Text = a6,
            TextSize = aV.TextSize,
            Visible = a6 ~= "",
            LayoutOrder = 1,
            Parent = a5,
        })
        if aU.Desc then
            CreateLabel({
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = aU.Desc,
                TextSize = aV.DescSize,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 2,
                Parent = a5,
            })
        end
        local a7 = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 0, aY + 2),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = IsTouch and 4 or 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(),
            ScrollingEnabled = false,
            LayoutOrder = 3,
            Parent = a5,
        })
        a7:SetAttribute("NoDrag", true)
        local a8 = Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = a7 })
        local a9 = CreateLabel({
            Size = UDim2.new(1, 0, 0, aY),
            Text = tostring(aU.EmptyText or "Nothing to order"),
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            Visible = false,
            Parent = a8,
        })
        local function ba(bb, bc, bd, be, bf)
            bf.BackgroundTransparency = 1
            bf.Text = ""
            bf.AutoButtonColor = false
            bf.Parent = bb
            local bg = Create("TextButton", bf)
            local bh = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = IsTouch and UDim2.fromOffset(16, 16) or UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Muted,
                ScaleType = Enum.ScaleType.Fit,
                Parent = bg,
            })
            applyIcon(bh, bc)
            if bh.Image ~= "" then
                return bg, { Object = bh, Color = "ImageColor3", Fade = "ImageTransparency" }
            end
            bh:Destroy()
            local bi = CreateLabel({
                Size = UDim2.fromScale(1, 1),
                Text = bd,
                TextSize = 18,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.None,
                Rotation = be,
                Parent = bg,
            })
            return bg, { Object = bi, Color = "TextColor3", Fade = "TextTransparency" }
        end
        local function bb(bc, bd, be, bf)
            tween(bc.Object, { [bc.Color] = bd, [bc.Fade] = be }, bf)
        end
        local bc = {}
        local bd = {}
        local be = {}
        local bf = nil
        local bg, bh
        local function bi(bj)
            return 1 + (bj - 1) * a_
        end
        local function bj()
            local bk = {}
            for bl, bm in ipairs(bd) do
                bk[bl] = bm.Value
            end
            return bk
        end
        local function bk(bl)
            local bm = #bd
            for bn, bo in ipairs(bd) do
                bo.Index.Text = tostring(bn)
                if bo ~= bf then
                    tween(
                        bo.Frame,
                        { Position = UDim2.fromOffset(3, bi(bn)) },
                        bl and 0 or 0.22,
                        Enum.EasingStyle.Quint
                    )
                end
                if bo.UpIcon then
                    tween(bo.UpIcon.Object, { [bo.UpIcon.Fade] = bn == 1 and 0.7 or 0 }, bl and 0 or 0.15)
                    tween(bo.DownIcon.Object, { [bo.DownIcon.Fade] = bn == bm and 0.7 or 0 }, bl and 0 or 0.15)
                end
            end
        end
        local function bl()
            local bm = #bd
            local bn = math.max(bm, 1) * a_ - aZ + 2
            local bo = math.clamp(bm, 1, a2)
            local bp = bo * a_ - aZ + 2
            local bq = bm > a2
            a7.Size = UDim2.new(1, 0, 0, bp)
            a7.CanvasSize = UDim2.fromOffset(0, bn)
            a8.Size = UDim2.new(1, bq and -8 or 0, 0, bn)
            if not bf then
                a7.ScrollingEnabled = bq
            end
            a9.Visible = bm == 0
            local br = math.max(bn - bp, 0)
            if a7.CanvasPosition.Y > br then
                a7.CanvasPosition = Vector2.new(0, br)
            end
        end
        local function bm(bn)
            bc.Value = bj()
            if not bn then
                wrapCallback(aU.Callback, bj())
            end
        end
        local function bn()
            if a7.ScrollingEnabled then
                return a7
            end
            return a5:FindFirstAncestorWhichIsA("ScrollingFrame")
        end
        local function bo(bp)
            local bq = Create(
                "Frame",
                { Size = UDim2.new(1, -6, 0, aY), BackgroundColor3 = Theme.Surface, BorderSizePixel = 0, Parent = a8 }
            )
            AddCorner(bq, UDim.new(0, 7))
            local br = { Value = bp, Frame = bq }
            br.Stroke = AddStroke(bq)
            br.Scale = Create("UIScale", { Parent = bq })
            local bs
            bs, br.GripIcon = ba(bq, "grip-vertical", "=", 0, { Size = UDim2.new(0, a0, 1, 0) })
            local bt = a0
            br.Index = CreateLabel({
                Position = UDim2.fromOffset(bt, 0),
                Size = UDim2.new(0, 22, 1, 0),
                TextSize = 12,
                TextColor3 = Theme.Accent,
                TextTruncate = Enum.TextTruncate.None,
                Visible = a3,
                Parent = bq,
            })
            if a3 then
                bt += 22
            end
            local bu = a4 and a1 * 2 + 8 or 10
            br.Text = CreateLabel({
                Position = UDim2.fromOffset(bt, 0),
                Size = UDim2.new(1, -(bt + bu), 1, 0),
                Text = tostring(bp),
                TextSize = 13,
                Parent = bq,
            })
            local bv = {}
            if a4 then
                local bw, bx
                bw, br.UpIcon = ba(
                    bq,
                    "chevron-up",
                    "\u{203a}",
                    -90,
                    {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -(a1 + 6), 0, 0),
                        Size = UDim2.new(0, a1, 1, 0),
                    }
                )
                bx, br.DownIcon = ba(
                    bq,
                    "chevron-down",
                    "\u{203a}",
                    90,
                    {
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -4, 0, 0),
                        Size = UDim2.new(0, a1, 1, 0),
                    }
                )
                for by, bz in pairs({ [bw] = -1, [bx] = 1 }) do
                    local bA = bz < 0 and br.UpIcon or br.DownIcon
                    local bB = setupDragging(by, bn)
                    by.MouseEnter:Connect(function()
                        if not isLastInputTouch() then
                            tween(bA.Object, { [bA.Color] = Theme.Accent }, 0.12)
                        end
                    end)
                    by.MouseLeave:Connect(function()
                        tween(bA.Object, { [bA.Color] = Theme.Muted }, 0.2)
                    end)
                    by.MouseButton1Click:Connect(function()
                        if bB() then
                            bg(br, bz)
                        end
                    end)
                    table.insert(bv, by)
                end
            end
            bs.InputBegan:Connect(function(bw)
                if isMouseButton(bw) then
                    bh(br)
                end
            end)
            bq.InputBegan:Connect(function(bw)
                if bw.UserInputType ~= Enum.UserInputType.MouseButton1 then
                    return
                end
                local bx = getMousePosition()
                for by, bz in ipairs(bv) do
                    if getAbsoluteBounds(bx, bz) then
                        return
                    end
                end
                bh(br)
            end)
            bq.MouseEnter:Connect(function()
                if not isLastInputTouch() and br ~= bf then
                    tween(br.Stroke, { Color = Theme.StrokeHover }, 0.12)
                    bb(br.GripIcon, Theme.Text, 0, 0.12)
                end
            end)
            bq.MouseLeave:Connect(function()
                if br ~= bf then
                    tween(br.Stroke, { Color = Theme.Stroke }, 0.25)
                    bb(br.GripIcon, Theme.Muted, 0, 0.25)
                end
            end)
            return br
        end
        local function bp(bq)
            local br = {}
            for bs, bt in ipairs(bd) do
                br[bt.Value] = br[bt.Value] or {}
                table.insert(br[bt.Value], bt)
            end
            local bs = {}
            for bt, bu in ipairs(bq) do
                local bv = br[bu]
                local bw = bv and table.remove(bv, 1)
                if not bw then
                    bw = bo(bu)
                    bw.Frame.Position = UDim2.fromOffset(3, bi(bt))
                end
                bs[bt] = bw
            end
            for bt, bu in pairs(br) do
                for bv, bw in ipairs(bu) do
                    bw.Frame:Destroy()
                end
            end
            bd = bs
        end
        local function bq(br, bs)
            local bt = {}
            for bu, bv in ipairs(br) do
                bt[bv] = (bt[bv] or 0) + 1
            end
            local bu = {}
            for bv, bw in ipairs({ bs, br }) do
                for bx, by in ipairs(bw) do
                    if (bt[by] or 0) > 0 then
                        bt[by] -= 1
                        table.insert(bu, by)
                    end
                end
            end
            return bu
        end
        local function br(bs)
            local bt = bi(bs) - 1
            local bu = a7.AbsoluteWindowSize.Y / aX.Scale.Scale
            local bv = a7.CanvasPosition.Y
            if bt < bv then
                bv = bt
            elseif bt + aY + 2 > bv + bu then
                bv = bt + aY + 2 - bu
            end
            if bv ~= a7.CanvasPosition.Y then
                tween(a7, { CanvasPosition = Vector2.new(0, math.max(bv, 0)) }, 0.2)
            end
        end
        function bg(bs, bt)
            if bf then
                return
            end
            local bu = table.find(bd, bs)
            local bv = bu and bu + bt
            if not bv or bv < 1 or bv > #bd then
                return
            end
            bd[bu], bd[bv] = bd[bv], bd[bu]
            bk(false)
            tween(bs.Stroke, { Color = Theme.Accent }, 0.08)
            task.delay(0.18, function()
                if bs ~= bf then
                    tween(bs.Stroke, { Color = Theme.Stroke }, 0.3)
                end
            end)
            br(bv)
            bm(false)
        end
        local bs, bt = 0, nil
        local bu, bv, bw = nil, nil, nil
        local function bx(by)
            local bz = aX.Scale.Scale
            local bA = (by.Y - bs - a7.AbsolutePosition.Y) / bz + a7.CanvasPosition.Y
            bA = math.clamp(bA, bi(1), bi(#bd))
            bf.Frame.Position = UDim2.fromOffset(3, bA)
            local bB = math.clamp(math.floor((bA - 1) / a_ + 0.5) + 1, 1, #bd)
            local bC = table.find(bd, bf)
            if bC ~= bB then
                table.remove(bd, bC)
                table.insert(bd, bB, bf)
                bk(false)
            end
        end
        local function by(bz)
            if not bf or not bt then
                return
            end
            local bA = aX.Scale.Scale
            local bB = a7.AbsolutePosition.Y
            local bC = bB + a7.AbsoluteSize.Y
            local bD = aY * bA
            local bE = 0
            if bt.Y < bB + bD then
                bE = -(bB + bD - bt.Y) / bD
            elseif bt.Y > bC - bD then
                bE = (bt.Y - (bC - bD)) / bD
            end
            if bE == 0 then
                return
            end
            local bF = math.max(a7.CanvasSize.Y.Offset - a7.AbsoluteWindowSize.Y / bA, 0)
            local bG = math.clamp(a7.CanvasPosition.Y + math.clamp(bE, -1.5, 1.5) * 360 * bz, 0, bF)
            if bG ~= a7.CanvasPosition.Y then
                a7.CanvasPosition = Vector2.new(0, bG)
                bx(bt)
            end
        end
        function bh(bz)
            if bf or #bd < 2 or bc._destroyed then
                return
            end
            bf = bz
            bu = table.clone(bd)
            bt = getMousePosition()
            bs = bt.Y - bz.Frame.AbsolutePosition.Y
            bz.Frame.ZIndex = 5
            tween(bz.Frame, { BackgroundColor3 = Theme.Surface3 }, 0.12)
            tween(bz.Stroke, { Color = Theme.Accent }, 0.12)
            tween(bz.Scale, { Scale = 1.02 }, 0.18, Enum.EasingStyle.Back)
            bb(bz.GripIcon, Theme.Accent, 0, 0.12)
            a7.ScrollingEnabled = false
            local bA = a5:FindFirstAncestorWhichIsA("ScrollingFrame")
            if bA and bA.ScrollingEnabled then
                bw = bA
                bA.ScrollingEnabled = false
            end
            bv = aX:_listen("Render", by)
        end
        local function bz(bA)
            local bB = bf
            if not bB then
                return
            end
            bf = nil
            bt = nil
            if bv then
                bv()
                bv = nil
            end
            if bw then
                bw.ScrollingEnabled = true
                bw = nil
            end
            tween(bB.Frame, { BackgroundColor3 = Theme.Surface }, 0.2)
            tween(bB.Stroke, { Color = Theme.Stroke }, 0.25)
            tween(bB.Scale, { Scale = 1 }, 0.2)
            bb(bB.GripIcon, Theme.Muted, 0, 0.25)
            task.delay(0.22, function()
                if bB ~= bf then
                    bB.Frame.ZIndex = 1
                end
            end)
            bk(false)
            bl()
            for bC, bD in ipairs(bd) do
                if bu[bC] ~= bD then
                    bm(bA)
                    break
                end
            end
        end
        aX:_listen("Changed", function(bA)
            if bf and isMouseMovement(bA) then
                bt = getMousePosition()
                bx(bt)
            end
        end, bc)
        aX:_listen("Ended", function(bA)
            if bf and isMouseButton(bA) then
                bz(false)
            end
        end, bc)
        table.insert(bc._listeners, function()
            bz(true)
        end)
        bc._onHide = function()
            bz(false)
        end
        function bc:Set(bA, bB)
            if type(bA) ~= "table" then
                return
            end
            bz(true)
            be = table.clone(bA)
            bp(bq(bj(), be))
            bk(false)
            bl()
            bm(bB)
        end
        function bc:Get()
            return bj()
        end
        function bc:Refresh(bA, bB, bC)
            bz(true)
            bA = type(bA) == "table" and table.clone(bA) or {}
            if bB ~= false then
                bA = bq(bA, bc:_saveValue())
            else
                be = {}
            end
            bp(bA)
            bk(false)
            bl()
            bm(bC)
        end
        function bc:_saveValue()
            local bA = bj()
            local bB = {}
            for bC, bD in ipairs(bA) do
                bB[bD] = (bB[bD] or 0) + 1
            end
            for bC, bD in ipairs(be) do
                if (bB[bD] or 0) > 0 then
                    bB[bD] -= 1
                else
                    table.insert(bA, bD)
                end
            end
            return bA
        end
        bp(type(aU.Items) == "table" and aU.Items or {})
        bk(true)
        bl()
        bc.Value = bj()
        return registerElement(self, aU, bc, a5, "OrderList")
    end
    for aU, aV in pairs(table.clone(ElementBase)) do
        if type(aV) == "function" and aU:sub(1, 1) ~= "_" and aU:sub(1, 6) ~= "Create" then
            ElementBase["Create" .. aU] = aV
        end
    end
    local function aU()
        local aV
        pcall(function()
            if typeof(identifyexecutor) == "function" then
                aV = (identifyexecutor())
            elseif typeof(getexecutorname) == "function" then
                aV = getexecutorname()
            end
        end)
        if type(aV) == "string" and #aV > 0 then
            return aV
        end
        return RunService:IsStudio() and "Studio" or "Unknown"
    end
    local function aV(aW)
        local aX = aU()
        local aY = aW.SupportedExecutors
        if type(aY) == "table" then
            local aZ = string.lower(aX)
            for a_, a0 in ipairs(aY) do
                if string.find(aZ, string.lower(tostring(a0)), 1, true) then
                    return aX, true, "Your executor is supported and fully compatible."
                end
            end
            return aX, false, "Not on the supported list. Some features may not work."
        end
        local aZ = {
            { "writefile", writefile },
            { "readfile", readfile },
            { "getcustomasset", getcustomasset },
            { "setclipboard", setclipboard or toclipboard },
            { "request", request or http_request or (syn and syn.request) },
        }
        local a_ = {}
        for a0, a1 in ipairs(aZ) do
            if type(a1[2]) ~= "function" then
                table.insert(a_, a1[1])
            end
        end
        if #a_ == 0 then
            return aX, true, "Your executor is supported and fully compatible."
        end
        return aX, false, "Missing " .. table.concat(a_, ", ") .. ". Some features may not work."
    end
    local aW = {}
    function aW.Path(aX)
        return tostring(aX) .. "/unsupported_skip.txt"
    end
    function aW.Available()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end
    function aW.Saved(aX, aY)
        if not aW.Available() then
            return false
        end
        local aZ = aW.Path(aX)
        local a_, a0 = pcall(function()
            return isfile(aZ) and readfile(aZ) or nil
        end)
        return a_ and a0 == aY
    end
    function aW.Write(aX, aY, aZ)
        if not aW.Available() then
            return false
        end
        return pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" then
                local a_ = ""
                for a0 in tostring(aX):gmatch("[^/\\]+") do
                    a_ = a_ == "" and a0 or a_ .. "/" .. a0
                    if not isfolder(a_) then
                        makefolder(a_)
                    end
                end
            end
            writefile(aY, aZ)
        end)
    end
    function aW.Save(aX, aY)
        return aW.Write(aX, aW.Path(aX), aY)
    end
    function aW.DisclaimerKey(aX)
        if aX.Id ~= nil then
            return (tostring(aX.Id):gsub("[\r\n]", " "))
        end
        local aY = tostring(aX.Title) .. "\0" .. tostring(aX.Text)
        local aZ = 5381
        for a_ = 1, #aY do
            aZ = (aZ * 33 + aY:byte(a_)) % 4294967296
        end
        return string.format("%08x", aZ)
    end
    function aW.DisclaimerAccepted(aX, aY)
        if not aW.Available() then
            return false
        end
        local aZ = tostring(aX) .. "/disclaimers.txt"
        local a_, a0 = pcall(function()
            return isfile(aZ) and readfile(aZ) or ""
        end)
        if not a_ or type(a0) ~= "string" then
            return false
        end
        for a1 in a0:gmatch("[^\r\n]+") do
            if a1 == aY then
                return true
            end
        end
        return false
    end
    function aW.AcceptDisclaimer(aX, aY)
        if aW.DisclaimerAccepted(aX, aY) then
            return true
        end
        local aZ = tostring(aX) .. "/disclaimers.txt"
        local a_, a0 = pcall(function()
            return isfile(aZ) and readfile(aZ) or ""
        end)
        a0 = a_ and type(a0) == "string" and a0 or ""
        if a0 ~= "" and not a0:match("\n$") then
            a0 ..= "\n"
        end
        return aW.Write(aX, aZ, a0 .. aY .. "\n")
    end
    local aX = nil
    local function aY()
        if aX == nil then
            local aZ, a_ = pcall(function()
                return MarketplaceService:GetProductInfo(game.PlaceId)
            end)
            aX = aZ and type(a_) == "table" and a_ or false
        end
        return aX or nil
    end
    local function aZ()
        local a_ = aY()
        if a_ and a_.Name then
            return a_.Name
        end
        return RunService:IsStudio() and "Studio" or "Unknown game"
    end
    local a_ = {
        US = "United States",
        GB = "United Kingdom",
        DE = "Germany",
        FR = "France",
        NL = "Netherlands",
        SG = "Singapore",
        JP = "Japan",
        AU = "Australia",
        BR = "Brazil",
        IN = "India",
        HK = "Hong Kong",
        CA = "Canada",
    }
    local function a0(a1)
        task.spawn(function()
            local a2 = request or http_request or (syn and syn.request) or (http and http.request)
            local a3
            if type(a2) == "function" then
                pcall(function()
                    local a4 = a2({ Url = "https://ipinfo.io/json", Method = "GET" })
                    local a5 = type(a4) == "table" and (a4.Body or a4.body) or nil
                    if type(a5) == "string" then
                        local a6 = HttpService:JSONDecode(a5)
                        if type(a6) == "table" and a6.country then
                            local a7 = a_[a6.country] or a6.country
                            a3 = a6.city and (a6.city .. ", " .. a7) or a7
                        end
                    end
                end)
            end
            a1(a3 or "Unavailable")
        end)
    end
    local a1 = setmetatable({}, {
        __index = function(a1, a2)
            if a2 == "Success" or a2 == "Warning" or a2 == "Error" then
                return Theme[a2]
            end
            return nil
        end,
    })
    local a2 = {}
    a2.__index = a2
    function Library._registry()
        local a3, a4 = pcall(function()
            return getgenv and getgenv() or shared
        end)
        a4 = a3 and type(a4) == "table" and a4 or shared
        if type(a4) ~= "table" then
            return nil
        end
        if type(a4.__NCTHUBWindows) ~= "table" then
            a4.__NCTHUBWindows = {}
        end
        return a4.__NCTHUBWindows
    end
    function Library.Window(a3, a4)
        a4 = resolveOptions(a4, { Name = "Title", LoadingSubtitle = "Subtitle", ToggleUIKeybind = "Keybind" })
        if type(a4.Keybind) == "string" then
            a4.Keybind = Enum.KeyCode[a4.Keybind]
        end
        local a5 = a4.Size or UDim2.fromOffset(760, 520)
        local a6 = a4.Keybind or Enum.KeyCode.RightControl
        local a7 = setmetatable({
            Tabs = {},
            CurrentTab = nil,
            Open = true,
            Keybind = a6,
            _connections = {},
            _controls = {},
            _inputListeners = { Began = {}, Changed = {}, Ended = {}, Render = {} },
            _frameSteps = {},
            _destroyed = false,
            _identity = { Names = {}, Avatars = {} },
            _pinned = {},
            Minimized = false,
            _hideName = false,
            _hideAvatar = false,
            Title = a4.Title or "NCT.HUB",
            _logoIcon = a4.Icon or Assets.Logo,
            _sessionStart = os.clock(),
            _islandLocked = a4.IslandDraggable == false,
        }, a2)
        local a8 = type(a4.ConfigurationSaving) == "table" and a4.ConfigurationSaving or {}
        a7.ConfigFolder = a8.FolderName or "NCT.HUB"
        a7._registryKey = "NCT.HUB:" .. tostring(a7.ConfigFolder) .. ":" .. tostring(a4.Title or "NCT.HUB")
        local a9 = Library._registry()
        if a9 then
            local ba = a9[a7._registryKey]
            if type(ba) == "table" and type(ba.Destroy) == "function" then
                pcall(ba.Destroy, ba)
            end
            a9[a7._registryKey] = a7
        end
        a7.ConfigName = a8.FileName
        a7._configListeners = {}
        a7._pendingFlags = {}
        local ba = a4.DefaultTheme or a4.Theme
        if ba ~= nil then
            Library.DefaultTheme = ba
        end
        a7:_applyDefaultTheme()
        a7._uiScale = math.clamp(tonumber(a4.UIScale) or 1, 0.6, 1.5)
        a7._adaptive = a4.AdaptiveSize ~= false
        a7.UIScale = a7._uiScale
        if a4.Density ~= nil then
            Library:SetDensity(a4.Density)
        end
        if a4.CornerRadius ~= nil then
            Library:SetCornerRadius(a4.CornerRadius, true)
        end
        local function bb(bc)
            return function(...)
                for bd, be in ipairs(a7._inputListeners[bc]) do
                    be(...)
                end
            end
        end
        local bc = bb("Render")
        table.insert(
            a7._connections,
            RunService.RenderStepped:Connect(function(bd)
                bc(bd)
                for be, bf in ipairs(a7._frameSteps) do
                    bf(bd)
                end
            end)
        )
        table.insert(a7._connections, UserInputService.InputBegan:Connect(bb("Began")))
        table.insert(a7._connections, UserInputService.InputChanged:Connect(bb("Changed")))
        table.insert(a7._connections, UserInputService.InputEnded:Connect(bb("Ended")))
        local bd = Create("ScreenGui", {
            Name = a4.Name or "NCT.HUB",
            IgnoreGuiInset = true,
            ResetOnSpawn = false,
            DisplayOrder = 999,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        })
        a7.Gui = bd
        local be = Create("Frame", {
            Name = "Window",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = a5,
            BackgroundTransparency = 1,
            Parent = bd,
        })
        a7.Root = be
        local bf = Create("UIScale", { Parent = be })
        a7.Scale = bf
        local bg = Create("ImageLabel", {
            Position = UDim2.fromOffset(-25, -25),
            Size = UDim2.new(1, 50, 1, 50),
            BackgroundTransparency = 1,
            Image = Assets.Shadow,
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = 0.6,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            Parent = be,
        })
        a7.Shadow = bg
        a7._shadowRest = 0.6
        local bh = Create(
            "CanvasGroup",
            {
                Name = "Fader",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                GroupTransparency = 1,
                ZIndex = 2,
                Parent = be,
            }
        )
        a7._fader = bh
        a7._bodyAlpha = 1
        local bi = Create("Frame", {
            Name = "Body",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 2,
            Parent = bh,
        })
        a7.Body = bi
        AddCorner(bi, UDim.new(0, 10))
        a7.BodyStroke = AddStroke(bi, Theme.Stroke)
        CreateFrame(bi)
        a7._backgroundImage = Create("ImageLabel", {
            Name = "BackgroundImage",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Crop,
            ImageTransparency = 1,
            Visible = false,
            ZIndex = 0,
            Parent = bi,
        })
        AddCorner(a7._backgroundImage, UDim.new(0, 10))
        a7.BackgroundTransparency = math.clamp(tonumber(a4.BackgroundTransparency) or 0.35, 0, 1)
        a7._backgroundGeneration = 0
        local bj = Create("Frame", {
            Name = "Sidebar",
            Size = UDim2.new(0, F, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = bi,
        })
        a7.Sidebar = bj
        local bk = Create(
            "Frame",
            {
                Name = "Fill",
                Size = UDim2.new(1, 24, 1, 0),
                BackgroundColor3 = Theme.Surface,
                BorderSizePixel = 0,
                ZIndex = 0,
                Parent = bj,
            }
        )
        AddCorner(bk, UDim.new(0, 10))
        a7.SidebarFill = bk
        Create("Frame", {
            Name = "Divider",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 1, 1, 0),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = bj,
        })
        local bl =
            Create("Frame", { Name = "Header", Size = UDim2.new(1, 0, 0, G), BackgroundTransparency = 1, Parent = bj })
        local bm = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 14, 0.5, 0),
            Size = UDim2.fromOffset(32, 32),
            BackgroundTransparency = 1,
            Image = "",
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            Parent = bl,
        })
        applyIcon(bm, a4.Icon or Assets.Logo, true)
        local bn = a4.Version or a4.Subtitle
        CreateLabel({
            Position = UDim2.new(0, 56, 0.5, bn and -15 or -9),
            Size = UDim2.new(1, -68, 0, 18),
            Text = a7.Title,
            TextSize = 14,
            FontFace = Fonts.Bold,
            Parent = bl,
        })
        if bn then
            CreateLabel({
                Position = UDim2.new(0, 56, 0.5, 3),
                Size = UDim2.new(1, -68, 0, 14),
                Text = tostring(bn),
                TextSize = 11,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                Parent = bl,
            })
        end
        local bo = a4.Profile ~= false
        local bp = Create("ScrollingFrame", {
            Name = "Tabs",
            Position = UDim2.fromOffset(0, G),
            Size = UDim2.new(1, 0, 1, -(G + (bo and M + 4 or 12))),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Parent = bj,
        })
        a7.TabList = bp
        local bq = Create("Frame", {
            Position = UDim2.fromOffset(8, 2),
            Size = UDim2.new(1, -16, 0, H),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Visible = false,
            Parent = bp,
        })
        AddCorner(bq, UDim.new(0, 7))
        local br = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(2, 14),
            BackgroundColor3 = Theme.Accent,
            Visible = false,
            BorderSizePixel = 0,
            Parent = bq,
        })
        AddCorner(br, UDim.new(1, 0))
        a7._indicatorPill = br
        a7.Indicator = bq
        local bs = Create("Frame", {
            Name = "Stack",
            Position = UDim2.fromOffset(8, 2),
            Size = UDim2.new(1, -16, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 2,
            Parent = bp,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = bs })
        a7._tabStack = bs
        a7:_overflowHint(bj, bp, bs, true, Theme.Surface)
        if bo then
            a7:_buildProfile(bj)
        end
        local bt = Create("Frame", {
            Name = "Content",
            Position = UDim2.fromOffset(F + 1, 0),
            Size = UDim2.new(1, -(F + 1), 1, 0),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = bi,
        })
        a7.Content = bt
        a7:_sidebarResize(bj, tonumber(a4.SidebarWidth) or F)
        a7._outLayer = Create(
            "CanvasGroup",
            {
                Name = "TransitionOut",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 2,
                Parent = bt,
            }
        )
        a7._inLayer = Create(
            "CanvasGroup",
            {
                Name = "TransitionIn",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 3,
                Parent = bt,
            }
        )
        local bu = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -14, 0, 14),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = Theme.Surface2,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 5,
            Parent = bt,
        })
        bu:SetAttribute("NoDrag", true)
        local bv = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            Parent = bu,
        })
        applyIcon(bv, "minimize-2")
        bu.MouseEnter:Connect(function()
            tween(bv, { ImageColor3 = Theme.Text, Size = UDim2.fromOffset(18, 18) }, 0.2, Enum.EasingStyle.Quint)
        end)
        bu.MouseLeave:Connect(function()
            tween(bv, { ImageColor3 = Theme.Muted, Size = UDim2.fromOffset(20, 20) }, 0.25, Enum.EasingStyle.Quint)
        end)
        bu.MouseButton1Click:Connect(function()
            a7:Minimize()
        end)
        a7.MinimizeButton = bu
        if a4.Search ~= false then
            a7:_buildSearch(bt)
        end
        local bw = Create("Frame", {
            Name = "Notifications",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -20, 1, -20),
            Size = UDim2.new(0, 280, 1, -40),
            BackgroundTransparency = 1,
            Parent = bd,
        })
        local function bx()
            bw.Size = UDim2.new(0, math.min(280, bd.AbsoluteSize.X - 40), 1, -40)
        end
        table.insert(a7._connections, bd:GetPropertyChangedSignal("AbsoluteSize"):Connect(bx))
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            Padding = UDim.new(0, 4),
            Parent = bw,
        })
        a7.NotifyHolder = bw
        a7._notifyOrder = 0
        a7._toasts = {}
        a7.MaxNotifications = a4.MaxNotifications or 4
        a7._controlsDirty = true
        table.insert(
            a7._connections,
            bi.DescendantAdded:Connect(function()
                a7._controlsDirty = true
            end)
        )
        table.insert(
            a7._connections,
            bi.DescendantRemoving:Connect(function()
                a7._controlsDirty = true
            end)
        )
        a7:SetDragStyle(a4.DragStyle or (a4.DragSkeleton == false and "Off" or "Outline"))
        a7:SetIslandStyle(a4.IslandStyle)
        if a4.Transparent then
            a7:SetTransparent(true)
        end
        if a4.Background then
            task.spawn(a7.SetBackground, a7, a4.Background)
        end
        a7:_enableDrag()
        a7.MaxSize = a4.MaxSize
        a7.KeepOnScreen = a4.KeepOnScreen ~= false
        a7:_enableResize(a4.MinSize or Vector2.new(480, 360))
        if a4.SaveSize ~= false then
            local by = a7
            local bz = { _type = "WindowSize", _listeners = {} }
            function bz:Get()
                local bA = by:GetSize()
                return { Width = bA.X, Height = bA.Y }
            end
            function bz:Set(bA)
                if type(bA) == "table" and tonumber(bA.Width) and tonumber(bA.Height) then
                    by:SetSize(Vector2.new(tonumber(bA.Width), tonumber(bA.Height)))
                end
            end
            local bA = type(a4.SaveSize) == "string" and a4.SaveSize or "__WindowSize"
            Library.Flags[bA] = bz
            a7:_flagCreated(bA, bz)
        end
        table.insert(
            a7._connections,
            UserInputService.InputBegan:Connect(function(by, bz)
                if bz then
                    return
                end
                if by.UserInputType == Enum.UserInputType.Keyboard and by.KeyCode == a7.Keybind then
                    task.defer(function()
                        local bA = a7._consumedKey == by.KeyCode and os.clock() - (a7._consumedAt or 0) < 0.2
                        a7._consumedKey = nil
                        if not bA and not a7._destroyed then
                            if a7.Minimized then
                                a7:Restore()
                            else
                                a7:Toggle(not a7.Open)
                            end
                        end
                    end)
                end
            end)
        )
        pcall(function()
            if typeof(syn) == "table" and typeof(syn.protect_gui) == "function" then
                syn.protect_gui(bd)
            end
        end)
        bd.Parent = a4.Parent or getHiddenUIRoot()
        bf.Scale = 0.9
        bg.ImageTransparency = 1
        a7.BodyStroke.Transparency = 1
        be.Visible = false
        a7:_fitToScreen(true)
        table.insert(
            a7._connections,
            bd:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                a7:_fitToScreen()
                a7:_clampToScreen()
            end)
        )
        local by = a4.ToggleButton
        if by == nil or by == true then
            by = {}
        end
        if type(by) == "table" then
            a7:_createToggleButton(by)
        end
        local bz = a7.ToggleButton ~= nil and a7:_toggleButtonAllowed()
        if (a4.OpenButton ~= nil and a4.OpenButton ~= false) or (a4.OpenButton == nil and IsTouch and not bz) then
            a7:_createOpenButton(type(a4.OpenButton) == "table" and a4.OpenButton or {})
        end
        if a4.Backdrop ~= false then
            a7:_buildBackdrop(type(a4.Backdrop) == "table" and a4.Backdrop or {})
        end
        a7._introDone = false
        table.insert(Library.Windows, a7)
        if a4.Home ~= false then
            a7:_buildHome(type(a4.Home) == "table" and a4.Home or {})
        end
        local bA = a4.Loading
        if type(bA) == "table" then
            a4.LoadingDuration = bA.Duration or a4.LoadingDuration
            a4.LoadingText = bA.Text or bA.Subtitle or a4.LoadingText
            a4.LoadingSteps = bA.Steps or a4.LoadingSteps
            a4.LoadingTitle = bA.Title or a4.LoadingTitle
            bA = bA.Enabled ~= false
        end
        local bB = {}
        local bC = a4.UnsupportedExecutor
        if bC ~= false then
            bC = type(bC) == "table" and bC or {}
            local bD = a4.SupportedExecutors or (type(a4.Home) == "table" and a4.Home.SupportedExecutors or nil)
            local bE, bF, bG = aV({ SupportedExecutors = bD })
            if not bF and not aW.Saved(a7.ConfigFolder, bE) then
                local bH = bC.Block == true
                local bI = a7.ConfigFolder
                table.insert(bB, {
                    Title = bC.Title or "Unsupported executor",
                    Subtitle = bE,
                    Text = bH and ((bC.Text or bG) .. " This script can't run here.") or (bC.Text or bG),
                    Icon = "shield-alert",
                    Color = Theme.Warning,
                    ContinueText = "Continue anyway",
                    ExitText = "Exit",
                    Block = bH,
                    RememberText = "Don't ask again on this executor",
                    Remember = function()
                        aW.Save(bI, bE)
                    end,
                })
            end
        end
        local bD = a4.Disclaimer or a4.Disclaimers
        if type(bD) == "string" or (type(bD) == "table" and (bD.Title ~= nil or bD.Text ~= nil)) then
            bD = { bD }
        end
        if type(bD) == "table" then
            for bE, bF in ipairs(bD) do
                if type(bF) == "string" then
                    bF = { Text = bF }
                end
                if type(bF) == "table" then
                    local bG = aW.DisclaimerKey(bF)
                    local bH = a7.ConfigFolder
                    local bI = bF.Block == true
                    local bJ = bF.Remember ~= false and not bI
                    if not (bJ and aW.DisclaimerAccepted(bH, bG)) then
                        local bK = bF.Callback
                        table.insert(bB, {
                            Title = bF.Title or "Disclaimer",
                            Subtitle = bF.Subtitle,
                            Text = bF.Text or "",
                            Icon = bF.Icon or "info",
                            Color = bF.Color or Theme.Accent,
                            ContinueText = bF.AcceptText or "I understand",
                            ExitText = bF.DeclineText == nil and "Exit" or bF.DeclineText,
                            RememberText = bJ and (bF.RememberText or "Don't show again") or nil,
                            Remember = function()
                                aW.AcceptDisclaimer(bH, bG)
                            end,
                            Callback = type(bK) == "function" and bK or nil,
                            Block = bI,
                        })
                    end
                end
            end
        end
        if #bB > 0 then
            a4._prompts = bB
        end
        if bA == false and a4._prompts then
            a4.LoadingDuration = a4.LoadingDuration or 0.5
            bA = true
        end
        if bA == false then
            task.defer(function()
                a7:_playIntro()
            end)
        else
            a7:_showLoader(a4)
        end
        return a7
    end
    Library.CreateWindow = Library.Window
    function Library:Notify(a3)
        local a4 = Library.Windows[#Library.Windows]
        if a4 then
            return a4:Notify(a3)
        end
    end
    function Library:Confirm(a3)
        local a4 = Library.Windows[#Library.Windows]
        if a4 then
            return a4:Confirm(a3)
        end
    end
    function Library:Dialog(a3)
        local a4 = Library.Windows[#Library.Windows]
        if a4 then
            return a4:Dialog(a3)
        end
    end
    local function a3(a4, a5, a6)
        local a7 = a4
        while a7 and a7 ~= a5 and a7:IsA("GuiObject") do
            if not a7.Visible then
                return false
            end
            local a8 = a7.Parent
            if
                a8
                and a8 ~= a5
                and a8:IsA("GuiObject")
                and (a8.ClipsDescendants or a8:IsA("ScrollingFrame"))
                and not getAbsoluteBounds(a6, a8)
            then
                return false
            end
            a7 = a8
        end
        return true
    end
    function a2:_refreshControls()
        local a4 = {}
        for a5, a6 in ipairs(self.Body:GetDescendants()) do
            if a6:IsA("GuiButton") or a6:IsA("TextBox") or a6:GetAttribute("NoDrag") then
                table.insert(a4, a6)
            end
        end
        self._controls = a4
        self._controlsDirty = false
    end
    function a2:_overControl(a4)
        if self._dialog or self:_overPopout(a4) then
            return true
        end
        if self._controlsDirty then
            self:_refreshControls()
        end
        for a5, a6 in ipairs(self._controls) do
            if a6.Parent and getAbsoluteBounds(a4, a6) and a3(a6, self.Body, a4) then
                return true
            end
        end
        return false
    end
    function a2:_tooltipCard()
        if self._tip then
            return self._tip
        end
        local a4 = Create("CanvasGroup", {
            Name = "Tooltip",
            Size = UDim2.fromOffset(0, 0),
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            Visible = false,
            ZIndex = 60,
            Parent = self.Gui,
        })
        local a5 = Create("UIScale", { Parent = a4 })
        local a6 = 4
        local a7 = Create("Frame", {
            Position = UDim2.fromOffset(a6, a6),
            Size = UDim2.fromOffset(0, 0),
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            Parent = a4,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = a7 })
        local function a8(a9)
            Create("UIStroke", {
                Color = Color3.new(0, 0, 0),
                Transparency = 0.35,
                Thickness = 1,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Parent = a9,
            })
        end
        local a9 = Create("Frame", {
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = a7,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = a9,
        })
        local ba = Create("ImageLabel", {
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            LayoutOrder = 1,
            Parent = a9,
        })
        local bb = CreateLabel({
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            TextSize = 13,
            FontFace = Fonts.Bold,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = a9,
        })
        a8(bb)
        local bc = CreateLabel({
            Size = UDim2.fromOffset(0, 0),
            AutomaticSize = Enum.AutomaticSize.XY,
            TextSize = 12,
            FontFace = Fonts.Medium,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            TextYAlignment = Enum.TextYAlignment.Top,
            LineHeight = 1.1,
            LayoutOrder = 2,
            Parent = a7,
        })
        a8(bc)
        Create("UISizeConstraint", { MaxSize = Vector2.new(240, math.huge), Parent = bc })
        local function bd()
            local be = math.max(a5.Scale, 0.01)
            local bf = a7.AbsoluteSize / be
            a4.Size = UDim2.fromOffset(bf.X + a6 * 2, bf.Y + a6 * 2)
        end
        a7:GetPropertyChangedSignal("AbsoluteSize"):Connect(bd)
        local be =
            { Holder = a4, Scale = a5, Pad = a6, Head = a9, Icon = ba, Title = bb, Body = bc, Shown = false, Fit = bd }
        self._tip = be
        self:_listen("Render", function(bf)
            local bg = self._tipOwner
            if not bg then
                return
            end
            local bh = bg._frame
            if
                bg._destroyed
                or not self.Open
                or self.Minimized
                or not bh
                or not bh.Parent
                or (bg._isShown and not bg:_isShown())
                or not a3(bh, self.Body, bh.AbsolutePosition + bh.AbsoluteSize / 2)
            then
                self:_hideTooltip()
                return
            end
            local bi = getMousePosition() - self.Gui.AbsolutePosition
            local bj = be.Pad * a5.Scale
            local bk = a4.AbsoluteSize - Vector2.one * bj * 2
            local bl = self.Gui.AbsoluteSize
            local bm, bn
            if be.Touch then
                bm, bn = bi.X - bk.X / 2, bi.Y - bk.Y - 30
            else
                bm, bn = bi.X + 14, bi.Y + 20
                if bm + bk.X > bl.X - 8 then
                    bm = bi.X - bk.X - 10
                end
                if bn + bk.Y > bl.Y - 8 then
                    bn = bi.Y - bk.Y - 12
                end
            end
            local bo = Vector2.new(
                math.clamp(bm, 8, math.max(8, bl.X - bk.X - 8)),
                math.clamp(bn, 8, math.max(8, bl.Y - bk.Y - 8))
            )
            local bp = be.Position
            if not bp or be.Snap then
                bp = bo + Vector2.new(0, 6)
                be.Snap = false
            else
                bp = bp:Lerp(bo, math.min(bf * 22, 1))
            end
            be.Position = bp
            a4.Position = UDim2.fromOffset(math.floor(bp.X - bj + 0.5), math.floor(bp.Y - bj + 0.5))
        end)
        self:_listen("Began", function(bf)
            if
                self._tipOwner
                and not be.Touch
                and (
                    bf.UserInputType == Enum.UserInputType.MouseButton1
                    or bf.UserInputType == Enum.UserInputType.MouseButton2
                    or bf.UserInputType == Enum.UserInputType.Keyboard
                )
            then
                self:_hideTooltip()
            end
        end)
        return be
    end
    function a2:_showTooltip(a4, a5)
        local a6 = a4._tooltip
        local a7, a8, a9
        if type(a6) == "table" then
            a7, a8, a9 = a6.Text or a6.Content or a6.Desc, a6.Title or a6.Name, a6.Icon
        elseif a6 ~= nil and a6 ~= false then
            a7 = tostring(a6)
        end
        if (a7 == nil or a7 == "") and (a8 == nil or a8 == "") then
            return
        end
        local ba = self:_tooltipCard()
        ba.Title.Text = a8 or ""
        ba.Title.Visible = a8 ~= nil and a8 ~= ""
        ba.Icon.Visible = a9 ~= nil
        if a9 ~= nil then
            applyIcon(ba.Icon, a9)
        end
        ba.Head.Visible = ba.Title.Visible or a9 ~= nil
        ba.Body.Text = a7 or ""
        ba.Body.Visible = a7 ~= nil and a7 ~= ""
        ba.Fit()
        ba.Body.TextColor3 = Theme.Text
        ba.Scale.Scale = math.max(self.Scale.Scale, 0.75)
        ba.Touch = a5 == true
        local bb = ba.Shown
        self._tipOwner = a4
        ba.Shown = true
        ba.Generation = (ba.Generation or 0) + 1
        local bc = ba.Holder
        if not bb then
            ba.Snap = true
            bc.Visible = true
            bc.GroupTransparency = 1
            ba.Scale.Scale = ba.Scale.Scale * 0.96
        end
        tween(bc, { GroupTransparency = 0 }, 0.14, Enum.EasingStyle.Quad)
        tween(ba.Scale, { Scale = math.max(self.Scale.Scale, 0.75) }, 0.18, Enum.EasingStyle.Back)
    end
    function a2:_hideTooltip(a4)
        local a5 = self._tip
        if not a5 or not a5.Shown or (a4 and self._tipOwner ~= a4) then
            return
        end
        self._tipOwner = nil
        self._tipHiddenAt = os.clock()
        a5.Shown = false
        a5.Generation = (a5.Generation or 0) + 1
        local a6 = a5.Generation
        tween(a5.Holder, { GroupTransparency = 1 }, 0.1, Enum.EasingStyle.Quad)
        task.delay(0.1, function()
            if a5.Generation == a6 then
                a5.Holder.Visible = false
            end
        end)
    end
    function a2:_attachTooltip(a4, a5)
        local a6, a7, a8 = false, 0, nil
        local function a9(ba, bb)
            a7 += 1
            local bc = a7
            task.delay(ba, function()
                if a7 ~= bc or not a6 or a4._destroyed or self._destroyed then
                    return
                end
                if bb and a8 and (getMousePosition() - a8).Magnitude > 10 then
                    return
                end
                self:_showTooltip(a4, bb)
            end)
        end
        table.insert(
            a4._listeners,
            (function()
                local ba = {
                    a5.MouseEnter:Connect(function()
                        if isLastInputTouch() then
                            return
                        end
                        a6 = true
                        local ba = os.clock() - (self._tipHiddenAt or 0) < 0.35 or self._tipOwner ~= nil
                        a9(ba and 0 or 0.45, false)
                    end),
                    a5.MouseLeave:Connect(function()
                        a6 = false
                        a7 += 1
                        self:_hideTooltip(a4)
                    end),
                    a5.InputBegan:Connect(function(ba)
                        if ba.UserInputType == Enum.UserInputType.Touch then
                            a6 = true
                            a8 = getMousePosition()
                            a9(0.5, true)
                        end
                    end),
                    a5.InputEnded:Connect(function(ba)
                        if ba.UserInputType == Enum.UserInputType.Touch then
                            a6 = false
                            a7 += 1
                            self:_hideTooltip(a4)
                        end
                    end),
                }
                return function()
                    for bb, bc in ipairs(ba) do
                        bc:Disconnect()
                    end
                end
            end)()
        )
    end
    Library.DragStyles = { "Outline", "Brackets", "Ghost", "Frame", "Off" }
    local function a4(a5)
        local a6 = a5.Root
        local a7 = a5.DragStyle or "Outline"
        local a8 = Create("Frame", {
            AnchorPoint = a6.AnchorPoint,
            Position = a6.Position,
            Size = UDim2.fromOffset(a6.AbsoluteSize.X, a6.AbsoluteSize.Y),
            BackgroundColor3 = a7 == "Ghost" and Theme.Background or Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 40,
            Parent = a5.Gui,
        })
        AddCorner(a8, UDim.new(0, 10))
        local a9 = {}
        local function ba(bb, bc)
            local bd = {}
            for be in pairs(bc) do
                bd[be] = 1
            end
            table.insert(a9, { Object = bb, Shown = bc, Hidden = bd })
        end
        local function bb(bc, bd)
            for be, bf in ipairs({ Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(1, 1) }) do
                local bg = UDim2.new(bf.X, bf.X == 0 and bd or -bd, bf.Y, bf.Y == 0 and bd or -bd)
                for bh, bi in ipairs({ UDim2.fromOffset(bc, 2), UDim2.fromOffset(2, bc) }) do
                    local bj = Create("Frame", {
                        AnchorPoint = bf,
                        Position = bg,
                        Size = bi,
                        BackgroundColor3 = Theme.Accent,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Parent = a8,
                    })
                    AddCorner(bj, UDim.new(1, 0))
                    ba(bj, { BackgroundTransparency = 0 })
                end
            end
        end
        if a7 == "Brackets" then
            bb(22, 0)
        elseif a7 == "Ghost" then
            ba(a8, { BackgroundTransparency = 0.35 })
            ba(AddStroke(a8, Theme.Stroke, 1, 1), { Transparency = 0 })
        elseif a7 == "Frame" then
            ba(AddStroke(a8, Theme.StrokeHover, 1, 1), { Transparency = 0 })
        else
            ba(a8, { BackgroundTransparency = 0.92 })
            ba(AddStroke(a8, Theme.Accent, 1, 1.5), { Transparency = 0.2 })
            bb(16, 6)
        end
        local bc = Create("UIScale", { Scale = 1.02, Parent = a8 })
        for bd, be in ipairs(a9) do
            tween(be.Object, be.Shown, 0.15, Enum.EasingStyle.Quad)
        end
        tween(bc, { Scale = 1 }, 0.25, Enum.EasingStyle.Quint)
        local function bd()
            for be, bf in ipairs(a9) do
                tween(bf.Object, bf.Hidden, 0.2, Enum.EasingStyle.Quad)
            end
            task.delay(0.22, function()
                a8:Destroy()
            end)
        end
        return a8, bd
    end
    function a2:_enableDrag()
        local a5, a6 = false, false
        local a7, a8 = Vector2.zero, Vector2.zero
        local a9 = nil
        local ba, bb = nil, nil
        local function bc()
            local bd = self.Root
            return bd.AbsolutePosition + bd.AbsoluteSize * bd.AnchorPoint - self.Gui.AbsolutePosition
        end
        local function bd()
            if not ba then
                return
            end
            local be = Vector2.new(ba.Position.X.Offset, ba.Position.Y.Offset)
            if self.KeepOnScreen then
                be = self:_clampedCentre(be)
            end
            if self._clampTween then
                self._clampTween:Cancel()
            end
            self._clampTween =
                tween(self.Root, { Position = UDim2.fromOffset(be.X, be.Y) }, 0.3, Enum.EasingStyle.Quint)
            bb()
            ba, bb = nil, nil
        end
        table.insert(
            self._connections,
            UserInputService.InputBegan:Connect(function(be)
                if not isMouseButton(be) then
                    return
                end
                if not self.Open or not self.Root.Visible then
                    return
                end
                local bf = getMousePosition()
                if self._resizeActive or (self._grip and getAbsoluteBounds(bf, self._grip)) then
                    return
                end
                if not getAbsoluteBounds(bf, self.Body) or self:_overControl(bf) then
                    return
                end
                if self._clampTween then
                    self._clampTween:Cancel()
                    self._clampTween = nil
                end
                a5, a6 = true, false
                a8 = bf
                a7 = bf - bc()
            end)
        )
        table.insert(
            self._connections,
            UserInputService.InputEnded:Connect(function(be)
                if not a5 then
                    return
                end
                if isMouseButton(be) then
                    a5 = false
                    a9 = nil
                    if ba then
                        bd()
                    else
                        self:_clampToScreen()
                    end
                end
            end)
        )
        table.insert(self._frameSteps, function(be)
            if not a5 then
                return
            end
            local bf = getMousePosition()
            if not a6 and (bf - a8).Magnitude > 3 then
                a6 = true
                if self.DragSkeleton then
                    ba, bb = a4(self)
                end
            end
            if not a6 then
                return
            end
            if ba and (not self.Open or not self.Root.Visible) then
                a5 = false
                bd()
                return
            end
            a9 = bf - a7
            local bg = 1 - math.exp(-be * 45)
            if ba then
                local bh = Vector2.new(ba.Position.X.Offset, ba.Position.Y.Offset)
                local bi = bh:Lerp(a9, bg)
                ba.Position = UDim2.fromOffset(bi.X, bi.Y)
            else
                local bh = bc():Lerp(a9, bg)
                self.Root.Position = UDim2.fromOffset(bh.X, bh.Y)
            end
        end)
    end
    function a2:SetDragStyle(a5)
        a5 = table.find(Library.DragStyles, a5) and a5 or "Outline"
        self.DragStyle = a5
        self.DragSkeleton = a5 ~= "Off"
        return a5
    end
    function a2:GetDragStyle()
        return self.DragStyle
    end
    Library.IslandStyles = { "Show on Hover", "Always Show" }
    function a2:SetIslandStyle(a5)
        a5 = table.find(Library.IslandStyles, a5) and a5 or "Show on Hover"
        self.IslandStyle = a5
        if self._islandSettle then
            self._islandSettle()
        end
        return a5
    end
    function a2:GetIslandStyle()
        return self.IslandStyle
    end
    function a2:SetDragSkeleton(a5)
        if a5 == false then
            self:SetDragStyle("Off")
        elseif self.DragStyle == "Off" or not self.DragStyle then
            self:SetDragStyle("Outline")
        end
    end
    function a2:_sidebarResize(a5, a6)
        local a7 = a5:FindFirstChild("Divider")
        local a8 = a6
        local function a9(ba, bb)
            if bb ~= false then
                a8 = ba
            end
            local bc = self.Body.AbsoluteSize.X / self.Scale.Scale - 300
            ba = math.floor(math.clamp(ba, 150, math.max(math.min(300, bc), 150)))
            self.SidebarWidth = ba
            a5.Size = UDim2.new(0, ba, 1, 0)
            self.Content.Position = UDim2.fromOffset(ba + 1, 0)
            self.Content.Size = UDim2.new(1, -(ba + 1), 1, 0)
        end
        self.SetSidebarWidth = function(ba, bb)
            a9(tonumber(bb) or F)
        end
        a9(a6)
        local ba = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.new(0, 6, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 6,
            Parent = a5,
        })
        ba:SetAttribute("NoDrag", true)
        local bb, bc, bd = false, 0, a6
        local function be(bf)
            if a7 then
                tween(a7, { BackgroundColor3 = bf and Theme.Accent or Theme.Stroke }, 0.15)
            end
        end
        ba.MouseEnter:Connect(function()
            be(true)
        end)
        ba.MouseLeave:Connect(function()
            if not bb then
                be(false)
            end
        end)
        ba.InputBegan:Connect(function(bf)
            if bf.UserInputType == Enum.UserInputType.MouseButton1 or bf.UserInputType == Enum.UserInputType.Touch then
                bb, bc, bd = true, bf.Position.X, self.SidebarWidth
                a8 = bd
                be(true)
            end
        end)
        self:_listen("Changed", function(bf)
            if bb and isMouseMovement(bf) then
                a9(bd + (bf.Position.X - bc) / self.Scale.Scale)
            end
        end)
        self:_listen("Ended", function(bf)
            if
                bb
                and (
                    bf.UserInputType == Enum.UserInputType.MouseButton1
                    or bf.UserInputType == Enum.UserInputType.Touch
                )
            then
                bb = false
                be(false)
            end
        end)
        self.Body:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if not bb then
                a9(a8, false)
            end
        end)
    end
    function a2:SetTransparent(a5)
        self.Transparent = a5 == true
        local a6 = self.Transparent
        self._shadowRest = a6 and 0.85 or 0.6
        tween(self.Body, { BackgroundTransparency = a6 and 0.35 or 0 }, 0.25)
        local a7 = a6 and 0.5 or (self.Background and 0.45 or 0)
        tween(self.SidebarFill, { BackgroundTransparency = a7 }, 0.25)
        if self.Open and not self.Minimized and self.Root.Visible then
            tween(self.Shadow, { ImageTransparency = self._shadowRest }, 0.25)
        end
    end
    local function a5(a6)
        local a7 = {}
        for a8, a9 in ipairs(a6:GetChildren()) do
            if a9:IsA("GuiObject") then
                table.insert(a7, a9)
            end
        end
        table.sort(a7, function(a8, a9)
            return a8.LayoutOrder < a9.LayoutOrder
        end)
        return a7
    end
    local function a6(a7, a8, a9)
        if not a7.Visible and not a9 then
            return
        end
        a7.Visible = false
        task.delay(a8, function()
            if not a7.Parent then
                return
            end
            local ba = Create("UIScale", { Scale = 0.94, Parent = a7 })
            a7.Visible = true
            tween(ba, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
            task.delay(0.4, function()
                ba:Destroy()
            end)
        end)
    end
    function a2:_revealCards(a7, a8)
        local a9 = a7.CurrentSubTab or a7
        if a9._revealed then
            return
        end
        a9._revealed = true
        local ba = 0
        local function bb(bc)
            a6(bc, (a8 or 0) + ba * 0.035)
            ba += 1
        end
        local bc = a9._columnSet
        for bd, be in ipairs(a5(a9.List)) do
            if bc and be == bc.Holder then
                local bf, bg = a5(bc.Left), a5(bc.Right)
                for bh = 1, math.max(#bf, #bg) do
                    if bf[bh] then
                        bb(bf[bh])
                    end
                    if bg[bh] then
                        bb(bg[bh])
                    end
                end
            else
                bb(be)
            end
        end
    end
    function a2:_playIntro(a7)
        if self._introDone or self._destroyed then
            return
        end
        self._introDone = true
        self:_refreshBackdrop(true)
        task.delay(0.4, function()
            self:_refreshToggleButton()
        end)
        task.delay(1.5, function()
            if not self._destroyed and not self.MiniBar then
                self:_buildMiniBar()
            end
        end)
        if self:GetMinimizeOnStart() then
            task.delay(0.6, function()
                if not self._destroyed and self.Open and not self.Minimized then
                    self:Minimize()
                end
            end)
        end
        local a8, a9, ba = self.Root, self.Shadow, self.Scale
        if self.CurrentTab then
            self:_revealCards(self.CurrentTab, a7 and 0.15 or 0.25)
        end
        a8.Visible = true
        if a7 then
            ba.Scale = self._fitScale or 1
            a8.Position = UDim2.fromScale(0.5, 0.5)
            self:_fade(0, 0.3)
            tween(self.BodyStroke, { Transparency = 0 }, 0.3)
            tween(a9, { ImageTransparency = 0.6 }, 0.3)
        else
            a8.Position = UDim2.new(0.5, 0, 0.5, 24)
            tween(ba, { Scale = self._fitScale or 1 }, 0.5, Enum.EasingStyle.Back)
            tween(a8, { Position = UDim2.fromScale(0.5, 0.5) }, 0.5, Enum.EasingStyle.Quint)
            self:_fade(0, 0.35)
            tween(self.BodyStroke, { Transparency = 0 }, 0.35)
        end
        if not a7 then
            tween(a9, { ImageTransparency = 0.6 }, 0.5)
        end
        for bb, bc in ipairs(self.Tabs) do
            a6(bc._button, 0.1 + bb * 0.05, true)
        end
        self.Indicator.Visible = false
        task.delay(0.15 + #self.Tabs * 0.05, function()
            if self.CurrentTab then
                self:_placeIndicator(self.CurrentTab)
            end
        end)
    end
    function a2:_showLoader(a7)
        local a8 = a7.LoadingDuration or 1.6
        local a9 = self.Gui
        local ba = a7.LoadingSteps or { "Preparing interface", "Loading icons", "Almost there" }
        local bb, bc, bd = 340, 22, 24
        local be = 80
        local bf = be + #ba * bd + 18
        local bg = Create("CanvasGroup", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 10),
            Size = UDim2.fromOffset(bb, bf),
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            ZIndex = 10,
            Parent = a9,
        })
        local bh = AddCorner(bg, UDim.new(0, 12))
        local bi = AddStroke(bg, Theme.Stroke, 1)
        local bj = Create("UIScale", { Scale = 0.97, Parent = bg })
        local bk = Create("ImageLabel", {
            Position = UDim2.fromOffset(-25, -25),
            Size = UDim2.new(1, 50, 1, 50),
            BackgroundTransparency = 1,
            Image = Assets.Shadow,
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            ZIndex = 0,
            Parent = bg,
        })
        local bl = Create("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = bg })
        local bm = Create("ImageLabel", {
            Position = UDim2.fromOffset(bc, bc),
            Size = UDim2.fromOffset(30, 30),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            Parent = bl,
        })
        applyIcon(bm, a7.Icon or Assets.Logo, true)
        local bn = bc + 42
        local bo = CreateLabel({
            Position = UDim2.fromOffset(bn, bc - 2),
            Size = UDim2.new(1, -(bn + 70), 0, 18),
            Text = a7.LoadingTitle or a7.Title or "NCT.HUB",
            TextSize = 15,
            FontFace = Fonts.Bold,
            Parent = bl,
        })
        local bp = CreateLabel({
            Position = UDim2.fromOffset(bn, bc + 17),
            Size = UDim2.new(1, -(bn + 70), 0, 15),
            Text = a7.LoadingText or a7.Subtitle or "Loading",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = bl,
        })
        local bq = CreateLabel({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -bc, 0, bc + 6),
            Size = UDim2.fromOffset(56, 16),
            Text = "0%",
            TextSize = 13,
            FontFace = Fonts.Medium,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = bl,
        })
        Create("Frame", {
            Position = UDim2.fromOffset(bc, be - 14),
            Size = UDim2.new(1, -bc * 2, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            Parent = bl,
        })
        local br = {}
        for bs, bt in ipairs(ba) do
            local bu = Create("Frame", {
                Position = UDim2.fromOffset(bc, be + (bs - 1) * bd),
                Size = UDim2.new(1, -bc * 2, 0, bd),
                BackgroundTransparency = 1,
                Parent = bl,
            })
            local bv = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 7, 0.5, 0),
                Size = UDim2.fromOffset(6, 6),
                BackgroundColor3 = Theme.Surface3,
                BorderSizePixel = 0,
                Parent = bu,
            })
            AddCorner(bv, UDim.new(1, 0))
            local bw = Create("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 7, 0.5, 0),
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                Visible = false,
                Parent = bu,
            })
            AddCorner(bw, UDim.new(1, 0))
            local bx = Create("UIStroke", { Color = Theme.Accent, Thickness = 2, Parent = bw })
            Create("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.5, 0),
                    NumberSequenceKeypoint.new(0.501, 1),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = bx,
            })
            local by = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 7, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Accent,
                ImageTransparency = 1,
                ScaleType = Enum.ScaleType.Fit,
                Parent = bu,
            })
            applyIcon(by, "check")
            local bz = CreateLabel({
                Position = UDim2.fromOffset(24, 0),
                Size = UDim2.new(1, -24, 1, 0),
                Text = tostring(bt),
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextTransparency = 1,
                Parent = bu,
            })
            br[bs] = { Dot = bv, Spinner = bw, Check = by, Label = bz, State = "pending" }
            task.delay(0.15 + bs * 0.06, function()
                if bg.Parent and br[bs].State == "pending" then
                    tween(bz, { TextTransparency = 0.45 }, 0.3)
                end
            end)
        end
        local function bs(bt, bu)
            local bv = br[bt]
            if not bv or bv.State == bu then
                return
            end
            bv.State = bu
            bv.Dot.Visible = bu == "pending"
            bv.Spinner.Visible = bu == "active"
            tween(bv.Check, { ImageTransparency = bu == "done" and 0 or 1 }, 0.2)
            tween(
                bv.Label,
                {
                    TextTransparency = bu == "pending" and 0.45 or 0,
                    TextColor3 = bu == "active" and Theme.Text or Theme.Muted,
                },
                0.2
            )
        end
        local bt = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Parent = bl,
        })
        local bu = Create(
            "Frame",
            { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = bt }
        )
        tween(bg, { GroupTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, 0.45, Enum.EasingStyle.Quint)
        tween(bj, { Scale = 1 }, 0.45, Enum.EasingStyle.Quint)
        tween(bk, { ImageTransparency = 0.55 }, 0.4)
        tween(bu, { Size = UDim2.fromScale(0.85, 1) }, a8 * 0.8, Enum.EasingStyle.Quart)
        local bv
        bv = RunService.RenderStepped:Connect(function(bw)
            if not bg.Parent then
                bv:Disconnect()
                return
            end
            bq.Text = math.floor(bu.Size.X.Scale * 100 + 0.5) .. "%"
            for bx, by in ipairs(br) do
                if by.State == "active" then
                    by.Spinner.Rotation = (by.Spinner.Rotation + bw * 360) % 360
                end
            end
        end)
        task.spawn(loadLucideIcons)
        for bw in ipairs(ba) do
            task.delay(a8 * (bw - 1) / #ba, function()
                if not bg.Parent then
                    return
                end
                if bw > 1 then
                    bs(bw - 1, "done")
                end
                bs(bw, "active")
            end)
        end
        local function bw()
            for bx in ipairs(br) do
                bs(bx, "done")
            end
        end
        local function bx()
            bw()
            tween(bl, { GroupTransparency = 1 }, 0.18)
            local by = self._fitScale or 1
            local bz = self.Root.Size
            tween(
                bg,
                { Size = UDim2.fromOffset(bz.X.Offset * by, bz.Y.Offset * by), Position = UDim2.fromScale(0.5, 0.5) },
                0.5,
                Enum.EasingStyle.Quint
            )
            tween(bh, { CornerRadius = UDim.new(0, Library._radius(10)) }, 0.5, Enum.EasingStyle.Quint)
            tween(bj, { Scale = 1 }, 0.5, Enum.EasingStyle.Quint)
            task.delay(0.28, function()
                self:_playIntro(true)
                tween(bg, { GroupTransparency = 1 }, 0.25)
                tween(bi, { Transparency = 1 }, 0.2)
                tween(bk, { ImageTransparency = 1 }, 0.2)
            end)
            task.delay(0.6, function()
                bg:Destroy()
            end)
        end
        local function by()
            bw()
            tween(bl, { GroupTransparency = 1 }, 0.18)
        end
        local function bz(bA, bB)
            local bC, bD, bE = 360, 24, 220
            local bF = bA.Color or Theme.Accent
            local bG = Create("CanvasGroup", {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.new(0, bC, 1, 0),
                BackgroundTransparency = 1,
                GroupTransparency = 1,
                ZIndex = 5,
                Parent = bg,
            })
            local bH = Create("Frame", {
                Position = UDim2.fromOffset(bD, bD),
                Size = UDim2.fromOffset(44, 44),
                BackgroundColor3 = bF,
                BackgroundTransparency = 0.86,
                BorderSizePixel = 0,
                Parent = bG,
            })
            AddCorner(bH, UDim.new(0, 12))
            AddStroke(bH, bF, 1).Transparency = 0.6
            local bI = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(22, 22),
                BackgroundTransparency = 1,
                ImageColor3 = bF,
                ScaleType = Enum.ScaleType.Fit,
                Parent = bH,
            })
            applyIcon(bI, bA.Icon or "info")
            CreateLabel({
                Position = UDim2.fromOffset(bD + 58, bA.Subtitle and bD + 3 or bD + 12),
                Size = UDim2.new(1, -(bD * 2 + 58), 0, 20),
                Text = bA.Title,
                TextSize = 17,
                Parent = bG,
            })
            if bA.Subtitle then
                CreateLabel({
                    Position = UDim2.fromOffset(bD + 58, bD + 25),
                    Size = UDim2.new(1, -(bD * 2 + 58), 0, 16),
                    Text = tostring(bA.Subtitle),
                    TextSize = 13,
                    TextColor3 = bF,
                    Parent = bG,
                })
            end
            local bJ = Create("ScrollingFrame", {
                Position = UDim2.fromOffset(bD, bD + 60),
                Size = UDim2.new(1, -bD * 2, 0, 16),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = IsTouch and 4 or 3,
                ScrollBarImageColor3 = Theme.Accent,
                ScrollBarImageTransparency = 0.4,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                CanvasSize = UDim2.new(),
                Parent = bG,
            })
            local bK = CreateLabel({
                Size = UDim2.new(1, -8, 0, 0),
                Text = tostring(bA.Text),
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = bJ,
            })
            local bL = Create("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, bD, 1, -bD + 4),
                Size = UDim2.new(1, -bD * 2, 0, 34),
                BackgroundTransparency = 1,
                Parent = bG,
            })
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8),
                Parent = bL,
            })
            local bM = false
            local bN = nil
            if not bA.Block and bA.RememberText and aW.Available() then
                local bO = IsTouch and 20 or 16
                bN = Create("TextButton", {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, bD, 1, -bD + 4 - 34 - 12),
                    Size = UDim2.new(1, -bD * 2, 0, IsTouch and 28 or 22),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = bG,
                })
                local bP = Create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(bO, bO),
                    BackgroundColor3 = Theme.Surface2,
                    BorderSizePixel = 0,
                    Parent = bN,
                })
                AddCorner(bP, UDim.new(0, 4))
                local bQ = AddStroke(bP, Theme.Stroke, 1)
                local bR = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(bO - 4, bO - 4),
                    BackgroundTransparency = 1,
                    ImageColor3 = Theme.AccentDark,
                    ImageTransparency = 1,
                    ScaleType = Enum.ScaleType.Fit,
                    Parent = bP,
                })
                applyIcon(bR, "check")
                local bS = CreateLabel({
                    Position = UDim2.fromOffset(bO + 8, 0),
                    Size = UDim2.new(1, -(bO + 8), 1, 0),
                    Text = bA.RememberText,
                    TextSize = 12,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    Parent = bN,
                })
                bN.MouseEnter:Connect(function()
                    tween(bQ, { Color = bM and Theme.Accent or Theme.StrokeHover }, 0.12)
                    tween(bS, { TextColor3 = Theme.Text }, 0.12)
                end)
                bN.MouseLeave:Connect(function()
                    tween(bQ, { Color = bM and Theme.Accent or Theme.Stroke }, 0.2)
                    tween(bS, { TextColor3 = bM and Theme.Text or Theme.Muted }, 0.2)
                end)
                bN.MouseButton1Click:Connect(function()
                    bM = not bM
                    tween(bP, { BackgroundColor3 = bM and Theme.Accent or Theme.Surface2 }, 0.15)
                    tween(bQ, { Color = bM and Theme.Accent or Theme.Stroke }, 0.15)
                    tween(bR, { ImageTransparency = bM and 0 or 1 }, 0.15)
                    tween(bS, { TextColor3 = bM and Theme.Text or Theme.Muted }, 0.15)
                end)
            end
            local bO = false
            local function bP(bQ, bR, bS, bT)
                local bU = Create("TextButton", {
                    Size = UDim2.fromOffset(0, 34),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = bR and Theme.Accent or Theme.Surface2,
                    BackgroundTransparency = bR and 0.12 or 0,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = bS,
                    Parent = bL,
                })
                AddCorner(bU, UDim.new(0, 7))
                local bV = AddStroke(bU, bR and Theme.Accent or Theme.Stroke, 1)
                bV.Transparency = bR and 0.4 or 0
                AddPadding(bU, 14, 14)
                CreateLabel({
                    Size = UDim2.new(0, 0, 1, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    Text = bQ,
                    TextSize = 13,
                    TextColor3 = bR and Theme.AccentDark or Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Parent = bU,
                })
                bU.MouseEnter:Connect(function()
                    if bR then
                        tween(bU, { BackgroundTransparency = 0 }, 0.12)
                        tween(bV, { Transparency = 0 }, 0.12)
                    else
                        tween(bV, { Color = Theme.StrokeHover }, 0.12)
                    end
                end)
                bU.MouseLeave:Connect(function()
                    if bR then
                        tween(bU, { BackgroundTransparency = 0.12 }, 0.2)
                        tween(bV, { Transparency = 0.4 }, 0.2)
                    else
                        tween(bV, { Color = Theme.Stroke }, 0.2)
                    end
                end)
                bU.MouseButton1Click:Connect(function()
                    if bO then
                        return
                    end
                    bO = true
                    bT()
                end)
            end
            if bA.ExitText ~= false then
                bP(bA.ExitText or "Exit", bA.Block, 1, function()
                    if bA.Callback then
                        task.spawn(bA.Callback, false)
                    end
                    tween(
                        bg,
                        { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 12) },
                        0.25,
                        Enum.EasingStyle.Quint
                    )
                    tween(bk, { ImageTransparency = 1 }, 0.2)
                    task.delay(0.25, function()
                        self:Destroy()
                    end)
                end)
            end
            if not bA.Block then
                bP(bA.ContinueText or "Continue", true, 2, function()
                    if bM and bA.Remember then
                        bA.Remember()
                    end
                    if bA.Callback then
                        task.spawn(bA.Callback, true)
                    end
                    tween(bG, { GroupTransparency = 1 }, 0.15)
                    task.delay(0.15, function()
                        bG:Destroy()
                        bB()
                    end)
                end)
            end
            local bQ = false
            local function bR()
                local bS, bT = pcall(function()
                    local bS = Instance.new("GetTextBoundsParams")
                    bS.Text = bK.Text
                    bS.Font = bK.FontFace
                    bS.Size = bK.TextSize
                    bS.Width = bC - bD * 2 - 8
                    return game:GetService("TextService"):GetTextBoundsAsync(bS)
                end)
                return bS and bT and math.ceil(bT.Y) + 2 or bK.TextBounds.Y
            end
            local function bS(bT)
                local bU = math.max(bR(), 16)
                local bV = math.min(bU, bE)
                bK.Size = UDim2.new(1, -8, 0, bU)
                bJ.Size = UDim2.new(1, -bD * 2, 0, bV)
                bJ.CanvasSize = UDim2.fromOffset(0, bU)
                local bW = bD + 60 + bV + 18 + 34 + bD - 4
                if bN then
                    bW += bN.Size.Y.Offset + 10
                end
                tween(bg, { Size = UDim2.fromOffset(bC, bW) }, bT, Enum.EasingStyle.Quint)
            end
            bK:GetPropertyChangedSignal("TextBounds"):Connect(function()
                if bQ and bg.Parent and bG.Parent then
                    bS(0.2)
                end
            end)
            task.delay(0.15, function()
                if not bg.Parent then
                    return
                end
                bQ = true
                bS(0.35)
                task.delay(0.12, function()
                    tween(bG, { GroupTransparency = 0 }, 0.3)
                    bH.Size = UDim2.fromOffset(34, 34)
                    bH.Position = UDim2.fromOffset(bD + 5, bD + 5)
                    tween(
                        bH,
                        { Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(bD, bD) },
                        0.45,
                        Enum.EasingStyle.Back
                    )
                end)
            end)
        end
        local function bA(bB, bC)
            if not bg.Parent then
                return
            end
            local bD = bB[bC]
            if not bD then
                bx()
                return
            end
            bz(bD, function()
                bA(bB, bC + 1)
            end)
        end
        task.delay(a8, function()
            tween(bu, { Size = UDim2.fromScale(1, 1) }, 0.25, Enum.EasingStyle.Quint)
            task.delay(0.25, function()
                if not bg.Parent then
                    return
                end
                if a7._prompts then
                    by()
                    bA(a7._prompts, 1)
                else
                    bx()
                end
            end)
        end)
    end
    function a2:_fitToScreen(a7)
        local a8 = self.Gui.AbsoluteSize
        if a8.X == 0 or a8.Y == 0 then
            return
        end
        local a9 = self.Root.Size
        local ba = (self._uiScale or 1) * (self._adaptive ~= false and Library._adaptiveFactor(a8) or 1)
        local bb = math.min(ba, (a8.X - 24) / math.max(a9.X.Offset, 1), (a8.Y - 24) / math.max(a9.Y.Offset, 1))
        self._fitScale = math.max(bb, 0.45)
        if self._introDone and self.Open then
            if a7 then
                self.Scale.Scale = self._fitScale
            else
                tween(self.Scale, { Scale = self._fitScale }, 0.2)
            end
        end
    end
    function Library._adaptiveFactor(a7)
        if IsTouch then
            return 1
        end
        local a8 = math.min(a7.X / 1920, a7.Y / 1020)
        if a8 > 0.9 and a8 < 1.15 then
            return 1
        end
        return math.clamp(math.floor(a8 * 20 + 0.5) / 20, 0.85, 1.75)
    end
    function a2:SetAdaptiveSize(a7)
        self._adaptive = a7 ~= false
        self:_fitToScreen()
        task.delay(0.22, function()
            if not self._destroyed then
                self:_clampToScreen()
            end
        end)
    end
    function a2:GetAdaptiveSize()
        return self._adaptive ~= false
    end
    function a2:SetUIScale(a7)
        a7 = math.clamp(tonumber(a7) or 1, 0.6, 1.5)
        self.UIScale = a7
        self._uiScale = a7
        self:_fitToScreen()
        task.delay(0.22, function()
            if not self._destroyed then
                self:_clampToScreen()
            end
        end)
    end
    function a2:GetUIScale()
        return self._uiScale or 1
    end
    Library.DensityModes = { Compact = 0.55, Default = 1, Comfortable = 1.45 }
    Library.Density = "Default"
    function Library._spaced(a7, a8)
        if a7 <= 0 then
            return 0
        end
        return math.max(math.floor(a7 * a8 + (a8 - 1) * 4 + 0.5), 0)
    end
    function Library._space(a7, a8)
        local a9 = Library.DensityModes[Library.Density] or 1
        if a7:IsA("UIListLayout") or a7:IsA("UIGridLayout") then
            a7:SetAttribute("Space", a8)
            a7.Padding = UDim.new(0, Library._spaced(a8, a9))
        elseif a7:IsA("UIPadding") then
            a7:SetAttribute("SpaceL", a8[1])
            a7:SetAttribute("SpaceR", a8[2])
            a7:SetAttribute("SpaceT", a8[3])
            a7:SetAttribute("SpaceB", a8[4])
            a7.PaddingLeft = UDim.new(0, math.floor(a8[1] * math.sqrt(a9) + 0.5))
            a7.PaddingRight = UDim.new(0, math.floor(a8[2] * math.sqrt(a9) + 0.5))
            a7.PaddingTop = UDim.new(0, Library._spaced(a8[3], a9))
            a7.PaddingBottom = UDim.new(0, Library._spaced(a8[4], a9))
        end
        return a7
    end
    function Library:SetDensity(a7)
        if type(a7) == "string" then
            for a8 in pairs(Library.DensityModes) do
                if a8:lower() == a7:lower() then
                    a7 = a8
                    break
                end
            end
        end
        if not Library.DensityModes[a7] then
            a7 = "Default"
        end
        Library.Density = a7
        for a8, a9 in ipairs(Library.Windows) do
            if a9.Gui and a9.Gui.Parent then
                for ba, bb in ipairs(a9.Gui:GetDescendants()) do
                    local bc = bb:GetAttribute("Space")
                    if bc then
                        Library._space(bb, bc)
                    elseif bb:GetAttribute("SpaceL") then
                        Library._space(bb, {
                            bb:GetAttribute("SpaceL"),
                            bb:GetAttribute("SpaceR"),
                            bb:GetAttribute("SpaceT"),
                            bb:GetAttribute("SpaceB"),
                        })
                    end
                end
            end
        end
        return a7
    end
    function a2:SetDensity(a7)
        return Library:SetDensity(a7)
    end
    function a2:GetDensity()
        return Library.Density
    end
    function a2:_clampedCentre(a7)
        local a8 = self.Gui.AbsoluteSize
        local a9 = self.Root.AbsoluteSize / 2
        return Vector2.new(
            math.clamp(a7.X, math.min(a9.X, a8.X / 2), math.max(a8.X - a9.X, a8.X / 2)),
            math.clamp(a7.Y, math.min(a9.Y, a8.Y / 2), math.max(a8.Y - a9.Y, a8.Y / 2))
        )
    end
    function a2:_clampToScreen()
        if not self.KeepOnScreen or self._resizeActive then
            return
        end
        local a7 = self.Root
        local a8 = a7.AbsolutePosition + a7.AbsoluteSize / 2 - self.Gui.AbsolutePosition
        local a9 = self:_clampedCentre(a8)
        if (a9 - a8).Magnitude > 0.5 then
            self._clampTween = tween(a7, { Position = UDim2.fromOffset(a9.X, a9.Y) }, 0.25, Enum.EasingStyle.Quint)
        end
    end
    function a2:_createOpenButton(a7)
        local a8 = self.Gui
        local a9 = Create("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 14),
            Size = UDim2.fromOffset(0, 40),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 30,
            Parent = a8,
        })
        AddCorner(a9, UDim.new(1, 0))
        AddStroke(a9, Theme.Stroke)
        AddPadding(a9, 12, 16)
        local ba = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 31,
            Parent = a9,
        })
        applyIcon(ba, a7.Icon or Assets.Logo, true)
        CreateLabel({
            Position = UDim2.fromOffset(28, 0),
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = a7.Title or "NCT.HUB",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.None,
            ZIndex = 31,
            Parent = a9,
        })
        self.OpenButton = a9
        local bb, bc = false, false
        local bd = Vector2.zero
        a9.InputBegan:Connect(function(be)
            if isMouseButton(be) then
                bb = true
                bc = false
                bd = getMousePosition() - a9.AbsolutePosition
            end
        end)
        table.insert(
            self._connections,
            UserInputService.InputChanged:Connect(function(be)
                if not bb then
                    return
                end
                if isMouseMovement(be) then
                    local bf = getMousePosition() - bd - a8.AbsolutePosition
                    if (bf - (a9.AbsolutePosition - a8.AbsolutePosition)).Magnitude > 3 then
                        bc = true
                    end
                    a9.AnchorPoint = Vector2.new(0, 0)
                    a9.Position = UDim2.fromOffset(
                        math.clamp(bf.X, 0, math.max(a8.AbsoluteSize.X - a9.AbsoluteSize.X, 0)),
                        math.clamp(bf.Y, 0, math.max(a8.AbsoluteSize.Y - a9.AbsoluteSize.Y, 0))
                    )
                end
            end)
        )
        table.insert(
            self._connections,
            UserInputService.InputEnded:Connect(function(be)
                if bb and isMouseButton(be) then
                    bb = false
                    if not bc then
                        self:Toggle()
                    end
                end
            end)
        )
    end
    function a2:_toggleButtonAllowed()
        return self._toggleEnabled and (IsTouch or self._togglePlatform == "Both")
    end
    function a2:_refreshToggleButton()
        local a7 = self.ToggleButton
        if not a7 then
            return
        end
        local a8 = self._introDone and not self._destroyed and self:_toggleButtonAllowed()
        if a8 and not a7.Visible then
            a7.Visible = true
            a7.Size = UDim2.fromOffset(0, 0)
            tween(a7, { Size = UDim2.fromOffset(self._toggleSize, self._toggleSize) }, 0.45, Enum.EasingStyle.Quint)
        elseif not a8 then
            a7.Visible = false
        end
        local a9 = self.Minimized or not self.Open
        tween(self._toggleStroke, { Color = a9 and Theme.Accent or Theme.Stroke, Transparency = a9 and 0.3 or 0 }, 0.35)
        local ba = self._toggleIcon
        tween(ba, { Rotation = a9 and 180 or 0 }, 0.5, Enum.EasingStyle.Quint)
        if not ba:GetAttribute("CustomIcon") then
            tween(ba, { ImageColor3 = a9 and Theme.Text or Theme.Accent }, 0.35)
        end
    end
    function a2:_createToggleButton(a7)
        local a8 = self.Gui
        local a9 = tonumber(a7.Size) or (IsTouch and 56 or 50)
        local ba = math.floor(a9 * 0.46)
        self._toggleEnabled = a7.Enabled ~= false
        self._togglePlatform = a7.Platform == "Both" and "Both" or "Mobile"
        self._toggleSize = a9
        local bb = Create("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = a7.Position or UDim2.new(0, 18 + a9 / 2, 0.5, 0),
            Size = UDim2.fromOffset(a9, a9),
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 30,
            Parent = a8,
        })
        AddCorner(bb, UDim.new(0, 12))
        local bc = AddStroke(bb, Theme.Stroke)
        local bd = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(ba, ba),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 31,
            Parent = bb,
        })
        local be = Create("UIScale", { Parent = bb })
        self.ToggleButton = bb
        self._toggleStroke = bc
        self._toggleIcon = bd
        self:SetToggleButtonIcon(a7.Icon or "layout-grid")
        local bf, bg = false, false
        local bh = Vector2.zero
        bb.InputBegan:Connect(function(bi)
            if isMouseButton(bi) then
                bf = true
                bg = false
                bh = getMousePosition() - bb.AbsolutePosition
                tween(be, { Scale = 0.94 }, 0.18, Enum.EasingStyle.Quint)
            end
        end)
        table.insert(
            self._connections,
            UserInputService.InputChanged:Connect(function(bi)
                if not bf or not isMouseMovement(bi) then
                    return
                end
                local bj = getMousePosition() - bh - a8.AbsolutePosition
                if (bj - (bb.AbsolutePosition - a8.AbsolutePosition)).Magnitude > 3 then
                    bg = true
                end
                if bg then
                    bb.AnchorPoint = Vector2.zero
                    bb.Position = UDim2.fromOffset(
                        math.clamp(bj.X, 0, math.max(a8.AbsoluteSize.X - bb.AbsoluteSize.X, 0)),
                        math.clamp(bj.Y, 0, math.max(a8.AbsoluteSize.Y - bb.AbsoluteSize.Y, 0))
                    )
                end
            end)
        )
        table.insert(
            self._connections,
            UserInputService.InputEnded:Connect(function(bi)
                if not bf or not isMouseButton(bi) then
                    return
                end
                bf = false
                tween(be, { Scale = 1 }, 0.4, Enum.EasingStyle.Quint)
                if bg then
                    return
                end
                aE(bb)
                if not self.Open then
                    self:Toggle(true)
                elseif self.Minimized then
                    self:Restore()
                else
                    self:Minimize()
                end
            end)
        )
    end
    function a2:SetToggleButton(a7)
        self._toggleEnabled = a7 ~= false
        self:_refreshToggleButton()
    end
    function a2:SetToggleButtonPlatform(a7)
        self._togglePlatform = a7 == "Both" and "Both" or "Mobile"
        self:_refreshToggleButton()
    end
    function a2:SetToggleButtonIcon(a7)
        local a8 = self._toggleIcon
        if not a8 then
            return
        end
        a8.Image = ""
        applyIcon(a8, a7)
        if a8.Image == "" then
            applyIcon(a8, Assets.Logo)
        end
        if not a8:GetAttribute("CustomIcon") then
            tween(a8, { ImageColor3 = (self.Minimized or not self.Open) and Theme.Text or Theme.Accent }, 0)
        end
    end
    function a2:_enableResize(a7)
        local a8 = self.MaxSize or Vector2.new(math.huge, math.huge)
        self._minSize = a7
        local a9 = self.Root
        local ba = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(1, 4, 1, 4),
            Size = UDim2.fromOffset(32, 32),
            BackgroundTransparency = 1,
            Active = true,
            ZIndex = 20,
            Parent = a9,
        })
        self._grip = ba
        local bb = Create("Frame", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.fromOffset(12, 12),
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1,
            ZIndex = 20,
            Parent = ba,
        })
        AddCorner(bb, UDim.new(0, 10))
        local bc = Create("UIStroke", { Color = Theme.Muted, Thickness = 2, Transparency = 0.55, Parent = bb })
        Create("UIGradient", {
            Rotation = 45,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.55, 1),
                NumberSequenceKeypoint.new(0.85, 0),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Parent = bc,
        })
        local function bd(be)
            tween(
                bc,
                { Color = be and Theme.Accent or Theme.Muted, Transparency = be and 0 or 0.55 },
                be and 0.15 or 0.3,
                Enum.EasingStyle.Quint
            )
        end
        local be = 20
        local bf = false
        local bg = Vector2.zero
        local bh = Vector2.zero
        local bi = Vector2.zero
        local bj = Vector2.zero
        local bk = Vector2.zero
        local bl = Vector2.zero
        local function bm()
            return Vector2.new(a9.Size.X.Offset, a9.Size.Y.Offset)
        end
        local function bn()
            if a9.AnchorPoint == Vector2.zero then
                return
            end
            if self._clampTween then
                self._clampTween:Cancel()
                self._clampTween = nil
            end
            local bo = a9.AbsolutePosition - self.Gui.AbsolutePosition
            a9.AnchorPoint = Vector2.zero
            a9.Position = UDim2.fromOffset(bo.X, bo.Y)
        end
        local function bo()
            local bp = a9.AbsolutePosition - self.Gui.AbsolutePosition
            local bq = a9.AbsoluteSize / 2
            a9.AnchorPoint = Vector2.new(0.5, 0.5)
            a9.Position = UDim2.fromOffset(bp.X + bq.X, bp.Y + bq.Y)
        end
        local function bp(bq)
            return Vector2.new(
                math.floor(math.clamp(bq.X, a7.X, a8.X) + 0.5),
                math.floor(math.clamp(bq.Y, a7.Y, a8.Y) + 0.5)
            )
        end
        ba.InputBegan:Connect(function(bq)
            if not isMouseButton(bq) or not self.Open then
                return
            end
            if not self._resizeActive then
                bn()
                bi = bm()
                bj = Vector2.zero
                bl = bi
            end
            self._resizeActive = true
            bf = true
            bg = bi
            bh = getMousePosition()
            bk = bp(bg)
            bd(true)
        end)
        ba.MouseEnter:Connect(function()
            if not bf then
                bd(true)
            end
        end)
        ba.MouseLeave:Connect(function()
            if not bf then
                bd(false)
            end
        end)
        table.insert(
            self._connections,
            UserInputService.InputEnded:Connect(function(bq)
                if bf and isMouseButton(bq) then
                    bf = false
                    bd(false)
                end
            end)
        )
        table.insert(self._frameSteps, function(bq)
            if not self._resizeActive then
                return
            end
            if bf then
                local br = (getMousePosition() - bh) / self.Scale.Scale
                bk = bp(bg + br)
            end
            local br = math.min(bq, 1 / 30)
            local bs = math.exp(-be * br)
            local bt = bi - bk
            local bu = (bj + bt * be) * br
            bj = (bj - bu * be) * bs
            bi = bk + (bt + bu) * bs
            local bv = Vector2.new(math.floor(bi.X + 0.5), math.floor(bi.Y + 0.5))
            if bv ~= bl then
                bl = bv
                a9.Size = UDim2.fromOffset(bv.X, bv.Y)
            end
            if not bf and (bi - bk).Magnitude < 0.3 and bj.Magnitude < 3 then
                bi = bk
                bj = Vector2.zero
                bl = bk
                a9.Size = UDim2.fromOffset(bk.X, bk.Y)
                bo()
                self._resizeActive = false
                self:_fitToScreen()
                self:_clampToScreen()
            end
        end)
    end
    function a2:GetSize()
        return Vector2.new(self.Root.Size.X.Offset, self.Root.Size.Y.Offset)
    end
    function a2:SetSize(a7, a8)
        if typeof(a7) == "UDim2" then
            a7 = Vector2.new(a7.X.Offset, a7.Y.Offset)
        end
        if typeof(a7) ~= "Vector2" or self._resizeActive then
            return
        end
        local a9 = self._minSize or Vector2.zero
        local ba = self.MaxSize or Vector2.new(math.huge, math.huge)
        a7 = Vector2.new(math.floor(math.clamp(a7.X, a9.X, ba.X) + 0.5), math.floor(math.clamp(a7.Y, a9.Y, ba.Y) + 0.5))
        if a7 == self:GetSize() then
            return
        end
        local bb = (a8 or not self.Root.Visible) and 0 or 0.3
        tween(self.Root, { Size = UDim2.fromOffset(a7.X, a7.Y) }, bb, Enum.EasingStyle.Quint)
        task.delay(bb + 0.02, function()
            if not self._destroyed then
                self:_fitToScreen()
                self:_clampToScreen()
            end
        end)
    end
    local a7 = 1
    local a8 = "airflow:"
    local function a9(ba, bb)
        return ba.ConfigFolder .. "/" .. bb .. ".json"
    end
    local function ba()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end
    local function bb(bc)
        if type(isfolder) ~= "function" or type(makefolder) ~= "function" then
            return
        end
        local bd = ""
        for be in tostring(bc):gmatch("[^/\\]+") do
            bd = bd == "" and be or bd .. "/" .. be
            if not isfolder(bd) then
                makefolder(bd)
            end
        end
    end
    local function bc(bd)
        return string.format(
            "%02x%02x%02x",
            math.floor(bd.R * 255 + 0.5),
            math.floor(bd.G * 255 + 0.5),
            math.floor(bd.B * 255 + 0.5)
        )
    end
    local function bd(be)
        if type(be) == "table" then
            if type(be.Hex) == "string" then
                be = be.Hex
            elseif type(be[1]) == "number" then
                return Color3.new(be[1], be[2] or 0, be[3] or 0)
            end
        end
        if type(be) == "string" then
            local bf, bg, bh = be:match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
            if bf then
                return Color3.fromRGB(tonumber(bf, 16), tonumber(bg, 16), tonumber(bh, 16))
            end
        end
        return nil
    end
    local function be(bf)
        local bg = bf._type
        local bh = bf:Get()
        if type(bf._saveValue) == "function" then
            bh = bf:_saveValue()
        end
        if bg == "Keybind" then
            return { Type = bg, Value = bh and bh.Name or nil }
        elseif bg == "ColorPicker" then
            return { Type = bg, Value = typeof(bh) == "Color3" and { Hex = bc(bh) } or nil }
        end
        return { Type = bg, Value = bh }
    end
    local function bf(bg, bh, bi)
        local bj = bg._type
        local bk = bh.Value
        if bj == "Keybind" then
            bg:Set(type(bk) == "string" and Enum.KeyCode[bk] or nil, bi)
        elseif bj == "ColorPicker" then
            local bl = bd(bk)
            if bl then
                bg:Set(bl, bi)
            end
        elseif bj == "Dropdown" then
            bg:Set(bk, bi)
        elseif bj == "Toggle" then
            if type(bk) == "boolean" then
                bg:Set(bk, bi)
            end
        elseif bj == "Slider" or bj == "Stepper" or bj == "Progress" then
            local bl = tonumber(bk)
            if bl then
                bg:Set(bl, bi)
            end
        elseif bk ~= nil then
            bg:Set(bk, bi)
        end
    end
    local function bg(bh, bi)
        return type(bi) == "table" and (bi.Type == nil or bi.Type == bh._type)
    end
    local function bh(bi)
        local bj = {}
        if bi and bi._pendingFlags then
            for bk, bl in pairs(bi._pendingFlags) do
                bj[bk] = bl.Entry
            end
        end
        local bk = bi and bi._ignoreFlags or {}
        for bl in pairs(bk) do
            bj[bl] = nil
        end
        for bl, bm in pairs(Library.Flags) do
            if not bk[bl] and bm._type and type(bm.Get) == "function" then
                local bn, bo = pcall(be, bm)
                if bn then
                    bj[bl] = bo
                end
            end
        end
        return bj
    end
    Library.LoadingOrder = { "Dropdown", "Slider", "Stepper", "Input", "ColorPicker", "Keybind", "Toggle" }
    function a2:SetIgnoreFlags(bi)
        self._ignoreFlags = self._ignoreFlags or {}
        for bj, bk in ipairs(bi or {}) do
            self._ignoreFlags[bk] = true
        end
    end
    function a2:SetLoadingOrder(bi)
        self._loadingOrder = type(bi) == "table" and bi or nil
    end
    function a2:_applyFlags(bi, bj)
        bj = bj == true
        self._pendingFlags = {}
        local bk = self._ignoreFlags or {}
        local bl = self._loadingOrder or Library.LoadingOrder
        local bm = {}
        for bn, bo in pairs(bi) do
            if not bk[bn] then
                local bp = Library.Flags[bn]
                if bp and type(bp.Set) == "function" then
                    if bg(bp, bo) then
                        table.insert(bm, { Element = bp, Entry = bo, Rank = table.find(bl, bp._type) or 0 })
                    end
                elseif type(bo) == "table" then
                    self._pendingFlags[bn] = { Entry = bo, Silent = bj }
                end
            end
        end
        table.sort(bm, function(bn, bo)
            return bn.Rank < bo.Rank
        end)
        for bn, bo in ipairs(bm) do
            task.defer(function()
                if not bo.Element._destroyed and not self._destroyed then
                    pcall(bf, bo.Element, bo.Entry, bj)
                end
            end)
        end
    end
    function a2:_flagCreated(bi, bj)
        local bk, bl = pcall(be, bj)
        if bk then
            bj._defaultEntry = bl
        end
        local bm = self._pendingFlags and self._pendingFlags[bi]
        if not bm then
            return
        end
        task.defer(function()
            if self._pendingFlags[bi] ~= bm or Library.Flags[bi] ~= bj or bj._destroyed then
                return
            end
            self._pendingFlags[bi] = nil
            if bg(bj, bm.Entry) then
                pcall(bf, bj, bm.Entry, bm.Silent)
            end
        end)
    end
    function a2:_configChanged()
        for bi, bj in ipairs(self._configListeners) do
            wrapCallback(bj)
        end
    end
    function a2:OnConfigChanged(bi)
        table.insert(self._configListeners, bi)
        return function()
            local bj = table.find(self._configListeners, bi)
            if bj then
                table.remove(self._configListeners, bj)
            end
        end
    end
    local function bi(bj)
        return type(bj) == "string" and bj ~= "" and not bj:find('[\\/:%*%?"<>|]')
    end
    local function bj(bk, bl, bm)
        return HttpService:JSONEncode({
            Folder = bk.ConfigFolder,
            Name = bl,
            Version = a7,
            Config = HttpService:JSONEncode(bm),
        })
    end
    local bk = [[ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/]]
    local bl = {}
    for bm = 1, #bk do
        bl[bk:byte(bm)] = bm - 1
    end
    local function bm(bn)
        if #bn % 4 ~= 0 then
            return nil
        end
        local bo = {}
        for bp = 1, #bn, 4 do
            local bq, br = 0, 0
            for bs = 0, 3 do
                local bt = bn:byte(bp + bs)
                local bu = bl[bt]
                if bt == 61 and bp + 3 >= #bn then
                    br += 1
                    bu = 0
                elseif bu == nil or br > 0 then
                    return nil
                end
                bq = bq * 64 + bu
            end
            if br > 2 then
                return nil
            end
            local bs = string.char(bit32.extract(bq, 16, 8), bit32.extract(bq, 8, 8), bit32.extract(bq, 0, 8))
            table.insert(bo, bs:sub(1, 3 - br))
        end
        return table.concat(bo)
    end
    local function bn(bo)
        bo = tostring(bo or ""):match("^%s*(.-)%s*$")
        if bo:sub(1, #a8) == a8 then
            bo = bm((bo:sub(#a8 + 1):gsub("%s", "")))
            if not bo then
                return nil, "invalid config code"
            end
        end
        local bp, bq = pcall(function()
            return HttpService:JSONDecode(bo)
        end)
        if not bp or type(bq) ~= "table" then
            return nil, "invalid config code"
        end
        local br = {}
        if type(bq.Config) == "string" or (type(bq.Config) == "table" and bq.Config.Type == nil) then
            br.Folder = type(bq.Folder) == "string" and bq.Folder or nil
            br.Name = type(bq.Name) == "string" and bq.Name or nil
            br.Version = tonumber(bq.Version)
            local bs = bq.Config
            if type(bs) == "string" then
                bp, bs = pcall(function()
                    return HttpService:JSONDecode(bq.Config)
                end)
                if not bp then
                    return nil, "invalid config code"
                end
            end
            if type(bs) ~= "table" then
                return nil, "invalid config code"
            end
            bq = bs
        end
        for bs, bt in pairs(bq) do
            if type(bs) ~= "string" or type(bt) ~= "table" then
                return nil, "invalid config code"
            end
        end
        return bq, br
    end
    local function bo(bp, bq, br)
        if not bi(bq) then
            return false, "invalid config name"
        end
        if not ba() then
            return false, "file API unavailable"
        end
        local bs, bt = pcall(bj, bp, bq, br)
        if not bs then
            return false, "could not encode config"
        end
        bb(bp.ConfigFolder)
        return pcall(writefile, a9(bp, bq), bt)
    end
    local function bp(bq, br)
        if not ba() then
            return nil, "file API unavailable"
        end
        if not bi(br) then
            return nil, "invalid config name"
        end
        local bs = a9(bq, br)
        if not isfile(bs) then
            return nil, "no config named " .. tostring(br)
        end
        local bt, bu = pcall(readfile, bs)
        if not bt or type(bu) ~= "string" then
            return nil, "could not read " .. br
        end
        local bv, bw = bn(bu)
        if not bv then
            return nil, "config is not valid JSON"
        end
        return bv, bw
    end
    function a2:ConfigExists(bq)
        return bi(bq) and ba() and isfile(a9(self, bq)) or false
    end
    function a2:SaveConfig(bq)
        bq = bq or self.ConfigName
        if not bq then
            return false, "no config name"
        end
        local br, bs = bo(self, bq, bh(self))
        if br then
            self.ConfigName = bq
        end
        return br, bs
    end
    function a2:LoadConfig(bq, br)
        bq = bq or self.ConfigName
        if not bq then
            return false, "no config name"
        end
        local bs, bt = bp(self, bq)
        if not bs then
            return false, bt
        end
        self:_applyFlags(bs, br)
        self.ConfigName = bq
        self.LoadedConfig = bq
        self:_configChanged()
        return true
    end
    function a2:DeleteConfig(bq)
        if not ba() or type(delfile) ~= "function" then
            return false, "file API unavailable"
        end
        if not bi(bq) then
            return false, "invalid config name"
        end
        local br = a9(self, bq)
        if not isfile(br) then
            return false, "no config named " .. bq
        end
        local bs, bt = pcall(delfile, br)
        if not bs then
            return false, bt
        end
        if self.LoadedConfig == bq then
            self.LoadedConfig = nil
        end
        self:_configChanged()
        return true
    end
    function a2:RenameConfig(bq, br)
        if not bi(br) then
            return false, "invalid config name"
        end
        if bq == br then
            return true
        end
        if self:ConfigExists(br) then
            return false, br .. " already exists"
        end
        local bs, bt = bp(self, bq)
        if not bs then
            return false, bt
        end
        local bu
        bu, bt = bo(self, br, bs)
        if not bu then
            return false, bt
        end
        if type(delfile) == "function" then
            pcall(delfile, a9(self, bq))
        end
        if self.LoadedConfig == bq then
            self.LoadedConfig = br
        end
        if self.ConfigName == bq then
            self.ConfigName = br
        end
        for bv, bw in ipairs({ "Global", "Account" }) do
            if self:GetAutoload(bw) == bq then
                self:SetAutoload(br, bw)
            end
        end
        self:_configChanged()
        return true
    end
    function a2:ListConfigs()
        local bq = {}
        if type(listfiles) ~= "function" or type(isfolder) ~= "function" or not isfolder(self.ConfigFolder) then
            return bq
        end
        local br, bs = pcall(listfiles, self.ConfigFolder)
        if not br or type(bs) ~= "table" then
            return bq
        end
        for bt, bu in ipairs(bs) do
            local bv = bu:match("([^/\\]+)%.json$")
            if bv then
                table.insert(bq, bv)
            end
        end
        table.sort(bq, function(bt, bu)
            return bt:lower() < bu:lower()
        end)
        return bq
    end
    function a2:ResetConfig(bq)
        self._pendingFlags = {}
        for br, bs in pairs(Library.Flags) do
            if bs._defaultEntry and type(bs.Set) == "function" then
                pcall(bf, bs, bs._defaultEntry, bq == true)
            end
        end
        self:_configChanged()
        return true
    end
    local function bq(br)
        if type(isfolder) ~= "function" or not isfolder(br) then
            return true
        end
        if type(delfolder) == "function" and pcall(delfolder, br) and not isfolder(br) then
            return true
        end
        if type(listfiles) == "function" then
            local bs, bt = pcall(listfiles, br)
            for bu, bv in ipairs(bs and bt or {}) do
                if isfolder(bv) then
                    bq(bv)
                elseif type(delfile) == "function" then
                    pcall(delfile, bv)
                end
            end
        end
        if type(delfolder) == "function" then
            pcall(delfolder, br)
        end
        return not isfolder(br)
    end
    function a2:ClearWorkspace()
        local br = bq(self.ConfigFolder)
        self.LoadedConfig = nil
        for bs, bt in ipairs(self._workspaceListeners or {}) do
            wrapCallback(bt)
        end
        self:_configChanged()
        return br
    end
    function a2:ExportConfig(br)
        local bs, bt
        if br then
            bs, bt = bp(self, br)
            if not bs then
                return nil, bt
            end
        else
            bs = bh(self)
            br = self.LoadedConfig or self.ConfigName
        end
        local bu, bv = pcall(bj, self, br, bs)
        if not bu then
            return nil, "could not encode config"
        end
        return bv
    end
    function a2:DecodeConfig(br)
        return bn(br)
    end
    function a2:ImportConfig(br, bs, bt)
        local bu, bv = bn(br)
        if not bu then
            return false, bv
        end
        if not bt and bv.Folder and bv.Folder ~= self.ConfigFolder then
            return false, "config is for " .. bv.Folder
        end
        if bs == true then
            bs = bv.Name
            if not bi(bs) then
                return false, "config has no usable name"
            end
        end
        if bs then
            local bw, bx = bo(self, bs, bu)
            if not bw then
                return false, bx
            end
        end
        self:_applyFlags(bu)
        if bs then
            self.ConfigName = bs
            self.LoadedConfig = bs
        end
        self:_configChanged()
        return true, nil, bs
    end
    local function br(bs)
        if not ba() or not isfile(bs) then
            return nil
        end
        local bt, bu = pcall(readfile, bs)
        if bt and type(bu) == "string" and bu ~= "" then
            return bu
        end
        return nil
    end
    local function bs(bt)
        if ba() and type(delfile) == "function" and isfile(bt) then
            pcall(delfile, bt)
        end
    end
    local function bt(bu)
        return bu.ConfigFolder .. "/configsettings.txt"
    end
    function a2:_readConfigSettings()
        local bu = br(bt(self))
        if bu then
            local bv, bw = pcall(function()
                return HttpService:JSONDecode(bu)
            end)
            if bv and type(bw) == "table" then
                return bw
            end
        end
        return {}
    end
    function a2:_writeConfigSettings(bu)
        if not ba() then
            return false, "file API unavailable"
        end
        local bv = self:_readConfigSettings()
        for bw, bx in pairs(bu) do
            bv[bw] = bx
        end
        bb(self.ConfigFolder)
        return pcall(writefile, bt(self), HttpService:JSONEncode(bv))
    end
    local function bu(bv, bw)
        if bw == "Account" then
            return bv.ConfigFolder .. "/autoload_" .. tostring(LocalPlayer and LocalPlayer.UserId or 0) .. ".txt"
        end
        return bv.ConfigFolder .. "/autoload.txt"
    end
    function a2:GetAutoloadMode()
        return self:_readConfigSettings().AutoloadMode == "Account" and "Account" or "Global"
    end
    function a2:GetAutoload(bv)
        if bv then
            return br(bu(self, bv))
        end
        return br(bu(self, "Account")) or br(bu(self, "Global"))
    end
    function a2:SetAutoload(bv, bw)
        if not ba() then
            return false, "file API unavailable"
        end
        bw = bw or self:GetAutoloadMode()
        local bx, by = true, nil
        if bv == nil or bv == "" then
            bs(bu(self, bw))
            if bw == "Global" then
                bs(bu(self, "Account"))
            end
        else
            bb(self.ConfigFolder)
            bx, by = pcall(writefile, bu(self, bw), tostring(bv))
            if bx and bw == "Global" then
                bs(bu(self, "Account"))
            end
        end
        self:_configChanged()
        return bx, by
    end
    function a2:SetAutoloadMode(bv)
        bv = bv == "Account" and "Account" or "Global"
        if bv == self:GetAutoloadMode() then
            return true
        end
        local bw = self:GetAutoload()
        local bx, by = self:_writeConfigSettings({ AutoloadMode = bv })
        if not bx then
            return false, by
        end
        bs(bu(self, bv == "Account" and "Global" or "Account"))
        if bw then
            return self:SetAutoload(bw, bv)
        end
        self:_configChanged()
        return true
    end
    function a2:GetMinimizeOnStart()
        return self:_readConfigSettings().MinimizeOnStart == true
    end
    function a2:SetMinimizeOnStart(bv)
        return self:_writeConfigSettings({ MinimizeOnStart = bv == true })
    end
    function a2:LoadAutoload(bv)
        if self._autoloaded then
            return false, "autoload already ran"
        end
        self._autoloaded = true
        local bw = self:GetAutoload()
        if not bw then
            return false, "no autoload config"
        end
        local bx, by = self:LoadConfig(bw, bv)
        pcall(self.Notify, self, {
            Title = bx and "Autoload" or "Autoload failed",
            Content = bx and ("Loaded config %q"):format(bw) or tostring(by),
            Type = bx and "Success" or "Error",
            Duration = 3,
        })
        return bx, by
    end
    Library._themeListeners = {}
    local function bv(bw)
        if typeof(bw) == "Color3" then
            return bw
        elseif type(bw) == "string" then
            local bx, by, bz = bw:match("^%s*#?(%x%x)(%x%x)(%x%x)%s*$")
            if bx then
                return Color3.fromRGB(tonumber(bx, 16), tonumber(by, 16), tonumber(bz, 16))
            end
        elseif type(bw) == "table" then
            local bx, by, bz = bw[1] or bw.R, bw[2] or bw.G, bw[3] or bw.B
            if tonumber(bx) and tonumber(by) and tonumber(bz) then
                return Color3.fromRGB(bx, by, bz)
            end
        end
        return nil
    end
    local function bw(bx)
        return string.format(
            "#%02X%02X%02X",
            math.floor(bx.R * 255 + 0.5),
            math.floor(bx.G * 255 + 0.5),
            math.floor(bx.B * 255 + 0.5)
        )
    end
    Library._toneTags = {}
    for bx, by in ipairs(ThemeKeys) do
        Library._toneTags[string.lower(by)] = by
    end
    function Library._dependsMet(bx)
        if type(bx) == "function" then
            local by, bz = pcall(bx)
            return by and bz and true or false
        end
        if type(bx) == "string" then
            bx = { Flag = bx }
        end
        if type(bx) ~= "table" then
            return true
        end
        if bx.Flag == nil then
            for by, bz in ipairs(bx) do
                if not Library._dependsMet(bz) then
                    return false
                end
            end
            return true
        end
        local by = Library.Flags[bx.Flag]
        local bz = false
        if by and type(by.Get) == "function" then
            local bA, bB = pcall(by.Get, by)
            if bA then
                if bx.Value ~= nil then
                    local bC = type(bx.Value) == "table" and bx.Value or { bx.Value }
                    local bD = type(bB) == "table" and bB or { bB }
                    for bE, bF in ipairs(bC) do
                        if table.find(bD, bF) then
                            bz = true
                            break
                        end
                    end
                else
                    bz = bB == true
                        or (type(bB) == "number" and bB ~= 0)
                        or (type(bB) == "string" and bB ~= "")
                        or (type(bB) == "table" and next(bB) ~= nil)
                        or typeof(bB) == "EnumItem"
                        or typeof(bB) == "Color3"
                end
            end
        end
        if bx.Not then
            bz = not bz
        end
        return bz
    end
    function Library._applyDepends(bx, by)
        local bz = bx._dependsOn == nil or Library._dependsMet(bx._dependsOn)
        if bz == bx._dependsMet and not by then
            return
        end
        bx._dependsMet = bz
        local bA = string.lower(tostring(bx._dependsMode or "Hide"))
        if bA == "disable" then
            if bx._dependHidden then
                Library._setDependHidden(bx, false)
            end
            bx._dependDisabled = not bz
            Library._setDisabled(bx, bx._frame, bx.Disabled)
        else
            if bx._dependDisabled then
                bx._dependDisabled = false
                Library._setDisabled(bx, bx._frame, bx.Disabled)
            end
            Library._setDependHidden(bx, not bz)
        end
    end
    function Library._setDependHidden(bx, by)
        by = by == true
        if by == (bx._dependHidden == true) then
            return
        end
        bx._dependHidden = by
        if by then
            if bx._onHide then
                bx._onHide()
            end
            if bx.Open and type(bx.SetOpen) == "function" then
                bx:SetOpen(false)
            end
        end
        local bz = bx._frame
        if bz then
            bz.Visible = bx._userVisible ~= false and not by
        end
        if bx._window then
            bx._window._controlsDirty = true
        end
    end
    function Library._watchDepends(bx, by)
        if not bx._dependents then
            bx._dependents = {}
            local bz = 0
            bx:_listen("Render", function()
                local bA = os.clock()
                if bA - bz < 0.1 then
                    return
                end
                bz = bA
                local bB = bx._dependents
                for bC = #bB, 1, -1 do
                    local bD = bB[bC]
                    if bD._destroyed then
                        table.remove(bB, bC)
                    elseif bD._dependsOn ~= nil then
                        Library._applyDepends(bD)
                    end
                end
            end)
        end
        if not table.find(bx._dependents, by) then
            table.insert(bx._dependents, by)
        end
        Library._applyDepends(by, true)
    end
    function Library._setDisabled(bx, by, bz)
        bx.Disabled = bz == true
        if not by then
            return
        end
        local bA = bx.Disabled or bx._dependDisabled == true
        if bA == (bx._covered == true) then
            return
        end
        bx._covered = bA
        if bA then
            if bx._onHide then
                bx._onHide()
            end
            if bx.Open and type(bx.SetOpen) == "function" then
                bx:SetOpen(false)
            end
        end
        local bB = bx._cover
        if not bB then
            bB = Create("TextButton", {
                Name = "DisabledCover",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Theme.Surface2,
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                ZIndex = 20,
                Visible = false,
                Parent = by,
            })
            bB:SetAttribute("NoDrag", true)
            AddCorner(bB)
            bx._cover = bB
        end
        bx._coverGeneration = (bx._coverGeneration or 0) + 1
        local bC = bx._coverGeneration
        if bA then
            bB.Visible = true
            tween(bB, { BackgroundTransparency = 0.4 }, 0.15)
        else
            tween(bB, { BackgroundTransparency = 1 }, 0.15)
            task.delay(0.16, function()
                if bx._coverGeneration == bC then
                    bB.Visible = false
                end
            end)
        end
    end
    function Library._gateButton(bx, by)
        local bz = by.Callback
        local bA = by.HoldToConfirm == true and 1 or tonumber(by.HoldToConfirm)
        local bB = table.clone(by)
        bB._gated = true
        local bC
        local bD = tostring(by.Name or "Button")
        local bE, bF = false, 0
        local function bG(bH)
            bE = bH
            bF += 1
            if not bC then
                return
            end
            bC._title.Text = bH and tostring(type(by.Confirm) == "string" and by.Confirm or "Click again to confirm")
                or bD
            tween(bC._title, { TextColor3 = bH and Theme.Warning or bC._titleColor }, 0.15)
        end
        bB.Callback = function()
            if bA then
                return
            end
            if bE then
                bG(false)
                wrapCallback(bz)
                return
            end
            bG(true)
            local bH = bF
            task.delay(tonumber(by.ConfirmTimeout) or 3, function()
                if bE and bF == bH then
                    bG(false)
                end
            end)
        end
        bC = bx:Button(bB)
        local bH = bC.SetText
        bC.SetText = function(bI, bJ)
            bD = tostring(bJ)
            if not bE then
                bH(bI, bJ)
            end
        end
        function bC:Disarm()
            if bE then
                bG(false)
            end
        end
        if bA then
            local bI = bC._fillHost
            local bJ = Create("Frame", {
                Size = UDim2.fromScale(0, 1),
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = 0.7,
                BorderSizePixel = 0,
                ZIndex = 0,
                Parent = bI,
            })
            local bK = 0
            local function bL()
                bK += 1
                tween(bJ, { Size = UDim2.fromScale(0, 1) }, 0.2, Enum.EasingStyle.Quint)
            end
            local bM = bC._frame
            bM.InputBegan:Connect(function(bN)
                if
                    bN.UserInputType ~= Enum.UserInputType.MouseButton1
                    and bN.UserInputType ~= Enum.UserInputType.Touch
                then
                    return
                end
                if bC.Disabled or bC._dependDisabled then
                    return
                end
                bK += 1
                local bO = bK
                bJ.Size = UDim2.fromScale(0, 1)
                tween(bJ, { Size = UDim2.fromScale(1, 1) }, bA, Enum.EasingStyle.Linear)
                task.delay(bA, function()
                    if bK == bO and not bC._destroyed then
                        bK += 1
                        tween(bJ, { BackgroundTransparency = 0.45 }, 0.08)
                        task.delay(0.12, function()
                            bJ.BackgroundTransparency = 0.7
                            tween(bJ, { Size = UDim2.fromScale(0, 1) }, 0.25, Enum.EasingStyle.Quint)
                        end)
                        wrapCallback(bz)
                    end
                end)
            end)
            bM.InputEnded:Connect(function(bN)
                if
                    bN.UserInputType == Enum.UserInputType.MouseButton1
                    or bN.UserInputType == Enum.UserInputType.Touch
                then
                    bL()
                end
            end)
            bM.MouseLeave:Connect(bL)
        end
        return bC
    end
    function Library._color(bx)
        if type(bx) == "string" then
            local by = Library._toneTags[string.lower(bx)]
            if by then
                return Theme[by]
            end
        end
        return bv(bx)
    end
    function Library._rich(bx)
        bx = tostring(bx == nil and "" or bx)
        if not string.find(bx, "<", 1, true) then
            return bx
        end
        return (
            string.gsub(bx, "<(/?)(%a+%d*)>", function(by, bz)
                local bA = Library._toneTags[string.lower(bz)]
                if not bA then
                    return nil
                end
                if by == "/" then
                    return "</font>"
                end
                return '<font color="' .. bw(Theme[bA]) .. '">'
            end)
        )
    end
    function Library.Colorize(...)
        local bx = { ... }
        if bx[1] == Library then
            table.remove(bx, 1)
        end
        local by, bz = tostring(bx[1] == nil and "" or bx[1]), bx[2]
        local bA = type(bz) == "string" and Library._toneTags[string.lower(bz)]
        if bA then
            return "<" .. bA .. ">" .. by .. "</" .. bA .. ">"
        end
        local bB = bv(bz)
        if not bB then
            return by
        end
        return '<font color="' .. bw(bB) .. '">' .. by .. "</font>"
    end
    function Library:SetCornerRadius(bx, by)
        bx = math.clamp(math.floor((tonumber(bx) or 10) + 0.5), 0, 20)
        Library.Roundness = bx / 10
        for bz, bA in pairs(Library._cornerBases) do
            if not bz.Parent then
                Library._cornerBases[bz] = nil
            else
                local bB = UDim.new(0, math.floor(bA * Library.Roundness + 0.5))
                if by then
                    bz.CornerRadius = bB
                else
                    tween(bz, { CornerRadius = bB }, 0.25, Enum.EasingStyle.Quint)
                end
            end
        end
        return bx
    end
    function Library:GetCornerRadius()
        return math.floor(Library.Roundness * 10 + 0.5)
    end
    function Library:SetTheme(bx, by)
        if type(bx) == "string" then
            local bz = Library.ThemePresets[bx]
            if not bz then
                return false
            end
            Library.ThemeName = bx
            bx = bz
        elseif type(bx) ~= "table" then
            return false
        end
        local bz = false
        for bA, bB in ipairs(ThemeKeys) do
            local bC = bv(bx[bB])
            if bC and bC ~= Theme[bB] then
                Theme[bB] = bC
                bz = true
            end
        end
        if not bz then
            return true
        end
        _()
        Y()
        stopThemeAnimation(by and 0 or 0.3)
        for bA, bB in pairs(S) do
            if bA.Parent then
                pcall(bB)
            end
        end
        for bA, bB in ipairs(Library._themeListeners) do
            pcall(bB)
        end
        return true
    end
    function Library:GetTheme()
        local bx = {}
        for by, bz in ipairs(ThemeKeys) do
            bx[bz] = Theme[bz]
        end
        return bx
    end
    function Library:SetDefaultTheme(bx)
        Library.DefaultTheme = bx
        if bx == nil then
            return true
        end
        local by = false
        for bz, bA in ipairs(Library.Windows) do
            if not bA._destroyed then
                if bA:GetDefaultTheme() then
                    return true
                end
                by = true
            end
        end
        return Library:SetTheme(bx, not by)
    end
    function Library:GetDefaultTheme()
        return Library.DefaultTheme
    end
    local function bx(by)
        return by.ConfigFolder .. "/themes"
    end
    function a2:SaveTheme(by)
        if not ba() then
            return false, "file API unavailable"
        end
        if type(by) ~= "string" or by == "" then
            return false, "theme needs a name"
        end
        bb(self.ConfigFolder)
        bb(bx(self))
        local bz = {}
        for bA, bB in ipairs(ThemeKeys) do
            bz[bB] = bw(Theme[bB])
        end
        return pcall(function()
            writefile(bx(self) .. "/" .. by .. ".json", HttpService:JSONEncode(bz))
        end)
    end
    function a2:LoadTheme(by, bz)
        if Library.ThemePresets[by] then
            return Library:SetTheme(by, bz)
        end
        local bA = br(bx(self) .. "/" .. tostring(by) .. ".json")
        if not bA then
            return false, "no theme named " .. tostring(by)
        end
        local bB, bC = pcall(function()
            return HttpService:JSONDecode(bA)
        end)
        if not bB or type(bC) ~= "table" then
            return false, "theme is not valid JSON"
        end
        Library.ThemeName = by
        return Library:SetTheme(bC, bz)
    end
    function a2:DeleteTheme(by)
        if not ba() or type(delfile) ~= "function" then
            return false, "file API unavailable"
        end
        local bz = bx(self) .. "/" .. tostring(by) .. ".json"
        if not isfile(bz) then
            return false, "no theme named " .. tostring(by)
        end
        delfile(bz)
        if self:GetDefaultTheme() == by then
            self:SetDefaultTheme(nil)
        end
        return true
    end
    function a2:ListThemes()
        local by = {}
        if type(listfiles) ~= "function" or type(isfolder) ~= "function" or not isfolder(bx(self)) then
            return by
        end
        for bz, bA in ipairs(listfiles(bx(self))) do
            local bB = bA:match("([^/\\]+)%.json$")
            if bB then
                table.insert(by, bB)
            end
        end
        table.sort(by)
        return by
    end
    function a2:GetDefaultTheme()
        return br(bx(self) .. "/default.txt")
    end
    function a2:SetDefaultTheme(by)
        if not ba() then
            return false, "file API unavailable"
        end
        bb(self.ConfigFolder)
        bb(bx(self))
        local bz = bx(self) .. "/default.txt"
        if by == nil or by == "" then
            if isfile(bz) and type(delfile) == "function" then
                pcall(delfile, bz)
            end
            return true
        end
        return pcall(writefile, bz, tostring(by))
    end
    function a2:_applyDefaultTheme()
        local by = self:GetDefaultTheme()
        if by then
            local bz, bA = pcall(self.LoadTheme, self, by, true)
            if bz and bA then
                return
            end
        end
        if Library.DefaultTheme ~= nil then
            pcall(Library.SetTheme, Library, Library.DefaultTheme, true)
        end
    end
    Library.BackgroundPresets = {
        ["Deep Violet"] = "rbxassetid://136310484943077",
        ["Blood Red"] = "rbxassetid://121343473918667",
        ["Cyanic"] = "rbxassetid://95656189244173",
        ["Amber Glow"] = "rbxassetid://107795771598485",
        ["Bloomings"] = "rbxassetid://133541508207801",
        ["Lavender Pink"] = "rbxassetid://126107479485287",
    }
    Library.BackgroundPresetOrder = { "Deep Violet", "Blood Red", "Cyanic", "Amber Glow", "Bloomings", "Lavender Pink" }
    Library._imageExtensions = { png = true, jpg = true, jpeg = true, webp = true, gif = true, bmp = true }
    function a2:_backgroundFolder()
        return self.ConfigFolder .. "/backgrounds"
    end
    function a2:_trimBackground(by)
        return (tostring(by or ""):match("^%s*(.-)%s*$"))
    end
    function a2:_resolveBackground(by)
        by = self:_trimBackground(by)
        local bz = Library.BackgroundPresets[by]
        if bz then
            return bz
        end
        if by:match("^%d+$") then
            return "rbxassetid://" .. by
        end
        if
            by:match("^rbxassetid://%d+")
            or by:match("^rbxasset://")
            or by:match("^rbxthumb://")
            or by:match("^https?://www%.roblox%.com/asset")
        then
            return by
        end
        local bA = ba() and typeof(getcustomasset) == "function"
        if by:match("^https?://") then
            if not bA then
                return nil, "web images need writefile and getcustomasset"
            end
            local bB = by:match("^[^?#]+") or by
            local bC = (bB:match("%.(%w+)$") or "png"):lower()
            if not Library._imageExtensions[bC] then
                bC = "png"
            end
            local bD = (bB:gsub("^https?://", ""):gsub("[^%w]", "_")):sub(-60)
            local bE = self:_backgroundFolder() .. "/cache"
            local bF = bE .. "/" .. bD .. "_" .. #by .. "." .. bC
            if not isfile(bF) then
                local bG, bH = pcall(function()
                    local bG = (syn and syn.request) or http_request or request
                    if bG then
                        local bH = bG({ Url = by, Method = "GET" })
                        return bH and bH.Body
                    end
                    return game:HttpGet(by, true)
                end)
                if not bG or type(bH) ~= "string" or #bH < 128 then
                    return nil, "could not download the image"
                end
                local bI = bH:sub(1, 64):lower()
                if bI:find("<!doctype") or bI:find("<html") then
                    return nil, "that link is a web page, not an image"
                end
                bb(bE)
                if not pcall(writefile, bF, bH) then
                    return nil, "could not save the image"
                end
            end
            local bG, bH = pcall(getcustomasset, bF)
            if bG and type(bH) == "string" and bH ~= "" then
                return bH
            end
            pcall(delfile, bF)
            return nil, "the downloaded file is not an image"
        end
        if bA then
            for bB, bC in ipairs({ self:_backgroundFolder() .. "/" .. by, by }) do
                if isfile(bC) then
                    local bD, bE = pcall(getcustomasset, bC)
                    if bD and type(bE) == "string" and bE ~= "" then
                        return bE
                    end
                    return nil, "could not load " .. by
                end
            end
        end
        return nil, "no image called " .. by
    end
    function a2:SetBackground(by)
        self._backgroundGeneration += 1
        local bz = self._backgroundGeneration
        local bA = self._backgroundImage
        by = by ~= false and self:_trimBackground(by) or ""
        if by == "" or by == "None" then
            self.Background = nil
            tween(bA, { ImageTransparency = 1 }, 0.25)
            task.delay(0.25, function()
                if self._backgroundGeneration == bz then
                    bA.Visible = false
                    bA.Image = ""
                end
            end)
            self:SetTransparent(self.Transparent)
            return true
        end
        local bB, bC = self:_resolveBackground(by)
        if self._backgroundGeneration ~= bz or self._destroyed then
            return false, "replaced by a newer background"
        end
        if not bB then
            return false, bC
        end
        self.Background = by
        bA.Image = bB
        bA.Visible = true
        tween(bA, { ImageTransparency = self.BackgroundTransparency }, 0.3)
        self:SetTransparent(self.Transparent)
        return true
    end
    function a2:GetBackground()
        return self.Background
    end
    function a2:SetBackgroundTransparency(by)
        self.BackgroundTransparency = math.clamp(tonumber(by) or 0.35, 0, 1)
        if self.Background then
            tween(self._backgroundImage, { ImageTransparency = self.BackgroundTransparency }, 0.15)
        end
    end
    function a2:ListBackgrounds()
        local by = table.clone(Library.BackgroundPresetOrder)
        local bz = self:_backgroundFolder()
        if type(listfiles) == "function" and type(isfolder) == "function" and isfolder(bz) then
            local bA = {}
            for bB, bC in ipairs(listfiles(bz)) do
                local bD = bC:match("([^/]+)$")
                local bE = bD and bD:match("%.(%w+)$")
                if bE and Library._imageExtensions[bE:lower()] then
                    table.insert(bA, bD)
                end
            end
            table.sort(bA)
            for bB, bC in ipairs(bA) do
                table.insert(by, bC)
            end
        end
        return by
    end
    local function by(bz, bA, bB)
        local bC = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, -10),
            Size = UDim2.fromOffset(200, 70),
            BackgroundTransparency = 1,
            Parent = bz,
        })
        local bD = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 0),
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ImageTransparency = 0.15,
            ScaleType = Enum.ScaleType.Fit,
            Parent = bC,
        })
        applyIcon(bD, bA)
        local bE = CreateLabel({
            Position = UDim2.fromOffset(0, 36),
            Size = UDim2.new(1, 0, 0, 16),
            Text = bB,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = bC,
        })
        return bC, bE, bD
    end
    local function bz(bA, bB)
        bB = bB or 0
        bA.GroupTransparency = 1
        bA.Position = UDim2.fromOffset(0, bB + 14)
        bA.Visible = true
        tween(bA, { GroupTransparency = 0, Position = UDim2.fromOffset(0, bB) }, 0.32, Enum.EasingStyle.Quint)
    end
    local function bA(bB)
        bB = math.max(math.floor(bB), 0)
        local bC = math.floor(bB / 86400)
        local bD = math.floor(bB / 3600) % 24
        local bE = math.floor(bB / 60) % 60
        if bC > 0 then
            return string.format("%dd %dh", bC, bD)
        elseif bD > 0 then
            return string.format("%dh %dm", bD, bE)
        elseif bE > 0 then
            return string.format("%dm %ds", bE, bB % 60)
        end
        return string.format("%ds", bB)
    end
    local function bB(bC)
        if type(bC) ~= "string" or bC == "" then
            return "Studio"
        end
        if #bC > 16 then
            return bC:sub(1, 8) .. "..." .. bC:sub(-4)
        end
        return bC
    end
    local function bC(bD)
        local bE = setclipboard or toclipboard or (Clipboard and Clipboard.set)
        if type(bE) ~= "function" then
            return false
        end
        return (pcall(bE, tostring(bD)))
    end
    local function bD(bE)
        local bF = string.format(
            [[https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100&excludeFullGames=true]],
            game.PlaceId,
            bE
        )
        local bG, bH = pcall(function()
            return game:HttpGet(bF)
        end)
        if not bG or type(bH) ~= "string" then
            return nil
        end
        local bI, bJ = pcall(function()
            return HttpService:JSONDecode(bH)
        end)
        if not bI or type(bJ) ~= "table" or type(bJ.data) ~= "table" then
            return nil
        end
        return bJ.data
    end
    local function bE(bF, bG, bH, bI)
        local bJ = Create("TextButton", {
            Size = UDim2.fromOffset(30, 16),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = bH,
            Parent = bF,
        })
        AddCorner(bJ, UDim.new(1, 0))
        AddStroke(bJ)
        local bK = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 2, 0.5, 0),
            Size = UDim2.fromOffset(12, 12),
            BackgroundColor3 = Theme.Muted,
            BorderSizePixel = 0,
            Parent = bJ,
        })
        AddCorner(bK, UDim.new(1, 0))
        local bL = bG == true
        local function bM(bN)
            local bO = bN and 0.22 or 0
            tween(bJ, { BackgroundColor3 = bL and Theme.Accent or Theme.Surface3 }, bO)
            tween(bK, {
                Position = bL and UDim2.new(0, 16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                BackgroundColor3 = bL and Theme.AccentDark or Theme.Muted,
            }, bO, Enum.EasingStyle.Back)
        end
        bJ.MouseButton1Click:Connect(function()
            bL = not bL
            bM(true)
            wrapCallback(bI, bL)
        end)
        bM(false)
        return bJ
    end
    local function bF(bG, bH, bI, bJ)
        local bK = Create("TextButton", {
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Parent = bG,
        })
        for bL, bM in pairs(bI) do
            bK[bL] = bM
        end
        AddCorner(bK, UDim.new(0, 6))
        local bL = AddStroke(bK)
        local bM = CreateLabel({
            Size = UDim2.fromScale(1, 1),
            Text = bH,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = bK,
        })
        if bK.AutomaticSize == Enum.AutomaticSize.X then
            bM.Size = UDim2.new(0, 0, 1, 0)
            bM.AutomaticSize = Enum.AutomaticSize.X
            bM.TextTruncate = Enum.TextTruncate.None
            AddPadding(bK, 14, 14)
        end
        bK.MouseEnter:Connect(function()
            tween(bK, { BackgroundTransparency = 0.15 }, 0.12)
            tween(bL, { Color = Theme.StrokeHover }, 0.12)
        end)
        bK.MouseLeave:Connect(function()
            tween(bK, { BackgroundTransparency = 0.45 }, 0.25)
            tween(bL, { Color = Theme.Stroke }, 0.25)
        end)
        bK.MouseButton1Click:Connect(function()
            aE(bK)
            wrapCallback(bJ)
        end)
        return bK, bM
    end
    local function bG(bH, bI, bJ)
        local bK = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, bI),
                BackgroundColor3 = Theme.Surface2,
                BorderSizePixel = 0,
                LayoutOrder = bJ,
                Parent = bH,
            }
        )
        bK:SetAttribute("NoDrag", true)
        AddCorner(bK, UDim.new(0, 10))
        AddStroke(bK)
        return bK
    end
    local bH = {
        Players = { "users", "Players" },
        Friends = { "user-check", "Friends" },
        Execs = { "zap", "Execs" },
        Session = { "timer", "Session" },
        Uptime = { "timer", "Session" },
        FPS = { "gauge", "FPS" },
        Ping = { "wifi", "Ping" },
        Executor = { "terminal", "Executor" },
        Game = { "gamepad-2", "Game" },
        Region = { "globe", "Region" },
        Time = { "clock", "Time" },
        ServerAge = { "server", "Server age" },
        Memory = { "cpu", "Memory" },
    }
    function Library._healthColor(bI, bJ, bK, bL)
        if type(bI) ~= "number" then
            return Theme.Text
        end
        if bL then
            return bI <= bJ and Theme.Success or bI <= bK and Theme.Warning or Theme.Error
        end
        return bI >= bJ and Theme.Success or bI >= bK and Theme.Warning or Theme.Error
    end
    local function bI(bJ)
        if not ba() then
            return nil
        end
        local bK = bJ .. "/executions.txt"
        local bL = 0
        pcall(function()
            bb(bJ)
            if isfile(bK) then
                bL = tonumber(readfile(bK)) or 0
            end
        end)
        bL += 1
        pcall(writefile, bK, tostring(bL))
        return bL
    end
    local function bJ(bK, bL, bM, bN, bO)
        local bP = Create("ScrollingFrame", {
            Position = UDim2.fromOffset(0, bM),
            Size = UDim2.new(1, 0, 1, -bM),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.5,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Parent = bL,
        })
        Library._space(AddPadding(bP, 24, 24, 2, 24), { 24, 24, 2, 24 })
        Library._space(
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = bP }),
            8
        )
        bK.List = bP
        bK._items = {}
        bK._groupboxes = {}
        bK._childCount = 0
        bK._emptyText = bO
        bK._empty, bK._emptyCaption = by(bL, bN, bO)
        bP.ChildAdded:Connect(function(bQ)
            if bQ:IsA("GuiObject") then
                bK._childCount += 1
                bK:_refreshEmpty()
            end
        end)
        bP.ChildRemoved:Connect(function(bQ)
            if bQ:IsA("GuiObject") then
                bK._childCount = math.max(bK._childCount - 1, 0)
                bK:_refreshEmpty()
            end
        end)
        bK:_refreshEmpty()
        return bP
    end
    function ElementBase:_refreshEmpty()
        local bK = self._empty
        if not bK then
            return
        end
        if self._subTabs then
            bK.Visible = false
        else
            bK.Visible = self._childCount == 0
        end
    end
    function ElementBase:_columns()
        if self._columnSet then
            return self._columnSet
        end
        local bK = Create("Frame", {
            Name = "Columns",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 100000,
            Parent = self.List,
        })
        local bL = Library._space(
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 10),
                Parent = bK,
            }),
            10
        )
        local function bM(bN)
            local bO = Create("Frame", {
                Size = UDim2.new(0.5, -5, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = bN,
                Parent = bK,
            })
            Library._space(
                Create(
                    "UIListLayout",
                    { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = bO }
                ),
                10
            )
            return bO
        end
        local bN = { Holder = bK, Left = bM(1), Right = bM(2), Counts = { 0, 0 }, Stacked = false }
        local bO = self.Window
        local function bP()
            local bQ = bK.AbsoluteSize.X / bO.Scale.Scale
            if bQ <= 0 then
                return
            end
            local bR = bQ < O
            local bS = bL.Padding.Offset
            if bR == bN.Stacked and bS == bN.Gap then
                return
            end
            bN.Stacked = bR
            bN.Gap = bS
            bL.FillDirection = bR and Enum.FillDirection.Vertical or Enum.FillDirection.Horizontal
            local bT = bR and UDim2.new(1, 0, 0, 0) or UDim2.new(0.5, -bS / 2, 0, 0)
            bN.Left.Size = bT
            bN.Right.Size = bT
        end
        bK:GetPropertyChangedSignal("AbsoluteSize"):Connect(bP)
        bL:GetPropertyChangedSignal("Padding"):Connect(bP)
        task.defer(bP)
        self._columnSet = bN
        return bN
    end
    function ElementBase:Groupbox(bK, bL)
        if self._groupbox then
            return self.Parent:Groupbox(bK, bL)
        end
        bK = resolveOptions(bK, { Title = "Name" })
        if bL ~= nil and bK.Icon == nil then
            bK.Icon = bL
        end
        local bM = self.Window
        local bN = self:_columns()
        local bO = bK.Side
        if bO == "Left" or bO == 1 then
            bO = 1
        elseif bO == "Right" or bO == 2 then
            bO = 2
        else
            bO = bN.Counts[1] <= bN.Counts[2] and 1 or 2
        end
        bN.Counts[bO] += 1
        local bP = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Surface2,
            BorderSizePixel = 0,
            LayoutOrder = bN.Counts[bO],
            Parent = bO == 1 and bN.Left or bN.Right,
        })
        bP:SetAttribute("NoDrag", true)
        AddCorner(bP, UDim.new(0, 10))
        AddStroke(bP)
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = bP })
        local bQ = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = 1,
            Parent = bP,
        })
        AddCorner(bQ, UDim.new(0, 10))
        local bR = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 10),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Parent = bQ,
        })
        local bS = 14
        if bK.Icon then
            local bT = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 14, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Accent,
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = 2,
                Parent = bQ,
            })
            applyIcon(bT, bK.Icon)
            bS = 37
        end
        local bT = Create("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 2,
            Parent = bQ,
        })
        applyIcon(bT, "chevron-down")
        local bU = bK.PopOut ~= false
        local bV, bW
        if bU then
            bV = Create("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -34, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                BackgroundColor3 = Theme.Surface2,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 3,
                Parent = bQ,
            })
            AddCorner(bV, UDim.new(0, 6))
            bW = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(13, 13),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Muted,
                ImageTransparency = IsTouch and 0 or 0.45,
                ScaleType = Enum.ScaleType.Fit,
                ZIndex = 3,
                Parent = bV,
            })
            applyIcon(bW, "picture-in-picture-2")
        end
        local bX = CreateLabel({
            Position = UDim2.fromOffset(bS, 0),
            Size = UDim2.new(1, -(bS + (bU and 66 or 40)), 1, 0),
            Text = bK.Name or "Groupbox",
            TextSize = 13,
            FontFace = Fonts.Bold,
            ZIndex = 2,
            Parent = bQ,
        })
        local bY = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Stroke,
                BorderSizePixel = 0,
                LayoutOrder = 2,
                Parent = bP,
            }
        )
        local bZ = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            LayoutOrder = 3,
            Parent = bP,
        })
        local b_ = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = bZ,
            }
        )
        Library._space(AddPadding(b_, 0, 0, 6, 8), { 0, 0, 6, 8 })
        Library._space(
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = b_ }),
            2
        )
        local b0 = setmetatable({
            Name = bK.Name or "Groupbox",
            Window = bM,
            Parent = self,
            List = b_,
            Frame = bP,
            _frame = bP,
            _order = 0,
            _groupbox = true,
            _metrics = CardMetrics.Row,
            _items = {},
        }, ElementBase)
        table.insert(self._groupboxes, b0)
        if type(b0.Name) == "string" and string.lower(b0.Name:match("^%s*(.-)%s*$")) == "menu" then
            task.defer(function()
                if bM._destroyed or bM._minimizeOnStartToggle or not bP.Parent then
                    return
                end
                local b1 = b0:CreateMinimizeOnStart()
                local b2 = b1 and b1._frame
                if not b2 then
                    return
                end
                local b3
                for b4, b5 in ipairs(b0._items) do
                    local b6 = b5._frame
                    if
                        b5._type == "Button"
                        and b6
                        and b6.Parent == b2.Parent
                        and (not b3 or b6.LayoutOrder < b3.LayoutOrder)
                    then
                        b3 = b6
                    end
                end
                if b3 then
                    local b4 = b3.LayoutOrder
                    for b5, b6 in ipairs(b2.Parent:GetChildren()) do
                        if b6:IsA("GuiObject") and b6 ~= b2 and b6.LayoutOrder >= b4 then
                            b6.LayoutOrder += 1
                        end
                    end
                    b2.LayoutOrder = b4
                    b0._order += 1
                end
            end)
        end
        local b1 = false
        local b2 = 0
        local function b3(b4, b5)
            b4 = b4 == true
            if b4 == b1 then
                return
            end
            b1 = b4
            b2 += 1
            local b6 = b2
            local b7 = b5 and 0 or 0.32
            if b4 then
                for b8, b9 in ipairs(b0._items) do
                    if b9._onHide then
                        b9._onHide()
                    end
                    if b9.Open and type(b9.SetOpen) == "function" then
                        b9:SetOpen(false)
                    end
                end
            end
            bM._controlsDirty = true
            local b8 = bM.Scale.Scale
            if b4 then
                bZ.AutomaticSize = Enum.AutomaticSize.None
                bZ.Size = UDim2.new(1, 0, 0, bZ.AbsoluteSize.Y / b8)
                tween(bZ, { Size = UDim2.new(1, 0, 0, 0) }, b7, Enum.EasingStyle.Quint)
            else
                tween(bZ, { Size = UDim2.new(1, 0, 0, b_.AbsoluteSize.Y / b8) }, b7, Enum.EasingStyle.Quint)
                local function b9()
                    if b2 == b6 and not b1 then
                        bZ.AutomaticSize = Enum.AutomaticSize.Y
                        bZ.Size = UDim2.new(1, 0, 0, 0)
                    end
                end
                if b7 > 0 then
                    task.delay(b7, b9)
                else
                    b9()
                end
            end
            local b9 = b5 and 0 or 0.3
            if b4 then
                local function ca()
                    if b2 == b6 and b1 then
                        bY.Visible = false
                        bR.Visible = false
                    end
                end
                if b7 > 0 then
                    task.delay(b7, ca)
                else
                    ca()
                end
            else
                bY.Visible = true
                bR.Visible = true
            end
            tween(bT, { Rotation = b4 and -90 or 0 }, b9, Enum.EasingStyle.Quint)
        end
        local function b4(b5)
            local b6 = b5 and 0.15 or 0.25
            tween(bT, { ImageColor3 = b5 and Theme.Text or Theme.Muted }, b6)
            if bW and not IsTouch then
                tween(bW, { ImageTransparency = b5 and 0 or 0.45 }, b6)
            end
        end
        bQ.MouseEnter:Connect(function()
            b4(true)
        end)
        bQ.MouseLeave:Connect(function()
            b4(false)
        end)
        local b5 = setupDragging(bQ, function()
            return bP:FindFirstAncestorWhichIsA("ScrollingFrame")
        end)
        local b6, b7 = false, 0
        local b8, b9, ca, cb, cc
        local cd, ce, cf, cg = nil, nil, false, false
        local ch = false
        local function ci()
            return math.max(bM.Scale.Scale, 0.05)
        end
        local function cj(ck)
            return (ck - bM._popLayer.AbsolutePosition) / ci()
        end
        local function ck(cl, cm, cn)
            local co = bM._popLayer.AbsoluteSize / ci()
            local cp = 8
            local cq = math.clamp(cl.X, cm / 2 + cp, math.max(co.X - cm / 2 - cp, cm / 2 + cp))
            local cr = math.clamp(cl.Y, cp, math.max(co.Y - math.min(cn, 120) - cp, cp))
            return Vector2.new(cq, cr)
        end
        local function cl()
            for cm, cn in ipairs(b0._items) do
                if cn._onHide then
                    cn._onHide()
                end
                if cn.Open and type(cn.SetOpen) == "function" then
                    cn:SetOpen(false)
                end
            end
        end
        local function cm(cn)
            if bW then
                applyIcon(bW, cn and "minimize-2" or "picture-in-picture-2")
            end
        end
        local function cn()
            if b6 or not bU or not bP.Parent or b0._destroyed then
                return
            end
            if b0._settleDock then
                b0._settleDock()
            end
            local co = bM:_popoutLayer()
            b6 = true
            b0._popped = true
            b7 += 1
            local cp = b7
            cl()
            bM:_closePopups()
            local cq = ci()
            local cr = bP.Parent
            local cs = cj(bP.AbsolutePosition)
            local ct = bP.AbsoluteSize.X / cq
            local cu = bP.AbsoluteSize.Y / cq
            cb = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, cu),
                BackgroundColor3 = Theme.Surface2,
                BackgroundTransparency = 0.6,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                LayoutOrder = bP.LayoutOrder,
                Parent = cr,
            })
            cb:SetAttribute("NoDrag", true)
            AddCorner(cb, UDim.new(0, 10))
            AddStroke(cb, Theme.Stroke, 1).Transparency = 0.3
            local cv = CreateLabel({
                Size = UDim2.new(1, -24, 0, 40),
                Position = UDim2.fromOffset(12, 0),
                Text = Library._rich(b0.Name) .. '<font transparency="0.4">  \u{b7}  popped out, click to dock</font>',
                TextSize = 12,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Center,
                RichText = true,
                TextTransparency = 1,
                Parent = cb,
            })
            local cw = cb
            cb.MouseEnter:Connect(function()
                tween(cw, { BackgroundTransparency = 0.35 }, 0.15)
            end)
            cb.MouseLeave:Connect(function()
                tween(cw, { BackgroundTransparency = 0.6 }, 0.25)
            end)
            cb.MouseButton1Click:Connect(function()
                if cb == cw then
                    b0:Dock()
                end
            end)
            tween(cb, { Size = UDim2.new(1, 0, 0, 40) }, 0.42, Enum.EasingStyle.Quint)
            tween(cv, { TextTransparency = 0 }, 0.3)
            cb.Visible = bP.Visible
            b8 = Create("Frame", {
                Name = "PopOut",
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromOffset(cs.X + ct / 2, cs.Y),
                Size = UDim2.fromOffset(ct, cu),
                BackgroundTransparency = 1,
                Parent = co,
            })
            b8:SetAttribute("NoDrag", true)
            b9 = Create("UIScale", { Parent = b8 })
            ca = Create("ImageLabel", {
                Position = UDim2.fromOffset(-24, -18),
                Size = UDim2.new(1, 48, 1, 44),
                BackgroundTransparency = 1,
                Image = Assets.Shadow,
                ImageColor3 = Color3.new(0, 0, 0),
                ImageTransparency = 1,
                ScaleType = Enum.ScaleType.Slice,
                SliceCenter = Rect.new(49, 49, 450, 450),
                ZIndex = 0,
                Parent = b8,
            })
            table.insert(bM._popPanels, b8)
            bP.Parent = b8
            bM._controlsDirty = true
            cm(true)
            local cx = ck(b0._popSpot or Vector2.new(cs.X + ct / 2 + 22, cs.Y - 14), ct, cu)
            ch = true
            b9.Scale = 0.97
            tween(b8, { Position = UDim2.fromOffset(cx.X, cx.Y) }, 0.5, Enum.EasingStyle.Quint)
            tween(b9, { Scale = 1 }, 0.55, Enum.EasingStyle.Back)
            tween(ca, { ImageTransparency = 0.35 }, 0.4)
            task.delay(0.5, function()
                if b7 == cp then
                    ch = false
                end
            end)
            local cy = b8
            cc = bM:_listen("Render", function()
                if b8 ~= cy or not cy.Parent then
                    return
                end
                local cz = bP.AbsoluteSize.Y / ci()
                if math.abs(cy.Size.Y.Offset - cz) > 0.5 then
                    cy.Size = UDim2.fromOffset(cy.Size.X.Offset, cz)
                end
                cy.Visible = bP.Visible
                if cb then
                    cb.Visible = bP.Visible
                end
                if not ch and not cd then
                    local cA = Vector2.new(cy.Position.X.Offset, cy.Position.Y.Offset)
                    local cB = ck(cA, cy.Size.X.Offset, cz)
                    if (cB - cA).Magnitude > 0.5 then
                        cy.Position = UDim2.fromOffset(cB.X, cB.Y)
                    end
                end
            end)
        end
        local function co(cp)
            if not b6 then
                return
            end
            b6 = false
            b0._popped = false
            b7 += 1
            cd, cf, cg = nil, false, false
            cl()
            bM:_closePopups()
            local cq, cr, cs, ct, cu = b8, cb, cc, b9, ca
            b8, cb, cc = nil, nil, nil
            cm(false)
            b0._popSpot = Vector2.new(cq.Position.X.Offset, cq.Position.Y.Offset)
            local cv = false
            local function cw()
                if cv then
                    return
                end
                cv = true
                if b0._settleDock == cw then
                    b0._settleDock = nil
                end
                if cs then
                    cs()
                end
                local cx = table.find(bM._popPanels, cq)
                if cx then
                    table.remove(bM._popPanels, cx)
                end
                if bP.Parent == cq then
                    if cr and cr.Parent and not b0._destroyed then
                        bP.Parent = cr.Parent
                        bP.LayoutOrder = cr.LayoutOrder
                    end
                end
                if cr then
                    cr:Destroy()
                end
                if bP.Parent ~= cq then
                    cq:Destroy()
                end
                ch = false
                bM._controlsDirty = true
            end
            b0._settleDock = cw
            local cx = not cp
                and cr
                and cr.Parent
                and bM.Root.Visible
                and bP.Visible
                and cr.AbsoluteSize.X > 0
                and a3(cr, bM.Body, cr.AbsolutePosition + cr.AbsoluteSize / 2)
            if not cx then
                cw()
                return
            end
            ch = true
            local cy = ci()
            local cz = bP.AbsoluteSize.Y / cy
            local cA = cr.AbsoluteSize.X / cy
            tween(cr, { Size = UDim2.new(1, 0, 0, cz) }, 0.36, Enum.EasingStyle.Quint)
            local cB = cr:FindFirstChildWhichIsA("TextLabel")
            if cB then
                tween(cB, { TextTransparency = 1 }, 0.12)
            end
            local cC = cj(cr.AbsolutePosition)
            tween(
                cq,
                { Position = UDim2.fromOffset(cC.X + cA / 2, cC.Y), Size = UDim2.fromOffset(cA, cz) },
                0.36,
                Enum.EasingStyle.Quint
            )
            tween(ct, { Scale = 1 }, 0.2)
            tween(cu, { ImageTransparency = 1 }, 0.3)
            task.delay(0.37, cw)
        end
        bQ.InputBegan:Connect(function(cp)
            if not b6 or not isMouseButton(cp) or not b8 then
                return
            end
            cd = Vector2.new(cp.Position.X, cp.Position.Y)
            ce = Vector2.new(b8.Position.X.Offset, b8.Position.Y.Offset)
            cf = false
            cg = false
        end)
        bM:_listen("Changed", function(cp)
            if not cd or not b8 or not isMouseMovement(cp) then
                return
            end
            local cq = Vector2.new(cp.Position.X, cp.Position.Y) - cd
            if not cf then
                if cq.Magnitude < (IsTouch and 8 or 5) then
                    return
                end
                cf, cg = true, true
                ch = false
                cl()
                bM:_closePopups()
                tween(b9, { Scale = 1.025 }, 0.18, Enum.EasingStyle.Quint)
                tween(ca, { ImageTransparency = 0.15 }, 0.18)
            end
            local cr = ck(ce + cq / ci(), b8.Size.X.Offset, b8.Size.Y.Offset)
            b8.Position = UDim2.fromOffset(cr.X, cr.Y)
        end, b0)
        bM:_listen("Ended", function(cp)
            if not cd or not isMouseButton(cp) then
                return
            end
            cd = nil
            if cf and b8 then
                cf = false
                tween(b9, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
                tween(ca, { ImageTransparency = 0.35 }, 0.3)
                b0._popSpot = Vector2.new(b8.Position.X.Offset, b8.Position.Y.Offset)
            end
        end, b0)
        if bV then
            bV.MouseEnter:Connect(function()
                tween(bV, { BackgroundTransparency = 0 }, 0.15)
                tween(bW, { ImageColor3 = Theme.Text }, 0.15)
            end)
            bV.MouseLeave:Connect(function()
                tween(bV, { BackgroundTransparency = 1 }, 0.25)
                tween(bW, { ImageColor3 = Theme.Muted }, 0.25)
            end)
            bV.MouseButton1Click:Connect(function()
                if b6 then
                    co()
                else
                    cn()
                end
            end)
        end
        bQ.MouseButton1Click:Connect(function()
            if cg then
                cg = false
                return
            end
            if b5() then
                b3(not b1)
            end
        end)
        function b0:PopOut()
            cn()
        end
        function b0:Dock()
            co()
        end
        function b0:IsPoppedOut()
            return b6
        end
        function b0:SetCollapsed(cp)
            b3(cp)
        end
        function b0:Collapse()
            b3(true)
        end
        function b0:Expand()
            b3(false)
        end
        function b0:IsCollapsed()
            return b1
        end
        function b0:SetTitle(cp)
            b0.Name = tostring(cp)
            bX.Text = b0.Name
        end
        b0._userVisible = bK.Visible ~= false
        function b0:IsVisible()
            return b0._userVisible
        end
        function b0:SetVisible(cp)
            cp = cp and true or false
            if cp == b0._userVisible then
                return
            end
            b0._userVisible = cp
            if not cp then
                for cq, cr in ipairs(b0._items) do
                    if cr._onHide then
                        cr._onHide()
                    end
                    if cr.Open and type(cr.SetOpen) == "function" then
                        cr:SetOpen(false)
                    end
                end
            end
            bP.Visible = cp
            bM._controlsDirty = true
        end
        if not b0._userVisible then
            bP.Visible = false
        end
        function b0:Destroy()
            for cp = #b0._items, 1, -1 do
                local cq = b0._items[cp]
                if type(cq.Destroy) == "function" then
                    cq:Destroy()
                end
            end
            local cp = b0.Parent
            local cq = table.find(cp._groupboxes, b0)
            if cq then
                table.remove(cp._groupboxes, cq)
            end
            bN.Counts[bO] = math.max(bN.Counts[bO] - 1, 0)
            co(true)
            b0._destroyed = true
            bM._controlsDirty = true
            bP:Destroy()
        end
        if bK.Collapsed then
            b3(true, true)
        end
        if bK.PoppedOut then
            task.defer(cn)
        end
        return b0
    end
    local function bK(bL)
        return function(bM, bN, bO)
            bN = resolveOptions(bN, { Title = "Name" })
            bN.Side = bL
            return bM:Groupbox(bN, bO)
        end
    end
    function ElementBase:CreateMinimizeOnStart(bL)
        bL = bL or {}
        local bM = self.Window
        if bM._minimizeOnStartToggle then
            return bM._minimizeOnStartToggle
        end
        bM._minimizeOnStartToggle = self:CreateToggle({
            Name = bL.Name or "Minimize UI on Start",
            CurrentValue = bM:GetMinimizeOnStart(),
            Callback = function(bN)
                bM:SetMinimizeOnStart(bN)
            end,
        })
        return bM._minimizeOnStartToggle
    end
    ElementBase.CreateGroupbox = ElementBase.Groupbox
    ElementBase.AddGroupbox = ElementBase.Groupbox
    ElementBase.AddLeftGroupbox = bK("Left")
    ElementBase.AddRightGroupbox = bK("Right")
    function ElementBase:ButtonRow(bL)
        local bM = type(bL) == "table" and (bL.Buttons or bL) or {}
        local bN = getCardMetrics(self).Compact
        local bO = IsTouch and 34 or 30
        local bP = aO(self, "Frame", bO + (bN and 4 or 14), {})
        local bQ = bN and 14 or 7
        local bR = Create("Frame", {
            Position = UDim2.fromOffset(bQ, bN and 2 or 7),
            Size = UDim2.new(1, -bQ * 2, 0, bO),
            BackgroundTransparency = 1,
            Parent = bP,
        })
        local bS = math.max(#bM, 1)
        local bT = { Buttons = {} }
        local bU = {}
        for bV, bW in ipairs(bM) do
            if type(bW) == "string" then
                bW = { Name = bW }
            end
            local bX = bW.Name or bW.Title or "Button"
            table.insert(bU, bX)
            local bY, bZ = bF(
                bR,
                bX,
                {
                    Position = UDim2.new((bV - 1) / bS, (bV - 1) * 6 / bS, 0, 0),
                    Size = UDim2.new(1 / bS, -6 * (bS - 1) / bS, 1, 0),
                },
                function()
                    wrapCallback(bW.Callback)
                end
            )
            bZ.TextSize = 13
            if bW.Style == "Primary" then
                tween(bY, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.12 }, 0)
                tween(bZ, { TextColor3 = Theme.AccentDark }, 0)
            elseif bW.Style == "Danger" then
                tween(bZ, { TextColor3 = Theme.Error }, 0)
            end
            bT.Buttons[bV] = { Button = bY, Label = bZ }
        end
        function bT:SetText(bV, bW)
            local bX = bT.Buttons[bV]
            if bX then
                bX.Label.Text = tostring(bW)
            end
        end
        return registerElement(
            self,
            { Name = table.concat(bU, " "), Visible = not (type(bL) == "table" and bL.Visible == false) },
            bT,
            bP,
            "ButtonRow"
        )
    end
    local function bL(bM, bN, bO, bP)
        local bQ = IsTouch and 34 or 30
        local bR = aO(bM, "Frame", bQ + 4, {})
        local bS = getCardMetrics(bM).Compact and 14 or 7
        local bT
        local bU = bO
            and bF(bR, bO, {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -bS, 0, 2),
                Size = UDim2.fromOffset(0, bQ),
                AutomaticSize = Enum.AutomaticSize.X,
            }, function()
                wrapCallback(bP, bT.Text)
            end)
        local bV = Create("Frame", {
            Position = UDim2.fromOffset(bS, 2),
            Size = UDim2.new(1, -(bS * 2 + (bU and 70 or 0)), 0, bQ),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Parent = bR,
        })
        AddCorner(bV, UDim.new(0, 6))
        local bW = AddStroke(bV)
        bT = Create("TextBox", {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = bN,
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            Parent = bV,
        })
        bT.Focused:Connect(function()
            tween(bW, { Color = Theme.StrokeHover }, 0.15)
        end)
        bT.FocusLost:Connect(function(bX)
            tween(bW, { Color = Theme.Stroke }, 0.2)
            if bX and bT.Text ~= "" then
                wrapCallback(bP, bT.Text)
            end
        end)
        if bU then
            local function bX()
                local bY = bU.AbsoluteSize.X / bM.Window.Scale.Scale
                bV.Size = UDim2.new(1, -(bS * 2 + bY + 6), 0, bQ)
            end
            bU:GetPropertyChangedSignal("AbsoluteSize"):Connect(bX)
            task.defer(bX)
        end
        return registerElement(bM, { Name = bN }, {
            Get = function()
                return bT.Text
            end,
            Set = function(bX, bY)
                bT.Text = tostring(bY or "")
            end,
        }, bR, "ActionInput")
    end
    local function bM(bN)
        return (tostring(bN or ""):match("^%s*(.-)%s*$"))
    end
    local function bN(bO, bP, bQ, bR)
        if bO._groupbox then
            return bO
        end
        local bS = bO:Groupbox({ Name = bP.Name or bQ, Icon = bP.Icon or bR, Side = bP.Side })
        bS._manager = true
        return bS
    end
    function ElementBase:ConfigManager(bO)
        bO = resolveOptions(bO, { Title = "Name" })
        local bP = bN(self, bO, "Configs", "folder")
        local bQ = self.Window
        local bR = {}
        local bS, bT, bU
        local function bV(bW, bX, bY)
            bQ:Notify({ Title = bX, Content = bY, Type = bW and "Success" or "Error", Duration = 3 })
        end
        local function bW()
            bT:Set(("loaded: %s   |   autoload: %s"):format(bQ.LoadedConfig or "none", bQ:GetAutoload() or "none"))
        end
        local function bX()
            local bY = bS:Get()
            if not bY then
                bV(false, "No config selected", "Pick one from the list first")
            end
            return bY
        end
        local bY = bL(bP, bO.Placeholder or "config name", nil, function(bY)
            bR:Create(bY)
        end)
        local bZ = bQ:ListConfigs()
        local b_ = bQ.LoadedConfig or bQ:GetAutoload()
        bS = bP:Dropdown({
            Stacked = true,
            Options = bZ,
            Default = table.find(bZ, b_) and b_ or nil,
            EmptyText = "--",
            NoneText = "--",
        })
        bP:ButtonRow({
            {
                Name = "Create",
                Callback = function()
                    bR:Create(bY:Get())
                end,
            },
            {
                Name = "Save",
                Callback = function()
                    bR:Save()
                end,
            },
        })
        bP:ButtonRow({
            {
                Name = "Load",
                Callback = function()
                    bR:Load()
                end,
            },
            {
                Name = "Delete",
                Style = "Danger",
                Callback = function()
                    bR:Delete()
                end,
            },
        })
        bP:ButtonRow({
            {
                Name = "Set autoload",
                Callback = function()
                    bR:SetAutoload()
                end,
            },
            {
                Name = "Clear autoload",
                Callback = function()
                    bR:ClearAutoload()
                end,
            },
        })
        bP:ButtonRow({
            {
                Name = "Rename",
                Callback = function()
                    bR:Rename(nil, bY:Get())
                end,
            },
            {
                Name = "Reset",
                Style = "Danger",
                Callback = function()
                    bR:Reset()
                end,
            },
        })
        bT = bP:Label("loaded: none   |   autoload: none")
        bU = bP:Dropdown({
            Name = "Autoload mode",
            Stacked = true,
            Options = { "All accounts", "This account" },
            Default = bQ:GetAutoloadMode() == "Account" and "This account" or "All accounts",
            AllowNone = false,
            Callback = function(b0)
                bR:SetAutoloadMode(b0 == "This account" and "Account" or "Global")
            end,
        })
        bP:Button({
            Name = "Refresh list",
            Callback = function()
                bR:Refresh()
            end,
        })
        bP:Divider({ Text = "share" })
        bP:Button({
            Name = "Copy code",
            Callback = function()
                bR:Export()
            end,
        })
        local b0 = bL(bP, "paste a config code...", nil, function(b0)
            bR:Import(b0)
        end)
        bP:Button({
            Name = "Import code",
            Callback = function()
                bR:Import(b0:Get())
            end,
        })
        function bR:Refresh()
            local b1 = bQ:ListConfigs()
            local b2 = bS:Get()
            bS:Refresh(b1, true)
            if b2 and not table.find(b1, b2) then
                bS:Set(bQ.LoadedConfig and table.find(b1, bQ.LoadedConfig) and bQ.LoadedConfig or nil, true)
            end
            bW()
        end
        local function b1(b2)
            bR:Refresh()
            bS:Set(b2, true)
        end
        function bR:Create(b2)
            b2 = bM(b2)
            if b2 == "" then
                bV(false, "Name the config", "Type a name before creating it")
                return
            end
            if not bi(b2) then
                bV(false, "Invalid name", 'Names cannot contain \\ / : * ? " < > |')
                return
            end
            local b3, b4 = bQ:SaveConfig(b2)
            if b3 then
                bQ.LoadedConfig = b2
                bY:Set("")
                b1(b2)
            end
            bV(b3, b3 and "Config created" or "Create failed", b3 and b2 or tostring(b4))
        end
        function bR:Save(b2)
            b2 = b2 or bS:Get()
            if not b2 then
                local b3 = bM(bY:Get())
                if b3 == "" then
                    bV(false, "No config selected", "Pick one from the list or type a name")
                    return
                end
                return bR:Create(b3)
            end
            local b3, b4 = bQ:SaveConfig(b2)
            if b3 then
                bQ.LoadedConfig = b2
                bW()
            end
            bV(b3, b3 and "Config saved" or "Save failed", b3 and b2 or tostring(b4))
        end
        function bR:Load(b2)
            b2 = b2 or bX()
            if not b2 then
                return
            end
            local b3, b4 = bQ:LoadConfig(b2)
            bV(b3, b3 and "Config loaded" or "Load failed", b3 and b2 or tostring(b4))
        end
        function bR:Delete(b2)
            b2 = b2 or bX()
            if not b2 then
                return
            end
            bQ:Confirm({
                Title = "Delete config",
                Content = "Remove " .. b2 .. "? This cannot be undone.",
                Icon = "trash-2",
                ConfirmText = "Delete",
                Callback = function()
                    local b3, b4 = bQ:DeleteConfig(b2)
                    if b3 then
                        if bQ:GetAutoload("Account") == b2 then
                            bQ:SetAutoload(nil, "Account")
                        end
                        if bQ:GetAutoload("Global") == b2 then
                            bQ:SetAutoload(nil, "Global")
                        end
                        bS:Set(nil, true)
                    end
                    bR:Refresh()
                    bV(b3, b3 and "Config deleted" or "Delete failed", b3 and b2 or tostring(b4))
                end,
            })
        end
        function bR:Rename(b2, b3)
            b2 = b2 or bX()
            if not b2 then
                return
            end
            b3 = bM(b3)
            if b3 == "" then
                bV(false, "Name the config", "Type the new name in the name box")
                return
            end
            if not bi(b3) then
                bV(false, "Invalid name", 'Names cannot contain \\ / : * ? " < > |')
                return
            end
            local b4, b5 = bQ:RenameConfig(b2, b3)
            if b4 then
                bY:Set("")
                b1(b3)
            end
            bV(b4, b4 and "Config renamed" or "Rename failed", b4 and (b2 .. " -> " .. b3) or tostring(b5))
        end
        function bR:Reset()
            bQ:Confirm({
                Title = "Reset settings",
                Content = [[Put every setting back to its default and delete this script's folder? Saved configs, themes and autoload are removed for good.]],
                Icon = "rotate-ccw",
                ConfirmText = "Reset",
                Callback = function()
                    bQ:ResetConfig()
                    local b2 = bQ:ClearWorkspace()
                    bQ:_applyDefaultTheme()
                    bS:Set(nil, true)
                    bR:Refresh()
                    bU:Set("All accounts", true)
                    bV(
                        b2,
                        b2 and "Settings reset" or "Reset incomplete",
                        b2 and "Everything is back to its default"
                            or "Some files in " .. bQ.ConfigFolder .. " could not be deleted"
                    )
                end,
            })
        end
        function bR:SetAutoload(b2)
            b2 = b2 or bX()
            if not b2 then
                return
            end
            local b3, b4 = bQ:SetAutoload(b2)
            bV(b3, b3 and "Autoload set" or "Autoload failed", b3 and b2 or tostring(b4))
        end
        function bR:ClearAutoload()
            local b2 = bQ:GetAutoload()
            if not b2 then
                bV(false, "No autoload", "Nothing is set to autoload")
                return
            end
            local b3, b4 = bQ:SetAutoload(nil)
            bV(b3, b3 and "Autoload cleared" or "Clear failed", b3 and b2 or tostring(b4))
        end
        function bR:ToggleAutoload(b2)
            b2 = b2 or bX()
            if not b2 then
                return
            end
            if bQ:GetAutoload() == b2 then
                bR:ClearAutoload()
            else
                bR:SetAutoload(b2)
            end
        end
        function bR:SetAutoloadMode(b2)
            local b3, b4 = bQ:SetAutoloadMode(b2)
            local b5 = b2 == "Account" and "This account" or "All accounts"
            if bU:Get() ~= b5 then
                bU:Set(b5, true)
            end
            bV(b3 ~= false, b3 ~= false and "Autoload mode" or "Mode change failed", b3 ~= false and b5 or tostring(b4))
        end
        function bR:Export(b2)
            local b3, b4 = bQ:ExportConfig(b2)
            if not b3 then
                bV(false, "Export failed", tostring(b4))
                return nil
            end
            bQ:CopyToClipboard(b3, "Config code")
            return b3
        end
        function bR:Import(b2)
            b2 = bM(b2)
            if b2 == "" then
                bV(false, "Nothing to import", "Paste a config code first")
                return
            end
            local b3, b4 = bQ:DecodeConfig(b2)
            if not b3 then
                bV(false, "Import failed", "Invalid config code")
                return
            end
            local b5 = bM(bY:Get())
            if b5 == "" then
                b5 = nil
                if bi(b4.Name) then
                    b5 = b4.Name
                    local b6 = 2
                    while bQ:ConfigExists(b5) do
                        b5 = ("%s (%d)"):format(b4.Name, b6)
                        b6 += 1
                    end
                end
            elseif not bi(b5) then
                bV(false, "Invalid name", 'Names cannot contain \\ / : * ? " < > |')
                return
            end
            local function b6()
                local b7, b8 = bQ:ImportConfig(b2, b5, true)
                if b7 then
                    b0:Set("")
                    if b5 then
                        bY:Set("")
                        b1(b5)
                    end
                end
                bV(
                    b7,
                    b7 and "Config imported" or "Import failed",
                    b7 and (b5 or "Applied to current settings") or tostring(b8)
                )
            end
            if b4.Folder and b4.Folder ~= bQ.ConfigFolder then
                bQ:Confirm({
                    Title = "Different script",
                    Content = ([[This config was made for %s. Import it anyway? Only matching settings are applied.]]):format(
                        b4.Folder
                    ),
                    Icon = "triangle-alert",
                    ConfirmText = "Import",
                    Callback = b6,
                })
                return
            end
            b6()
        end
        local b2 = bQ:OnConfigChanged(function()
            bR:Refresh()
            if bQ.LoadedConfig and bS:Get() == nil then
                bS:Set(bQ.LoadedConfig, true)
            end
        end)
        bT._listeners = bT._listeners or {}
        table.insert(bT._listeners, b2)
        bW()
        return bR
    end
    local bO = {
        "Midnight",
        "Nebula",
        "Synthwave",
        "Sakura",
        "Velvet",
        "Rose",
        "Crimson",
        "Sunset",
        "Amber",
        "Gold",
        "Cyber",
        "Toxic",
        "Matcha",
        "Emerald",
        "Aurora",
        "Ocean",
        "Frost",
        "Abyss",
        "Mono",
        "Halloween",
        "Haunted",
        "Christmas",
        "Valentine",
        "Lunar",
        "Tropical",
        "Dracula",
        "Coffee",
    }
    local function bP()
        local bQ, bR = {}, {}
        for bS, bT in ipairs(bO) do
            if Library.ThemePresets[bT] then
                table.insert(bQ, bT)
                bR[bT] = true
            end
        end
        local bS = {}
        for bT in pairs(Library.ThemePresets) do
            if not bR[bT] then
                table.insert(bS, bT)
            end
        end
        table.sort(bS)
        for bT, bU in ipairs(bS) do
            table.insert(bQ, bU)
        end
        return bQ
    end
    function ElementBase:ThemeManager(bQ)
        bQ = resolveOptions(bQ, { Title = "Name" })
        local bR = bN(self, bQ, "Themes", "palette")
        local bS = self.Window
        local bT = {}
        local bU, bV, bW, bX
        local bY, bZ, b_, b0, b1, b2
        local b3, b4, b5, b6
        local b7, b8, b9, ca
        local function cb(cc, cd, ce)
            bS:Notify({ Title = cd, Content = ce, Type = cc and "Success" or "Error", Duration = 3 })
        end
        local function cc()
            local cd = bS:GetDefaultTheme()
            bV:Set("Default theme: " .. (cd or "none"))
            local ce = bU:Get() or bX:Get()
            bW:SetText(2, (ce and ce == cd) and "Clear Default" or "Set Default")
        end
        local function cd()
            local ce = bU:Get()
            if not ce then
                cb(false, "No theme selected", "Pick one from the list first")
            end
            return ce
        end
        bX = bR:Dropdown({
            Name = "Preset",
            Options = bP(),
            Default = Library.ThemePresets[Library.ThemeName or ""] and Library.ThemeName or nil,
            NoneText = "custom",
            AllowNone = false,
            Callback = function(ce)
                if ce then
                    Library:SetTheme(ce)
                    bU:Set(nil, true)
                    cc()
                end
            end,
        })
        local ce = {
            None = "None",
            Snow = "Snow",
            Rain = "Rain",
            Ember = "Hell Fire",
            Sakura = "Sakura",
            Fireflies = "Fireflies",
            Matrix = "Matrix",
        }
        if bS._backdrop and bQ.Weather ~= false then
            bY = bR:Dropdown({
                Name = "Weather",
                Options = { "Snow", "Rain", "Hell Fire", "Sakura", "Fireflies", "Matrix", "None" },
                Default = ce[bS.Weather] or "None",
                AllowNone = false,
                Callback = function(cf)
                    if cf then
                        bS:SetWeather(cf)
                    end
                end,
            })
        end
        if bS._backdrop and bQ.Weather ~= false then
            bZ = bR:Dropdown({
                Name = "Weather Mode",
                Options = { "Screen", "UI" },
                Default = bS.WeatherMode,
                AllowNone = false,
                Callback = function(cf)
                    if cf then
                        bS:SetWeatherMode(cf)
                    end
                end,
            })
        end
        if bS._backdrop and bQ.Dim ~= false then
            b_ = bR:Toggle({
                Name = "Dim",
                Default = bS._backdropDim,
                Callback = function(cf)
                    bS:SetDim(cf)
                end,
            })
        end
        if bQ.Transparent ~= false then
            b0 = bR:Toggle({
                Name = "Transparent",
                Default = bS.Transparent == true,
                Callback = function(cf)
                    bS:SetTransparent(cf)
                end,
            })
        end
        if bQ.DragSkeleton ~= false and bQ.DragStyle ~= false then
            b1 = bR:Dropdown({
                Name = "Drag Style",
                Options = Library.DragStyles,
                Default = bS.DragStyle,
                AllowNone = false,
                Callback = function(cf)
                    if cf then
                        bS:SetDragStyle(cf)
                    end
                end,
            })
        end
        if bQ.IslandStyle ~= false then
            b2 = bR:Dropdown({
                Name = "Dynamic Island",
                Options = Library.IslandStyles,
                Default = bS.IslandStyle,
                AllowNone = false,
                Callback = function(cf)
                    if cf then
                        bS:SetIslandStyle(cf)
                    end
                end,
            })
        end
        if bQ.AdaptiveSize ~= false then
            b9 = bR:Toggle({
                Name = "Adaptive Size",
                Default = bS:GetAdaptiveSize(),
                Callback = function(cf)
                    bS:SetAdaptiveSize(cf)
                end,
            })
        end
        if bQ.Scale ~= false then
            b7 = bR:Slider({
                Name = "UI Scale",
                Min = 60,
                Max = 150,
                Increment = 5,
                Default = math.floor(bS:GetUIScale() * 100 + 0.5),
                Suffix = "%",
                Callback = function(cf)
                    if not (b7 and b7.Dragging) then
                        bS:SetUIScale(cf / 100)
                    end
                end,
                OnRelease = function(cf)
                    bS:SetUIScale(cf / 100)
                end,
            })
        end
        if bQ.Density ~= false then
            b8 = bR:Dropdown({
                Name = "Density",
                Options = { "Compact", "Default", "Comfortable" },
                Default = Library.Density,
                AllowNone = false,
                Callback = function(cf)
                    if cf then
                        Library:SetDensity(cf)
                    end
                end,
            })
        end
        if bQ.CornerRadius ~= false then
            ca = bR:Slider({
                Name = "Corner Radius",
                Min = 0,
                Max = 20,
                Increment = 1,
                Default = Library:GetCornerRadius(),
                Suffix = "px",
                Callback = function(cf)
                    Library:SetCornerRadius(cf)
                end,
            })
        end
        if bQ.Background ~= false then
            b6 = function(cf)
                if cf == nil or cf == "" then
                    return "None"
                end
                return table.find(bS:ListBackgrounds(), cf) and cf or nil
            end
            local function cf(cg, ch)
                task.spawn(function()
                    local ci, cj = bS:SetBackground(cg)
                    if ci and not ch then
                        b3:Set(b6(bS.Background), true)
                    elseif not ci and cj ~= "replaced by a newer background" then
                        cb(false, "Background failed", tostring(cj))
                    end
                end)
            end
            local cg = bS:ListBackgrounds()
            table.insert(cg, 1, "None")
            b3 = bR:Dropdown({
                Name = "Background",
                Options = cg,
                Default = b6(bS.Background),
                NoneText = "custom",
                AllowNone = false,
                Callback = function(ch)
                    if ch then
                        cf(ch, true)
                    end
                end,
            })
            b4 = bL(bR, "image id or url", "Set", function(ch)
                ch = bM(ch)
                if ch == "" then
                    cb(false, "No image", "Paste an image id or link first")
                    return
                end
                cf(ch)
            end)
            b5 = bR:Slider({
                Name = "Background Opacity",
                Min = 0,
                Max = 100,
                Default = math.floor((1 - bS.BackgroundTransparency) * 100 + 0.5),
                Suffix = "%",
                Callback = function(ch)
                    bS:SetBackgroundTransparency(1 - ch / 100)
                end,
            })
        end
        local cf = bL(bR, bQ.Placeholder or "theme name", "Create", function(cf)
            bT:Create(cf)
        end)
        bU = bR:Dropdown({
            Name = "Theme",
            Options = bS:ListThemes(),
            Default = (function()
                local cg = bS:GetDefaultTheme()
                return cg and not Library.ThemePresets[cg] and cg or nil
            end)(),
            EmptyText = "no themes",
            NoneText = "select",
            Callback = function()
                cc()
            end,
        })
        bR:ButtonRow({
            {
                Name = "Save",
                Callback = function()
                    bT:Save()
                end,
            },
            {
                Name = "Load",
                Callback = function()
                    bT:Load()
                end,
            },
        })
        bW = bR:ButtonRow({
            {
                Name = "Delete",
                Callback = function()
                    bT:Delete()
                end,
            },
            {
                Name = "Set Default",
                Callback = function()
                    bT:ToggleDefault()
                end,
            },
        })
        bV = bR:Label("Default theme: none")
        function bT:Refresh()
            bU:Refresh(bS:ListThemes(), true)
            if b3 then
                local cg = bS:ListBackgrounds()
                table.insert(cg, 1, "None")
                b3:Refresh(cg, true, true)
            end
            cc()
        end
        function bT:Create(cg)
            cg = bM(cg)
            if cg == "" then
                cb(false, "Name the theme", "Type a name before creating it")
                return
            end
            if Library.ThemePresets[cg] then
                cb(false, "Name taken", cg .. " is a built-in preset")
                return
            end
            local ch, ci = bS:SaveTheme(cg)
            bT:Refresh()
            if ch then
                bU:Set(cg, true)
                cf:Set("")
                cc()
            end
            cb(ch, ch and "Theme created" or "Create failed", ch and cg or tostring(ci))
        end
        function bT:Save(cg)
            cg = cg or cd()
            if not cg then
                return
            end
            local ch, ci = bS:SaveTheme(cg)
            cb(ch, ch and "Theme saved" or "Save failed", ch and cg or tostring(ci))
        end
        function bT:Load(cg)
            cg = cg or cd()
            if not cg then
                return
            end
            local ch, ci = bS:LoadTheme(cg)
            if ch then
                bX:Set(nil, true)
            end
            cb(ch ~= false, ch and "Theme loaded" or "Load failed", ch and cg or tostring(ci))
        end
        function bT:Delete(cg)
            cg = cg or cd()
            if not cg then
                return
            end
            bS:Confirm({
                Title = "Delete theme",
                Content = "Remove " .. cg .. "? This cannot be undone.",
                Icon = "trash-2",
                ConfirmText = "Delete",
                Callback = function()
                    local ch, ci = bS:DeleteTheme(cg)
                    bT:Refresh()
                    cb(ch, ch and "Theme deleted" or "Delete failed", ch and cg or tostring(ci))
                end,
            })
        end
        function bT:ToggleDefault(cg)
            cg = cg or bU:Get() or bX:Get()
            if not cg then
                cb(false, "Nothing selected", "Pick a theme or a preset first")
                return
            end
            local ch = bS:GetDefaultTheme() == cg
            local ci, cj = bS:SetDefaultTheme(not ch and cg or nil)
            cc()
            cb(ci ~= false, ch and "Default cleared" or "Default theme set", ci ~= false and cg or tostring(cj))
        end
        if bQ.Customize ~= false then
            bR:Divider()
            local cg = bQ.Colors
                or {
                    { "Accent", "Accent" },
                    { "Background", "Background" },
                    { "Surface2", "Surface" },
                    { "Text", "Text" },
                    { "Muted", "Muted text" },
                }
            for ch, ci in ipairs(cg) do
                local cj, ck = ci[1], ci[2] or ci[1]
                local cl, cm = nil, false
                local cn
                cn = bR:ColorPicker({
                    Name = ck,
                    Default = Theme[cj],
                    Callback = function(co)
                        cl = co
                        if cm then
                            return
                        end
                        cm = true
                        task.delay(0.08, function()
                            cm = false
                            Library:SetTheme({ [cj] = cl }, true)
                            bX:Set(nil, true)
                        end)
                    end,
                })
                table.insert(Library._themeListeners, function()
                    if cn.Value ~= Theme[cj] then
                        cn:Set(Theme[cj], true)
                    end
                end)
            end
        end
        if bQ.Flag ~= false then
            local cg = type(bQ.Flag) == "string" and bQ.Flag or "__Theme"
            local ch = { _type = "Theme", _searchName = "Theme", _searchKey = "theme", _listeners = {} }
            function ch:Get()
                local ci = {}
                for cj, ck in ipairs(ThemeKeys) do
                    ci[ck] = bc(Theme[ck])
                end
                return {
                    Name = bX:Get() or bU:Get(),
                    Colors = ci,
                    Weather = bY and bS.Weather or nil,
                    WeatherMode = bZ and bS.WeatherMode or nil,
                    Dim = if b_ then bS._backdropDim == true else nil,
                    Transparent = if b0 then bS.Transparent == true else nil,
                    DragStyle = b1 and bS.DragStyle or nil,
                    IslandStyle = b2 and bS.IslandStyle or nil,
                    CornerRadius = ca and Library:GetCornerRadius() or nil,
                    UIScale = b7 and bS:GetUIScale() or nil,
                    AdaptiveSize = if b9 then bS:GetAdaptiveSize() else nil,
                    Density = b8 and Library.Density or nil,
                    Background = b3 and (bS.Background or "") or nil,
                    BackgroundTransparency = b3 and bS.BackgroundTransparency or nil,
                }
            end
            function ch:Set(ci)
                if type(ci) ~= "table" then
                    return
                end
                if type(ci.Colors) == "table" then
                    Library:SetTheme(ci.Colors)
                end
                local cj = type(ci.Name) == "string" and ci.Name or nil
                if cj and Library.ThemePresets[cj] then
                    Library.ThemeName = cj
                    bX:Set(cj, true)
                    bU:Set(nil, true)
                else
                    if cj then
                        Library.ThemeName = cj
                    end
                    bX:Set(nil, true)
                    bU:Set(cj and table.find(bS:ListThemes(), cj) and cj or nil, true)
                end
                if bY and type(ci.Weather) == "string" then
                    bS:SetWeather(ci.Weather)
                    bY:Set(ce[bS.Weather] or "None", true)
                end
                if bZ and type(ci.WeatherMode) == "string" then
                    bS:SetWeatherMode(ci.WeatherMode)
                    bZ:Set(bS.WeatherMode, true)
                end
                if b_ and type(ci.Dim) == "boolean" then
                    bS:SetDim(ci.Dim)
                    b_:Set(ci.Dim, true)
                end
                if b0 and type(ci.Transparent) == "boolean" then
                    bS:SetTransparent(ci.Transparent)
                    b0:Set(ci.Transparent, true)
                end
                if b1 and type(ci.DragStyle) == "string" then
                    b1:Set(bS:SetDragStyle(ci.DragStyle), true)
                elseif b1 and type(ci.DragSkeleton) == "boolean" then
                    bS:SetDragSkeleton(ci.DragSkeleton)
                    b1:Set(bS.DragStyle, true)
                end
                if b2 and type(ci.IslandStyle) == "string" then
                    b2:Set(bS:SetIslandStyle(ci.IslandStyle), true)
                end
                if ca and tonumber(ci.CornerRadius) then
                    ca:Set(Library:SetCornerRadius(ci.CornerRadius), true)
                end
                if b9 and type(ci.AdaptiveSize) == "boolean" then
                    bS:SetAdaptiveSize(ci.AdaptiveSize)
                    b9:Set(ci.AdaptiveSize, true)
                end
                if b7 and tonumber(ci.UIScale) then
                    bS:SetUIScale(tonumber(ci.UIScale))
                    b7:Set(math.floor(bS:GetUIScale() * 100 + 0.5), true)
                end
                if b8 and type(ci.Density) == "string" then
                    b8:Set(Library:SetDensity(ci.Density), true)
                end
                if b3 and tonumber(ci.BackgroundTransparency) then
                    bS:SetBackgroundTransparency(tonumber(ci.BackgroundTransparency))
                    b5:Set(math.floor((1 - bS.BackgroundTransparency) * 100 + 0.5), true)
                end
                if b3 and type(ci.Background) == "string" and ci.Background ~= (bS.Background or "") then
                    local ck = ci.Background
                    b3:Set(b6(ck), true)
                    task.spawn(bS.SetBackground, bS, ck)
                end
                cc()
            end
            Library.Flags[cg] = ch
            bS:_flagCreated(cg, ch)
        end
        bS._workspaceListeners = bS._workspaceListeners or {}
        table.insert(bS._workspaceListeners, function()
            bU:Set(nil, true)
            bT:Refresh()
        end)
        cc()
        return bT
    end
    ElementBase.CreateButtonRow = ElementBase.ButtonRow
    ElementBase.CreateConfigManager = ElementBase.ConfigManager
    ElementBase.CreateThemeManager = ElementBase.ThemeManager
    local bQ = { Plain = 18, Row = 20, Badge = 24, Dot = 20, Bar = 34, Stat = 44 }
    local function bR(bS)
        return Library._color(bS) or Theme.Accent
    end
    local function bS(bT)
        if bT == math.floor(bT) then
            return tostring(math.floor(bT))
        end
        return string.format("%.1f", bT)
    end
    local function bT(bU, bV)
        if type(bU) == "number" and type(bV) == "number" then
            return bU, bV
        end
        if type(bU) == "string" then
            local bW = (bU:gsub(",", ""))
            local bX, bY = bW:match("^%s*(%-?[%d%.]+)%s*/%s*(%-?[%d%.]+)")
            if bX then
                return tonumber(bX), tonumber(bY)
            end
        end
        return nil, nil
    end
    function ElementBase:Status(bU)
        bU = resolveOptions(
            bU,
            { Title = "Name", Text = "Value", Content = "Value", CurrentValue = "Value", Default = "Value" }
        )
        local bV = bQ[bU.Style] and bU.Style or "Plain"
        local bW = getCardMetrics(self).Compact
        local bX = self.Window
        local bY = bQ[bV]
        local bZ = 1
        local b_, b0 = aO(self, "Frame", bY + bZ * 2, bU)
        b_.BackgroundTransparency = 1
        b0.Transparency = 1
        b0:SetAttribute("Hidden", true)
        local b1 = bW and 14 or 2
        local b2 = Create(
            "Frame",
            {
                Position = UDim2.fromOffset(b1, bZ),
                Size = UDim2.new(1, -b1 * 2, 0, bY),
                BackgroundTransparency = 1,
                Parent = b_,
            }
        )
        local b3 = {
            Value = bU.Value,
            Max = bU.Max,
            Tone = bU.Tone or "Accent",
            Name = bU.Name or "",
            Color = bU.Color or bU.ValueColor,
        }
        local b4, b5, b6, b7, b8, b9, ca
        local cb = false
        local function cc()
            return bV == "Plain" and (b3.Name .. ":") or b3.Name
        end
        if bV == "Plain" then
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 5),
                Parent = b2,
            })
            b4 = CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 14,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Text,
                TextTransparency = 0.4,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 1,
                Parent = b2,
            })
            b5 = CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                TextSize = 14,
                TextColor3 = Theme.Text,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 2,
                Parent = b2,
            })
        elseif bV == "Stat" then
            b4 = CreateLabel({
                Position = UDim2.fromOffset(0, 1),
                Size = UDim2.new(1, 0, 0, 16),
                TextSize = 13,
                TextColor3 = Theme.Text,
                TextTransparency = 0.4,
                Parent = b2,
            })
            b5 = CreateLabel({
                Position = UDim2.fromOffset(0, 18),
                Size = UDim2.new(1, 0, 0, 24),
                TextSize = 20,
                FontFace = Fonts.Bold,
                TextColor3 = Theme.Text,
                Parent = b2,
            })
        else
            local cd = 0
            if bV == "Dot" then
                cd = 18
                b9 = Create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0, 5, 0.5, 0),
                    Size = UDim2.fromOffset(8, 8),
                    BackgroundColor3 = bR(b3.Tone),
                    BackgroundTransparency = 0.4,
                    BorderSizePixel = 0,
                    Parent = b2,
                })
                AddCorner(b9, UDim.new(1, 0))
                b8 = Create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0, 5, 0.5, 0),
                    Size = UDim2.fromOffset(8, 8),
                    BackgroundColor3 = bR(b3.Tone),
                    BorderSizePixel = 0,
                    Parent = b2,
                })
                AddCorner(b8, UDim.new(1, 0))
                if bU.Pulse ~= false then
                    TweenService:Create(
                        b9,
                        TweenInfo.new(1.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, -1),
                        { Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1 }
                    ):Play()
                else
                    b9.Visible = false
                end
            end
            local ce = bV == "Bar" and 18 or bY
            b4 = CreateLabel({
                Position = UDim2.fromOffset(cd, 0),
                Size = UDim2.new(0.55, -cd, 0, ce),
                TextSize = 14,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Text,
                TextTransparency = 0.4,
                Parent = b2,
            })
            if bV == "Badge" then
                cb = true
                b6 = Create("Frame", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(0, 20),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = bR(b3.Tone),
                    BackgroundTransparency = 0.86,
                    BorderSizePixel = 0,
                    Parent = b2,
                })
                AddCorner(b6, UDim.new(1, 0))
                b7 = AddStroke(b6, bR(b3.Tone), 0.6)
                AddPadding(b6, 10, 10)
                b5 = CreateLabel({
                    Size = UDim2.new(0, 0, 1, 0),
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 14,
                    TextColor3 = bR(b3.Tone),
                    TextTruncate = Enum.TextTruncate.None,
                    Parent = b6,
                })
            else
                b5 = CreateLabel({
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0.45, 0, 0, ce),
                    TextSize = 14,
                    TextColor3 = Theme.Text,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = b2,
                })
            end
            if bV == "Bar" then
                local cf = Create("Frame", {
                    Position = UDim2.fromOffset(0, 24),
                    Size = UDim2.new(1, 0, 0, 5),
                    BackgroundColor3 = Theme.Surface3,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Parent = b2,
                })
                AddCorner(cf, UDim.new(1, 0))
                ca = Create(
                    "Frame",
                    { Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = bR(b3.Tone), BorderSizePixel = 0, Parent = cf }
                )
                AddCorner(ca, UDim.new(1, 0))
            end
        end
        local cd = nil
        local function ce(cf)
            b4.Text = Library._rich(cc())
            local cg = b3.Value
            local ch = cg == nil and (bU.Placeholder or "-") or tostring(cg)
            if bV == "Bar" then
                local ci, cj = bT(cg, b3.Max)
                if ci and cj then
                    b3.Max = cj
                    ch = bS(ci) .. " / " .. bS(cj)
                    local ck = cj > 0 and math.clamp(ci / cj, 0, 1) or 0
                    tween(ca, { Size = UDim2.new(ck, 0, 1, 0) }, cf and 0.4 or 0, Enum.EasingStyle.Quint)
                elseif type(cg) == "number" and cg <= 1 then
                    ch = string.format("%d%%", math.floor(cg * 100 + 0.5))
                    tween(
                        ca,
                        { Size = UDim2.new(math.clamp(cg, 0, 1), 0, 1, 0) },
                        cf and 0.4 or 0,
                        Enum.EasingStyle.Quint
                    )
                end
            end
            ch = Library._rich((bU.Prefix or "") .. ch .. (bU.Suffix or ""))
            local ci = cd ~= nil and ch ~= cd
            cd = ch
            b5.Text = ch
            local cj = bR(b3.Tone)
            local ck = cf and 0.25 or 0
            local cl = not cb and Library._color(b3.Color) or Theme.Text
            if not cb and not (ci and cf and bU.Flash ~= false) then
                tween(b5, { TextColor3 = cl }, ck)
            end
            if b6 then
                tween(b6, { BackgroundColor3 = cj }, ck)
                tween(b7, { Color = cj }, ck)
                tween(b5, { TextColor3 = cj }, ck)
            end
            if b8 then
                tween(b8, { BackgroundColor3 = cj }, ck)
                tween(b9, { BackgroundColor3 = cj }, 0)
            end
            if ca then
                tween(ca, { BackgroundColor3 = cj }, ck)
            end
            if ci and cf and not cb and bU.Flash ~= false then
                tween(b5, { TextColor3 = Theme.Accent }, 0.08)
                task.delay(0.1, function()
                    if b5.Parent then
                        tween(b5, { TextColor3 = Library._color(b3.Color) or Theme.Text }, 0.45)
                    end
                end)
            end
        end
        b4.RichText = true
        b5.RichText = true
        ag(b2, function()
            if cd ~= nil then
                ce(false)
            end
        end)
        function b3:Set(cf, cg)
            b3.Value = cf
            if cg ~= nil then
                b3.Max = cg
            end
            ce(true)
        end
        function b3:Get()
            return b3.Value
        end
        function b3:SetTone(cf)
            b3.Tone = cf
            ce(true)
        end
        function b3:SetColor(cf)
            b3.Color = cf
            ce(true)
        end
        function b3:SetName(cf)
            b3.Name = tostring(cf)
            ce(false)
        end
        function b3:Text()
            return b5.Text
        end
        function b3._shownColor()
            if b3.Color ~= nil then
                return Library._color(b3.Color) or Theme.Text
            end
            if bV == "Badge" or bV == "Dot" or bV == "Bar" then
                return bR(b3.Tone)
            end
            return Theme.Text
        end
        b3._listeners = {}
        if type(bU.Update) == "function" then
            local cf = math.max(tonumber(bU.UpdateRate) or 1, 0.05)
            local cg = true
            table.insert(b3._listeners, function()
                cg = false
            end)
            task.spawn(function()
                while cg and b_.Parent do
                    local ch, ci, cj = aK(bU.Update)
                    if ch then
                        if ci ~= nil then
                            b3.Value = ci
                        end
                        if type(cj) == "number" then
                            b3.Max = cj
                        elseif type(cj) == "string" or typeof(cj) == "Color3" then
                            b3.Tone = cj
                        end
                        ce(true)
                    else
                        warn("[NCT.HUB] status update error: " .. tostring(ci))
                    end
                    task.wait(cf)
                end
            end)
            function b3:SetUpdateRate(ch)
                cf = math.max(tonumber(ch) or cf, 0.05)
            end
        end
        if bU.Pin then
            table.insert(bX._pinned, b3)
            table.insert(b3._listeners, function()
                local cf = table.find(bX._pinned, b3)
                if cf then
                    table.remove(bX._pinned, cf)
                end
            end)
        end
        ce(false)
        return registerElement(self, bU, b3, b_, "Status")
    end
    function ElementBase:Statuses(bU, bV)
        local bW = {}
        for bX, bY in ipairs(bU or {}) do
            local bZ = type(bY) == "table" and table.clone(bY) or { Name = tostring(bY) }
            for b_, b0 in pairs(bV or {}) do
                if bZ[b_] == nil then
                    bZ[b_] = b0
                end
            end
            local b_ = self:Status(bZ)
            bW[bZ.Name or bZ.Title or bX] = b_
        end
        return bW
    end
    function ElementBase:StatusList(bU)
        bU = resolveOptions(bU, { Title = "Name" })
        local bV = getCardMetrics(self).Compact
        local bW = self.Window
        local bX = math.max(math.floor(tonumber(bU.MaxRows) or 5), 1)
        local bY = aO(self, "Frame", 0, bU)
        bY.AutomaticSize = Enum.AutomaticSize.Y
        if bV then
            AddPadding(bY, 14, 14, 6, 8)
        else
            AddPadding(bY, 14, 14, 11, 12)
        end
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = bY })
        local bZ = CreateLabel({
            Size = UDim2.new(1, 0, 0, 16),
            Text = string.upper(tostring(bU.Name or "")),
            TextSize = 11,
            TextColor3 = Theme.Muted,
            Visible = tostring(bU.Name or "") ~= "",
            LayoutOrder = 1,
            Parent = bY,
        })
        local b_ = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            ScrollingEnabled = false,
            LayoutOrder = 2,
            Parent = bY,
        })
        b_:SetAttribute("NoDrag", true)
        local b0 = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = b_,
            }
        )
        local b1 = AddPadding(b0, 0, 0, 0, 0)
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = b0 })
        local b2 = CreateLabel({
            Size = UDim2.new(1, 0, 0, 24),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = tostring(bU.EmptyText or "Nothing yet"),
            TextSize = 13,
            LineHeight = 1.1,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 0,
            Parent = b0,
        })
        local b3, b4, b5, b6 = {}, {}, nil, {}
        local b7 = { _listeners = {} }
        local function b8()
            if b7._destroyed then
                return
            end
            local b9 = bW.Scale.Scale
            local ca = #b4
            local cb = 0
            if ca == 0 then
                cb = b2.AbsoluteSize.Y / b9
            else
                local cc = math.min(ca, bX)
                for cd = 1, cc do
                    cb += b3[cd].Frame.AbsoluteSize.Y / b9
                end
                cb += (cc - 1) * 2
            end
            cb = math.ceil(cb)
            local cc = ca > bX
            b_.ScrollingEnabled = cc
            b1.PaddingRight = UDim.new(0, cc and 8 or 0)
            if b_.Size.Y.Offset ~= cb then
                b_.Size = UDim2.new(1, 0, 0, cb)
            end
            local cd = math.max(b_.AbsoluteCanvasSize.Y - b_.AbsoluteWindowSize.Y, 0) / b9
            if b_.CanvasPosition.Y > cd then
                b_.CanvasPosition = Vector2.new(0, cd)
            end
        end
        local function b9(ca)
            if ca.Value.Visible then
                ca.Text.Size = UDim2.new(1, -(math.ceil(ca.Value.AbsoluteSize.X / bW.Scale.Scale) + 12), 0, 24)
            else
                ca.Text.Size = UDim2.new(1, 0, 0, 24)
            end
        end
        local function ca(cb)
            local cc = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = cb,
                Parent = b0,
            })
            local cd = {
                Frame = cc,
                Text = CreateLabel({
                    Size = UDim2.new(1, 0, 0, 24),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    Text = "",
                    TextSize = 13,
                    LineHeight = 1.1,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    TextWrapped = true,
                    TextTruncate = Enum.TextTruncate.None,
                    RichText = true,
                    Parent = cc,
                }),
                Value = CreateLabel({
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 0, 24),
                    AutomaticSize = Enum.AutomaticSize.X,
                    Text = "",
                    TextSize = 12,
                    FontFace = Fonts.Medium,
                    TextColor3 = Theme.Text,
                    RichText = true,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.None,
                    Visible = false,
                    Parent = cc,
                }),
            }
            cd.Connections = {
                cc:GetPropertyChangedSignal("AbsoluteSize"):Connect(b8),
                cd.Value:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    b9(cd)
                end),
            }
            return cd
        end
        local function cb(cc)
            if type(cc) == "table" then
                local cd = cc.Text or cc.Name or cc[1]
                local ce = cc.Tone or cc.Color
                return {
                    Text = tostring(cd == nil and "" or cd),
                    Value = cc.Value ~= nil and tostring(cc.Value) or nil,
                    Tone = (type(ce) == "string" or typeof(ce) == "Color3") and ce or nil,
                }
            end
            return { Text = tostring(cc) }
        end
        local function cc(cd)
            return cd.Text .. "\0" .. (cd.Value or "\1") .. "\0" .. tostring(cd.Tone or "")
        end
        local function cd(ce, cf)
            local cg = cc(cf)
            if ce.Key == cg then
                return
            end
            ce.Key = cg
            ce.Text.Text = Library._rich(cf.Text)
            local ch = cf.Tone and Library._color(cf.Tone) or nil
            if cf.Value then
                ce.Value.Text = Library._rich(cf.Value)
                ce.Value.Visible = true
                tween(ce.Value, { TextColor3 = ch or Theme.Text }, 0)
                tween(ce.Text, { TextColor3 = Theme.Muted }, 0)
            else
                ce.Value.Visible = false
                tween(ce.Text, { TextColor3 = ch or Theme.Muted }, 0)
            end
            b9(ce)
        end
        local function ce(cf)
            for cg, ch in ipairs(cf.Connections) do
                ch:Disconnect()
            end
            cf.Frame:Destroy()
        end
        function b7:Set(cf)
            if type(cf) ~= "table" or b7._destroyed then
                return
            end
            local cg, ch = {}, {}
            b6 = {}
            for ci, cj in ipairs(cf) do
                b6[ci] = type(cj) == "table" and table.clone(cj) or cj
                local ck = cb(cj)
                cg[ci] = ck
                ch[ci] = cc(ck)
            end
            local ci = table.concat(ch, "\2") .. "#" .. #cg
            if ci == b5 then
                return
            end
            b5 = ci
            b4 = cg
            for cj, ck in ipairs(b4) do
                local cl = b3[cj]
                if not cl then
                    cl = ca(cj)
                    b3[cj] = cl
                end
                cd(cl, ck)
            end
            for cj = #b3, #b4 + 1, -1 do
                ce(b3[cj])
                b3[cj] = nil
            end
            b2.Visible = #b4 == 0
            b8()
        end
        function b7:Get()
            local cf = {}
            for cg, ch in ipairs(b6) do
                cf[cg] = type(ch) == "table" and table.clone(ch) or ch
            end
            return cf
        end
        function b7:Clear()
            b7:Set({})
        end
        function b7:SetName(cf)
            cf = tostring(cf or "")
            bZ.Text = string.upper(cf)
            bZ.Visible = cf ~= ""
            b7._searchName = cf
            b7._searchKey = string.lower(cf)
        end
        local cf = math.max(tonumber(bU.UpdateRate) or 1, 0.05)
        function b7:SetUpdateRate(cg)
            cf = math.max(tonumber(cg) or cf, 0.05)
        end
        ag(b0, function()
            for cg, ch in ipairs(b3) do
                if b4[cg] then
                    ch.Key = nil
                    cd(ch, b4[cg])
                end
            end
        end)
        local cg = b2:GetPropertyChangedSignal("AbsoluteSize"):Connect(b8)
        table.insert(b7._listeners, function()
            b7._destroyed = true
            cg:Disconnect()
            for ch, ci in ipairs(b3) do
                for cj, ck in ipairs(ci.Connections) do
                    ck:Disconnect()
                end
            end
        end)
        local function ch()
            if bW._destroyed or not bW.Open or bW.Minimized or not b7._userVisible then
                return false
            end
            local ci = self
            if ci._groupbox then
                if ci._userVisible == false then
                    return false
                end
                ci = ci.Parent
            end
            if ci._isSubTab then
                if ci.Parent.CurrentSubTab ~= ci then
                    return false
                end
                ci = ci.Parent
            end
            return bW.CurrentTab == ci
        end
        if type(bU.Update) == "function" then
            local ci = true
            table.insert(b7._listeners, function()
                ci = false
            end)
            task.defer(function()
                local cj = true
                while ci and bY.Parent do
                    if cj or ch() then
                        cj = false
                        local ck, cl = aK(bU.Update)
                        if ck then
                            if cl ~= nil then
                                b7:Set(cl)
                            end
                        else
                            warn("[NCT.HUB] status list update error: " .. tostring(cl))
                        end
                    end
                    task.wait(cf)
                end
            end)
        end
        b7:Set(bU.Rows or {})
        return registerElement(self, bU, b7, bY, "StatusList")
    end
    ElementBase.CreateStatus = ElementBase.Status
    ElementBase.AddStatus = ElementBase.Status
    ElementBase.CreateStatuses = ElementBase.Statuses
    ElementBase.CreateStatusList = ElementBase.StatusList
    ElementBase.AddStatusList = ElementBase.StatusList
    function ElementBase:_mediaCard(bU, bV)
        bU = resolveOptions(bU, { Title = "Name", Description = "Desc" })
        local bW = getCardMetrics(self)
        local bX = bW.Compact
        local bY = math.clamp(tonumber(bU.Height) or bV, 40, 600)
        local bZ = bX and 14 or 8
        local b_ = type(bU.Name) == "string" and bU.Name ~= ""
        local b0 = bX and 4 or 10
        local b1 = b_ and (b0 + (bU.Desc and 38 or 22)) or (bX and 4 or bZ)
        local b2 = b1 + bY + (bX and 6 or bZ)
        local b3, b4 = aO(self, "Frame", b2, bU)
        aG(b3, b4)
        local b5, b6
        if b_ then
            b5 = CreateLabel({
                Position = UDim2.fromOffset(14, b0),
                Size = UDim2.new(1, -28, 0, bW.TitleHeight),
                Text = bU.Name,
                TextSize = bW.TextSize,
                Parent = b3,
            })
            if bU.Desc then
                b6 = CreateLabel({
                    Position = UDim2.fromOffset(14, b0 + bW.TitleHeight + 1),
                    Size = UDim2.new(1, -28, 0, bW.DescLine),
                    Text = bU.Desc,
                    TextSize = bW.DescSize,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    Parent = b3,
                })
            end
        end
        local b7 = Create("Frame", {
            Position = UDim2.fromOffset(bZ, b1),
            Size = UDim2.new(1, -bZ * 2, 0, bY),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = b3,
        })
        AddCorner(b7, UDim.new(0, 6))
        AddStroke(b7, Theme.Stroke)
        local b8 = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ImageTransparency = 0.3,
            ScaleType = Enum.ScaleType.Fit,
            Parent = b7,
        })
        local b9 = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 3,
            Parent = b7,
        })
        Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = b9 })
        local ca = CreateLabel({
            Position = UDim2.fromOffset(10, 8),
            Size = UDim2.new(1, -20, 1, -10),
            TextSize = 12,
            TextColor3 = Color3.new(1, 1, 1),
            ZIndex = 4,
            Parent = b9,
        })
        local function cb(cc)
            cc = cc ~= nil and tostring(cc) or ""
            ca.Text = cc
            b9.Visible = cc ~= ""
        end
        cb(bU.Caption)
        return bU, { Frame = b3, Stroke = b4, Media = b7, Placeholder = b8, Title = b5, Desc = b6, SetCaption = cb }
    end
    function ElementBase:Image(bU)
        local bV
        bU, bV = self:_mediaCard(bU, 160)
        local bW = self.Window
        local bX = bV.Media
        applyIcon(bV.Placeholder, "image")
        local function bY(bZ, b_)
            local b0, b1 = pcall(function()
                return Enum.ScaleType[tostring(bZ)]
            end)
            return b0 and b1 or b_
        end
        local bZ = Create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ImageTransparency = 1,
            ScaleType = bY(bU.ScaleType or "Crop", Enum.ScaleType.Crop),
            ZIndex = 2,
            Parent = bX,
        })
        AddCorner(bZ, UDim.new(0, 6))
        if bU.Color then
            bZ.ImageColor3 = bU.Color
        end
        local b_ = { Value = nil }
        local b0 = 0
        function b_:SetImage(b1)
            b0 += 1
            local b2 = b0
            b_.Value = b1
            if b1 == nil or b1 == "" or b1 == "None" then
                tween(bZ, { ImageTransparency = 1 }, 0.2)
                tween(bV.Placeholder, { ImageTransparency = 0.3 }, 0.2)
                return true
            end
            local b3, b4
            if type(b1) == "number" then
                b3 = "rbxassetid://" .. math.floor(b1)
            elseif type(b1) == "string" and ({ avatar = true, headshot = true })[b1:lower()] then
                b3 = "rbxthumb://type=AvatarHeadShot&id=" .. j.UserId .. "&w=420&h=420"
            else
                local b5, b6, b7 = pcall(bW._resolveBackground, bW, tostring(b1))
                if b5 then
                    b3, b4 = b6, b7
                else
                    b4 = tostring(b6)
                end
            end
            if b0 ~= b2 then
                return false, "replaced by a newer image"
            end
            if not b3 then
                warn("[NCT.HUB] image: " .. tostring(b4))
                return false, b4
            end
            bZ.ImageTransparency = 1
            bZ.Image = b3
            task.spawn(function()
                local b5 = 0
                while not bZ.IsLoaded and b5 < 4 and b0 == b2 and bZ.Parent do
                    b5 += task.wait(0.05)
                end
                if b0 == b2 and bZ.Parent then
                    tween(bZ, { ImageTransparency = 0 }, 0.35)
                    tween(bV.Placeholder, { ImageTransparency = 1 }, 0.2)
                end
            end)
            return true
        end
        b_.Set = b_.SetImage
        function b_:Get()
            return b_.Value
        end
        function b_:SetCaption(b1)
            bV.SetCaption(b1)
        end
        function b_:SetScaleType(b1)
            bZ.ScaleType = bY(b1, bZ.ScaleType)
        end
        function b_:SetColor(b1)
            bZ.ImageColor3 = typeof(b1) == "Color3" and b1 or Color3.new(1, 1, 1)
        end
        function b_:SetTitle(b1)
            if bV.Title then
                bV.Title.Text = tostring(b1)
            end
        end
        if bU.Image ~= nil then
            task.spawn(b_.SetImage, b_, bU.Image)
        end
        return registerElement(self, bU, b_, bV.Frame, "Image")
    end
    function ElementBase:Viewport(bU)
        local bV
        bU, bV = self:_mediaCard(bU, 180)
        local bW = self.Window
        local bX = bV.Media
        applyIcon(bV.Placeholder, "box")
        local bY = Create("ViewportFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ImageTransparency = 1,
            Ambient = bU.Ambient or Color3.fromRGB(165, 160, 175),
            LightColor = bU.LightColor or Color3.fromRGB(255, 250, 245),
            LightDirection = Vector3.new(-0.6, -1, -0.8),
            ZIndex = 2,
            Parent = bX,
        })
        local bZ = Instance.new("Camera")
        bZ.FieldOfView = math.clamp(tonumber(bU.FieldOfView) or 35, 10, 90)
        bZ.Parent = bY
        bY.CurrentCamera = bZ
        local b_ = Instance.new("WorldModel")
        b_.Parent = bY
        local b0 = { Model = nil, Spin = bU.Spin ~= false, SpinSpeed = tonumber(bU.SpinSpeed) or 25 }
        local b1 = math.rad(tonumber(bU.Angle) or 0)
        local b2 = math.rad(tonumber(bU.Pitch) or 10)
        local b3 = tonumber(bU.Distance) or 1
        local b4, b5, b6 = nil, 10, CFrame.new()
        local b7 = nil
        local b8 = 0
        local b9, ca, cb = false, 0, 0
        local function cc()
            if not b4 then
                return
            end
            local cd = b6:VectorToWorldSpace(
                Vector3.new(math.sin(b1) * math.cos(b2), math.sin(b2), -math.cos(b1) * math.cos(b2))
            )
            bZ.CFrame = CFrame.lookAt(b4 + cd * b5, b4)
        end
        local function cd(ce)
            local cf, cg
            if ce:IsA("Model") then
                cf, cg = ce:GetBoundingBox()
                b6 = ce:GetPivot().Rotation
            elseif ce:IsA("BasePart") then
                cf, cg = ce.CFrame, ce.Size
                b6 = ce.CFrame.Rotation
            else
                return false
            end
            b4 = cf.Position
            local ch = math.max(cg.Magnitude / 2, 0.5)
            b5 = ch / math.tan(math.rad(bZ.FieldOfView / 2)) * b3
            cc()
            return true
        end
        local function ce(cf)
            local cg = cf
            if bU.Clone ~= false then
                local ch = cf.Archivable
                pcall(function()
                    cf.Archivable = true
                end)
                local ci, cj = pcall(cf.Clone, cf)
                pcall(function()
                    cf.Archivable = ch
                end)
                cg = ci and cj or nil
            end
            if not cg then
                return nil
            end
            local function ch(ci)
                if ci:IsA("LuaSourceContainer") or ci:IsA("Sound") or ci:IsA("ForceField") then
                    ci:Destroy()
                elseif ci:IsA("BasePart") then
                    ci.Anchored = true
                    ci.CanCollide = false
                end
            end
            for ci, cj in ipairs(cg:GetDescendants()) do
                pcall(ch, cj)
            end
            if cg:IsA("BasePart") then
                cg.Anchored = true
            end
            local ci = cg:FindFirstChildOfClass("Humanoid")
            if ci then
                ci.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            end
            return cg
        end
        local function cf(cg)
            if type(cg) == "function" then
                local ch, ci = pcall(cg)
                cg = ch and ci or nil
            end
            if type(cg) == "string" and ({ avatar = true, player = true, character = true })[cg:lower()] then
                cg = LocalPlayer
            end
            if typeof(cg) == "Instance" and cg:IsA("Player") then
                local ch = cg.Character
                if not ch then
                    ch = cg.CharacterAdded:Wait()
                    task.wait(0.5)
                end
                cg = ch
            end
            return typeof(cg) == "Instance" and cg or nil
        end
        function b0:SetModel(cg)
            b8 += 1
            local ch = b8
            b7 = cg
            if b0.Model then
                b0.Model:Destroy()
                b0.Model = nil
            end
            b4 = nil
            if cg == nil then
                tween(bY, { ImageTransparency = 1 }, 0.2)
                tween(bV.Placeholder, { ImageTransparency = 0.3 }, 0.2)
                return true
            end
            local ci = cf(cg)
            if b8 ~= ch then
                return false, "replaced by a newer model"
            end
            if not ci then
                return false, "no model to show"
            end
            local cj = ce(ci)
            if not cj then
                return false, "could not copy the model"
            end
            cj.Parent = b_
            b0.Model = cj
            if not cd(cj) then
                cj:Destroy()
                b0.Model = nil
                return false, "not a Model or a part"
            end
            bY.ImageTransparency = 1
            tween(bY, { ImageTransparency = 0 }, 0.35)
            tween(bV.Placeholder, { ImageTransparency = 1 }, 0.2)
            return true
        end
        b0.Set = b0.SetModel
        function b0:Get()
            return b0.Model
        end
        function b0:Refresh()
            return b0:SetModel(b7)
        end
        function b0:SetSpin(cg)
            b0.Spin = cg ~= false
        end
        function b0:SetSpinSpeed(cg)
            b0.SpinSpeed = tonumber(cg) or b0.SpinSpeed
        end
        function b0:SetAngle(cg)
            b1 = math.rad(tonumber(cg) or 0)
            cc()
        end
        function b0:SetCaption(cg)
            bV.SetCaption(cg)
        end
        function b0:SetTitle(cg)
            if bV.Title then
                bV.Title.Text = tostring(cg)
            end
        end
        bX.InputBegan:Connect(function(cg)
            if isMouseButton(cg) and b0.Model then
                b9 = true
                ca = getMousePosition().X
            end
        end)
        bW:_listen("Changed", function(cg)
            if b9 and isMouseMovement(cg) then
                local ch = getMousePosition().X
                b1 -= (ch - ca) * 0.012
                ca = ch
                cc()
            end
        end, b0)
        bW:_listen("Ended", function(cg)
            if b9 and isMouseButton(cg) then
                b9 = false
                cb = os.clock() + 1.5
            end
        end, b0)
        bW:_listen("Render", function(cg)
            if b0.Spin and b4 and not b9 and os.clock() >= cb and bW.Open and not bW.Minimized and bV.Frame.Visible then
                b1 += math.rad(b0.SpinSpeed) * cg
                cc()
            end
        end, b0)
        if bU.Model ~= nil then
            task.spawn(b0.SetModel, b0, bU.Model)
        end
        return registerElement(self, bU, b0, bV.Frame, "Viewport")
    end
    function ElementBase:Table(bU)
        bU = resolveOptions(bU, { Title = "Name", Description = "Desc", Data = "Rows", OnRowClick = "Callback" })
        local bV = self.Window
        local bW = getCardMetrics(self)
        local bX = bW.Compact
        local bY = tonumber(bU.RowHeight) or (IsTouch and 32 or 26)
        local bZ = math.max(math.floor(tonumber(bU.MaxRows) or 8), 1)
        local b_ = IsTouch and 28 or 24
        local b0 = bX and 12 or 13
        local b1 = bX and 14 or 8
        local b2 = type(bU.Name) == "string" and bU.Name ~= ""
        local b3 = bX and 4 or 10
        local b4 = bU.Search ~= false
        local b5 = IsTouch and 30 or 26
        local b6 = b2 and (b3 + (bU.Desc and 38 or 22)) or (bX and 4 or b1)
        local b7 = b6 + (b4 and b5 + 6 or 0)
        local b8 = bX and 6 or b1
        local b9 = bU.Editable == true
        if not b9 and type(bU.Columns) == "table" then
            for ca, cb in ipairs(bU.Columns) do
                if type(cb) == "table" and cb.Type ~= nil then
                    b9 = true
                    break
                end
            end
        end
        local ca = b9 and bU.AllowAdd ~= false
        local cb = b9 and bU.AllowRemove ~= false
        local cc = ca and (IsTouch and 30 or 26) + 6 or 0
        local cd, ce = aO(self, "Frame", b7 + b_ + bY + cc + b8, bU)
        aG(cd, ce)
        local cf
        if b2 then
            cf = CreateLabel({
                Position = UDim2.fromOffset(14, b3),
                Size = UDim2.new(1, -28, 0, bW.TitleHeight),
                Text = bU.Name,
                TextSize = bW.TextSize,
                Parent = cd,
            })
            if bU.Desc then
                CreateLabel({
                    Position = UDim2.fromOffset(14, b3 + bW.TitleHeight + 1),
                    Size = UDim2.new(1, -28, 0, bW.DescLine),
                    Text = bU.Desc,
                    TextSize = bW.DescSize,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    Parent = cd,
                })
            end
        end
        local cg = ""
        local ch, ci
        if b4 then
            local cj = Create("Frame", {
                Position = UDim2.fromOffset(b1, b6),
                Size = UDim2.new(1, -b1 * 2, 0, b5),
                BackgroundColor3 = Theme.Surface,
                BorderSizePixel = 0,
                Parent = cd,
            })
            cj:SetAttribute("NoDrag", true)
            AddCorner(cj, UDim.new(0, 6))
            local ck = AddStroke(cj)
            local cl, cm = aB(cj, "search", Theme.Muted, UDim2.new(0, 9, 0.5, 0))
            cl.Size = UDim2.fromOffset(13, 13)
            ci = CreateLabel({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -9, 0, 0),
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = "",
                TextSize = 11,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextTruncate = Enum.TextTruncate.None,
                Visible = false,
                Parent = cj,
            })
            ch = Create("TextBox", {
                Position = UDim2.fromOffset(29, 0),
                Size = UDim2.new(1, -90, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                PlaceholderText = bU.SearchPlaceholder or "Search",
                PlaceholderColor3 = Theme.Muted,
                TextColor3 = Theme.Text,
                TextSize = 12,
                FontFace = Fonts.Regular,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ClearTextOnFocus = false,
                Parent = cj,
            })
            ch.Focused:Connect(function()
                tween(ck, { Color = Theme.StrokeHover }, 0.15)
                tween(cm, { ImageColor3 = Theme.Accent }, 0.15)
            end)
            ch.FocusLost:Connect(function()
                tween(ck, { Color = Theme.Stroke }, 0.2)
                tween(cm, { ImageColor3 = Theme.Muted }, 0.2)
            end)
        end
        local cj = Create("Frame", {
            Position = UDim2.fromOffset(b1, b7),
            Size = UDim2.new(1, -b1 * 2, 0, b_ + bY),
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = cd,
        })
        AddCorner(cj, UDim.new(0, 6))
        AddStroke(cj, Theme.Stroke)
        local ck = Create("Frame", {
            Size = UDim2.new(1, 0, 0, b_),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Parent = cj,
        })
        Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            Parent = ck,
        })
        local cl = Create("ScrollingFrame", {
            Position = UDim2.fromOffset(0, b_),
            Size = UDim2.new(1, 0, 1, -b_),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Parent = cj,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = cl })
        local cm = CreateLabel({
            Position = UDim2.fromOffset(0, b_),
            Size = UDim2.new(1, 0, 0, bY),
            Text = bU.EmptyText or "Nothing here yet",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = cj,
        })
        local cn
        if ca then
            cn = Create("TextButton", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, b1, 1, -b8),
                Size = UDim2.new(1, -b1 * 2, 0, cc - 6),
                BackgroundColor3 = Theme.Surface,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Text = "",
                Parent = cd,
            })
            cn:SetAttribute("NoDrag", true)
            AddCorner(cn, UDim.new(0, 6))
            local co = AddStroke(cn)
            local cp = CreateLabel({
                Size = UDim2.fromScale(1, 1),
                Text = "+  " .. tostring(bU.AddText or "Add row"),
                TextSize = 12,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = cn,
            })
            cn.MouseEnter:Connect(function()
                tween(cp, { TextColor3 = Theme.Text }, 0.12)
                tween(co, { Color = Theme.StrokeHover }, 0.12)
            end)
            cn.MouseLeave:Connect(function()
                tween(cp, { TextColor3 = Theme.Muted }, 0.2)
                tween(co, { Color = Theme.Stroke }, 0.2)
            end)
        end
        local co = { Rows = {} }
        local cp = nil
        local cq, cr = {}, {}
        local cs = {}
        local ct, cu = nil, false
        local cv = nil
        local cw = { Color3.fromRGB(245, 200, 90), Color3.fromRGB(200, 206, 218), Color3.fromRGB(214, 146, 96) }
        local function cx(cy)
            local cz = type(cy.Align) == "string" and cy.Align:lower() or nil
            if cz == "right" then
                return Enum.TextXAlignment.Right
            elseif cz == "center" or cz == "centre" then
                return Enum.TextXAlignment.Center
            end
            return Enum.TextXAlignment.Left
        end
        local function cy()
            local cz, cA, cB = 0, 0, 0
            for cC, cD in ipairs(cq) do
                local cE = tonumber(cD.Width)
                if cE and cE > 1 then
                    cz += cE
                elseif cE and cE > 0 then
                    cA += cE
                else
                    cB += 1
                end
            end
            local cC = math.max(1 - cA, 0)
            for cD, cE in ipairs(cq) do
                local cF = tonumber(cE.Width)
                local cG
                if cF and cF > 1 then
                    cE.UDim = UDim.new(0, cF)
                else
                    cG = (cF and cF > 0) and cF or (cB > 0 and cC / cB or 0)
                    cE.UDim = UDim.new(cG, -cz * cG)
                end
            end
        end
        local function cz(cA, cB)
            if cB.Rank or cB.Remove then
                return nil
            end
            if cA[1] ~= nil or cB.Key == nil then
                return cA[cB.Index]
            end
            return cA[cB.Key]
        end
        local function cA(cB, cC, cD)
            if type(cC.Format) == "function" then
                local cE, cF = pcall(cC.Format, cB, cD)
                if cE and cF ~= nil then
                    return tostring(cF)
                end
            end
            if type(cB) == "number" then
                local cE = cB == math.floor(cB)
                local cF = cE and string.format("%d", cB) or string.format("%.2f", cB)
                local cG, cH, cI = cF:match("^(%-?)(%d+)(.*)$")
                if cH then
                    cH = cH:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
                    return cG .. cH .. cI
                end
                return cF
            end
            if cB == nil then
                return ""
            end
            return tostring(cB)
        end
        local function cB()
            for cC, cD in ipairs(cr) do
                local cE = cD.Column
                local cF = ct ~= nil and ct == cE
                tween(cD.Label, { TextColor3 = cF and Theme.Text or Theme.Muted }, 0.15)
                cD.Arrow.Visible = cF
                if cF then
                    tween(cD.Arrow, { Rotation = cu and 0 or 180 }, 0.2, Enum.EasingStyle.Quint)
                end
            end
        end
        local function cC()
            local cD = {}
            for cE, cF in ipairs(co.Rows) do
                cD[cE] = { Row = cF, Index = cE }
            end
            if ct then
                local cE = ct
                table.sort(cD, function(cF, cG)
                    local cH, cI = cz(cF.Row, cE), cz(cG.Row, cE)
                    local cJ, cK = tonumber(cH), tonumber(cI)
                    if cJ and cK then
                        if cJ ~= cK then
                            if cu then
                                return cJ > cK
                            end
                            return cJ < cK
                        end
                    elseif cH ~= nil and cI ~= nil then
                        local cL, cM = string.lower(tostring(cH)), string.lower(tostring(cI))
                        if cL ~= cM then
                            if cu then
                                return cL > cM
                            end
                            return cL < cM
                        end
                    elseif cH ~= cI then
                        return cH ~= nil
                    end
                    return cF.Index < cG.Index
                end)
            end
            for cE, cF in ipairs(cD) do
                cF.Rank = cE
            end
            if cg == "" then
                return cD
            end
            local cE = {}
            for cF, cG in ipairs(cD) do
                for cH, cI in ipairs(cq) do
                    if not cI.Rank and not cI.Remove then
                        local cJ = cA(cz(cG.Row, cI), cI, cG.Row)
                        cJ = string.lower((string.gsub(cJ, "<[^>]->", "")))
                        if string.find(cJ, cg, 1, true) then
                            table.insert(cE, cG)
                            break
                        end
                    end
                end
            end
            return cE
        end
        local function cD(cE, cF, cG)
            if cE[1] ~= nil or cF.Key == nil then
                cE[cF.Index] = cG
            else
                cE[cF.Key] = cG
            end
        end
        local function cE(cF)
            local cG = string.lower(tostring(cF.Type or ""))
            if cG == "boolean" or cG == "bool" or cG == "switch" then
                return "toggle"
            elseif cG == "select" or cG == "option" then
                return "dropdown"
            end
            return cG
        end
        local cF, cG, cH, cI, cJ, cK
        local cL, cM, cN, cO, cP = {}, {}, nil, nil, nil
        local function cQ()
            if cF then
                cF.Visible = false
                if cI:IsFocused() then
                    cI:ReleaseFocus()
                end
            end
            cH = nil
            if bV._closePopup == cQ then
                bV._closePopup = nil
            end
        end
        local function cR()
            if not cF or not cF.Visible or not cH then
                return
            end
            if not cH.Parent or not cH:IsDescendantOf(cd) then
                cQ()
                return
            end
            local cS = cF.Parent
            local cT = math.max(bV.Scale.Scale, 0.01)
            local cU = (cH.AbsolutePosition - cS.AbsolutePosition) / cT
            local cV = cH.AbsoluteSize / cT
            local cW = cS.AbsoluteSize / cT
            local cX, cY = cF.Size.X.Offset, cF.Size.Y.Offset
            local cZ = cU.Y + cV.Y + 4
            if cZ + cY > cW.Y - 8 and cU.Y - 4 - cY >= 8 then
                cZ = cU.Y - 4 - cY
            end
            cF.Position = UDim2.fromOffset(math.clamp(cU.X, 8, math.max(cW.X - cX - 8, 8)), cZ)
        end
        local function cS(cT, cU, cV)
            if bV._closePopup and bV._closePopup ~= cQ then
                bV._closePopup()
            end
            if not cF then
                cF = Create(
                    "Frame",
                    { BackgroundColor3 = Theme.Surface2, BorderSizePixel = 0, ZIndex = 45, Visible = false }
                )
                cF:SetAttribute("NoDrag", true)
                AddCorner(cF, UDim.new(0, 6))
                AddStroke(cF, Theme.Stroke)
                cJ = Create("Frame", {
                    Position = UDim2.fromOffset(4, 4),
                    Size = UDim2.new(1, -8, 0, IsTouch and 28 or 24),
                    BackgroundColor3 = Theme.Surface,
                    BorderSizePixel = 0,
                    ZIndex = 46,
                    Visible = false,
                    Parent = cF,
                })
                AddCorner(cJ, UDim.new(0, 4))
                local cW = AddStroke(cJ)
                local cX, cY = aB(cJ, "search", Theme.Muted, UDim2.new(0, 8, 0.5, 0))
                cX.Size = UDim2.fromOffset(12, 12)
                cX.ZIndex = 47
                cI = Create("TextBox", {
                    Position = UDim2.fromOffset(26, 0),
                    Size = UDim2.new(1, -32, 1, 0),
                    BackgroundTransparency = 1,
                    Text = "",
                    PlaceholderText = "Search",
                    PlaceholderColor3 = Theme.Muted,
                    TextColor3 = Theme.Text,
                    TextSize = 12,
                    FontFace = Fonts.Regular,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    ClearTextOnFocus = false,
                    ZIndex = 47,
                    Parent = cJ,
                })
                cI.Focused:Connect(function()
                    tween(cW, { Color = Theme.StrokeHover }, 0.15)
                    tween(cY, { ImageColor3 = Theme.Accent }, 0.15)
                end)
                cI.FocusLost:Connect(function(cZ)
                    tween(cW, { Color = Theme.Stroke }, 0.2)
                    tween(cY, { ImageColor3 = Theme.Muted }, 0.2)
                    if cZ and cF.Visible and cO and cM[1] ~= nil then
                        cO(cM[1])
                    end
                end)
                cI:GetPropertyChangedSignal("Text"):Connect(function()
                    if cN then
                        cN()
                    end
                end)
                cK = CreateLabel({
                    Size = UDim2.new(1, 0, 0, IsTouch and 28 or 24),
                    Text = "No matches",
                    TextSize = 12,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    ZIndex = 47,
                    Visible = false,
                    Parent = cF,
                })
                cG = Create("ScrollingFrame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ScrollBarThickness = 2,
                    ScrollBarImageColor3 = Theme.Accent,
                    ScrollingDirection = Enum.ScrollingDirection.Y,
                    CanvasSize = UDim2.new(),
                    ZIndex = 45,
                    Parent = cF,
                })
                AddPadding(cG, 4, 4, 4, 4)
                cG:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
                    if cP and cF.Visible then
                        cP()
                    end
                end)
                bV:_listen("Began", function(cZ)
                    if not cF.Visible then
                        return
                    end
                    if cZ.KeyCode == Enum.KeyCode.Escape then
                        cQ()
                    elseif isMouseButton(cZ) and not getAbsoluteBounds(getMousePosition(), cF) then
                        cQ()
                    end
                end, co)
                bV:_listen("Render", cR, co)
            end
            cO = function(cW)
                cQ()
                if cz(cU, cV) ~= cW then
                    cD(cU, cV, cW)
                    co:_edited()
                end
            end
            local cW = cV.Options
            if type(cW) == "function" then
                local cX, cY = pcall(cW, cU)
                cW = cX and cY or nil
            end
            cW = type(cW) == "table" and cW or {}
            local cX = cz(cU, cV)
            local cY = IsTouch and 28 or 24
            local cZ = cY + 2
            local c_ = {}
            local c0 = cV.Searchable == true
                or (cV.Searchable ~= false and tonumber(cV.SearchAfter) ~= nil and #cW > tonumber(cV.SearchAfter))
            local c1 = c0 and (IsTouch and 28 or 24) + 4 or 0
            cJ.Visible = c0
            cI.Text = ""
            cI.PlaceholderText = cV.SearchPlaceholder or (#cW > 6 and ("Search " .. #cW .. " options") or "Search")
            local c2 = math.max(bV.Scale.Scale, 0.01)
            local c3 = math.max(cT.AbsoluteSize.X / c2, c0 and 160 or 120)
            local c4 = math.max(math.floor(tonumber(cV.MaxRows) or 6), 1)
            local function c5()
                local c6 = {}
                local c7 = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, cY),
                    BackgroundColor3 = Theme.Surface3,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    ZIndex = 46,
                    Visible = false,
                    Parent = cG,
                })
                AddCorner(c7, UDim.new(0, 4))
                c6.Button = c7
                c6.Label = CreateLabel({
                    Position = UDim2.fromOffset(8, 0),
                    Size = UDim2.new(1, -16, 1, 0),
                    TextSize = 12,
                    FontFace = Fonts.Regular,
                    ZIndex = 47,
                    Parent = c7,
                })
                c7.MouseEnter:Connect(function()
                    tween(c7, { BackgroundTransparency = 0.25 }, 0.1)
                end)
                c7.MouseLeave:Connect(function()
                    tween(c7, { BackgroundTransparency = c6.Selected and 0.4 or 1 }, 0.2)
                end)
                c7.MouseButton1Click:Connect(function()
                    if c6.Option ~= nil and cO then
                        cO(c6.Option)
                    end
                end)
                return c6
            end
            cP = function()
                local c6 = math.max(math.floor(cG.CanvasPosition.Y / cZ), 0) + 1
                local c7 = c4 + 1
                for c8 = 1, math.max(c7, #cL) do
                    local c9 = c6 + c8 - 1
                    local da = c8 <= c7 and cM[c9] or nil
                    local db = cL[c8]
                    if da == nil then
                        if db then
                            db.Button.Visible = false
                            db.Option = nil
                        end
                    else
                        if not db then
                            db = c5()
                            cL[c8] = db
                        end
                        db.Button.Position = UDim2.fromOffset(0, (c9 - 1) * cZ)
                        if db.Option ~= da then
                            local dc = da == cX
                            db.Option = da
                            db.Selected = dc
                            db.Label.Text = tostring(da)
                            db.Label.TextColor3 = dc and Theme.Accent or Theme.Text
                            db.Button.BackgroundTransparency = dc and 0.4 or 1
                        end
                        db.Button.Visible = true
                    end
                end
            end
            cN = function()
                local c6 = string.lower(bM(cI.Text))
                if c6 == "" then
                    cM = cW
                else
                    cM = {}
                    for c7, c8 in ipairs(cW) do
                        local c9 = c_[c8]
                        if c9 == nil then
                            c9 = string.lower(tostring(c8))
                            c_[c8] = c9
                        end
                        if string.find(c9, c6, 1, true) then
                            table.insert(cM, c8)
                        end
                    end
                end
                local c7 = #cM
                cK.Visible = c7 == 0
                cK.Position = UDim2.fromOffset(0, c1 + 4)
                cG.Position = UDim2.fromOffset(0, c1)
                cG.Size = UDim2.new(1, 0, 1, -c1)
                cG.CanvasSize = UDim2.fromOffset(0, math.max(c7 * cZ - 2, 0) + 8)
                cG.CanvasPosition = Vector2.zero
                cF.Size = UDim2.fromOffset(c3, c1 + math.clamp(c7, 1, c4) * cZ + 6)
                for c8, c9 in ipairs(cL) do
                    c9.Option = nil
                end
                cP()
            end
            cN()
            cF.Parent = bV:_popupHost(cd)
            cH = cT
            cF.Visible = true
            bV._closePopup = cQ
            cR()
            if c0 and not IsTouch then
                task.defer(function()
                    if cF.Visible and cH == cT then
                        cI:CaptureFocus()
                    end
                end)
            end
        end
        local function cT(cU)
            local cV = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, -6, 1, -6),
                BackgroundColor3 = Theme.Surface,
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                Parent = cU,
            })
            cV:SetAttribute("NoDrag", true)
            AddCorner(cV, UDim.new(0, 4))
            return cV, AddStroke(cV)
        end
        local function cU(cV, cW, cX)
            local cY = cE(cW)
            if cY == "toggle" then
                local cZ = cx(cW)
                local c_ = cZ == Enum.TextXAlignment.Right and 1 or (cZ == Enum.TextXAlignment.Center and 0.5 or 0)
                local c0 = Create("TextButton", {
                    AnchorPoint = Vector2.new(c_, 0.5),
                    Position = UDim2.new(c_, c_ == 1 and -6 or 0, 0.5, 0),
                    Size = UDim2.fromOffset(28, 16),
                    BackgroundColor3 = Theme.Surface3,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    Parent = cX,
                })
                c0:SetAttribute("NoDrag", true)
                AddCorner(c0, UDim.new(1, 0))
                local c1 = Create("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 2, 0.5, 0),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundColor3 = Color3.new(1, 1, 1),
                    BorderSizePixel = 0,
                    Parent = c0,
                })
                AddCorner(c1, UDim.new(1, 0))
                c0.MouseButton1Click:Connect(function()
                    local c2 = cV.Data
                    if c2 then
                        cD(c2, cW, cz(c2, cW) ~= true)
                        co:_edited()
                    end
                end)
                return { Kind = "Toggle", Switch = c0, Knob = c1 }
            elseif cY == "dropdown" then
                local cZ = cT(cX)
                local c_ = Create(
                    "TextButton",
                    {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        AutoButtonColor = false,
                        Text = "",
                        Parent = cZ,
                    }
                )
                local c0 = CreateLabel({
                    Position = UDim2.fromOffset(6, 0),
                    Size = UDim2.new(1, -24, 1, 0),
                    TextSize = b0 - 1,
                    FontFace = Fonts.Regular,
                    Parent = c_,
                })
                local c1 = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -5, 0.5, 0),
                    Size = UDim2.fromOffset(10, 10),
                    BackgroundTransparency = 1,
                    ImageColor3 = Theme.Muted,
                    ScaleType = Enum.ScaleType.Fit,
                    Parent = c_,
                })
                applyIcon(c1, "chevron-down")
                c_.MouseButton1Click:Connect(function()
                    if cV.Data then
                        if cH == cZ and cF and cF.Visible then
                            cQ()
                        else
                            cS(cZ, cV.Data, cW)
                        end
                    end
                end)
                return { Kind = "Dropdown", Label = c0 }
            end
            local cZ = cY == "number"
            local c_, c0 = cT(cX)
            local c1 = Create("TextBox", {
                Position = UDim2.fromOffset(6, 0),
                Size = UDim2.new(1, -12, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                PlaceholderText = cW.Placeholder or "",
                PlaceholderColor3 = Theme.Muted,
                TextColor3 = Theme.Text,
                TextSize = b0 - 1,
                FontFace = Fonts.Regular,
                TextXAlignment = cx(cW),
                TextTruncate = Enum.TextTruncate.AtEnd,
                ClearTextOnFocus = false,
                Parent = c_,
            })
            local c2 = nil
            c1.Focused:Connect(function()
                tween(c0, { Color = Theme.Accent }, 0.15)
                c2 = cV.Data
                if c2 then
                    local c3 = cz(c2, cW)
                    c1.Text = c3 == nil and "" or tostring(c3)
                end
            end)
            c1.FocusLost:Connect(function()
                tween(c0, { Color = Theme.Stroke }, 0.2)
                local c3 = c2
                c2 = nil
                if not c3 then
                    return
                end
                local c4 = c1.Text
                if cZ then
                    c4 = Library._parseAmount(c4)
                    if c4 == nil then
                        co:_redraw()
                        return
                    end
                    if cW.Integer then
                        c4 = math.floor(c4 + 0.5)
                    end
                    c4 = math.clamp(c4, tonumber(cW.Min) or -math.huge, tonumber(cW.Max) or math.huge)
                end
                if c4 ~= cz(c3, cW) then
                    cD(c3, cW, c4)
                    co:_edited()
                else
                    co:_redraw()
                end
            end)
            return { Kind = "Input", Input = c1, Numeric = cZ }
        end
        local function cV(cW, cX)
            local cY = Create("ImageButton", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Muted,
                ScaleType = Enum.ScaleType.Fit,
                Parent = cX,
            })
            cY:SetAttribute("NoDrag", true)
            applyIcon(cY, "x")
            cY.MouseEnter:Connect(function()
                tween(cY, { ImageColor3 = Theme.Error }, 0.12)
            end)
            cY.MouseLeave:Connect(function()
                tween(cY, { ImageColor3 = Theme.Muted }, 0.2)
            end)
            cY.MouseButton1Click:Connect(function()
                local cZ = cW.Index
                if cZ and cW.Data and co.Rows[cZ] == cW.Data then
                    table.remove(co.Rows, cZ)
                    co:_edited()
                end
            end)
            return { Kind = "Remove" }
        end
        local function cW(cX, cY, cZ, c_)
            if cX.Kind == "Toggle" then
                local c0 = cY == true
                tween(cX.Switch, { BackgroundColor3 = c0 and Theme.Accent or Theme.Surface3 }, 0.15)
                tween(
                    cX.Knob,
                    { Position = c0 and UDim2.new(1, -14, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) },
                    0.15,
                    Enum.EasingStyle.Quint
                )
            elseif cX.Kind == "Dropdown" then
                cX.Label.Text = cY == nil and (cZ.Placeholder or "Select") or tostring(cY)
                cX.Label.TextColor3 = cY == nil and Theme.Muted or Theme.Text
            elseif cX.Kind == "Input" and not cX.Input:IsFocused() then
                if cY == nil then
                    cX.Input.Text = ""
                else
                    cX.Input.Text = cX.Numeric and cA(cY, cZ, c_) or tostring(cY)
                end
            end
        end
        local function cX()
            local cY = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, bY),
                BackgroundColor3 = Theme.Surface3,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Text = "",
                Parent = cl,
            })
            local cZ = Create("Frame", {
                Position = UDim2.new(0, 3, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(0, 2, 1, -10),
                BackgroundColor3 = Theme.Accent,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = cY,
            })
            AddCorner(cZ, UDim.new(1, 0))
            local c_ = Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = cY })
            AddPadding(c_, 10, 10)
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = c_,
            })
            local c0 = { Frame = cY, Marker = cZ, Cells = {}, Hover = false }
            for c1, c2 in ipairs(cq) do
                local c3 = Create("Frame", {
                    Size = UDim2.new(c2.UDim.Scale, c2.UDim.Offset, 1, 0),
                    BackgroundTransparency = 1,
                    LayoutOrder = c1,
                    Parent = c_,
                })
                local c4 = CreateLabel({
                    Size = UDim2.new(1, -6, 1, 0),
                    TextSize = b0,
                    FontFace = c2.Rank and Fonts.Bold or Fonts.Regular,
                    TextColor3 = Theme.Text,
                    TextXAlignment = cx(c2),
                    RichText = not c2.Rank,
                    Parent = c3,
                })
                local c5
                if c2.Rank then
                    c4.Size = UDim2.fromScale(1, 1)
                    c4.TextXAlignment = Enum.TextXAlignment.Center
                    c5 = Create("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.fromOffset(bY - 8, bY - 8),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ZIndex = 0,
                        Parent = c3,
                    })
                    AddCorner(c5, UDim.new(1, 0))
                end
                local c6
                if c2.Remove then
                    c4.Visible = false
                    c6 = cV(c0, c3)
                elseif b9 and c2.Type ~= nil then
                    c4.Visible = false
                    c6 = cU(c0, c2, c3)
                end
                c0.Cells[c1] = { Label = c4, Badge = c5, Editor = c6 }
            end
            local c1 = setupDragging(cY, function()
                return cl
            end)
            cY.MouseEnter:Connect(function()
                c0.Hover = true
                tween(cY, { BackgroundTransparency = 0.35 }, 0.1)
            end)
            cY.MouseLeave:Connect(function()
                c0.Hover = false
                tween(
                    cY,
                    {
                        BackgroundColor3 = c0.Highlighted and Theme.Accent or Theme.Surface3,
                        BackgroundTransparency = c0.Rest or 1,
                    },
                    0.2
                )
            end)
            cY.MouseButton1Click:Connect(function()
                if c0.Data and c1() then
                    wrapCallback(bU.Callback, c0.Data, c0.Index)
                end
            end)
            return c0
        end
        local function cY(cZ)
            local c_ = cp or #co.Rows
            local c0 = math.clamp(c_, 1, bZ)
            local c1 = b_ + c0 * bY
            local c2 = b7 + c1 + cc + b8
            if cv == c2 then
                return
            end
            local c3 = (cZ or cv == nil) and 0 or 0.25
            cv = c2
            tween(cj, { Size = UDim2.new(1, -b1 * 2, 0, c1) }, c3, Enum.EasingStyle.Quint)
            tween(cd, { Size = UDim2.new(1, 0, 0, c2) }, c3, Enum.EasingStyle.Quint)
        end
        local function cZ()
            local c_ = cC()
            for c0, c1 in ipairs(c_) do
                local c2 = cs[c0]
                if not c2 then
                    c2 = cX()
                    cs[c0] = c2
                end
                local c3 = c1.Row
                c2.Data = c3
                c2.Index = c1.Index
                c2.Frame.LayoutOrder = c0
                c2.Frame.Visible = true
                local c4 = c3.Highlight == true
                if not c4 and type(bU.Highlight) == "function" then
                    local c5, c6 = pcall(bU.Highlight, c3, c1.Index)
                    c4 = c5 and c6 == true
                end
                c2.Highlighted = c4
                c2.Rest = c4 and 0.86 or (c0 % 2 == 0 and 0.78 or 1)
                if not c2.Hover then
                    c2.Frame.BackgroundColor3 = c4 and Theme.Accent or Theme.Surface3
                    c2.Frame.BackgroundTransparency = c2.Rest
                    aa(c2.Frame, { BackgroundColor3 = c2.Frame.BackgroundColor3 })
                end
                c2.Marker.BackgroundTransparency = c4 and 0 or 1
                for c5, c6 in ipairs(cq) do
                    local c7 = c2.Cells[c5]
                    if c6.Rank then
                        local c8 = cw[c1.Rank]
                        c7.Label.Text = tostring(c1.Rank)
                        c7.Label.TextColor3 = c8 and Color3.fromRGB(28, 22, 18) or Theme.Muted
                        aa(c7.Label, { TextColor3 = c7.Label.TextColor3 })
                        c7.Badge.BackgroundColor3 = c8 or Theme.Surface3
                        c7.Badge.BackgroundTransparency = c8 and 0.05 or 1
                    elseif c6.Remove then
                    else
                        local c8 = cz(c3, c6)
                        c7.Label.Text = Library._rich(cA(c8, c6, c3))
                        local c9 = c6.Color
                        if type(c9) == "function" then
                            local da, db = pcall(c9, c8, c3)
                            c9 = da and db or nil
                        end
                        if type(c3.Colors) == "table" then
                            local da = c3.Colors[c6.Key or c6.Index]
                            if da == nil then
                                da = c3.Colors[c6.Index]
                            end
                            if da ~= nil then
                                c9 = da
                            end
                        end
                        local da = Library._color(c9) or (c4 and Theme.Accent or Theme.Text)
                        c7.Label.TextColor3 = da
                        aa(c7.Label, { TextColor3 = da })
                        if c7.Editor then
                            cW(c7.Editor, c8, c6, c3)
                        end
                    end
                end
            end
            for c0 = #c_ + 1, #cs do
                cs[c0].Frame.Visible = false
                cs[c0].Data = nil
            end
            cp = #c_
            cm.Visible = #c_ == 0
            cm.Text = (#c_ == 0 and cg ~= "" and #co.Rows > 0) and (bU.NoMatchText or "No rows match")
                or (bU.EmptyText or "Nothing here yet")
            if ci then
                ci.Visible = cg ~= ""
                ci.Text = #c_ .. " / " .. #co.Rows
            end
            cY()
        end
        local function c_()
            for c0, c1 in ipairs(cr) do
                c1.Frame:Destroy()
            end
            table.clear(cr)
            for c0, c1 in ipairs(cs) do
                c1.Frame:Destroy()
            end
            table.clear(cs)
            local c0 = ck:FindFirstChild("Cells")
                or Create(
                    "Frame",
                    { Name = "Cells", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = ck }
                )
            if not c0:FindFirstChildOfClass("UIListLayout") then
                AddPadding(c0, 10, 10)
                Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Parent = c0,
                })
            end
            for c1, c2 in ipairs(cq) do
                local c3 = Create("TextButton", {
                    Size = UDim2.new(c2.UDim.Scale, c2.UDim.Offset, 1, 0),
                    BackgroundTransparency = 1,
                    AutoButtonColor = false,
                    Text = "",
                    LayoutOrder = c1,
                    Parent = c0,
                })
                local c4 = c2.Rank and Enum.TextXAlignment.Center or cx(c2)
                local c5 = c4 == Enum.TextXAlignment.Right
                local c6 = CreateLabel({
                    Size = UDim2.new(1, c4 == Enum.TextXAlignment.Center and 0 or -16, 1, 0),
                    Position = UDim2.fromOffset(c5 and 16 or 0, 0),
                    Text = string.upper(c2.Name),
                    TextSize = 11,
                    FontFace = Fonts.Bold,
                    TextColor3 = Theme.Muted,
                    TextXAlignment = c4,
                    Parent = c3,
                })
                local c7 = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.fromOffset(12, 12),
                    BackgroundTransparency = 1,
                    ImageColor3 = Theme.Accent,
                    ScaleType = Enum.ScaleType.Fit,
                    Visible = false,
                    Parent = c3,
                })
                applyIcon(c7, "chevron-down")
                local function c8()
                    local c9 = c6.TextBounds.X
                    if c5 then
                        c7.Position = UDim2.new(1, -(c9 + 15), 0.5, 0)
                    elseif c4 == Enum.TextXAlignment.Center then
                        c7.Position = UDim2.new(0.5, c9 / 2 + 3, 0.5, 0)
                    else
                        local da = c3.AbsoluteSize.X / math.max(bV.Scale.Scale, 0.01)
                        c7.Position = UDim2.new(0, math.clamp(c9 + 4, 0, math.max(da - 12, 0)), 0.5, 0)
                    end
                end
                c6:GetPropertyChangedSignal("TextBounds"):Connect(c8)
                c3:GetPropertyChangedSignal("AbsoluteSize"):Connect(c8)
                task.defer(c8)
                local c9 = c2.Sortable and not c2.Rank
                if c9 then
                    c3.MouseEnter:Connect(function()
                        if ct ~= c2 then
                            tween(c6, { TextColor3 = Theme.Text }, 0.12)
                        end
                    end)
                    c3.MouseLeave:Connect(function()
                        if ct ~= c2 then
                            tween(c6, { TextColor3 = Theme.Muted }, 0.2)
                        end
                    end)
                    c3.MouseButton1Click:Connect(function()
                        if ct ~= c2 then
                            local da = false
                            for db, dc in ipairs(co.Rows) do
                                local dd = cz(dc, c2)
                                if dd ~= nil then
                                    da = tonumber(dd) ~= nil
                                    break
                                end
                            end
                            ct, cu = c2, da
                            c2.FirstDescending = da
                        elseif cu == c2.FirstDescending then
                            cu = not cu
                        else
                            ct = nil
                        end
                        cB()
                        cZ()
                    end)
                end
                table.insert(cr, { Frame = c3, Label = c6, Arrow = c7, Column = c2 })
            end
            cB()
        end
        function co:SetColumns(c0)
            table.clear(cq)
            if bU.Rank then
                table.insert(cq, { Name = "#", Rank = true, Width = IsTouch and 40 or 36, Sortable = false })
            end
            for c1, c2 in ipairs(type(c0) == "table" and c0 or {}) do
                if type(c2) ~= "table" then
                    c2 = { Name = tostring(c2) }
                end
                local c3 = c2.Name or c2.Title or ("Column " .. c1)
                table.insert(cq, {
                    Name = c3,
                    Key = c2.Key or c3,
                    Index = c1,
                    Width = c2.Width,
                    Align = c2.Align,
                    Format = c2.Format,
                    Color = c2.Color,
                    Sortable = c2.Sortable ~= false and bU.Sortable ~= false,
                    Type = c2.Type,
                    Options = c2.Options,
                    Min = c2.Min,
                    Max = c2.Max,
                    Integer = c2.Integer,
                    Default = c2.Default,
                    Placeholder = c2.Placeholder,
                    Searchable = c2.Searchable,
                    SearchAfter = c2.SearchAfter,
                    SearchPlaceholder = c2.SearchPlaceholder,
                    MaxRows = c2.MaxRows,
                })
            end
            if cb then
                table.insert(cq, { Name = "", Remove = true, Width = IsTouch and 30 or 26, Sortable = false })
            end
            cQ()
            ct = nil
            cy()
            c_()
            cZ()
        end
        local function c0(c1)
            if type(c1) == "number" then
                return cq[c1 + (bU.Rank and 1 or 0)]
            end
            for c2, c3 in ipairs(cq) do
                if not c3.Rank and (c3.Key == c1 or c3.Name == c1) then
                    return c3
                end
            end
            return nil
        end
        local function c1()
            if b9 then
                wrapCallback(bU.OnChanged, co.Rows)
            end
        end
        function co:_edited()
            cZ()
            c1()
        end
        function co:_redraw()
            cZ()
        end
        function co:_saveValue()
            local c2 = {}
            for c3, c4 in ipairs(co.Rows) do
                c2[c3] = table.clone(c4)
            end
            return c2
        end
        function co:SetRows(c2, c3)
            co.Rows = {}
            for c4, c5 in ipairs(type(c2) == "table" and c2 or {}) do
                c5 = type(c5) == "table" and c5 or { c5 }
                co.Rows[c4] = b9 and table.clone(c5) or c5
            end
            cZ()
            if not c3 then
                c1()
            end
        end
        co.Set = co.SetRows
        function co:GetRows()
            return co.Rows
        end
        co.Get = co.GetRows
        function co:AddRow(c2, c3)
            c2 = type(c2) == "table" and c2 or { c2 }
            if tonumber(c3) then
                table.insert(co.Rows, math.clamp(math.floor(c3), 1, #co.Rows + 1), c2)
            else
                table.insert(co.Rows, c2)
            end
            cZ()
            return #co.Rows
        end
        function co:UpdateRow(c2, c3)
            if not co.Rows[c2] then
                return false
            end
            co.Rows[c2] = type(c3) == "table" and c3 or { c3 }
            cZ()
            for c4, c5 in ipairs(cs) do
                if c5.Index == c2 and c5.Frame.Visible then
                    local c6 = c5.Highlighted and Theme.Accent or Theme.Surface3
                    tween(c5.Frame, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.7 }, 0.08)
                    task.delay(0.1, function()
                        if not c5.Hover then
                            tween(c5.Frame, { BackgroundColor3 = c6, BackgroundTransparency = c5.Rest }, 0.5)
                        end
                    end)
                    break
                end
            end
            return true
        end
        function co:RemoveRow(c2)
            if not co.Rows[c2] then
                return false
            end
            table.remove(co.Rows, c2)
            cZ()
            return true
        end
        function co:Clear()
            co:SetRows({})
        end
        function co:Sort(c2, c3)
            ct = c2 ~= nil and c0(c2) or nil
            cu = c3 == true
            if ct then
                ct.FirstDescending = cu
            end
            cB()
            cZ()
        end
        function co:SetTitle(c2)
            if cf then
                cf.Text = tostring(c2)
            end
        end
        function co:SetMaxRows(c2)
            bZ = math.max(math.floor(tonumber(c2) or bZ), 1)
            cY()
        end
        co:SetColumns(bU.Columns or {})
        co:SetRows(bU.Rows or {}, true)
        function co:NewRow()
            if type(bU.NewRow) == "function" then
                local c2, c3 = pcall(bU.NewRow)
                if c2 and type(c3) == "table" then
                    return c3
                end
            elseif type(bU.NewRow) == "table" then
                return table.clone(bU.NewRow)
            end
            local c2 = {}
            for c3, c4 in ipairs(cq) do
                if not c4.Rank and not c4.Remove then
                    local c5 = c4.Default
                    if c5 == nil then
                        local c6 = cE(c4)
                        if c6 == "toggle" then
                            c5 = false
                        elseif c6 == "number" then
                            c5 = tonumber(c4.Min) or 0
                        elseif c6 == "dropdown" then
                            c5 = type(c4.Options) == "table" and c4.Options[1] or nil
                        else
                            c5 = ""
                        end
                    end
                    c2[c4.Key] = c5
                end
            end
            return c2
        end
        if cn then
            cn.MouseButton1Click:Connect(function()
                if ch then
                    ch.Text = ""
                end
                table.insert(co.Rows, co:NewRow())
                co:_edited()
                task.defer(function()
                    cl.CanvasPosition = Vector2.new(0, 1e7)
                end)
            end)
        end
        if bU.SortBy ~= nil then
            co:Sort(bU.SortBy, bU.SortDescending ~= false)
        end
        cY(true)
        if ch then
            ch:GetPropertyChangedSignal("Text"):Connect(function()
                local c2 = string.lower(bM(ch.Text))
                if c2 ~= cg then
                    cg = c2
                    cl.CanvasPosition = Vector2.zero
                    cZ()
                end
            end)
        end
        function co:SetSearch(c2)
            if ch then
                ch.Text = tostring(c2 or "")
            end
        end
        ag(cj, cZ)
        return registerElement(self, bU, co, cd, "Table")
    end
    function ElementBase:Log(bU)
        bU = resolveOptions(bU, { Title = "Name", Description = "Desc", Max = "MaxEntries", Limit = "MaxEntries" })
        local bV = getCardMetrics(self)
        local bW = bV.Compact
        local bX = bW and 14 or 8
        local bY = type(bU.Name) == "string" and bU.Name ~= ""
        local bZ = bW and 4 or 10
        local b_ = IsTouch and 22 or 20
        local b0 = bW and 12 or 13
        local b1 = math.max(math.floor(tonumber(bU.MaxRows or bU.Lines) or 6), 1)
        local b2 = math.max(math.floor(tonumber(bU.MaxEntries) or 100), 1)
        local b3 = bY and (bZ + (bU.Desc and 38 or 22)) or (bW and 4 or bX)
        local b4 = bW and 6 or bX
        local b5 = b1 * b_ + 8
        local b6 = bU.Timestamps ~= false
        local b7, b8 = aO(self, "Frame", b3 + b5 + b4, bU)
        aG(b7, b8)
        local b9
        if bY then
            b9 = CreateLabel({
                Position = UDim2.fromOffset(14, bZ),
                Size = UDim2.new(1, -28, 0, bV.TitleHeight),
                Text = bU.Name,
                TextSize = bV.TextSize,
                Parent = b7,
            })
            if bU.Desc then
                CreateLabel({
                    Position = UDim2.fromOffset(14, bZ + bV.TitleHeight + 1),
                    Size = UDim2.new(1, -28, 0, bV.DescLine),
                    Text = bU.Desc,
                    TextSize = bV.DescSize,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    Parent = b7,
                })
            end
        end
        local ca = Create("Frame", {
            Position = UDim2.fromOffset(bX, b3),
            Size = UDim2.new(1, -bX * 2, 0, b5),
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = b7,
        })
        AddCorner(ca, UDim.new(0, 6))
        AddStroke(ca, Theme.Stroke)
        local cb = Create("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Parent = ca,
        })
        AddPadding(cb, 8, 8, 4, 4)
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = cb })
        local cc = CreateLabel({
            Size = UDim2.fromScale(1, 1),
            Text = bU.EmptyText or "Nothing logged yet",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = ca,
        })
        local cd = { Entries = {} }
        local ce = {}
        local cf = 0
        local function cg(ch)
            local ci = ce[ch]
            if not ci then
                return
            end
            local cj = Library._rich(ch.Text)
            if b6 then
                cj = ('<font color="#%s">%s</font>  %s'):format(
                    Theme.Muted:ToHex(),
                    os.date(bU.TimeFormat or "%H:%M:%S", ch.Time),
                    cj
                )
            end
            ci.Text = cj
            ci.TextColor3 = Library._color(ch.Color) or Theme.Text
        end
        local function ch(ci)
            while #cd.Entries > ci do
                local cj = table.remove(cd.Entries, 1)
                if ce[cj] then
                    ce[cj]:Destroy()
                    ce[cj] = nil
                end
            end
            cc.Visible = #cd.Entries == 0
        end
        local function ci()
            return cb.CanvasPosition.Y >= cb.AbsoluteCanvasSize.Y - cb.AbsoluteWindowSize.Y - 4
        end
        function cd:Push(cj, ck)
            local cl = ci()
            cf += 1
            local cm = { Text = tostring(cj == nil and "" or cj), Color = ck, Time = os.time() }
            table.insert(cd.Entries, cm)
            ce[cm] = CreateLabel({
                Size = UDim2.new(1, 0, 0, b_),
                AutomaticSize = Enum.AutomaticSize.Y,
                TextSize = b0,
                FontFace = Fonts.Regular,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                RichText = true,
                LayoutOrder = cf,
                Parent = cb,
            })
            cg(cm)
            ch(b2)
            if cl then
                task.defer(function()
                    cb.CanvasPosition = Vector2.new(0, 1e7)
                end)
            end
            return cm
        end
        cd.Add = cd.Push
        cd.Log = cd.Push
        function cd:Clear()
            ch(0)
        end
        function cd:Get()
            local cj = {}
            for ck, cl in ipairs(cd.Entries) do
                cj[ck] = { Text = cl.Text, Color = cl.Color, Time = cl.Time }
            end
            return cj
        end
        function cd:SetTitle(cj)
            if b9 then
                b9.Text = tostring(cj)
            end
        end
        function cd:SetMaxEntries(cj)
            b2 = math.max(math.floor(tonumber(cj) or b2), 1)
            ch(b2)
        end
        ag(ca, function()
            for cj, ck in ipairs(cd.Entries) do
                cg(ck)
            end
        end)
        return registerElement(self, bU, cd, b7, "Log")
    end
    ElementBase.CreateLog = ElementBase.Log
    ElementBase.AddLog = ElementBase.Log
    ElementBase.Feed = ElementBase.Log
    ElementBase.CreateFeed = ElementBase.Log
    ElementBase.AddFeed = ElementBase.Log
    ElementBase.CreateImage = ElementBase.Image
    ElementBase.AddImage = ElementBase.Image
    ElementBase.CreateViewport = ElementBase.Viewport
    ElementBase.AddViewport = ElementBase.Viewport
    ElementBase.CreateTable = ElementBase.Table
    ElementBase.AddTable = ElementBase.Table
    ElementBase.CreateLeaderboard = ElementBase.Table
    local function bU(bV)
        if bV.OutFrame then
            bV.OutFrame.Parent = bV.Area
            bV.OutFrame.Visible = false
            bV.OutFrame = nil
        end
        bV.Out.Visible = false
    end
    local function bV(bW)
        if bW.InFrame then
            bW.InFrame.Parent = bW.Area
            bW.InFrame.Position = UDim2.fromOffset(0, 0)
            bW.InFrame = nil
        end
        bW.In.Visible = false
    end
    function ElementBase:_setupSubTabs()
        local bW = self._headerBottom
        local bX = self._page
        local bY = Create("ScrollingFrame", {
            Name = "SubTabs",
            Position = UDim2.fromOffset(24, bW - 4),
            Size = UDim2.new(1, -48, 0, 32),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.X,
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            CanvasSize = UDim2.new(),
            Parent = bX,
        })
        bY:SetAttribute("NoDrag", true)
        local bZ = Create("Frame", {
            Size = UDim2.fromOffset(0, 32),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            Visible = false,
            Parent = bY,
        })
        AddCorner(bZ, UDim.new(0, 8))
        AddStroke(bZ, Theme.Stroke)
        local b_ = Create(
            "Frame",
            {
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                ZIndex = 2,
                Parent = bY,
            }
        )
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 4),
            Parent = b_,
        })
        self.Window:_overflowHint(bX, bY, b_, false, Theme.Background)
        local b0 = bW + 36
        local b1 = Create("Frame", {
            Name = "SubPages",
            Position = UDim2.fromOffset(0, b0),
            Size = UDim2.new(1, 0, 1, -b0),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = bX,
        })
        local b2 = {
            Strip = bY,
            Row = b_,
            Highlight = bZ,
            Area = b1,
            Out = Create(
                "CanvasGroup",
                { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 2, Parent = b1 }
            ),
            In = Create(
                "CanvasGroup",
                { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 3, Parent = b1 }
            ),
            Generation = 0,
        }
        self._sub = b2
        self._subTabs = {}
        self.List.Visible = false
        self:_refreshEmpty()
        b_:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
            if self.CurrentSubTab and not b2.Moving then
                self:_placeSubHighlight(self.CurrentSubTab, true)
            end
        end)
    end
    function ElementBase:_placeSubHighlight(bW, bX)
        local bY = self._sub
        local bZ = self.Window.Scale.Scale
        local b_ = bW._button
        local b0 = b_.AbsoluteSize.X / bZ
        if b0 <= 0 then
            return
        end
        local b1 = (b_.AbsolutePosition.X - bY.Row.AbsolutePosition.X) / bZ
        local b2 = { Position = UDim2.fromOffset(b1, 0), Size = UDim2.fromOffset(b0, 32) }
        if bX or not bY.Highlight.Visible then
            bY.Highlight.Visible = true
            bY.Highlight.Position = b2.Position
            bY.Highlight.Size = b2.Size
        else
            bY.Moving = true
            tween(bY.Highlight, b2, 0.35, Enum.EasingStyle.Quint)
            task.delay(0.36, function()
                bY.Moving = false
            end)
        end
        local b3 = bY.Strip.AbsoluteSize.X / bZ
        local b4 = bY.Strip.CanvasPosition.X
        if b1 < b4 then
            tween(bY.Strip, { CanvasPosition = Vector2.new(math.max(b1 - 8, 0), 0) }, 0.3, Enum.EasingStyle.Quint)
        elseif b1 + b0 > b4 + b3 then
            tween(bY.Strip, { CanvasPosition = Vector2.new(b1 + b0 - b3 + 8, 0) }, 0.3, Enum.EasingStyle.Quint)
        end
    end
    function ElementBase:SubTab(bW, bX)
        if self._groupbox or self._isSubTab then
            return self.Parent:SubTab(bW, bX)
        end
        bW = resolveOptions(bW, { Title = "Name", Description = "Desc" })
        if bX ~= nil and bW.Icon == nil then
            bW.Icon = bX
        end
        if not self._subTabs then
            self:_setupSubTabs()
        end
        local bY = self._sub
        local bZ = #self._subTabs + 1
        local b_ = setmetatable({
            Name = bW.Name or ("Page " .. bZ),
            Window = self.Window,
            Parent = self,
            _order = 0,
            _isSubTab = true,
            _index = bZ,
            _iconName = bW.Icon,
        }, ElementBase)
        local b0 = Create(
            "Frame",
            {
                Name = b_.Name,
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Visible = false,
                Parent = bY.Area,
            }
        )
        b_._frame = b0
        bJ(b_, b0, 0, bW.Icon or self._iconName or "layout-grid", bW.EmptyText or "Nothing here yet")
        local b1 = Create("TextButton", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = bZ,
            Parent = bY.Row,
        })
        AddPadding(b1, 14, 14)
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = b1,
        })
        if bW.Icon then
            local b2 = Create("ImageLabel", {
                Size = UDim2.fromOffset(14, 14),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Muted,
                ScaleType = Enum.ScaleType.Fit,
                LayoutOrder = 1,
                Parent = b1,
            })
            applyIcon(b2, bW.Icon)
            if b2:GetAttribute("CustomIcon") then
                b2.ImageTransparency = 0.4
            end
            b_._iconImage = b2
        end
        b_._label = CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = b_.Name,
            TextSize = 13,
            TextColor3 = Theme.Muted,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = b1,
        })
        b_._button = b1
        b1.MouseEnter:Connect(function()
            if self.CurrentSubTab ~= b_ then
                tween(b_._label, { TextColor3 = Theme.Text }, 0.12)
            end
        end)
        b1.MouseLeave:Connect(function()
            if self.CurrentSubTab ~= b_ then
                tween(b_._label, { TextColor3 = Theme.Muted }, 0.2)
            end
        end)
        b1.MouseButton1Click:Connect(function()
            self:SelectSubTab(b_)
        end)
        table.insert(self._subTabs, b_)
        if bZ == 1 then
            self:SelectSubTab(b_, true)
        end
        return b_
    end
    ElementBase.CreateSubTab = ElementBase.SubTab
    ElementBase.AddSubTab = ElementBase.SubTab
    function ElementBase:SelectSubTab(bW, bX)
        if type(bW) ~= "table" then
            for bY, bZ in ipairs(self._subTabs or {}) do
                if bZ.Name == bW or bY == bW then
                    bW = bZ
                    break
                end
            end
        end
        if type(bW) ~= "table" or not self._sub then
            return
        end
        local bY = self.CurrentSubTab
        if bY == bW then
            return
        end
        self.Window:_resetSearch()
        self.Window:_closePopups()
        self.CurrentSubTab = bW
        local bZ = self._sub
        bU(bZ)
        bV(bZ)
        bZ.Generation += 1
        local b_ = bZ.Generation
        local b0 = bX and 0 or 0.2
        if bY then
            tween(bY._label, { TextColor3 = Theme.Muted }, b0)
            if bY._iconImage then
                ar(bY._iconImage, Theme.Muted, false, b0)
            end
        end
        tween(bW._label, { TextColor3 = Theme.Text }, b0)
        if bW._iconImage then
            ar(bW._iconImage, Theme.Accent, true, b0)
        end
        self:_placeSubHighlight(bW, bX)
        if bX or not bY then
            if bY then
                bY._frame.Visible = false
            end
            bW._frame.Visible = true
            return
        end
        local b1 = bW._index > bY._index and 1 or -1
        bZ.OutFrame = bY._frame
        bY._frame.Parent = bZ.Out
        bZ.Out.GroupTransparency = 0
        bZ.Out.Position = UDim2.fromOffset(0, 0)
        bZ.Out.Visible = true
        tween(bZ.Out, { GroupTransparency = 1, Position = UDim2.fromOffset(-b1 * 28, 0) }, 0.2)
        bZ.InFrame = bW._frame
        bW._frame.Visible = true
        bW._frame.Parent = bZ.In
        bZ.In.GroupTransparency = 1
        bZ.In.Position = UDim2.fromOffset(b1 * 28, 0)
        bZ.In.Visible = true
        tween(bZ.In, { GroupTransparency = 0, Position = UDim2.fromOffset(0, 0) }, 0.34, Enum.EasingStyle.Quint)
        task.delay(0.2, function()
            if bZ.Generation == b_ then
                bU(bZ)
            end
        end)
        task.delay(0.34, function()
            if bZ.Generation == b_ then
                bV(bZ)
            end
        end)
    end
    a2._searchIcons = {
        Tab = "app-window",
        Page = "panels-top-left",
        Groupbox = "layout-grid",
        Button = "mouse-pointer-click",
        ButtonRow = "mouse-pointer-click",
        Toggle = "toggle-right",
        Slider = "sliders-horizontal",
        Dropdown = "list",
        Input = "text-cursor-input",
        Keybind = "keyboard",
        ColorPicker = "palette",
        Stepper = "chevrons-up-down",
        Progress = "activity",
        Status = "activity",
        StatusList = "activity",
        Label = "type",
        Paragraph = "type",
        OrderList = "list-ordered",
    }
    function a2:_searchResults(bW)
        local bX = {}
        local function bY(bZ, b_)
            if type(bZ) ~= "string" or bZ == "" then
                return
            end
            local b0 = string.find(string.lower(bZ), bW, 1, true)
            if not b0 then
                return
            end
            b_.Name = bZ
            b_.At = b0
            b_.Rank = b0 == 1 and 0 or (string.find(string.sub(bZ, b0 - 1, b0 - 1), "[%s%p]") and 1 or 2)
            b_.Order = #bX + 1
            table.insert(bX, b_)
        end
        local function bZ(b_)
            return not b_._destroyed
                and b_._type ~= "Section"
                and b_._type ~= "Divider"
                and (b_._isShown == nil or b_:_isShown())
        end
        for b_, b0 in ipairs(self.Tabs) do
            bY(b0.Name, { Kind = "Tab", Tab = b0, Icon = b0._iconName })
            for b1, b2 in ipairs(b0._subTabs or { b0 }) do
                local b3 = b2._isSubTab and b2 or nil
                local b4 = b0.Name
                if b3 then
                    bY(b3.Name, { Kind = "Page", Tab = b0, Sub = b3, Path = b0.Name })
                    b4 = b0.Name .. "  \u{203a}  " .. b3.Name
                end
                if not b2._noSearch then
                    for b5, b6 in ipairs(b2._items or {}) do
                        if bZ(b6) then
                            bY(b6._searchName, { Kind = b6._type, Tab = b0, Sub = b3, Target = b6, Path = b4 })
                        end
                    end
                    for b5, b6 in ipairs(b2._groupboxes or {}) do
                        if b6._userVisible ~= false then
                            bY(b6.Name, { Kind = "Groupbox", Tab = b0, Sub = b3, Target = b6, Path = b4 })
                            local b7 = b4 .. "  \u{203a}  " .. b6.Name
                            for b8, b9 in ipairs(b6._items) do
                                if bZ(b9) then
                                    bY(
                                        b9._searchName,
                                        { Kind = b9._type, Tab = b0, Sub = b3, Target = b9, Group = b6, Path = b7 }
                                    )
                                end
                            end
                        end
                    end
                end
            end
        end
        table.sort(bX, function(b_, b0)
            if b_.Rank ~= b0.Rank then
                return b_.Rank < b0.Rank
            end
            return b_.Order < b0.Order
        end)
        return bX
    end
    function a2:_flash(bW, bX)
        for bY, bZ in ipairs({ "SearchFlash", "SearchGlow" }) do
            local b_ = bW:FindFirstChild(bZ)
            if b_ then
                b_:Destroy()
            end
        end
        bX = bX or 8
        local bY = Theme.Accent
        local bZ = bY:Lerp(Color3.new(1, 1, 1), 0.65)
        local b_ = Create(
            "Frame",
            { Name = "SearchGlow", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10, Parent = bW }
        )
        AddCorner(b_, UDim.new(0, bX))
        local b0 = Create(
            "UIStroke",
            { Color = bY, Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b_ }
        )
        local b1 = Create("Frame", {
            Name = "SearchFlash",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = bY,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 10,
            Parent = bW,
        })
        AddCorner(b1, UDim.new(0, bX))
        local b2 = Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.7),
                NumberSequenceKeypoint.new(0.4, 0.55),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(0.6, 0.55),
                NumberSequenceKeypoint.new(1, 0.7),
            }),
            Rotation = 18,
            Offset = Vector2.new(-1, 0),
            Parent = b1,
        })
        local b3 = Create("UIStroke", {
            Color = Color3.new(1, 1, 1),
            Thickness = 1.6,
            Transparency = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = b1,
        })
        local b4 = Create("UIGradient", {
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, bY),
                ColorSequenceKeypoint.new(0.5, bZ),
                ColorSequenceKeypoint.new(1, bY),
            }),
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.45),
                NumberSequenceKeypoint.new(0.5, 0),
                NumberSequenceKeypoint.new(1, 0.45),
            }),
            Parent = b3,
        })
        local b5 = pcall(function()
            b0.BorderStrokePosition = Enum.BorderStrokePosition.Inner
            b3.BorderStrokePosition = Enum.BorderStrokePosition.Inner
        end)
        local b6 = b5 and 6 or 3
        if not b5 then
            b_.Position = UDim2.fromOffset(b6 + 1, b6 + 1)
            b_.Size = UDim2.new(1, -(b6 + 1) * 2, 1, -(b6 + 1) * 2)
            b1.Position = UDim2.fromOffset(2, 2)
            b1.Size = UDim2.new(1, -4, 1, -4)
        end
        local b7
        if not bW:FindFirstChildOfClass("UIScale") then
            b7 = Create("UIScale", { Scale = 0.975, Parent = bW })
            tween(b7, { Scale = 1 }, 0.4, Enum.EasingStyle.Quint)
        end
        tween(b1, { BackgroundTransparency = 0.8 }, 0.2, Enum.EasingStyle.Quad)
        tween(b3, { Transparency = 0 }, 0.2, Enum.EasingStyle.Quad)
        tween(b0, { Thickness = b6, Transparency = 0.72 }, 0.35, Enum.EasingStyle.Quint)
        tween(b2, { Offset = Vector2.new(1, 0) }, 0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
        tween(b4, { Rotation = 540 }, 2.2, Enum.EasingStyle.Quad)
        task.spawn(function()
            task.wait(0.75)
            tween(b1, { BackgroundTransparency = 0.9 }, 0.35, Enum.EasingStyle.Sine)
            tween(b0, { Thickness = b6 / 2, Transparency = 0.85 }, 0.35, Enum.EasingStyle.Sine)
            task.wait(0.35)
            tween(b1, { BackgroundTransparency = 0.84 }, 0.3, Enum.EasingStyle.Sine)
            tween(b0, { Thickness = b6 * 0.85, Transparency = 0.76 }, 0.3, Enum.EasingStyle.Sine)
            task.wait(0.4)
            tween(b1, { BackgroundTransparency = 1 }, 0.55, Enum.EasingStyle.Quad)
            tween(b3, { Transparency = 1 }, 0.65, Enum.EasingStyle.Quad)
            tween(b0, { Thickness = b6, Transparency = 1 }, 0.65, Enum.EasingStyle.Quad)
            task.wait(0.7)
            b1:Destroy()
            b_:Destroy()
            if b7 then
                b7:Destroy()
            end
        end)
    end
    function a2:_revealResult(bW)
        local bX, bY, bZ, b_ = bW.Tab, bW.Sub, bW.Target, bW.Group
        if self.CurrentTab ~= bX then
            self:SelectTab(bX)
        end
        if bY then
            bX:SelectSubTab(bY)
        end
        if not bZ then
            local b0 = bY and bY._button or bX._button
            task.delay(0.1, function()
                if b0.Parent then
                    self:_flash(b0, bY and 8 or 10)
                end
            end)
            return
        end
        local b0 = b_ ~= nil and b_:IsCollapsed()
        if b0 then
            b_:Expand()
        end
        local b1 = (bY or bX).List
        task.spawn(function()
            task.wait()
            task.wait()
            if b0 then
                task.wait(0.3)
            end
            local b2 = bZ._frame
            if self._destroyed or bZ._destroyed or not b2 or not b2.Parent or not b1 then
                return
            end
            local b3 = self.Scale.Scale
            local b4 = (b2.AbsolutePosition.Y - b1.AbsolutePosition.Y) / b3 + b1.CanvasPosition.Y
            local b5 = b2.AbsoluteSize.Y / b3
            local b6 = b1.AbsoluteWindowSize.Y / b3
            local b7 = math.max(b1.AbsoluteCanvasSize.Y / b3 - b6, 0)
            local b8 = math.clamp(b4 + b5 / 2 - b6 / 2, 0, b7)
            if math.abs(b8 - b1.CanvasPosition.Y) > 2 then
                tween(b1, { CanvasPosition = Vector2.new(0, b8) }, 0.45, Enum.EasingStyle.Quint)
                task.wait(0.25)
            end
            if b2.Parent then
                self:_flash(b2, bZ._groupbox and 10 or 8)
            end
        end)
    end
    function a2:_resetSearch()
        if self.SearchBox and self.SearchBox.Text ~= "" then
            self.SearchBox.Text = ""
        end
    end
    function a2:_fitTitle(bW)
        local bX = self.SearchBox and (self._searchWidth or N) + 72 or 56
        local bY = bW._titleX + bX
        bW._title.Size = UDim2.new(1, -bY, 0, 24)
        if bW._desc then
            bW._desc.Size = UDim2.new(1, -bY, 0, 16)
        end
    end
    function a2:_buildSearch(bW)
        local bX = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -56, 0, 14),
            Size = UDim2.fromOffset(N, 34),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 5,
            Parent = bW,
        })
        bX:SetAttribute("NoDrag", true)
        local bY = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -2),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            Parent = bX,
        })
        local bZ = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -1),
            Size = UDim2.new(0, 0, 0, 2),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = bX,
        })
        AddCorner(bZ, UDim.new(1, 0))
        local b_, b0 = aB(bX, "search", Theme.Muted, UDim2.new(0, 2, 0.5, -1))
        b0.Parent.Size = UDim2.fromOffset(15, 15)
        local b1 = Create("TextBox", {
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -28, 1, -2),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = "Search",
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            Parent = bX,
        })
        bX.MouseEnter:Connect(function()
            if not b1:IsFocused() then
                tween(bY, { BackgroundColor3 = Theme.StrokeHover }, 0.15)
            end
        end)
        bX.MouseLeave:Connect(function()
            tween(bY, { BackgroundColor3 = Theme.Stroke }, 0.25)
        end)
        self.SearchBox = b1
        local b2 = IsTouch and 40 or 34
        local b3 = 8
        local b4 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Size = UDim2.fromOffset(300, 0),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 45,
            Parent = self.Body,
        })
        b4:SetAttribute("NoDrag", true)
        local b5 = Create("ImageLabel", {
            Position = UDim2.fromOffset(-18, -12),
            Size = UDim2.new(1, 36, 1, 36),
            BackgroundTransparency = 1,
            Image = Assets.Shadow,
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            Parent = b4,
        })
        local b6 = Create(
            "Frame",
            {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = Theme.Background,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = b4,
            }
        )
        AddCorner(b6, UDim.new(0, 10))
        local b7 = AddStroke(b6, Theme.Stroke, 1)
        CreateFrame(b6)
        local b8 = Create("ScrollingFrame", {
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.new(1, -12, 1, -12),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = IsTouch and 4 or 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(),
            Parent = b6,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = b8 })
        local b9 = CreateLabel({
            Size = UDim2.new(1, 0, 0, b2),
            Text = "No results",
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            LayoutOrder = 0,
            Visible = false,
            Parent = b8,
        })
        local ca = {}
        local cb = {}
        local cc = 1
        local cd = false
        local ce = 0
        local cf = Vector2.new(300, 0)
        local cg = nil
        local ch
        local function ci()
            local cj = self.Scale.Scale
            local ck = self.Body.AbsolutePosition
            local cl = self.Body.AbsoluteSize.X / cj
            local cm = (bX.AbsolutePosition.X + bX.AbsoluteSize.X - ck.X) / cj
            local cn = (bX.AbsolutePosition.Y + bX.AbsoluteSize.Y - ck.Y) / cj + 6
            cm = math.clamp(cm, cf.X + 8, math.max(cl - 8, cf.X + 8))
            b4.Position = UDim2.fromOffset(cm, cn)
        end
        local function cj()
            local ck = self.Scale.Scale
            local cl = self.Body.AbsoluteSize / ck
            local cm = (bX.AbsolutePosition.Y + bX.AbsoluteSize.Y - self.Body.AbsolutePosition.Y) / ck + 6
            local cn = math.max(#ca, 1)
            local co = math.min(cn, b3) * (b2 + 2) - 2 + 12
            co = math.max(math.min(co, cl.Y - cm - 12), b2 + 12)
            local cp = math.min(math.max(bX.AbsoluteSize.X / ck, 300), math.max(cl.X - 16, 160))
            cf = Vector2.new(cp, co)
        end
        local function ck()
            for cl, cm in ipairs(ca) do
                local cn = cl == cc
                tween(cm.Button, { BackgroundTransparency = cn and 0.35 or 1 }, 0.12)
                ar(cm.Icon, cn and Theme.Accent or Theme.Muted, cn, 0.12)
            end
        end
        local function cl()
            local cm = (cc - 1) * (b2 + 2)
            local cn = b8.AbsoluteWindowSize.Y / self.Scale.Scale
            local co = b8.CanvasPosition.Y
            if cm < co then
                co = cm
            elseif cm + b2 > co + cn then
                co = cm + b2 - cn
            else
                return
            end
            b8.CanvasPosition = Vector2.new(0, math.max(co, 0))
        end
        local function cm(cn)
            if cn == cd then
                return
            end
            cd = cn
            ce += 1
            local co = ce
            if cn then
                if self._closePopup and self._closePopup ~= ch then
                    self._closePopup()
                end
                self._closePopup = ch
                ci()
                b4.Size = UDim2.fromOffset(cf.X, 0)
                b4.Visible = true
                tween(b4, { Size = UDim2.fromOffset(cf.X, cf.Y) }, 0.26, Enum.EasingStyle.Quint)
                tween(b7, { Transparency = 0 }, 0.12)
                tween(b5, { ImageTransparency = 0.55 }, 0.26)
                if not cg then
                    cg = self:_listen("Render", ci)
                end
            else
                if self._closePopup == ch then
                    self._closePopup = nil
                end
                tween(b4, { Size = UDim2.fromOffset(cf.X, 0) }, 0.18, Enum.EasingStyle.Quint)
                tween(b5, { ImageTransparency = 1 }, 0.14)
                task.delay(0.19, function()
                    if ce == co and not cd then
                        b4.Visible = false
                        b7.Transparency = 1
                        if cg then
                            cg()
                            cg = nil
                        end
                    end
                end)
            end
        end
        ch = function()
            cm(false)
        end
        local function cn(co)
            if not co then
                return
            end
            cm(false)
            b1.Text = ""
            if b1:IsFocused() then
                b1:ReleaseFocus()
            end
            self:_revealResult(co)
        end
        local function co(cp)
            return (string.gsub(string.gsub(string.gsub(cp, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"))
        end
        local function cp(cq)
            for cr, cs in ipairs(ca) do
                cs.Button:Destroy()
            end
            table.clear(ca)
            cb = self:_searchResults(cq)
            cc = 1
            local cr = bc(Theme.Accent)
            for cs, ct in ipairs(cb) do
                if cs > 50 then
                    break
                end
                local cu = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, b2),
                    BackgroundColor3 = Theme.Surface3,
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = cs,
                    Parent = b8,
                })
                AddCorner(cu, UDim.new(0, 7))
                local cv = Create("Frame", {
                    Position = UDim2.fromOffset(10, 0),
                    Size = UDim2.new(1, -20, 1, 0),
                    BackgroundTransparency = 1,
                    ClipsDescendants = true,
                    Parent = cu,
                })
                Create("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 5),
                    Parent = cv,
                })
                local cw = 0
                local cx = nil
                local function cy(cz)
                    if not cz then
                        return
                    end
                    cw += 1
                    local cA = Create("ImageLabel", {
                        Size = UDim2.fromOffset(14, 14),
                        BackgroundTransparency = 1,
                        ImageColor3 = Theme.Muted,
                        ScaleType = Enum.ScaleType.Fit,
                        LayoutOrder = cw,
                        Parent = cv,
                    })
                    applyIcon(cA, cz)
                    cx = cx or cA
                end
                local function cz(cA, cB, cC)
                    cw += 1
                    return CreateLabel({
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        Text = cA,
                        RichText = cC == true,
                        TextSize = 13,
                        FontFace = cB and Fonts.Medium or Fonts.Regular,
                        TextColor3 = cB or Theme.Muted,
                        TextTruncate = Enum.TextTruncate.None,
                        LayoutOrder = cw,
                        Parent = cv,
                    })
                end
                local function cA()
                    cz(">")
                end
                local cB, cC, cD = ct.Tab, ct.Sub, ct.Group
                local cE = ct.Kind == "Tab"
                local cF = ct.Kind == "Page"
                local cG = ct.Kind == "Groupbox"
                cy(cB._iconName or "layout-grid")
                if not cE then
                    cz(cB.Name)
                    if cC then
                        cA()
                        cy(cC._iconName or "layers")
                        if not cF then
                            cz(cC.Name)
                        end
                    end
                    if cD and not cG then
                        cA()
                        cz(cD.Name)
                    end
                    if not cF then
                        cA()
                    end
                end
                local cH = ct.Name
                local cI = ct.At + #cq
                local cJ = co(string.sub(cH, 1, ct.At - 1))
                    .. "<b>"
                    .. co(string.sub(cH, ct.At, cI - 1))
                    .. "</b>"
                    .. co(string.sub(cH, cI))
                cz(cJ, Theme.Accent, true)
                local cK = cx
                local cL = setupDragging(cu, function()
                    return b8
                end)
                cu.MouseEnter:Connect(function()
                    if not isLastInputTouch() then
                        cc = cs
                        ck()
                    end
                end)
                cu.MouseButton1Click:Connect(function()
                    if cL() then
                        cn(ct)
                    end
                end)
                table.insert(ca, { Button = cu, Icon = cK })
            end
            b9.Visible = #ca == 0
            b8.CanvasSize = UDim2.fromOffset(0, math.max(#ca, 1) * (b2 + 2) - 2)
            b8.CanvasPosition = Vector2.zero
            ck()
            cj()
            if cd then
                ci()
                tween(b4, { Size = UDim2.fromOffset(cf.X, cf.Y) }, 0.2, Enum.EasingStyle.Quint)
            end
        end
        local function cq()
            local cr = string.match(string.lower(b1.Text), "^%s*(.-)%s*$")
            if cr == "" then
                cm(false)
                return
            end
            cp(cr)
            cm(true)
        end
        b1.Focused:Connect(function()
            tween(bZ, { Size = UDim2.new(1, 0, 0, 2) }, 0.35, Enum.EasingStyle.Quint)
            tween(b0, { ImageColor3 = Theme.Accent }, 0.15)
            if b1.Text ~= "" then
                cq()
            end
        end)
        b1.FocusLost:Connect(function(cr)
            tween(bZ, { Size = UDim2.new(0, 0, 0, 2) }, 0.3, Enum.EasingStyle.Quint)
            tween(b0, { ImageColor3 = Theme.Muted }, 0.2)
            if cr and cd then
                cn(cb[cc])
            end
        end)
        b1:GetPropertyChangedSignal("Text"):Connect(cq)
        self:_listen("Began", function(cr)
            if not cd then
                return
            end
            if cr.KeyCode == Enum.KeyCode.Up or cr.KeyCode == Enum.KeyCode.Down then
                if #ca > 0 then
                    local cs = cr.KeyCode == Enum.KeyCode.Up and -1 or 1
                    cc = math.clamp(cc + cs, 1, #ca)
                    ck()
                    cl()
                end
            elseif cr.KeyCode == Enum.KeyCode.Escape then
                cm(false)
            elseif isMouseButton(cr) then
                local cs = getMousePosition()
                if not getAbsoluteBounds(cs, b4) and not getAbsoluteBounds(cs, bX) then
                    cm(false)
                end
            end
        end)
        local function cr()
            local cs = bW.AbsoluteSize.X / self.Scale.Scale
            local ct = math.clamp(math.floor(cs * 0.32), 110, N)
            bX.Size = UDim2.fromOffset(ct, 34)
            if ct ~= self._searchWidth then
                self._searchWidth = ct
                for cu, cv in ipairs(self.Tabs) do
                    self:_fitTitle(cv)
                end
            end
        end
        bW:GetPropertyChangedSignal("AbsoluteSize"):Connect(cr)
        task.defer(cr)
    end
    function a2:_trackName(bW, bX)
        table.insert(self._identity.Names, { Label = bW, Kind = bX })
        self:_renderIdentity()
    end
    function a2:_trackAvatar(bW, bX)
        table.insert(self._identity.Avatars, { Image = bW, Placeholder = bX })
        self:_renderIdentity(true)
    end
    function a2:_renderIdentity(bW)
        local identity = self._identity or { Names = {}, Avatars = {} }
        local playerName = (LocalPlayer and LocalPlayer.Name) or "Player"
        local displayName = (LocalPlayer and LocalPlayer.DisplayName) or playerName
        for _, entry in ipairs(identity.Names or {}) do
            if entry.Label and entry.Label.Parent then
                if entry.Kind == "User" then
                    entry.Label.Text = self._hideName and "@hidden" or ("@" .. playerName)
                else
                    entry.Label.Text = self._hideName and "Hidden" or displayName
                end
            end
        end
        local duration = bW and 0 or 0.2
        for _, entry in ipairs(identity.Avatars or {}) do
            if entry.Image and entry.Image.Parent then
                tween(entry.Image, { ImageTransparency = self._hideAvatar and 1 or 0 }, duration)
            end
            if entry.Placeholder and entry.Placeholder.Parent then
                tween(entry.Placeholder, { ImageTransparency = self._hideAvatar and 0.2 or 1 }, duration)
            end
        end
    end
    function a2:SetHideName(bW)
        self._hideName = bW == true
        self:_renderIdentity()
    end
    function a2:SetHideAvatar(bW)
        self._hideAvatar = bW == true
        self:_renderIdentity()
    end
    local function bW(bX, bY, bZ, b_, b0, b1)
        local b2 = Create("Frame", { BackgroundColor3 = Theme.Surface3, BorderSizePixel = 0, Parent = bY })
        for b3, b4 in pairs(bZ) do
            b2[b3] = b4
        end
        AddCorner(b2, UDim.new(1, 0))
        AddStroke(b2, b_ or Theme.Stroke, b0 or 0, b1 or 1)
        local b3 = Create("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150",
            Parent = b2,
        })
        AddCorner(b3, UDim.new(1, 0))
        local b4 = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(0.45, 0.45),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = b2,
        })
        applyIcon(b4, "user")
        bX:_trackAvatar(b3, b4)
        return b2
    end
    function a2:_buildProfile(bX)
        Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -M),
            Size = UDim2.new(1, -20, 0, 1),
            BackgroundColor3 = Theme.Stroke,
            BorderSizePixel = 0,
            Parent = bX,
        })
        local bY = Create("TextButton", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -8),
            Size = UDim2.new(1, -16, 0, M - 16),
            BackgroundColor3 = Theme.Surface2,
            BackgroundTransparency = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = bX,
        })
        AddCorner(bY, UDim.new(0, 8))
        local bZ = AddStroke(bY, Theme.Stroke, 0)
        local b_ = bW(
            self,
            bY,
            { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(32, 32) }
        )
        local b0 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, 1, 1, 1),
            Size = UDim2.fromOffset(9, 9),
            BackgroundColor3 = Theme.Success,
            BorderSizePixel = 0,
            ZIndex = 2,
            Parent = b_,
        })
        AddCorner(b0, UDim.new(1, 0))
        AddStroke(b0, Theme.Surface2, 0, 2)
        local b1 = CreateLabel({
            Position = UDim2.new(0, 48, 0.5, -15),
            Size = UDim2.new(1, -74, 0, 15),
            TextSize = 12,
            FontFace = Fonts.Bold,
            Parent = bY,
        })
        self:_trackName(b1, "Display")
        local b2 = CreateLabel({
            Position = UDim2.new(0, 48, 0.5, 1),
            Size = UDim2.new(1, -74, 0, 13),
            Text = "\u{2026}",
            TextSize = 11,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = bY,
        })
        local b3 = Create("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            Parent = bY,
        })
        applyIcon(b3, "chevron-right")
        task.spawn(function()
            b2.Text = aZ()
        end)
        bY.MouseEnter:Connect(function()
            if isLastInputTouch() then
                return
            end
            tween(bZ, { Color = Theme.StrokeHover }, 0.12)
            tween(b3, { ImageColor3 = Theme.Text, Position = UDim2.new(1, -6, 0.5, 0) }, 0.15)
        end)
        bY.MouseLeave:Connect(function()
            tween(bZ, { Color = Theme.Stroke }, 0.2)
            tween(b3, { ImageColor3 = Theme.Muted, Position = UDim2.new(1, -8, 0.5, 0) }, 0.2)
        end)
        bY.MouseButton1Click:Connect(function()
            if self.Home then
                self:SelectTab(self.Home)
            end
        end)
        self.Profile = bY
    end
    function a2:Rejoin()
        self:Notify({
            Title = "Rejoining",
            Content = "Teleporting back into this server",
            Icon = "refresh-cw",
            Duration = 3,
        })
        task.spawn(function()
            local bX, bY = pcall(function()
                if #PlayersService:GetPlayers() <= 1 or game.JobId == "" then
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                else
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
                end
            end)
            if not bX then
                self:Notify({ Title = "Rejoin failed", Content = tostring(bY), Type = "Error", Duration = 4 })
            end
        end)
    end
    local function bX(bY, bZ, b_, b0)
        task.spawn(function()
            local b1 = bD(bZ)
            if not b1 then
                bY:Notify({
                    Title = b0 .. " failed",
                    Content = "Could not load the server list",
                    Type = "Error",
                    Duration = 4,
                })
                return
            end
            local b2 = {}
            for b3, b4 in ipairs(b1) do
                if type(b4) == "table" and b4.id ~= game.JobId then
                    local b5, b6 = tonumber(b4.playing), tonumber(b4.maxPlayers)
                    if b5 and b6 and b5 < b6 then
                        table.insert(b2, b4)
                    end
                end
            end
            local b3 = #b2 > 0 and b_(b2) or nil
            if not b3 then
                bY:Notify({
                    Title = b0 .. " failed",
                    Content = "No other open server found",
                    Type = "Warning",
                    Duration = 4,
                })
                return
            end
            bY:Notify({
                Title = b0,
                Content = string.format("Joining a server with %d/%d players", b3.playing, b3.maxPlayers),
                Icon = "server",
                Duration = 3,
            })
            local b4, b5 = pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, b3.id, LocalPlayer)
            end)
            if not b4 then
                bY:Notify({ Title = b0 .. " failed", Content = tostring(b5), Type = "Error", Duration = 4 })
            end
        end)
    end
    function a2:ServerHop()
        bX(self, "Desc", function(bY)
            return bY[math.random(1, #bY)]
        end, "Server hop")
    end
    function a2:JoinLowestServer()
        bX(self, "Asc", function(bY)
            table.sort(bY, function(bZ, b_)
                return bZ.playing < b_.playing
            end)
            return bY[1]
        end, "Lowest server")
    end
    function a2:CopyToClipboard(bY, bZ)
        local b_ = bC(bY)
        self:Notify({
            Title = b_ and "Copied" or "Clipboard unavailable",
            Content = b_ and (bZ or tostring(bY)) or "Your executor has no setclipboard",
            Type = b_ and "Success" or "Error",
            Icon = b_ and "clipboard-check" or nil,
            Duration = 2.5,
        })
        return b_
    end
    function a2:_homeCard(bY, bZ)
        local b_ = bG(bY, 0, bZ)
        b_.AutomaticSize = Enum.AutomaticSize.Y
        AddPadding(b_, 16, 16, 14, 14)
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = b_ })
        return b_
    end
    function a2:_homeCaption(bY, bZ, b_)
        return CreateLabel({
            Size = UDim2.new(1, 0, 0, 22),
            Text = string.upper(bZ),
            TextSize = 10,
            TextColor3 = Theme.Muted,
            TextYAlignment = Enum.TextYAlignment.Top,
            LayoutOrder = b_,
            Parent = bY,
        })
    end
    function a2:_homeChip(bY, bZ, b_, b0, b1)
        local b2 = Create("TextButton", {
            Size = UDim2.fromOffset(0, 24),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = bZ,
            Parent = bY,
        })
        AddCorner(b2, UDim.new(0, 6))
        local b3 = AddStroke(b2)
        AddPadding(b2, 8, 9)
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = b2,
        })
        local b4 = Create("ImageLabel", {
            Size = UDim2.fromOffset(12, 12),
            BackgroundTransparency = 1,
            ImageColor3 = b1 or Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            LayoutOrder = 1,
            Parent = b2,
        })
        applyIcon(b4, b_)
        local b5 = CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = b0,
            TextSize = 12,
            TextColor3 = b1 or Theme.Muted,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = b2,
        })
        return b2, b5, b4, b3
    end
    function a2:_homeToggleChip(bY, bZ, b_, b0, b1, b2)
        local b3, b4, b5, b6 = self:_homeChip(bY, bZ, b_, b0)
        local b7 = b1 == true
        local function b8(b9)
            tween(
                b3,
                {
                    BackgroundColor3 = b7 and Theme.Accent or Theme.Surface3,
                    BackgroundTransparency = b7 and 0.85 or 0.2,
                },
                b9
            )
            tween(b6, { Color = b7 and Theme.Accent or Theme.Stroke, Transparency = b7 and 0.6 or 0 }, b9)
            tween(b4, { TextColor3 = b7 and Theme.Accent or Theme.Muted }, b9)
            tween(b5, { ImageColor3 = b7 and Theme.Accent or Theme.Muted }, b9)
        end
        b8(0)
        b3.MouseButton1Click:Connect(function()
            b7 = not b7
            b8(0.2)
            wrapCallback(b2, b7)
        end)
        return b3
    end
    function a2:_homeProfile(bY, bZ, b_)
        local b0 = bG(bY, 140, b_)
        b0.ClipsDescendants = true
        local b1 = Create("ImageLabel", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -16, 1, 0),
            Size = UDim2.fromOffset(140, 140),
            BackgroundTransparency = 1,
            Image = "rbxthumb://type=AvatarBust&id=" .. tostring(LocalPlayer.UserId) .. "&w=420&h=420",
            ScaleType = Enum.ScaleType.Fit,
            Parent = b0,
        })
        Create("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 1),
                NumberSequenceKeypoint.new(0.45, 0),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Parent = b1,
        })
        local b2 = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.6, 0.55),
            Size = UDim2.fromOffset(40, 40),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = b1,
        })
        applyIcon(b2, "user")
        self:_trackAvatar(b1, b2)
        local b3 = UDim2.new(1, -190, 0, 0)
        CreateLabel({
            Position = UDim2.fromOffset(22, 20),
            Size = b3 + UDim2.fromOffset(0, 14),
            Text = string.upper(bZ.Welcome or "Welcome back"),
            TextSize = 10,
            TextColor3 = Theme.Muted,
            Parent = b0,
        })
        local b4 = CreateLabel({
            Position = UDim2.fromOffset(22, 35),
            Size = b3 + UDim2.fromOffset(0, 32),
            TextSize = 26,
            FontFace = Fonts.Bold,
            Parent = b0,
        })
        self:_trackName(b4, "Display")
        local b5 = CreateLabel({
            Position = UDim2.fromOffset(22, 67),
            Size = b3 + UDim2.fromOffset(0, 16),
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = b0,
        })
        self:_trackName(b5, "User")
        local b6 = Create(
            "Frame",
            {
                Position = UDim2.new(0, 22, 1, -40),
                Size = UDim2.new(1, -44, 0, 24),
                BackgroundTransparency = 1,
                Parent = b0,
            }
        )
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = b6,
        })
        local b7 = bZ.Tier
        if b7 == nil then
            b7 = "Free"
        end
        if b7 then
            local b8, b9, ca = self:_homeChip(b6, 1, bZ.TierIcon or self._logoIcon, tostring(b7), Theme.Accent)
            b8.Active = false
            b9.FontFace = Fonts.Bold
            ca.Size = UDim2.fromOffset(13, 13)
            self.TierLabel = b9
        end
        local b8, b9 = self:_homeChip(b6, 2, "clock", "")
        b8.Active = false
        b8.Visible = false
        self:_homeToggleChip(b6, 3, "eye-off", "Name", self._hideName, function(ca)
            self:SetHideName(ca)
        end)
        self:_homeToggleChip(b6, 4, "user-x", "Avatar", self._hideAvatar, function(ca)
            self:SetHideAvatar(ca)
        end)
        return function()
            local ca = bZ.Expiry
            if type(ca) == "function" then
                local cb, cc = pcall(ca)
                ca = cb and cc or nil
            end
            if type(ca) == "number" then
                local cb = ca - os.time()
                b9.Text = cb > 0 and (bA(cb) .. " left") or "Expired"
            elseif ca ~= nil then
                b9.Text = tostring(ca)
            end
            b8.Visible = b9.Text ~= ""
        end
    end
    function a2:_homeGraph(bY, bZ, b_, b0, b1)
        local b2 = Create("Frame", { BackgroundTransparency = 1, LayoutOrder = bZ, Parent = bY })
        local b3 = aB(b2, b_, Theme.Muted, UDim2.new(0, 0, 0, 7))
        b3.Size = UDim2.fromOffset(12, 12)
        CreateLabel({
            Position = UDim2.fromOffset(18, 0),
            Size = UDim2.new(1, -18, 0, 14),
            Text = string.upper(b0),
            TextSize = 10,
            TextColor3 = Theme.Muted,
            Parent = b2,
        })
        local b4 = CreateLabel({
            Position = UDim2.fromOffset(0, 16),
            Size = UDim2.new(1, 0, 0, 28),
            Text = "\u{2026}",
            TextSize = 24,
            FontFace = Fonts.Bold,
            RichText = true,
            Parent = b2,
        })
        local b5 = Create(
            "Frame",
            {
                Position = UDim2.fromOffset(0, 50),
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Parent = b2,
            }
        )
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
            Parent = b5,
        })
        local b6 = 24
        local b7, b8 = {}, {}
        for b9 = 1, b6 do
            local ca = Create(
                "Frame",
                {
                    Size = UDim2.new(1 / b6, -2, 0, 2),
                    BackgroundColor3 = Theme.Surface3,
                    BorderSizePixel = 0,
                    LayoutOrder = b9,
                    Parent = b5,
                }
            )
            AddCorner(ca, UDim.new(0, 2))
            b7[b9] = ca
        end
        local function b9(ca, cb)
            table.insert(b8, ca)
            if #b8 > b6 then
                table.remove(b8, 1)
            end
            local cc = b1 or 1
            for cd, ce in ipairs(b8) do
                cc = math.max(cc, ce)
            end
            local cd = b6 - #b8
            for ce, cf in ipairs(b7) do
                local cg = b8[ce - cd]
                local ch = ce == b6
                local ci = cg and math.max(cg / cc, 0.08) or 0
                tween(cf, {
                    Size = UDim2.new(1 / b6, -2, ci, cg and 0 or 2),
                    BackgroundColor3 = (ch and cb) or (cg and Theme.Muted or Theme.Surface3),
                    BackgroundTransparency = ch and 0 or (cg and 0.6 or 0),
                }, 0.35, Enum.EasingStyle.Quint)
            end
        end
        return b4, b9
    end
    function a2:_homeFigure(bY, bZ, b_)
        local b0 = Create("Frame", { BackgroundTransparency = 1, LayoutOrder = bZ, Parent = bY })
        local b1 = CreateLabel({
            Size = UDim2.new(1, -8, 0, 20),
            Text = "\u{2026}",
            TextSize = 15,
            FontFace = Fonts.Bold,
            RichText = true,
            Parent = b0,
        })
        CreateLabel({
            Position = UDim2.fromOffset(0, 21),
            Size = UDim2.new(1, -8, 0, 14),
            Text = string.upper(b_),
            TextSize = 10,
            TextColor3 = Theme.Muted,
            Parent = b0,
        })
        return b1
    end
    function a2:_homeAction(bY, bZ, b_, b0, b1)
        local b2 = Create("TextButton", {
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            LayoutOrder = bZ,
            Parent = bY,
        })
        AddCorner(b2, UDim.new(0, 8))
        local b3 = AddStroke(b2)
        local b4 = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, 11),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Text,
            ScaleType = Enum.ScaleType.Fit,
            Parent = b2,
        })
        applyIcon(b4, b_)
        CreateLabel({
            Position = UDim2.new(0, 4, 0, 32),
            Size = UDim2.new(1, -8, 0, 14),
            Text = b0,
            TextSize = 11,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = b2,
        })
        b2.MouseEnter:Connect(function()
            tween(b2, { BackgroundTransparency = 0 }, 0.15, Enum.EasingStyle.Quint)
            tween(b3, { Color = Theme.StrokeHover }, 0.15)
            tween(b4, { ImageColor3 = Theme.Accent }, 0.15)
        end)
        b2.MouseLeave:Connect(function()
            tween(b2, { BackgroundTransparency = 0.5 }, 0.25, Enum.EasingStyle.Quint)
            tween(b3, { Color = Theme.Stroke }, 0.25)
            tween(b4, { ImageColor3 = Theme.Text }, 0.25)
        end)
        b2.MouseButton1Click:Connect(function()
            aE(b2)
            wrapCallback(b1)
        end)
        return b2
    end
    function a2:_homeGame(bY, bZ)
        local b_ = self:_homeCard(bY, bZ)
        local b0 =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = 1, Parent = b_ })
        local b1 = Create("ImageLabel", {
            Size = UDim2.fromOffset(44, 44),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=150&h=150",
            Parent = b0,
        })
        AddCorner(b1, UDim.new(0, 10))
        AddStroke(b1)
        local b2 = CreateLabel({
            Position = UDim2.fromOffset(56, 3),
            Size = UDim2.new(1, -56, 0, 20),
            Text = "Loading",
            TextSize = 15,
            FontFace = Fonts.Bold,
            Parent = b0,
        })
        local b3 = CreateLabel({
            Position = UDim2.fromOffset(56, 24),
            Size = UDim2.new(1, -56, 0, 16),
            Text = "",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = b0,
        })
        local b4 = nil
        task.spawn(function()
            local b5 = aY()
            b2.Text = b5 and b5.Name or aZ()
            b4 = b5 and type(b5.Creator) == "table" and b5.Creator.Name or nil
        end)
        local b5 = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Parent = b_,
        })
        AddPadding(b5, 0, 0, 12, 0)
        Create("UIGridLayout", {
            CellPadding = UDim2.fromOffset(6, 6),
            CellSize = UDim2.new(0.25, -5, 0, 54),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = b5,
        })
        self:_homeAction(b5, 1, "refresh-cw", "Rejoin", function()
            self:Rejoin()
        end)
        self:_homeAction(b5, 2, "shuffle", "Hop", function()
            self:ServerHop()
        end)
        self:_homeAction(b5, 3, "users", "Lowest", function()
            self:JoinLowestServer()
        end)
        self:_homeAction(b5, 4, "copy", "Job ID", function()
            self:CopyToClipboard(game.JobId, "Job ID")
        end)
        CreateLabel({
            Size = UDim2.new(1, 0, 0, 26),
            Text = "Job " .. bB(game.JobId) .. "  \u{b7}  Place " .. tostring(game.PlaceId),
            TextSize = 11,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextYAlignment = Enum.TextYAlignment.Bottom,
            LayoutOrder = 3,
            Parent = b_,
        })
        return function()
            local b6 = getServerPlayerCounts() .. " players"
            b3.Text = b4 and ("by " .. b4 .. "  \u{b7}  " .. b6) or b6
        end
    end
    function a2:_homeLink(bY, bZ, b_, b0, b1, b2, b3)
        local b4 = Create(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 46), BackgroundTransparency = 1, LayoutOrder = bZ, Parent = bY }
        )
        Create(
            "Frame",
            {
                Name = "Rule",
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Stroke,
                BorderSizePixel = 0,
                Parent = b4,
            }
        )
        local b5 = aB(b4, b_, Theme.Accent, UDim2.new(0, 0, 0.5, 0))
        b5.Size = UDim2.fromOffset(16, 16)
        local b6 = CreateLabel({
            Position = UDim2.fromOffset(28, 6),
            Size = UDim2.new(1, -68, 0, 18),
            Text = b0,
            TextSize = 13,
            Parent = b4,
        })
        local b7 = CreateLabel({
            Position = UDim2.fromOffset(28, 24),
            Size = UDim2.new(1, -68, 0, 15),
            Text = b1,
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = b4,
        })
        local b8 = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(30, 30),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Parent = b4,
        })
        AddCorner(b8, UDim.new(0, 8))
        local b9 = AddStroke(b8)
        local ca = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(14, 14),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            Parent = b8,
        })
        applyIcon(ca, b2)
        b8.MouseEnter:Connect(function()
            tween(b8, { BackgroundTransparency = 0 }, 0.15, Enum.EasingStyle.Quint)
            tween(b9, { Color = Theme.StrokeHover }, 0.15)
            tween(ca, { ImageColor3 = Theme.Accent }, 0.15)
        end)
        b8.MouseLeave:Connect(function()
            tween(b8, { BackgroundTransparency = 0.5 }, 0.25, Enum.EasingStyle.Quint)
            tween(b9, { Color = Theme.Stroke }, 0.25)
            tween(ca, { ImageColor3 = Theme.Muted }, 0.25)
        end)
        b8.MouseButton1Click:Connect(function()
            wrapCallback(b3)
        end)
        return b4, b6, b7
    end
    function a2:_homeLinks(bY, bZ, b_)
        local b0 = {}
        if bZ.Discord then
            table.insert(
                b0,
                { Icon = bZ.DiscordIcon or "message-circle", Title = bZ.DiscordTitle or "Community", Text = bZ.Discord }
            )
        end
        if bZ.Website then
            table.insert(
                b0,
                { Icon = bZ.WebsiteIcon or "globe", Title = bZ.WebsiteTitle or "Website", Text = bZ.Website }
            )
        end
        for b1, b2 in ipairs(bZ.Links or {}) do
            table.insert(b0, b2)
        end
        local b1 = bZ.Features
        if #b0 == 0 and b1 == false then
            return nil, function() end
        end
        local b2 = self:_homeCard(bY, b_)
        self:_homeCaption(b2, "Links", 0)
        for b3, b4 in ipairs(b0) do
            local b5 = type(b4.Callback) == "function"
            self:_homeLink(
                b2,
                b3,
                b4.Icon or "link",
                b4.Title or "",
                b4.Text or "",
                b5 and "arrow-up-right" or "copy",
                function()
                    if b5 then
                        wrapCallback(b4.Callback)
                    else
                        self:CopyToClipboard(b4.Copy or b4.Text, b4.Title)
                    end
                end
            )
        end
        local b3 = function() end
        if b1 ~= false then
            if type(b1) == "table" then
                self._featuresTitle = b1.Title
                self._features = b1.List or (#b1 > 0 and b1 or nil)
            end
            local b4, b5, b6 = self:_homeLink(
                b2,
                100,
                type(b1) == "table" and b1.Icon or "list-checks",
                type(b1) == "table" and b1.Title or "Feature list",
                "",
                "chevron-right",
                function()
                    self:ShowFeatures()
                end
            )
            b3 = function()
                local b7 = type(b1) == "table" and b1.Desc
                b6.Text = b7 or (self:_featureSummary())
            end
            task.defer(b3)
        end
        local b5 = nil
        for b6, b7 in ipairs(b2:GetChildren()) do
            if b7:IsA("Frame") and b7:FindFirstChild("Rule") and (not b5 or b7.LayoutOrder < b5.LayoutOrder) then
                b5 = b7
            end
        end
        if b5 then
            b5.Rule.Visible = false
        end
        return b2, b3
    end
    function a2:_homeExecutor(bY, bZ, b_)
        local b0 = Create(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, LayoutOrder = b_, Parent = bY }
        )
        local b1, b2, b3 = aV(bZ)
        local b5 = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 4, 0.5, 0),
            Size = UDim2.fromOffset(7, 7),
            BackgroundColor3 = b2 and Theme.Success or Theme.Warning,
            BorderSizePixel = 0,
            Parent = b0,
        })
        AddCorner(b5, UDim.new(1, 0))
        local b6 = Create("Frame", {
            Position = UDim2.fromOffset(18, 0),
            Size = UDim2.new(1, -170, 1, 0),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = b0,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = b6,
        })
        CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = b1,
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 1,
            Parent = b6,
        })
        CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = b3,
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = b2 and Theme.Muted or Theme.Warning,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = b6,
        })
        local b7 = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -2, 0.5, 0),
            Size = UDim2.fromOffset(0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Parent = b0,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = b7,
        })
        CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = IsTouch and "Tap the pill or" or "Hide with",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 1,
            Parent = b7,
        })
        local b8 = Create("Frame", {
            Size = UDim2.fromOffset(0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            LayoutOrder = 2,
            Parent = b7,
        })
        AddCorner(b8, UDim.new(0, 5))
        AddStroke(b8)
        AddPadding(b8, 6, 6)
        self._keyChipLabel = CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = keycodeToName(self.Keybind),
            TextSize = 11,
            FontFace = Fonts.Bold,
            TextTruncate = Enum.TextTruncate.None,
            Parent = b8,
        })
    end
    a2._featureKinds = {
        Toggle = true,
        Slider = true,
        Dropdown = true,
        Input = true,
        Keybind = true,
        ColorPicker = true,
        Stepper = true,
        Button = true,
        ButtonRow = true,
        OrderList = true,
    }
    function a2:_featureGroups()
        local bY, bZ = {}, {}
        for b_, b0 in ipairs(self.Tabs) do
            if b0 ~= self.Home and b0._userVisible ~= false then
                local b1 = { Name = b0.Name, Icon = b0._iconName, Items = {} }
                for b2, b3 in ipairs(b0._subTabs or { b0 }) do
                    local b5 = b3._isSubTab and b3 or nil
                    local function b6(b7, b8, b9, ca)
                        if type(b7) ~= "string" or b7 == "" then
                            return
                        end
                        local cb = {
                            Name = b7,
                            Kind = b8._type == "ButtonRow" and "Button" or b8._type,
                            Path = ca,
                            Result = { Tab = b0, Sub = b5, Target = b8, Group = b9 },
                        }
                        table.insert(b1.Items, cb)
                        bZ[string.lower(b7)] = bZ[string.lower(b7)] or cb
                    end
                    local function b7(b8, b9, ca)
                        if b8._destroyed or not self._featureKinds[b8._type] or (b8._isShown and not b8:_isShown()) then
                            return
                        end
                        if b8._type == "ButtonRow" and b8.Buttons then
                            for cb, cc in ipairs(b8.Buttons) do
                                b6(cc.Label.Text, b8, b9, ca)
                            end
                        else
                            b6(b8._searchName, b8, b9, ca)
                        end
                    end
                    if not b3._noSearch then
                        for b8, b9 in ipairs(b3._items or {}) do
                            b7(b9, nil, b5 and b5.Name or nil)
                        end
                        for b8, b9 in ipairs(b3._groupboxes or {}) do
                            if b9._userVisible ~= false and not b9._manager then
                                for ca, cb in ipairs(b9._items) do
                                    b7(cb, b9, b5 and (b5.Name .. "  \u{203a}  " .. b9.Name) or b9.Name)
                                end
                            end
                        end
                    end
                end
                if #b1.Items > 0 then
                    table.insert(bY, b1)
                end
            end
        end
        local b_ = self._features
        if type(b_) ~= "table" then
            return bY
        end
        local function b0(b1)
            if type(b1) ~= "table" then
                b1 = { Name = b1 }
            end
            local b2 = tostring(b1.Name or b1.Title or b1[1] or "")
            local b3 = bZ[string.lower(b2)]
            return {
                Name = b2,
                Desc = b1.Desc or b1.Description,
                Tag = b1.Tag,
                Icon = b1.Icon,
                Kind = b3 and b3.Kind,
                Path = b3 and b3.Path,
                Result = b3 and b3.Result,
                Callback = b1.Callback,
            }
        end
        local b1, b2 = {}, nil
        for b3, b5 in ipairs(b_) do
            if type(b5) == "table" and type(b5.Items) == "table" then
                local b6 = { Name = tostring(b5.Name or b5.Title or "Features"), Icon = b5.Icon, Items = {} }
                for b7, b8 in ipairs(b5.Items) do
                    table.insert(b6.Items, b0(b8))
                end
                table.insert(b1, b6)
            else
                if not b2 then
                    b2 = { Name = self._featuresTitle or "Features", Items = {} }
                    table.insert(b1, b2)
                end
                table.insert(b2.Items, b0(b5))
            end
        end
        return b1
    end
    function a2:_featureSummary()
        local bY = self:_featureGroups()
        local bZ = 0
        for b_, b0 in ipairs(bY) do
            bZ += #b0.Items
        end
        local b_ = bZ .. (bZ == 1 and " feature" or " features")
        if type(self._features) ~= "table" and #bY > 0 then
            b_ ..= " across " .. #bY .. (#bY == 1 and " tab" or " tabs")
        end
        return b_, bY, bZ
    end
    function a2:ShowFeatures()
        if self._dialog then
            self._dialog.Close()
        end
        local bY, bZ, b_ = self:_featureSummary()
        local b0 = 16
        local b1 = IsTouch and 44 or 38
        local b2 = self.Body
        local b3 = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 40,
            Parent = b2,
        })
        local b5 = Create("CanvasGroup", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 10),
            Size = UDim2.fromOffset(420, 460),
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Active = true,
            Parent = b3,
        })
        AddCorner(b5, UDim.new(0, 12))
        local b6 = AddStroke(b5, Theme.Stroke, 1)
        local b7 = Create("UIScale", { Scale = 0.94, Parent = b5 })
        local function b8()
            local b9 = self.Scale.Scale
            local ca = b2.AbsoluteSize / b9
            b5.Size = UDim2.fromOffset(math.min(440, ca.X - 24), math.min(480, ca.Y - 24))
        end
        b8()
        local b9 = b2:GetPropertyChangedSignal("AbsoluteSize"):Connect(b8)
        local ca = aB(b5, "list-checks", Theme.Accent, UDim2.new(0, b0, 0, b0 + 10))
        ca.Size = UDim2.fromOffset(18, 18)
        CreateLabel({
            Position = UDim2.fromOffset(b0 + 28, b0),
            Size = UDim2.new(1, -(b0 * 2 + 28 + 36), 0, 18),
            Text = self._featuresTitle or "Features",
            TextSize = 15,
            Parent = b5,
        })
        CreateLabel({
            Position = UDim2.fromOffset(b0 + 28, b0 + 19),
            Size = UDim2.new(1, -(b0 * 2 + 28 + 36), 0, 14),
            Text = bY,
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = b5,
        })
        local cb = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -(b0 - 6), 0, b0 - 6),
            Size = IsTouch and UDim2.fromOffset(40, 40) or UDim2.fromOffset(32, 32),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = b5,
        })
        AddCorner(cb, UDim.new(0, 8))
        local cc = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ScaleType = Enum.ScaleType.Fit,
            Parent = cb,
        })
        applyIcon(cc, "x")
        if cc.Image == "" then
            cc:Destroy()
            CreateLabel({
                Size = UDim2.fromScale(1, 1),
                Text = "\u{d7}",
                TextSize = 20,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = cb,
            })
        end
        cb.MouseEnter:Connect(function()
            tween(cb, { BackgroundTransparency = 0.5 }, 0.12)
        end)
        cb.MouseLeave:Connect(function()
            tween(cb, { BackgroundTransparency = 1 }, 0.2)
        end)
        local cd = b0 + 44
        local ce = Create("Frame", {
            Position = UDim2.fromOffset(b0, cd),
            Size = UDim2.new(1, -b0 * 2, 0, IsTouch and 36 or 32),
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Parent = b5,
        })
        AddCorner(ce, UDim.new(0, 7))
        local cf = AddStroke(ce)
        local cg, ch = aB(ce, "search", Theme.Muted, UDim2.new(0, 10, 0.5, 0))
        ch.Parent.Size = UDim2.fromOffset(14, 14)
        local ci = Create("TextBox", {
            Position = UDim2.fromOffset(32, 0),
            Size = UDim2.new(1, -40, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = "Search features",
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ClearTextOnFocus = false,
            Parent = ce,
        })
        ci.Focused:Connect(function()
            tween(cf, { Color = Theme.StrokeHover }, 0.15)
            tween(ch, { ImageColor3 = Theme.Accent }, 0.15)
        end)
        ci.FocusLost:Connect(function()
            tween(cf, { Color = Theme.Stroke }, 0.2)
            tween(ch, { ImageColor3 = Theme.Muted }, 0.2)
        end)
        cd += (IsTouch and 36 or 32) + 10
        local cj = Create("ScrollingFrame", {
            Position = UDim2.fromOffset(b0, cd),
            Size = UDim2.new(1, -b0 * 2 + 6, 1, -(cd + b0 - 4)),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = IsTouch and 4 or 3,
            ScrollBarImageColor3 = Theme.Accent,
            ScrollBarImageTransparency = 0.4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(),
            Parent = b5,
        })
        local ck = Create(
            "Frame",
            {
                Size = UDim2.new(1, -10, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = cj,
            }
        )
        local cl =
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = ck })
        cl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            cj.CanvasSize = UDim2.fromOffset(0, cl.AbsoluteContentSize.Y / self.Scale.Scale + 4)
        end)
        local cm = CreateLabel({
            Size = UDim2.new(1, 0, 0, 60),
            Text = b_ == 0 and "No features yet" or "No matches",
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Center,
            LayoutOrder = 0,
            Visible = b_ == 0,
            Parent = ck,
        })
        local cn = {}
        local co = false
        local cp = nil
        function cn.Close()
            if co then
                return
            end
            co = true
            if self._dialog == cn then
                self._dialog = nil
            end
            b9:Disconnect()
            if cp then
                task.defer(cp)
            end
            if ci:IsFocused() then
                ci:ReleaseFocus()
            end
            tween(b3, { BackgroundTransparency = 1 }, 0.18)
            tween(b5, { Position = UDim2.new(0.5, 0, 0.5, 8), GroupTransparency = 1 }, 0.18, Enum.EasingStyle.Quint)
            tween(b7, { Scale = 0.96 }, 0.18, Enum.EasingStyle.Quint)
            tween(b6, { Transparency = 1 }, 0.12)
            task.delay(0.2, function()
                b3:Destroy()
            end)
        end
        local cq = {}
        local cr = 0
        for cs, ct in ipairs(bZ) do
            cr += 1
            local cu = Create(
                "Frame",
                { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = cr, Parent = ck }
            )
            local cv = aB(cu, ct.Icon or "layout-grid", Theme.Accent, UDim2.new(0, 2, 0, 18))
            cv.Size = UDim2.fromOffset(14, 14)
            CreateLabel({
                Position = UDim2.fromOffset(24, 10),
                Size = UDim2.new(1, -70, 0, 16),
                Text = string.upper(ct.Name),
                TextSize = 11,
                TextColor3 = Theme.Muted,
                Parent = cu,
            })
            local cw = CreateLabel({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -4, 0, 10),
                Size = UDim2.new(0, 40, 0, 16),
                Text = tostring(#ct.Items),
                TextSize = 11,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = cu,
            })
            local cx = { Header = cu, Count = cw, Rows = {} }
            for cy, cz in ipairs(ct.Items) do
                cr += 1
                local cA = cz.Desc or cz.Path
                local cB = cz.Result ~= nil or type(cz.Callback) == "function"
                local cC = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, cA and b1 + 4 or b1 - 4),
                    BackgroundColor3 = Theme.Surface2,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = cr,
                    Parent = ck,
                })
                AddCorner(cC, UDim.new(0, 8))
                local cD =
                    aB(cC, cz.Icon or self._searchIcons[cz.Kind] or "check", Theme.Muted, UDim2.new(0, 10, 0.5, 0))
                cD.Size = UDim2.fromOffset(14, 14)
                local cE = 12 + (cB and 22 or 0)
                local cF
                if cz.Tag then
                    cF = Create("Frame", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -(cB and 30 or 10), 0.5, 0),
                        Size = UDim2.fromOffset(0, 20),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = Theme.Accent,
                        BackgroundTransparency = 0.85,
                        BorderSizePixel = 0,
                        Parent = cC,
                    })
                    AddCorner(cF, UDim.new(0, 5))
                    AddPadding(cF, 7, 7)
                    CreateLabel({
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        Text = tostring(cz.Tag),
                        TextSize = 11,
                        TextColor3 = Theme.Accent,
                        TextTruncate = Enum.TextTruncate.None,
                        Parent = cF,
                    })
                end
                local cG = CreateLabel({
                    Position = UDim2.fromOffset(34, cA and 5 or 0),
                    Size = UDim2.new(1, -(34 + cE), 0, cA and 18 or b1 - 4),
                    Text = cz.Name,
                    TextSize = 13,
                    Parent = cC,
                })
                local cH
                if cA then
                    cH = CreateLabel({
                        Position = UDim2.fromOffset(34, 23),
                        Size = UDim2.new(1, -(34 + cE), 0, 14),
                        Text = cA,
                        TextSize = 11,
                        FontFace = Fonts.Regular,
                        TextColor3 = Theme.Muted,
                        Parent = cC,
                    })
                end
                if cF then
                    local function cI()
                        local cJ = 34 + cE + cF.AbsoluteSize.X / self.Scale.Scale + 8
                        cG.Size = UDim2.new(1, -cJ, 0, cG.Size.Y.Offset)
                        if cH then
                            cH.Size = UDim2.new(1, -cJ, 0, 14)
                        end
                    end
                    cF:GetPropertyChangedSignal("AbsoluteSize"):Connect(cI)
                    task.defer(cI)
                end
                if cB then
                    local cI = Create("ImageLabel", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, -10, 0.5, 0),
                        Size = UDim2.fromOffset(14, 14),
                        BackgroundTransparency = 1,
                        ImageColor3 = Theme.Muted,
                        ImageTransparency = 0.4,
                        ScaleType = Enum.ScaleType.Fit,
                        Parent = cC,
                    })
                    applyIcon(cI, "arrow-up-right")
                end
                local cI = setupDragging(cC, function()
                    return cj
                end)
                cC.MouseEnter:Connect(function()
                    if not isLastInputTouch() then
                        tween(cC, { BackgroundTransparency = 0.3 }, 0.12)
                    end
                end)
                cC.MouseLeave:Connect(function()
                    tween(cC, { BackgroundTransparency = 1 }, 0.2)
                end)
                cC.MouseButton1Click:Connect(function()
                    if not cB or not cI() then
                        return
                    end
                    cn.Close()
                    if cz.Result then
                        self:_revealResult(cz.Result)
                    end
                    wrapCallback(cz.Callback)
                end)
                table.insert(cx.Rows, { Frame = cC, Key = string.lower(cz.Name .. " " .. (cA or "")) })
            end
            table.insert(cq, cx)
        end
        ci:GetPropertyChangedSignal("Text"):Connect(function()
            local cs = string.lower(ci.Text)
            local ct = false
            for cu, cv in ipairs(cq) do
                local cw = 0
                for cx, cy in ipairs(cv.Rows) do
                    local cz = cs == "" or string.find(cy.Key, cs, 1, true) ~= nil
                    cy.Frame.Visible = cz
                    if cz then
                        cw += 1
                    end
                end
                cv.Header.Visible = cw > 0
                cv.Count.Text = tostring(cw)
                ct = ct or cw > 0
            end
            cm.Visible = not ct
            cj.CanvasPosition = Vector2.zero
        end)
        cb.MouseButton1Click:Connect(cn.Close)
        b3.MouseButton1Click:Connect(cn.Close)
        cp = self:_listen("Began", function(cs)
            if cs.KeyCode == Enum.KeyCode.Escape then
                cn.Close()
            end
        end)
        self._dialog = cn
        tween(b3, { BackgroundTransparency = 0.45 }, 0.25)
        tween(b5, { Position = UDim2.fromScale(0.5, 0.5), GroupTransparency = 0 }, 0.3, Enum.EasingStyle.Quint)
        tween(b7, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
        return cn
    end
    function a2:_homeStats(bY, bZ, b_, b0)
        local b1 = bZ.Stats or { "Players", "Execs", "Session", "FPS", "Ping" }
        local b2 = self:_homeCard(bY, b_)
        local b3 =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 76), BackgroundTransparency = 1, LayoutOrder = 1, Parent = b2 })
        Create("UIGridLayout", {
            CellPadding = UDim2.fromOffset(24, 0),
            CellSize = UDim2.new(0.5, -12, 0, 76),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = b3,
        })
        local b5 = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Stroke,
                BorderSizePixel = 0,
                LayoutOrder = 2,
                Parent = b2,
            }
        )
        local b6 = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 3,
            Parent = b2,
        })
        AddPadding(b6, 0, 0, 12, 0)
        local b7 = Create("UIGridLayout", {
            CellPadding = UDim2.fromOffset(0, 8),
            CellSize = UDim2.new(0.25, 0, 0, 36),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = b6,
        })
        local b8, b9 = {}, {}
        local ca, cb = 0, 0
        for cc, cd in ipairs(b1) do
            local ce = bH[cd]
            if ce and not b8[cd] then
                if cd == "FPS" or cd == "Ping" then
                    ca += 1
                    b8[cd], b9[cd] = self:_homeGraph(b3, cc, ce[1], ce[2], cd == "FPS" and 60 or 100)
                else
                    cb += 1
                    b8[cd] = self:_homeFigure(b6, cc, ce[2])
                end
            end
        end
        b3.Visible = ca > 0
        b6.Visible = cb > 0
        b5.Visible = ca > 0 and cb > 0
        if ca == 0 then
            AddPadding(b6, 0, 0, 0, 0)
        end
        local function cc()
            local cd = b6.AbsoluteSize.X / self.Scale.Scale
            local ce = math.clamp(cb, 1, cd >= 440 and 5 or 3)
            b7.CellSize = UDim2.new(1 / ce, 0, 0, 36)
        end
        b6:GetPropertyChangedSignal("AbsoluteSize"):Connect(cc)
        task.defer(cc)
        if b8.Executor then
            b8.Executor.Text = aU()
        end
        if b8.Game then
            b8.Game.Text = "Loading"
            task.spawn(function()
                b8.Game.Text = aZ()
            end)
        end
        if b8.Region then
            b8.Region.Text = "Loading"
            a0(function(cd)
                b8.Region.Text = cd
            end)
        end
        if b8.Execs then
            local cd = bI(bZ.StatsFolder or self.ConfigFolder)
            b8.Execs.Text = cd and tostring(cd) or "\u{2014}"
        end
        if b8.Friends then
            local cd = {}
            local function ce()
                local cf = 0
                for cg, ch in ipairs(PlayersService:GetPlayers()) do
                    if ch ~= LocalPlayer then
                        local ci = cd[ch.UserId]
                        if ci == nil then
                            local cj, ck = pcall(function()
                                return LocalPlayer:IsFriendsWith(ch.UserId)
                            end)
                            ci = cj and ck == true
                            cd[ch.UserId] = ci
                        end
                        if ci then
                            cf += 1
                        end
                    end
                end
                b8.Friends.Text = tostring(cf)
            end
            task.spawn(ce)
            table.insert(
                self._connections,
                PlayersService.PlayerAdded:Connect(function()
                    task.spawn(ce)
                end)
            )
            table.insert(
                self._connections,
                PlayersService.PlayerRemoving:Connect(function()
                    task.defer(ce)
                end)
            )
        end
        local cd = b8.Session or b8.Uptime
        local ce = os.clock()
        local cf = 0
        self:_listen("Render", function()
            cf += 1
        end)
        local cg = bZ.StatColors ~= false
        local function ch(ci, cj)
            if cg and ci.TextColor3 ~= cj then
                tween(ci, { TextColor3 = cj }, 0.3)
            end
        end
        return function()
            if b8.FPS then
                b8.FPS.Text = tostring(cf)
                ch(b8.FPS, Library._healthColor(cf, 50, 30))
                b9.FPS(cf, Library._healthColor(cf, 50, 30))
            end
            cf = 0
            if b8.Ping then
                local ci, cj = pcall(function()
                    return math.floor(LocalPlayer:GetNetworkPing() * 1000)
                end)
                cj = ci and cj or 0
                b8.Ping.Text = cj .. "ms"
                ch(b8.Ping, Library._healthColor(cj, 90, 180, true))
                b9.Ping(cj, Library._healthColor(cj, 90, 180, true))
            end
            if b8.Players then
                b8.Players.Text = getServerPlayerCounts()
            end
            if cd then
                cd.Text = bA(os.clock() - ce)
            end
            if b8.Time then
                b8.Time.Text = os.date(bZ.TimeFormat or "%H:%M")
            end
            if b8.ServerAge then
                b8.ServerAge.Text = bA(workspace.DistributedGameTime)
            end
            if b8.Memory then
                local ci, cj = pcall(function()
                    return Stats:GetTotalMemoryUsageMb()
                end)
                b8.Memory.Text = ci and string.format("%d MB", cj) or "\u{2014}"
                ch(b8.Memory, ci and Library._healthColor(cj, 1500, 3000, true) or Theme.Text)
            end
        end, function()
            cf = 0
        end
    end
    local function bY(bZ, b_)
        local b0 = bZ.List
        if type(b_.Content) == "string" then
            local b1 = bG(b0, 0, 1)
            b1.AutomaticSize = Enum.AutomaticSize.Y
            AddPadding(b1, 16, 16, 14, 16)
            CreateLabel({
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = b_.Content,
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = b1,
            })
        end
        if type(b_.Entries) == "table" then
            for b1, b2 in ipairs(b_.Entries) do
                local b3 = bG(b0, 0, b1 + 1)
                b3.AutomaticSize = Enum.AutomaticSize.Y
                AddPadding(b3, 16, 16, 14, 16)
                Create(
                    "UIListLayout",
                    { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = b3 }
                )
                local b5 = Create(
                    "Frame",
                    { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, Parent = b3 }
                )
                CreateLabel({
                    Size = UDim2.new(1, -90, 1, 0),
                    Text = b2.Title or b2.Version or "Update",
                    TextSize = 15,
                    Parent = b5,
                })
                if b2.Date or b2.Tag then
                    local b6 = Create("Frame", {
                        AnchorPoint = Vector2.new(1, 0.5),
                        Position = UDim2.new(1, 0, 0.5, 0),
                        Size = UDim2.fromOffset(0, 20),
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundColor3 = Theme.Surface,
                        BorderSizePixel = 0,
                        Parent = b5,
                    })
                    AddCorner(b6, UDim.new(0, 5))
                    AddStroke(b6)
                    AddPadding(b6, 8, 8)
                    CreateLabel({
                        Size = UDim2.new(0, 0, 1, 0),
                        AutomaticSize = Enum.AutomaticSize.X,
                        Text = b2.Tag or b2.Date,
                        TextSize = 11,
                        TextColor3 = Theme.Muted,
                        TextTruncate = Enum.TextTruncate.None,
                        Parent = b6,
                    })
                end
                local b6 = b2.Content or b2.Body
                if type(b2.Changes) == "table" then
                    b6 = "\u{2022} " .. table.concat(b2.Changes, "\n\u{2022} ")
                end
                if b6 then
                    CreateLabel({
                        Size = UDim2.new(1, 0, 0, 0),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        Text = b6,
                        TextSize = 13,
                        FontFace = Fonts.Regular,
                        TextColor3 = Theme.Muted,
                        TextWrapped = true,
                        TextTruncate = Enum.TextTruncate.None,
                        TextYAlignment = Enum.TextYAlignment.Top,
                        LayoutOrder = 2,
                        Parent = b3,
                    })
                end
            end
        end
        if type(b_.Build) == "function" then
            wrapCallback(b_.Build, bZ, b0)
        else
            bZ._noSearch = true
        end
    end
    function a2:_buildHome(bZ)
        self._hideName = bZ.HideName == true
        self._hideAvatar = bZ.HideAvatar == true
        self:_renderIdentity(true)
        local b_ = self:Tab({
            Name = bZ.Name or "Home",
            Desc = bZ.Desc,
            Icon = bZ.Icon or "house",
            PageTitle = bZ.Title or "Home",
        })
        b_._order = 100
        self.Home = b_
        local b0 = bZ.Pages or bZ.Tabs
        local b1 = b_
        if type(b0) == "table" and #b0 > 0 then
            b1 = b_:SubTab({ Name = bZ.OverviewName or "Overview", Icon = bZ.TabIcon or "layout-grid" })
        end
        b1._noSearch = true
        b1._order = 100
        local b2 = b1.List
        local b3 = self:_homeProfile(b2, bZ, 1)
        local b5, b6 = self:_homeStats(b2, bZ, 2, b_)
        local b7 = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 3,
            Parent = b2,
        })
        local b8 =
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 10), Parent = b7 })
        local function b9(ca)
            local cb = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = ca,
                Parent = b7,
            })
            Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = cb })
            return cb
        end
        local ca, cb = b9(1), b9(2)
        local cc = self:_homeGame(ca, 1)
        local cd, ce = self:_homeLinks(cb, bZ, 1)
        if not cd then
            cb:Destroy()
        end
        local function cf()
            local cg = cd ~= nil and b7.AbsoluteSize.X / self.Scale.Scale >= 540
            b8.FillDirection = cg and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
            local ch = cg and UDim2.new(0.5, -5, 0, 0) or UDim2.new(1, 0, 0, 0)
            ca.Size = ch
            if cd then
                cb.Size = ch
            end
        end
        b7:GetPropertyChangedSignal("AbsoluteSize"):Connect(cf)
        task.defer(cf)
        self:_homeExecutor(b2, bZ, 4)
        if type(b0) == "table" then
            for cg, ch in ipairs(b0) do
                bY(b_:SubTab({ Name = ch.Name or ch.Title or "Page", Icon = ch.Icon }), ch)
            end
        end
        b3()
        b5()
        cc()
        task.spawn(function()
            while not self._destroyed and b_._page.Parent do
                task.wait(1)
                if self.Open and self.CurrentTab == b_ then
                    b5()
                    b3()
                    cc()
                    ce()
                else
                    b6()
                end
            end
        end)
        return b_
    end
    function a2:Tab(bZ, b_)
        bZ = resolveOptions(bZ, { Title = "Name", Description = "Desc" })
        if b_ ~= nil and bZ.Icon == nil then
            bZ.Icon = b_
        end
        local b0 = setmetatable({ Name = bZ.Name or "Tab", Window = self, _order = 0 }, ElementBase)
        local b1 = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, H),
            BackgroundColor3 = Theme.Surface3,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = #self.Tabs + 1,
            Parent = self._tabStack,
        })
        AddCorner(b1, UDim.new(0, 7))
        local b2 = AddStroke(b1, Theme.Stroke, 1)
        b2.Enabled = false
        b0._button = b1
        local b3 = bZ.Icon ~= nil
        if b3 then
            local b5 = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 20, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Muted,
                ScaleType = Enum.ScaleType.Fit,
                Parent = b1,
            })
            applyIcon(b5, bZ.Icon)
            if b5:GetAttribute("CustomIcon") then
                b5.ImageTransparency = 0.4
            end
            b0._icon = b5
        end
        b0._label = CreateLabel({
            Position = UDim2.fromOffset(b3 and 38 or 14, 0),
            Size = UDim2.new(1, b3 and -46 or -22, 1, 0),
            Text = b0.Name,
            TextSize = 13,
            TextColor3 = Theme.Muted,
            Parent = b1,
        })
        local b5 = Create(
            "Frame",
            {
                Name = b0.Name,
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Visible = false,
                Parent = self.Content,
            }
        )
        b0._page = b5
        local b6 = 24
        if b3 then
            local b7 = aB(b5, bZ.Icon, Theme.Accent, UDim2.new(0, 24, 0, 32))
            b7.Size = UDim2.fromOffset(20, 20)
            b6 = 54
        end
        b0._titleX = b6
        b0._title = CreateLabel({
            Position = UDim2.fromOffset(b6, 20),
            Size = UDim2.new(1, -b6, 0, 24),
            Text = bZ.PageTitle or b0.Name,
            TextSize = 22,
            Parent = b5,
        })
        if bZ.Desc then
            b0._desc = CreateLabel({
                Position = UDim2.fromOffset(b6, 44),
                Size = UDim2.new(1, -b6, 0, 16),
                Text = bZ.Desc,
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                Parent = b5,
            })
        end
        local b7 = bZ.Desc and 70 or 58
        b0._headerBottom = b7
        b0._iconName = bZ.Icon
        bJ(b0, b5, b7, bZ.Icon or "layout-grid", bZ.EmptyText or "Nothing here yet")
        local b8 = Create("UIScale", { Parent = b1 })
        local function b9()
            tween(b8, { Scale = 1 }, 0.3, Enum.EasingStyle.Quint)
        end
        b1.MouseEnter:Connect(function()
            if self.CurrentTab ~= b0 and not isLastInputTouch() then
                tween(b1, { BackgroundTransparency = 0.75 }, 0.2, Enum.EasingStyle.Quint)
                tween(b0._label, { TextColor3 = Theme.Text }, 0.2)
                if b0._icon then
                    ar(b0._icon, Theme.Text, true, 0.2)
                end
            end
        end)
        b1.MouseLeave:Connect(function()
            b9()
            if self.CurrentTab ~= b0 then
                tween(b1, { BackgroundTransparency = 1 }, 0.3, Enum.EasingStyle.Quint)
                tween(b0._label, { TextColor3 = Theme.Muted }, 0.3)
                if b0._icon then
                    ar(b0._icon, Theme.Muted, false, 0.3)
                end
            end
        end)
        b1.MouseButton1Down:Connect(function()
            tween(b8, { Scale = 0.97 }, 0.15, Enum.EasingStyle.Quint)
        end)
        b1.MouseButton1Up:Connect(b9)
        local ca = setupDragging(b1, function()
            return self.TabList
        end)
        b1.MouseButton1Click:Connect(function()
            b9()
            if ca() then
                self:SelectTab(b0)
            end
        end)
        b0._stroke = b2
        self:_fitTitle(b0)
        if not self._introDone then
            b1.Visible = false
        end
        table.insert(self.Tabs, b0)
        if #self.Tabs == 1 then
            task.defer(function()
                if not self.CurrentTab then
                    self:SelectTab(b0)
                end
            end)
        end
        return b0
    end
    a2.CreateTab = a2.Tab
    function a2:CloudConfigs(bZ)
        bZ = resolveOptions(bZ, { Title = "Name", Description = "Desc" })
        local b_ = self
        local b0 =
            self:Tab({ Name = bZ.Name or "Cloud", Desc = bZ.Desc, Icon = bZ.Icon or "cloud", PageTitle = bZ.PageTitle })
        b0._noSearch = true
        b0.List.Visible = false
        if b0._empty then
            b0._empty:Destroy()
            b0._empty = nil
        end
        local b1 = 116
        local b2 = IsTouch and 36 or 32
        local b3 = IsTouch and 30 or 26
        local b5 = { "Popular", "New", "Top", "Installs" }
        local b6 = { Popular = "Popular", New = "Newest", Top = "Top rated", Installs = "Most installed" }
        local b7 = { "All", "Favorites", "Mine", "Installed" }
        local b8 = 40
        local b9 = math.max(math.floor(tonumber(bZ.DescriptionLimit) or 300), 20)
        local ca = math.max(math.floor(tonumber(bZ.PageSize) or 20), 1)
        local cb = type(bZ.Tags) == "table" and bZ.Tags or {}
        local cc = math.max(math.floor(tonumber(bZ.MaxTags) or 3), 0)
        local cd = tostring(bZ.StreamerName or "Ouroboros User")
        local ce = { Tab = b0 }
        local cf, cg = {}, {}
        local ch = {}
        local ci, cj, ck = false, 0, 0
        local cl = false
        local cm = { Search = "", Sort = "Popular", Filter = "All", Tag = nil }
        local cn, co = {}, nil
        local cp, cq, cr = {}, nil, 0
        local cs = b_:_readConfigSettings()
        local ct = type(cs.CloudFavorites) == "table" and cs.CloudFavorites or {}
        local cu = type(cs.CloudInstalled) == "table" and cs.CloudInstalled or {}
        if table.find(b5, cs.CloudSort) then
            cm.Sort = cs.CloudSort
        elseif table.find(b5, bZ.Sort) then
            cm.Sort = bZ.Sort
        end
        local function cv(cw, cx)
            b_:_writeConfigSettings({ [cw] = cx })
        end
        local function cw(cx, cy, cz)
            b_:Notify({ Title = cy, Content = cz, Type = cx and "Success" or "Error", Duration = 3 })
        end
        local function cx()
            return b_._hideName == true
        end
        local function cy(cz)
            local cA = type(cz) == "string" and b_:DecodeConfig(cz)
            if not cA then
                return nil
            end
            local cB = 0
            for cC in pairs(cA) do
                cB += 1
            end
            return cB
        end
        local function cz(cA)
            cA = math.max(math.floor(tonumber(cA) or 0), 0)
            if cA >= 1e6 then
                return (("%.1f"):format(cA / 1e6):gsub("%.0$", "")) .. "m"
            elseif cA >= 1e3 then
                return (("%.1f"):format(cA / 1e3):gsub("%.0$", "")) .. "k"
            end
            return tostring(cA)
        end
        local function cA(cB)
            cB = tonumber(cB)
            if not cB then
                return nil
            end
            local cC = os.time() - cB
            if cC < 60 then
                return "just now"
            elseif cC < 3600 then
                return math.floor(cC / 60) .. "m ago"
            elseif cC < 86400 then
                return math.floor(cC / 3600) .. "h ago"
            elseif cC < 604800 then
                return math.floor(cC / 86400) .. "d ago"
            elseif cC < 2592000 then
                return math.floor(cC / 604800) .. "w ago"
            end
            return os.date("%d %b %Y", cB)
        end
        local function cB(cC)
            return (cC:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&apos;"))
        end
        local function cC(cD)
            local cE = string.lower(cm.Search)
            if cE == "" then
                return cB(cD)
            end
            local cF = string.lower(cD)
            local cG = bc(Theme.Accent)
            local cH, cI = {}, 1
            while true do
                local cJ, cK = string.find(cF, cE, cI, true)
                if not cJ then
                    break
                end
                table.insert(cH, cB(cD:sub(cI, cJ - 1)))
                table.insert(cH, ('<font color="#%s"><b>%s</b></font>'):format(cG, cB(cD:sub(cJ, cK))))
                cI = cK + 1
            end
            table.insert(cH, cB(cD:sub(cI)))
            return table.concat(cH)
        end
        local function cD(cE)
            if type(cE) ~= "table" then
                return nil
            end
            local cF = cE.Id ~= nil and tostring(cE.Id) or HttpService:GenerateGUID(false)
            local cG = cg[cF] or { Id = cF }
            for cH, cI in pairs(cE) do
                if cH ~= "Id" then
                    cG[cH] = cI
                end
            end
            cG.Name = tostring(cG.Name or "Untitled")
            cG.Author = tostring(cG.Author or "Unknown")
            cG.Description = cG.Description ~= nil and tostring(cG.Description) or ""
            local cH = {}
            for cI, cJ in ipairs(type(cG.Tags) == "table" and cG.Tags or {}) do
                table.insert(cH, tostring(cJ))
            end
            cG.Tags = cH
            cG.Installs = tonumber(cG.Installs) or 0
            cG.Likes = tonumber(cG.Likes) or 0
            cG.Updated = tonumber(cG.Updated or cG.Created)
            cG.Liked = cG.Liked == true
            if type(cG.Code) ~= "string" or cG.Code == "" then
                cG.Code = nil
            end
            cG.Count = tonumber(cG.Count) or cy(cG.Code)
            cG.Mine = cG.Mine == true
                or tonumber(cG.AuthorId) == LocalPlayer.UserId
                or tonumber(cG.OwnerId) == LocalPlayer.UserId
            cg[cF] = cG
            return cG
        end
        local function cE(cF)
            return {
                Id = cF.Id,
                Name = cF.Name,
                Description = cF.Description,
                Author = cF.Author,
                AuthorId = cF.AuthorId,
                Tags = table.clone(cF.Tags),
                Installs = cF.Installs,
                Likes = cF.Likes,
                Liked = cF.Liked,
                Updated = cF.Updated,
                Code = cF.Code,
                Count = cF.Count,
                Folder = cF.Folder,
                Mine = cF.Mine,
            }
        end
        local function cF(cG)
            local cH = cE(cG)
            cH.Code = nil
            cH.Liked = nil
            return cH
        end
        local function cG(cH)
            local cI = cu[cH.Id]
            if type(cI) ~= "table" then
                return nil
            end
            if cH.Updated and tonumber(cI.Updated) and cH.Updated > tonumber(cI.Updated) then
                return "Update"
            end
            return "Installed"
        end
        local function cH(cI)
            return type(cI.Folder) == "string" and cI.Folder ~= b_.ConfigFolder
        end
        local function cI(cJ, cK, cL, cM, cN)
            local cO = Create("TextButton", {
                Size = UDim2.fromOffset(cM, cM),
                BackgroundColor3 = Theme.Surface2,
                BackgroundTransparency = cN and 1 or 0,
                Text = "",
                AutoButtonColor = false,
                Parent = cJ,
            })
            AddCorner(cO, UDim.new(0, 8))
            if not cN then
                aG(cO, AddStroke(cO))
            end
            local cP = Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(15, 15),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Muted,
                ScaleType = Enum.ScaleType.Fit,
                Parent = cO,
            })
            applyIcon(cP, cK)
            if cP.Image == "" then
                cP:Destroy()
                cP = CreateLabel({
                    Size = UDim2.fromScale(1, 1),
                    Text = cL,
                    TextSize = 15,
                    TextColor3 = Theme.Muted,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextTruncate = Enum.TextTruncate.None,
                    Parent = cO,
                })
            end
            return cO, cP
        end
        local function cJ(cK, cL)
            tween(cK, { BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.12 }, 0)
            tween(cL, { TextColor3 = Theme.AccentDark }, 0)
            cL.FontFace = Fonts.Bold
        end
        local function cK(cL)
            for cM, cN in ipairs(cL:GetChildren()) do
                if cN:IsA("GuiObject") then
                    cN:Destroy()
                end
            end
        end
        local function cL(cM, cN, cO, cP)
            local cQ = Create("TextButton", {
                Size = UDim2.fromOffset(0, b3),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.Surface2,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = cO,
                Parent = cM,
            })
            cQ:SetAttribute("NoDrag", true)
            AddCorner(cQ, UDim.new(1, 0))
            local cR = AddStroke(cQ)
            AddPadding(cQ, 12, 12)
            local cS = CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = cN,
                TextSize = 12,
                TextColor3 = Theme.Muted,
                TextTruncate = Enum.TextTruncate.None,
                Parent = cQ,
            })
            local cT = { Button = cQ, Label = cS }
            function cT.Set(cU, cV)
                local cW = cV and 0 or 0.15
                tween(cQ, { BackgroundColor3 = cU and Theme.Accent or Theme.Surface2 }, cW)
                tween(cS, { TextColor3 = cU and Theme.AccentDark or Theme.Muted }, cW)
                tween(cR, { Transparency = cU and 1 or 0 }, cW)
            end
            if cP then
                cQ.MouseButton1Click:Connect(cP)
            else
                cQ.Active = false
            end
            return cT
        end
        local function cM(cN, cO, cP)
            local cQ = CreateLabel({
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.Surface3,
                BackgroundTransparency = 0.2,
                Text = cO,
                TextSize = 11,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = cP,
                Parent = cN,
            })
            AddCorner(cQ, UDim.new(0, 5))
            AddPadding(cQ, 7, 7)
            return cQ
        end
        local function cN(cO, cP, cQ)
            return Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, cP),
                Wraps = cQ == true,
                Parent = cO,
            })
        end
        local function cO(cP, cQ)
            return Create(
                "UIListLayout",
                { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, cQ), Parent = cP }
            )
        end
        local function cP(cQ, cR, cS, cT, cU, cV)
            return CreateLabel({
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = cR,
                TextSize = cS,
                FontFace = cV or Fonts.Regular,
                TextColor3 = cT or Theme.Text,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                TextYAlignment = Enum.TextYAlignment.Top,
                LayoutOrder = cU,
                Parent = cQ,
            })
        end
        local function cQ(cR, cS)
            local cT = Create("ScrollingFrame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = Theme.Accent,
                ScrollBarImageTransparency = 0.4,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(),
                Visible = cS ~= false,
                Parent = cR,
            })
            cT:SetAttribute("NoDrag", true)
            return cT
        end
        local function cR(cS, cT, cU, cV, cW)
            local cX = cV > b2
            local cY = Create("Frame", {
                Size = UDim2.new(1, 0, 0, cV),
                BackgroundColor3 = Theme.Surface,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = cT,
                Parent = cS,
            })
            AddCorner(cY, UDim.new(0, 8))
            local cZ = AddStroke(cY)
            local c_ = Create("TextBox", {
                Position = UDim2.fromOffset(10, cX and 8 or 0),
                Size = UDim2.new(1, -20, 1, cX and -24 or 0),
                BackgroundTransparency = 1,
                Text = "",
                PlaceholderText = cU,
                PlaceholderColor3 = Theme.Muted,
                TextColor3 = Theme.Text,
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = cX and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
                MultiLine = cX,
                TextWrapped = cX,
                ClearTextOnFocus = false,
                Parent = cY,
            })
            local c0 = cX
                and CreateLabel({
                    AnchorPoint = Vector2.new(1, 1),
                    Position = UDim2.new(1, -10, 1, -4),
                    Size = UDim2.fromOffset(0, 14),
                    AutomaticSize = Enum.AutomaticSize.X,
                    Text = "",
                    TextSize = 11,
                    FontFace = Fonts.Regular,
                    TextColor3 = Theme.Muted,
                    TextTruncate = Enum.TextTruncate.None,
                    Parent = cY,
                })
            c_.Focused:Connect(function()
                tween(cZ, { Color = Theme.StrokeHover }, 0.15)
            end)
            c_.FocusLost:Connect(function()
                tween(cZ, { Color = Theme.Stroke }, 0.2)
            end)
            c_:GetPropertyChangedSignal("Text"):Connect(function()
                local c1 = c_.Text
                local c2 = utf8.len(c1) or #c1
                if cW and c2 > cW then
                    local c3 = utf8.offset(c1, cW + 1)
                    c_.Text = c3 and c1:sub(1, c3 - 1) or c1:sub(1, cW)
                    return
                end
                if c0 then
                    c0.Text = cW and (c2 .. "/" .. cW) or ""
                end
            end)
            if c0 and cW then
                c0.Text = "0/" .. cW
            end
            return c_, cZ
        end
        local function cS(cT)
            cT = bM((tostring(cT or ""):gsub('[\\/:%*%?"<>|]', "")))
            if cT == "" then
                cT = "Cloud config"
            end
            local cU, cV = cT, 2
            while b_:ConfigExists(cU) do
                cU = ("%s (%d)"):format(cT, cV)
                cV += 1
            end
            return cU
        end
        local cT = b0._headerBottom
        local cU = Create("Frame", {
            Position = UDim2.fromOffset(23, cT - 1),
            Size = UDim2.new(1, -46, 1, -(cT + 14)),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = b0._page,
        })
        for cV, cW in ipairs({ "Browse", "Detail", "Publish" }) do
            cn[cW] = Create(
                "Frame",
                { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = cU }
            )
            AddPadding(cn[cW], 1, 1, 1, 1)
        end
        local function cV(cW)
            if co == cW then
                return
            end
            local cX = co
            co = cW
            if cX then
                cX.Visible = false
            end
            local cY = cW == cn.Browse and -24 or 24
            cW.Position = UDim2.fromOffset(cY, 0)
            cW.Visible = true
            tween(cW, { Position = UDim2.fromOffset(0, 0) }, 0.3, Enum.EasingStyle.Quint)
        end
        local cW = cn.Browse
        local cX = Create("Frame", { Size = UDim2.new(1, 0, 0, b2), BackgroundTransparency = 1, Parent = cW })
        local cY, cZ = bF(cX, "Publish", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
        }, function()
            ce:OpenPublish()
        end)
        cJ(cY, cZ)
        cY.Visible = type(bZ.OnPublish) == "function"
        local c_, c0 = cI(cX, "refresh-cw", "R", b2)
        c_.AnchorPoint = Vector2.new(1, 0)
        local c1 = Create(
            "Frame",
            {
                Size = UDim2.new(1, -(b2 + 8), 1, 0),
                BackgroundColor3 = Theme.Surface2,
                BorderSizePixel = 0,
                Parent = cX,
            }
        )
        AddCorner(c1, UDim.new(0, 8))
        local c2 = AddStroke(c1)
        local c3, c4 = aB(c1, "search", Theme.Muted, UDim2.new(0, 10, 0.5, 0))
        c3.Size = UDim2.fromOffset(14, 14)
        local c5 = Create("TextBox", {
            Position = UDim2.fromOffset(32, 0),
            Size = UDim2.new(1, -62, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = bZ.SearchPlaceholder or (IsTouch and "Search configs..." or "Search configs...   ( / )"),
            PlaceholderColor3 = Theme.Muted,
            TextColor3 = Theme.Text,
            TextSize = 13,
            FontFace = Fonts.Regular,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            ClipsDescendants = true,
            Parent = c1,
        })
        local c6 = cI(c1, "x", "x", 24, true)
        c6.AnchorPoint = Vector2.new(1, 0.5)
        c6.Position = UDim2.new(1, -4, 0.5, 0)
        c6.Visible = false
        local c7
        local c8 = 0
        local c9 = type(cs.CloudRecent) == "table" and cs.CloudRecent or {}
        local da = Create("Frame", {
            Position = UDim2.fromOffset(0, b2 + 4),
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Surface2,
            BorderSizePixel = 0,
            Visible = false,
            ZIndex = 5,
            Parent = cW,
        })
        AddCorner(da, UDim.new(0, 8))
        AddStroke(da)
        AddPadding(da, 6, 6, 6, 6)
        cO(da, 2)
        local function db(dc)
            dc = bM(dc)
            if #dc < 2 then
                return
            end
            for dd = #c9, 1, -1 do
                if string.lower(c9[dd]) == string.lower(dc) then
                    table.remove(c9, dd)
                end
            end
            table.insert(c9, 1, dc)
            while #c9 > 6 do
                table.remove(c9)
            end
            cv("CloudRecent", c9)
        end
        local function dc(dd)
            dd = dd and #c9 > 0 and c5.Text == ""
            if dd == da.Visible then
                return
            end
            da.Visible = dd
            if not dd then
                return
            end
            cK(da)
            local de = Create(
                "Frame",
                { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 0, Parent = da }
            )
            CreateLabel({
                Position = UDim2.fromOffset(8, 0),
                Size = UDim2.new(1, -60, 1, 0),
                Text = "Recent searches",
                TextSize = 11,
                TextColor3 = Theme.Muted,
                Parent = de,
            })
            local df = Create("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -6, 0, 0),
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Text = "Clear",
                TextSize = 11,
                FontFace = Fonts.Medium,
                TextColor3 = Theme.Accent,
                AutoButtonColor = false,
                Parent = de,
            })
            df.MouseButton1Down:Connect(function()
                c9 = {}
                cv("CloudRecent", c9)
                dc(false)
            end)
            for dg, dh in ipairs(c9) do
                local di = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, IsTouch and 32 or 28),
                    BackgroundColor3 = Theme.Surface3,
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = dg,
                    Parent = da,
                })
                AddCorner(di, UDim.new(0, 6))
                local dj = aB(di, "history", Theme.Muted, UDim2.new(0, 8, 0.5, 0))
                dj.Size = UDim2.fromOffset(13, 13)
                CreateLabel({
                    Position = UDim2.fromOffset(28, 0),
                    Size = UDim2.new(1, -34, 1, 0),
                    Text = dh,
                    TextSize = 13,
                    FontFace = Fonts.Regular,
                    Parent = di,
                })
                di.MouseEnter:Connect(function()
                    tween(di, { BackgroundTransparency = 0.5 }, 0.1)
                end)
                di.MouseLeave:Connect(function()
                    tween(di, { BackgroundTransparency = 1 }, 0.15)
                end)
                di.MouseButton1Down:Connect(function()
                    c8 += 1
                    c5.Text = dh
                    cm.Search = dh
                    db(dh)
                    dc(false)
                    c5:ReleaseFocus()
                    c7(false)
                end)
            end
        end
        local function dd()
            local de = b_.Scale.Scale
            local df = cY.Visible and (cY.AbsoluteSize.X / de + 8) or 0
            c_.Position = UDim2.new(1, -df, 0, 0)
            c1.Size = UDim2.new(1, -(df + b2 + 8), 1, 0)
            da.Size = UDim2.new(1, -(df + b2 + 8), 0, 0)
        end
        cY:GetPropertyChangedSignal("AbsoluteSize"):Connect(dd)
        task.defer(dd)
        local de = Create(
            "Frame",
            {
                Position = UDim2.fromOffset(0, b2 + 7),
                Size = UDim2.new(1, 0, 0, b3 + 2),
                BackgroundTransparency = 1,
                Parent = cW,
            }
        )
        local df = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -1, 0, 1),
            Size = UDim2.fromOffset(0, b3),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Surface2,
            Text = "",
            AutoButtonColor = false,
            Parent = de,
        })
        AddCorner(df, UDim.new(1, 0))
        aG(df, AddStroke(df))
        AddPadding(df, 10, 12)
        cN(df, 6)
        local dg = aB(df, "arrow-down-up", Theme.Accent, UDim2.new())
        dg.Size = UDim2.fromOffset(13, 13)
        local dh = CreateLabel({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = b6[cm.Sort],
            TextSize = 12,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 2,
            Parent = df,
        })
        local di = Create("ScrollingFrame", {
            Size = UDim2.new(1, -120, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollingDirection = Enum.ScrollingDirection.X,
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            CanvasSize = UDim2.new(),
            Parent = de,
        })
        di:SetAttribute("NoDrag", true)
        cN(di, 6)
        AddPadding(di, 1, 1, 1, 1)
        local function dj()
            local dk = df.AbsoluteSize.X / b_.Scale.Scale
            di.Size = UDim2.new(1, -(dk + 8), 1, 0)
        end
        df:GetPropertyChangedSignal("AbsoluteSize"):Connect(dj)
        task.defer(dj)
        local dk = b2 + 8 + b3 + 10
        local dl = cQ(cW)
        dl.Position = UDim2.fromOffset(0, dk)
        dl.Size = UDim2.new(1, 0, 1, -dk)
        AddPadding(dl, 1, 6, 1, 12)
        cO(dl, 10)
        local dm =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, LayoutOrder = 0, Parent = dl })
        local dn = CreateLabel({
            Size = UDim2.new(1, -100, 1, 0),
            Text = "",
            RichText = true,
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = dm,
        })
        local dp = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(0, 16),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Text = "Clear filters",
            TextSize = 12,
            FontFace = Fonts.Medium,
            TextColor3 = Theme.Accent,
            AutoButtonColor = false,
            Visible = false,
            Parent = dm,
        })
        local dq
        local function dr()
            return cm.Search ~= "" or cm.Tag ~= nil or cm.Filter ~= "All"
        end
        local function ds(dt)
            local du = {}
            if cm.Filter ~= "All" then
                table.insert(du, "in " .. cm.Filter)
            end
            if cm.Tag then
                table.insert(du, "tagged " .. cB(cm.Tag))
            end
            if cm.Search ~= "" then
                table.insert(du, ('matching <font color="#%s">"%s"</font>'):format(bc(Theme.Accent), cB(cm.Search)))
            end
            local dv = #du > 0 and (" " .. table.concat(du, ", ")) or ""
            if dt or (cl and #cf == 0) then
                dn.Text = "Searching" .. dv .. "..."
            else
                local dw = #cf
                dn.Text = ("%d%s config%s%s"):format(dw, ci and "+" or "", (dw == 1 and not ci) and "" or "s", dv)
            end
            dp.Visible = dr()
        end
        local dt = nil
        local function du(dv)
            cl = dv
            if dv and not dt then
                c0.Rotation = 0
                dt = TweenService:Create(
                    c0,
                    TweenInfo.new(0.9, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1),
                    { Rotation = 360 }
                )
                dt:Play()
            elseif not dv and dt then
                dt:Cancel()
                dt = nil
                tween(c0, { Rotation = 360 }, 0.35, Enum.EasingStyle.Quint)
            end
            ds()
        end
        local dv = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Parent = dl,
        })
        local dw = Create("UIGridLayout", {
            CellSize = UDim2.new(1, 0, 0, b1),
            CellPadding = UDim2.fromOffset(8, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = dv,
        })
        local function dx()
            local dy = dl.AbsoluteSize.X / b_.Scale.Scale
            local dz = dy >= 620 and 2 or 1
            dw.CellSize = UDim2.new(1 / dz, -(dz - 1) * 8 / dz, 0, b1)
        end
        dl:GetPropertyChangedSignal("AbsoluteSize"):Connect(dx)
        task.defer(dx)
        local dy = bF(dl, "Load more", { Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 2, Visible = false }, function()
            ce:LoadMore()
        end)
        local dz = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 180),
                BackgroundTransparency = 1,
                Visible = false,
                LayoutOrder = 3,
                Parent = dl,
            }
        )
        local dA = {}
        local function dB(dC)
            for dD = 1, dC do
                local dE = Create(
                    "Frame",
                    { BackgroundColor3 = Theme.Surface2, BorderSizePixel = 0, LayoutOrder = 100000 + #dA, Parent = dv }
                )
                AddCorner(dE, UDim.new(0, 10))
                AddStroke(dE)
                for dF, dG in ipairs({ { 14, 0.45 }, { 36, 0.3 }, { 58, 0.8 }, { 76, 0.6 } }) do
                    local dH = Create("Frame", {
                        Position = UDim2.fromOffset(14, dG[1]),
                        Size = UDim2.new(dG[2], -14, 0, dF == 1 and 14 or 10),
                        BackgroundColor3 = Theme.Surface3,
                        BorderSizePixel = 0,
                        Parent = dE,
                    })
                    AddCorner(dH, UDim.new(0, 4))
                    TweenService
                        :Create(
                            dH,
                            TweenInfo.new(0.75, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
                            { BackgroundTransparency = 0.65 }
                        )
                        :Play()
                end
                table.insert(dA, dE)
            end
        end
        local function dC()
            for dD, dE in ipairs(dA) do
                dE:Destroy()
            end
            dA = {}
        end
        local function dD(dE, dF)
            cK(dz)
            dz.Visible = dE ~= nil
            if not dE then
                return
            end
            local dG, dH = by(dz, dE == "error" and "cloud-off" or "search-x", dF)
            dG.Size = UDim2.fromOffset(280, 70)
            dG.Position = UDim2.new(0.5, 0, 0, 60)
            dH.TextWrapped = true
            dH.TextTruncate = Enum.TextTruncate.None
            dH.Size = UDim2.new(1, 0, 0, 32)
            if dE == "error" or dr() then
                bF(dz, dE == "error" and "Try again" or "Clear filters", {
                    AnchorPoint = Vector2.new(0.5, 0),
                    Position = UDim2.new(0.5, 0, 0, 132),
                    Size = UDim2.fromOffset(0, 30),
                    AutomaticSize = Enum.AutomaticSize.X,
                }, function()
                    if dE == "error" then
                        ce:Refresh()
                    else
                        dq()
                    end
                end)
            end
            ds()
        end
        local dE, dF, dG
        local function dH(dI)
            local dJ = dI.Record
            dI.Title.Text = cC(dJ.Name)
            local dK = { "by " .. dJ.Author }
            local dL = cA(dJ.Updated)
            if dL then
                table.insert(dK, dL)
            end
            if dJ.Count then
                table.insert(dK, dJ.Count .. (dJ.Count == 1 and " setting" or " settings"))
            end
            dI.Meta.Text = table.concat(dK, "  \u{b7}  ")
            dI.Desc.Text = dJ.Description ~= "" and cC(dJ.Description) or "No description"
            dI.Desc.TextTransparency = dJ.Description ~= "" and 0.2 or 0.55
            dI.Likes.Text = cz(dJ.Likes)
            dI.Installs.Text = cz(dJ.Installs)
            tween(dI.Heart, { ImageColor3 = dJ.Liked and Theme.Accent or Theme.Muted }, 0.15)
            local dM = cG(dJ)
            local dN, dO
            if dM == "Update" then
                dN, dO = "UPDATE", Theme.Accent
            elseif dM == "Installed" then
                dN, dO = "INSTALLED", Theme.Success
            elseif dJ.Mine then
                dN, dO = "YOURS", Theme.Accent
            elseif cH(dJ) then
                dN, dO = "OTHER SCRIPT", Theme.Warning
            end
            dI.Badge.Visible = dN ~= nil
            if dN then
                dI.Badge.Text = dN
                tween(dI.Badge, { TextColor3 = dO, BackgroundColor3 = dO }, 0)
            end
            dI.Star.Visible = ct[dJ.Id] ~= nil
            dI.InstallText.Text = dM == "Update" and "Update" or (dM == "Installed" and "Reinstall" or "Install")
            cK(dI.TagRow)
            for dP, dQ in ipairs(dJ.Tags) do
                if dP > 3 then
                    cM(dI.TagRow, "+" .. (#dJ.Tags - 3), dP)
                    break
                end
                cM(dI.TagRow, dQ, dP)
            end
        end
        local function dI(dJ, dK)
            local dL = Create(
                "TextButton",
                {
                    BackgroundColor3 = Theme.Surface2,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    LayoutOrder = dK,
                    Parent = dv,
                }
            )
            dL:SetAttribute("NoDrag", true)
            AddCorner(dL, UDim.new(0, 10))
            aG(dL, AddStroke(dL))
            AddPadding(dL, 14, 14, 12, 12)
            local dM = { Record = dJ, Frame = dL }
            dM.Title = CreateLabel({
                Size = UDim2.new(1, -110, 0, 18),
                RichText = true,
                TextSize = 14,
                FontFace = Fonts.Bold,
                Parent = dL,
            })
            local dN = Create("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Parent = dL,
            })
            local dO = cN(dN, 6)
            dO.HorizontalAlignment = Enum.HorizontalAlignment.Right
            dM.Star = CreateLabel({
                Size = UDim2.fromOffset(14, 18),
                Text = "\u{2605}",
                TextSize = 13,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 1,
                Parent = dN,
            })
            dM.Badge = CreateLabel({
                Size = UDim2.fromOffset(0, 17),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 0.85,
                TextSize = 10,
                FontFace = Fonts.Bold,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 2,
                Parent = dN,
            })
            AddCorner(dM.Badge, UDim.new(0, 5))
            AddPadding(dM.Badge, 6, 6)
            dM.Meta = CreateLabel({
                Position = UDim2.fromOffset(0, 20),
                Size = UDim2.new(1, 0, 0, 16),
                TextSize = 12,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                Parent = dL,
            })
            dM.Desc = CreateLabel({
                Position = UDim2.fromOffset(0, 41),
                RichText = true,
                Size = UDim2.new(1, 0, 0, 30),
                TextSize = 12,
                FontFace = Fonts.Regular,
                TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = dL,
            })
            local dP = Create("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                Parent = dL,
            })
            dM.TagRow = Create(
                "Frame",
                { Size = UDim2.new(1, -190, 1, 0), BackgroundTransparency = 1, ClipsDescendants = true, Parent = dP }
            )
            cN(dM.TagRow, 4)
            local dQ, dR = bF(
                dP,
                "Install",
                {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(76, 26),
                },
                function()
                    dF(dJ)
                end
            )
            cJ(dQ, dR)
            dM.InstallText = dR
            local dS = Create("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -86, 0.5, 0),
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Parent = dP,
            })
            cN(dS, 4)
            local function dT(dU, dV)
                local dW, dX = aB(dS, dU, Theme.Muted, UDim2.new())
                dW.Size = UDim2.fromOffset(12, 12)
                dW.LayoutOrder = dV
                local dY = CreateLabel({
                    Size = UDim2.fromOffset(0, 20),
                    AutomaticSize = Enum.AutomaticSize.X,
                    TextSize = 12,
                    TextColor3 = Theme.Muted,
                    TextTruncate = Enum.TextTruncate.None,
                    LayoutOrder = dV + 1,
                    Parent = dS,
                })
                return dY, dX
            end
            dM.Likes, dM.Heart = dT("heart", 1)
            Create("Frame", { Size = UDim2.fromOffset(4, 1), BackgroundTransparency = 1, LayoutOrder = 3, Parent = dS })
            dM.Installs = dT("download", 4)
            local dU = setupDragging(dL, function()
                return dl
            end)
            dL.MouseButton1Click:Connect(function()
                if dU() then
                    if cm.Search ~= "" then
                        db(cm.Search)
                    end
                    dE(dJ)
                end
            end)
            ch[dJ.Id] = dM
            dH(dM)
            return dM
        end
        local function dJ()
            for dK, dL in pairs(ch) do
                dL.Frame:Destroy()
            end
            ch = {}
            for dK, dL in ipairs(cf) do
                dI(dL, dK)
            end
        end
        local function dK()
            local dL = cm.Filter == "Favorites" and ct or cu
            local dM = string.lower(cm.Search)
            local dN = {}
            for dO, dP in pairs(dL) do
                local dQ = cm.Filter == "Favorites" and dP or (type(dP) == "table" and dP.Record)
                if type(dQ) == "table" then
                    dQ = table.clone(dQ)
                    dQ.Id = dO
                    local dR = cD(dQ)
                    local dS = dM == ""
                        or string.find(string.lower(dR.Name), dM, 1, true)
                        or string.find(string.lower(dR.Description), dM, 1, true)
                    if dS and cm.Tag then
                        dS = table.find(dR.Tags, cm.Tag) ~= nil
                    end
                    if dS then
                        table.insert(dN, dR)
                    end
                end
            end
            table.sort(dN, function(dO, dP)
                if cm.Sort == "New" then
                    return (dO.Updated or 0) > (dP.Updated or 0)
                elseif cm.Sort == "Installs" then
                    return dO.Installs > dP.Installs
                end
                return dO.Likes > dP.Likes
            end)
            return dN
        end
        local function dL()
            if cm.Filter == "Favorites" then
                return [[No favorites yet. Open a config and press Favorite to keep it here.]]
            elseif cm.Filter == "Installed" then
                return "Nothing installed from the cloud yet"
            elseif cm.Filter == "Mine" then
                return "You haven't published anything yet"
            elseif cm.Search ~= "" or cm.Tag then
                return "No configs match your search"
            end
            return tostring(bZ.EmptyText or "No configs shared yet. Be the first!")
        end
        function c7(dM)
            ck += 1
            local dN = ck
            if cm.Filter == "Favorites" or cm.Filter == "Installed" then
                du(false)
                dC()
                cf = dK()
                ci = false
                dJ()
                dy.Visible = false
                dD(#cf == 0 and "empty" or nil, dL())
                return
            end
            if type(bZ.OnFetch) ~= "function" then
                dJ()
                dD(#cf == 0 and "empty" or nil, dL())
                return
            end
            if dM then
                if not ci then
                    return
                end
                cj += 1
            else
                cj = 1
                cf = {}
                dJ()
                dl.CanvasPosition = Vector2.zero
            end
            du(true)
            dC()
            dB(dM and 2 or 4)
            dy.Visible = false
            dD(nil)
            local dO = {
                Search = cm.Search,
                Sort = cm.Sort,
                Filter = cm.Filter,
                Tag = cm.Tag,
                Page = cj,
                PageSize = ca,
                Folder = b_.ConfigFolder,
                UserId = LocalPlayer.UserId,
            }
            task.spawn(function()
                local dP, dQ, dR = aK(function()
                    return bZ.OnFetch(dO)
                end)
                if dN ~= ck then
                    return
                end
                du(false)
                dC()
                if not dP or type(dQ) ~= "table" then
                    if dM then
                        cj -= 1
                    end
                    if not dP then
                        warn("[NCT.HUB] cloud OnFetch error: " .. tostring(dQ))
                    end
                    ci = dM and ci or false
                    dy.Visible = false
                    dD("error", not dP and "Could not load configs" or tostring(dR or "Could not load configs"))
                    return
                end
                ci = dR == true
                local dS = {}
                for dT, dU in ipairs(cf) do
                    dS[dU] = true
                end
                for dT, dU in ipairs(dQ) do
                    local dV = cD(dU)
                    if dV and not dS[dV] then
                        dS[dV] = true
                        table.insert(cf, dV)
                        dI(dV, #cf)
                    end
                end
                dy.Visible = ci
                dD(#cf == 0 and "empty" or nil, dL())
            end)
        end
        dl:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            if not ci or cl then
                return
            end
            local dM = b_.Scale.Scale
            local dN = dl.AbsoluteCanvasSize.Y / dM - dl.AbsoluteWindowSize.Y / dM - dl.CanvasPosition.Y
            if dN < 160 then
                c7(true)
            end
        end)
        local dM, dN = {}, {}
        local function dO(dP)
            for dQ, dR in pairs(dM) do
                dR.Set(cm.Filter == dQ, dP)
            end
            for dQ, dR in pairs(dN) do
                dR.Set(cm.Tag == dQ, dP)
            end
            dh.Text = b6[cm.Sort]
        end
        for dP, dQ in ipairs(b7) do
            if not (dQ == "Mine" and bZ.MineFilter == false) then
                dM[dQ] = cL(di, dQ, dP, function()
                    if cm.Filter ~= dQ then
                        cm.Filter = dQ
                        dO()
                        c7(false)
                    end
                end)
            end
        end
        if #cb > 0 then
            Create(
                "Frame",
                {
                    Size = UDim2.fromOffset(1, 16),
                    BackgroundColor3 = Theme.Stroke,
                    BorderSizePixel = 0,
                    LayoutOrder = 10,
                    Parent = di,
                }
            )
        end
        for dP, dQ in ipairs(cb) do
            dQ = tostring(dQ)
            dN[dQ] = cL(di, dQ, 10 + dP, function()
                cm.Tag = cm.Tag ~= dQ and dQ or nil
                dO()
                c7(false)
            end)
        end
        df.MouseButton1Click:Connect(function()
            local dP = table.find(b5, cm.Sort) or 1
            cm.Sort = b5[dP % #b5 + 1]
            cv("CloudSort", cm.Sort)
            dO()
            c7(false)
        end)
        function dq()
            c8 += 1
            c5.Text = ""
            cm.Search, cm.Tag, cm.Filter = "", nil, "All"
            dO()
            c7(false)
        end
        dp.MouseButton1Click:Connect(dq)
        c5:GetPropertyChangedSignal("Text"):Connect(function()
            c6.Visible = c5.Text ~= ""
            dc(c5:IsFocused())
            c8 += 1
            local dP = c8
            local dQ = bM(c5.Text)
            if dQ ~= cm.Search then
                ds(true)
            end
            task.delay(0.35, function()
                dQ = bM(c5.Text)
                if dP == c8 and dQ ~= cm.Search then
                    cm.Search = dQ
                    c7(false)
                end
            end)
        end)
        c5.Focused:Connect(function()
            tween(c2, { Color = Theme.Accent }, 0.15)
            tween(c4, { ImageColor3 = Theme.Accent }, 0.15)
            dc(true)
        end)
        c5.FocusLost:Connect(function(dP)
            tween(c2, { Color = Theme.Stroke }, 0.2)
            tween(c4, { ImageColor3 = Theme.Muted }, 0.2)
            db(c5.Text)
            task.delay(0.15, function()
                if not c5:IsFocused() then
                    dc(false)
                end
            end)
            if dP then
                c8 += 1
                local dQ = bM(c5.Text)
                if dQ ~= cm.Search then
                    cm.Search = dQ
                    c7(false)
                end
            end
        end)
        c6.MouseButton1Click:Connect(function()
            c8 += 1
            c5.Text = ""
            if cm.Search ~= "" then
                cm.Search = ""
                c7(false)
            end
        end)
        b_:_listen("Began", function(dP, dQ)
            if dQ or dP.KeyCode ~= Enum.KeyCode.Slash then
                return
            end
            if b_.Open and b_.CurrentTab == b0 and co == cn.Browse and not UserInputService:GetFocusedTextBox() then
                task.defer(function()
                    c5:CaptureFocus()
                    c5.Text = c5.Text:gsub("/$", "")
                end)
            end
        end, ce)
        c_.MouseButton1Click:Connect(function()
            ce:Refresh()
        end)
        local function dP(dQ, dR, dS)
            if dQ.Code then
                dR(dQ.Code)
                return
            end
            local function dT(dU)
                if dS then
                    dS(dU)
                else
                    cw(false, "Could not load config", dU)
                end
            end
            if type(bZ.OnFetchCode) ~= "function" then
                dT("This config has no code")
                return
            end
            task.spawn(function()
                local dU, dV, dW = aK(function()
                    return bZ.OnFetchCode(cE(dQ))
                end)
                if dU and type(dV) == "string" and dV ~= "" then
                    dQ.Code = dV
                    dQ.Count = dQ.Count or cy(dV)
                    dR(dV)
                else
                    dT(tostring(dW or (not dU and "the request failed") or "no code came back"))
                end
            end)
        end
        function dF(dQ)
            if dQ._busy then
                return
            end
            dQ._busy = true
            dP(dQ, function(dR)
                dQ._busy = nil
                local dS, dT = b_:DecodeConfig(dR)
                if not dS then
                    cw(false, "Install failed", "The config code is invalid")
                    return
                end
                local dU = 0
                for dV in pairs(dS) do
                    dU += 1
                end
                local dV = cu[dQ.Id]
                local dW = nil
                if ba() then
                    dW = type(dV) == "table" and type(dV.Name) == "string" and b_:ConfigExists(dV.Name) and dV.Name
                        or cS(dQ.Name)
                end
                local dX = dT.Folder and dT.Folder ~= b_.ConfigFolder
                local function dY(dZ)
                    local d_ = dZ and dW or nil
                    local d0, d1 = b_:ImportConfig(dR, d_, true)
                    if not d0 then
                        cw(false, "Install failed", tostring(d1))
                        return
                    end
                    cu[dQ.Id] = { Updated = dQ.Updated or os.time(), Name = d_, At = os.time(), Record = cF(dQ) }
                    cv("CloudInstalled", cu)
                    dQ.Installs += 1
                    dG(dQ)
                    cw(true, "Config installed", d_ and ("Saved as " .. d_) or "Applied to your current settings")
                    if bZ.OnInstall then
                        task.spawn(wrapCallback, bZ.OnInstall, cE(dQ), d_)
                    end
                end
                local dZ = ("%s by %s changes %d setting%s."):format(dQ.Name, dQ.Author, dU, dU == 1 and "" or "s")
                if dX then
                    dZ ..= (" It was made for %s, so only matching settings apply."):format(dT.Folder)
                end
                if dW then
                    dZ ..= (" Install also saves it as %s; Apply only doesn't."):format(dW)
                end
                local d_ = { { Title = "Cancel" } }
                table.insert(d_, {
                    Title = "Apply only",
                    Variant = not dW and "Primary" or nil,
                    Callback = function()
                        dY(false)
                    end,
                })
                if dW then
                    table.insert(d_, {
                        Title = "Install",
                        Variant = "Primary",
                        Callback = function()
                            dY(true)
                        end,
                    })
                end
                b_:Dialog({
                    Title = cG(dQ) == "Update" and "Update config" or "Install config",
                    Content = dZ,
                    Icon = dX and "triangle-alert" or "download",
                    Buttons = d_,
                })
            end, function(dR)
                dQ._busy = nil
                cw(false, "Could not load config", dR)
            end)
        end
        local function dQ(dR)
            if type(bZ.OnLike) ~= "function" or dR._liking then
                return
            end
            local dS = not dR.Liked
            dR.Liked = dS
            dR.Likes = math.max(dR.Likes + (dS and 1 or -1), 0)
            dR._liking = true
            dG(dR)
            task.spawn(function()
                local dT, dU, dV = aK(function()
                    return bZ.OnLike(cE(dR), dS)
                end)
                dR._liking = nil
                if not dT or dU == false then
                    dR.Liked = not dS
                    dR.Likes = math.max(dR.Likes + (dS and -1 or 1), 0)
                    dG(dR)
                    cw(false, "Like not saved", tostring(dV or "Try again in a moment"))
                end
            end)
        end
        local function dR(dS)
            local dT = ct[dS.Id] == nil
            ct[dS.Id] = dT and cF(dS) or nil
            cv("CloudFavorites", ct)
            dG(dS)
            b_:Notify({
                Title = dT and "Added to favorites" or "Removed from favorites",
                Content = dS.Name,
                Icon = "star",
                Duration = 2,
            })
        end
        local function dS(dT)
            local dU = table.find(cf, dT)
            if dU then
                table.remove(cf, dU)
            end
            cg[dT.Id] = nil
            local dV = ch[dT.Id]
            if dV then
                dV.Frame:Destroy()
                ch[dT.Id] = nil
            end
            if #cf == 0 and not cl then
                dD("empty", dL())
            end
        end
        local function dT(dU)
            b_:Confirm({
                Title = "Delete config",
                Content = ([[Remove %s from the cloud? People who installed it keep their copy.]]):format(dU.Name),
                Icon = "trash-2",
                ConfirmText = "Delete",
                Callback = function()
                    task.spawn(function()
                        local dV, dW, dX = aK(function()
                            return bZ.OnDelete(cE(dU))
                        end)
                        if not dV or dW == false then
                            cw(false, "Delete failed", tostring(dX or "Try again in a moment"))
                            return
                        end
                        ct[dU.Id] = nil
                        cv("CloudFavorites", ct)
                        dS(dU)
                        cV(cn.Browse)
                        cw(true, "Config deleted", dU.Name)
                    end)
                end,
            })
        end
        local function dU(dV)
            local dW = type(bZ.ReportReasons) == "table" and bZ.ReportReasons or { "Broken", "Spam", "Inappropriate" }
            local dX = { { Title = "Cancel" } }
            for dY, dZ in ipairs(dW) do
                table.insert(dX, {
                    Title = tostring(dZ),
                    Callback = function()
                        task.spawn(function()
                            local d_, d0 = aK(function()
                                return bZ.OnReport(cE(dV), tostring(dZ))
                            end)
                            local d1 = d_ and d0 ~= false
                            cw(
                                d1,
                                d1 and "Report sent" or "Report failed",
                                d1 and "Thanks for letting us know" or "Try again in a moment"
                            )
                        end)
                    end,
                })
            end
            b_:Dialog({
                Title = "Report config",
                Content = ("What's wrong with %s?"):format(dV.Name),
                Icon = "flag",
                Buttons = dX,
            })
        end
        local dV = cQ(cn.Detail)
        AddPadding(dV, 1, 8, 1, 16)
        cO(dV, 10)
        local function dW(dX)
            local dY = type(dX) == "table" and dX.Value or nil
            if dY == nil then
                return "None"
            elseif type(dY) == "boolean" then
                return dY and "On" or "Off"
            elseif type(dY) == "number" then
                return (("%.2f"):format(dY):gsub("%.?0+$", ""))
            elseif type(dY) == "table" then
                if type(dY.Hex) == "string" then
                    return "#" .. string.upper(dY.Hex)
                elseif type(dY.Colors) == "table" then
                    local dZ = type(dY.Name) == "string" and dY.Name or "Custom"
                    if type(dY.Background) == "string" and dY.Background ~= "" then
                        dZ ..= ", image"
                    end
                    return dZ
                end
                local dZ = {}
                for d_, d0 in ipairs(dY) do
                    dZ[d_] = tostring(d0)
                end
                return #dZ > 0 and table.concat(dZ, ", ") or "None"
            end
            return tostring(dY)
        end
        local function dX(dY)
            local dZ, d_ = pcall(HttpService.JSONEncode, HttpService, type(dY) == "table" and dY.Value or nil)
            return dZ and d_ or tostring(dY)
        end
        local function dY()
            local dZ = cq
            if not dZ or not cp.Meta then
                return
            end
            cp.Title.Text = dZ.Name
            local d_ = { "by " .. dZ.Author }
            local d0 = cA(dZ.Updated)
            if d0 then
                table.insert(d_, "updated " .. d0)
            end
            if cH(dZ) then
                table.insert(d_, "made for " .. dZ.Folder)
            end
            cp.Meta.Text = table.concat(d_, "  \u{b7}  ")
            cp.Stats.Text = ("%s like%s  \u{b7}  %s install%s"):format(
                cz(dZ.Likes),
                dZ.Likes == 1 and "" or "s",
                cz(dZ.Installs),
                dZ.Installs == 1 and "" or "s"
            )
            if cp.BuiltFor ~= dZ or cp.BuiltMine ~= dZ.Mine then
                cp.BuiltFor, cp.BuiltMine = dZ, dZ.Mine
                local d1 = cp.Actions
                cK(d1)
                local d2 = 0
                local function d3(d4, d5, d6)
                    d2 += 1
                    local d7, d8 = bF(
                        d1,
                        d4,
                        { Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = d2 },
                        d6
                    )
                    d8.TextSize = 13
                    if d5 == "Primary" then
                        cJ(d7, d8)
                    elseif d5 == "Danger" then
                        tween(d8, { TextColor3 = Theme.Error }, 0)
                    end
                    return d8
                end
                cp.InstallLabel = d3("Install", "Primary", function()
                    dF(dZ)
                end)
                if type(bZ.OnLike) == "function" then
                    cp.LikeLabel = d3("Like", nil, function()
                        dQ(dZ)
                    end)
                end
                cp.FavoriteLabel = d3("Favorite", nil, function()
                    dR(dZ)
                end)
                d3("Copy code", nil, function()
                    dP(dZ, function(d4)
                        b_:CopyToClipboard(d4, "Config code")
                    end)
                end)
                if dZ.Mine then
                    if type(bZ.OnUpdate) == "function" then
                        d3("Edit", nil, function()
                            ce:OpenPublish(dZ)
                        end)
                    end
                    if type(bZ.OnDelete) == "function" then
                        d3("Delete", "Danger", function()
                            dT(dZ)
                        end)
                    end
                elseif type(bZ.OnReport) == "function" then
                    d3("Report", "Danger", function()
                        dU(dZ)
                    end)
                end
            end
            local d1 = cG(dZ)
            cp.InstallLabel.Text = d1 == "Update" and "Update" or (d1 == "Installed" and "Reinstall" or "Install")
            if cp.LikeLabel then
                cp.LikeLabel.Text = (dZ.Liked and "Liked" or "Like") .. "  \u{b7}  " .. cz(dZ.Likes)
            end
            cp.FavoriteLabel.Text = ct[dZ.Id] and "Favorited" or "Favorite"
        end
        local function dZ(d_, d0)
            local function d1(d2)
                if cr == d0 then
                    cp.Summary.Text = d2
                end
            end
            dP(d_, function(d2)
                if cr ~= d0 then
                    return
                end
                local d3 = b_:DecodeConfig(d2)
                if not d3 then
                    d1("The config code is invalid")
                    return
                end
                local d4 = bh(b_)
                local d5 = {}
                local d6 = 0
                for d7, d8 in pairs(d3) do
                    local d9 = Library.Flags[d7]
                    local ea = d9 ~= nil
                    local eb = ea and dX(d8) ~= dX(d4[d7])
                    if eb then
                        d6 += 1
                    end
                    table.insert(d5, {
                        Name = d9 and d9._searchName ~= "" and d9._searchName or d7,
                        Value = dW(d8),
                        Known = ea,
                        Changed = eb,
                        Rank = eb and 0 or (ea and 1 or 2),
                    })
                end
                table.sort(d5, function(d7, d8)
                    if d7.Rank ~= d8.Rank then
                        return d7.Rank < d8.Rank
                    end
                    return string.lower(d7.Name) < string.lower(d8.Name)
                end)
                d_.Count = #d5
                cp.Summary.Text = d6 == 0 and ("%d settings, all the same as yours"):format(#d5)
                    or ("%d settings, %d different from yours"):format(#d5, d6)
                cK(cp.Rows)
                for d7, d8 in ipairs(d5) do
                    if d7 > 150 then
                        cP(cp.Rows, ("and %d more"):format(#d5 - 150), 12, Theme.Muted, d7)
                        break
                    end
                    local d9 = Create("Frame", {
                        Size = UDim2.new(1, 0, 0, 30),
                        BackgroundColor3 = Theme.Surface2,
                        BackgroundTransparency = d8.Changed and 0 or 0.5,
                        BorderSizePixel = 0,
                        LayoutOrder = d7,
                        Parent = cp.Rows,
                    })
                    AddCorner(d9, UDim.new(0, 7))
                    if d8.Changed then
                        local ea = Create("Frame", {
                            AnchorPoint = Vector2.new(0, 0.5),
                            Position = UDim2.new(0, 10, 0.5, 0),
                            Size = UDim2.fromOffset(6, 6),
                            BackgroundColor3 = Theme.Accent,
                            BorderSizePixel = 0,
                            Parent = d9,
                        })
                        AddCorner(ea, UDim.new(1, 0))
                    end
                    CreateLabel({
                        Position = UDim2.fromOffset(24, 0),
                        Size = UDim2.new(0.55, -24, 1, 0),
                        Text = d8.Known and d8.Name or (d8.Name .. "  (not in this script)"),
                        TextSize = 12,
                        TextColor3 = d8.Known and Theme.Text or Theme.Muted,
                        Parent = d9,
                    })
                    CreateLabel({
                        AnchorPoint = Vector2.new(1, 0),
                        Position = UDim2.new(1, -10, 0, 0),
                        Size = UDim2.new(0.45, -10, 1, 0),
                        Text = d8.Value,
                        TextSize = 12,
                        FontFace = Fonts.Regular,
                        TextColor3 = d8.Changed and Theme.Accent or Theme.Muted,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        Parent = d9,
                    })
                end
                if ch[d_.Id] then
                    dH(ch[d_.Id])
                end
            end, d1)
        end
        function dE(d_)
            cq = d_
            cr += 1
            local d0 = cr
            cK(dV)
            cp = {}
            dV.CanvasPosition = Vector2.zero
            bF(
                dV,
                "Back",
                { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 },
                function()
                    cV(cn.Browse)
                end
            )
            cp.Title = cP(dV, d_.Name, 20, Theme.Text, 2, Fonts.Bold)
            cp.Meta = cP(dV, "", 12, Theme.Muted, 3)
            if d_.Description ~= "" then
                cP(dV, d_.Description, 13, Theme.Text, 4)
            end
            if #d_.Tags > 0 then
                local d1 = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    LayoutOrder = 5,
                    Parent = dV,
                })
                cN(d1, 4, true)
                for d2, d3 in ipairs(d_.Tags) do
                    cM(d1, d3, d2)
                end
            end
            cp.Stats = cP(dV, "", 12, Theme.Muted, 6)
            cp.Actions = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 7,
                Parent = dV,
            })
            cN(cp.Actions, 6, true)
            Create(
                "Frame",
                {
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Theme.Stroke,
                    BorderSizePixel = 0,
                    LayoutOrder = 8,
                    Parent = dV,
                }
            )
            cP(dV, "Settings", 14, Theme.Text, 9, Fonts.Bold)
            cp.Summary = cP(dV, "Loading settings...", 12, Theme.Muted, 10)
            cp.Rows = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 11,
                Parent = dV,
            })
            cO(cp.Rows, 4)
            dY()
            cV(cn.Detail)
            dZ(d_, d0)
        end
        function dG(d_)
            local d0 = ch[d_.Id]
            if d0 then
                dH(d0)
            end
            if cq == d_ and co == cn.Detail then
                dY()
            end
        end
        local d_ = { Mode = "Publish", Record = nil, Source = false, Tags = {}, Busy = false }
        local d0 = cQ(cn.Publish)
        AddPadding(d0, 1, 8, 1, 16)
        cO(d0, 8)
        bF(
            d0,
            "Back",
            { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 },
            function()
                cV(d_.Mode == "Edit" and d_.Record and cn.Detail or cn.Browse)
            end
        )
        local d1 = cP(d0, "Publish a config", 20, Theme.Text, 2, Fonts.Bold)
        cP(d0, "Name", 12, Theme.Muted, 3)
        local d2 = cR(d0, 4, "What is it for?", b2, b8)
        cP(d0, "Description", 12, Theme.Muted, 5)
        local d3 = cR(d0, 6, "What does it do, and how should people use it?", 90, b9)
        local d4 = cP(d0, "Tags", 12, Theme.Muted, 7)
        local d5 = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 8,
            Parent = d0,
        })
        cN(d5, 6, true)
        d4.Visible = #cb > 0 and cc > 0
        d5.Visible = d4.Visible
        cP(d0, "Settings to share", 12, Theme.Muted, 9)
        local d6 = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 10,
            Parent = d0,
        })
        cN(d6, 6, true)
        local d7 = cP(d0, "", 12, Theme.Muted, 11)
        local d8 = cP(d0, "", 12, Theme.Muted, 12)
        local d9 = cP(d0, "", 12, Theme.Error, 13)
        d9.Visible = false
        local ea = Create(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 14, Parent = d0 }
        )
        cN(ea, 6)
        local eb, ec = bF(
            ea,
            "Publish",
            { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1 },
            function()
                ce:_submit()
            end
        )
        cJ(eb, ec)
        bF(
            ea,
            "Cancel",
            { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2 },
            function()
                cV(d_.Mode == "Edit" and d_.Record and cn.Detail or cn.Browse)
            end
        )
        local ed = {}
        local function ee()
            for ef, eg in pairs(ed) do
                eg.Set(table.find(d_.Tags, ef) ~= nil)
            end
            d4.Text = cc > 0 and ("Tags  (%d/%d)"):format(#d_.Tags, cc) or "Tags"
        end
        for ef, eg in ipairs(cb) do
            eg = tostring(eg)
            ed[eg] = cL(d5, eg, ef, function()
                local eh = table.find(d_.Tags, eg)
                if eh then
                    table.remove(d_.Tags, eh)
                elseif #d_.Tags < cc then
                    table.insert(d_.Tags, eg)
                else
                    cw(false, "Too many tags", ("Pick up to %d"):format(cc))
                end
                ee()
            end)
        end
        local function ef(eg)
            if d_.Source == "Keep" then
                return nil, d_.Record and d_.Record.Count
            elseif d_.Source then
                local eh, ei = b_:ExportConfig(d_.Source)
                if not eh then
                    return nil, nil, ei
                end
                return eh, cy(eh)
            end
            local eh, ei = pcall(bj, b_, eg ~= "" and eg or "Cloud config", bh(b_))
            if not eh then
                return nil, nil, "could not encode your settings"
            end
            return ei, cy(ei)
        end
        local eg = {}
        local function eh()
            for ei, ej in pairs(eg) do
                ej.Set(ei == (d_.Source or "*current"))
            end
            local ei, ej, ek = ef(bM(d2.Text))
            if ek then
                d7.Text = tostring(ek)
            elseif d_.Source == "Keep" then
                d7.Text = "Keeps the settings already published" .. (ej and (" (" .. ej .. ")") or "")
            else
                d7.Text = ("%d setting%s from %s"):format(
                    ej or 0,
                    ej == 1 and "" or "s",
                    d_.Source or "your current settings"
                )
            end
        end
        local function ei()
            cK(d6)
            eg = {}
            local ej = 0
            local function ek(el, em)
                ej += 1
                eg[el] = cL(d6, em, ej, function()
                    d_.Source = el ~= "*current" and el or false
                    eh()
                end)
            end
            if d_.Mode == "Edit" then
                ek("Keep", "Keep published settings")
            end
            ek("*current", "Current settings")
            for el, em in ipairs(b_:ListConfigs()) do
                ek(em, em)
            end
            eh()
        end
        local function ej(ek)
            d9.Text = tostring(ek)
            d9.Visible = true
        end
        function ce:OpenPublish(ek)
            local el = type(ek) == "table" and ek.Id and cg[ek.Id] or nil
            if el then
                d_.Mode, d_.Record = "Edit", el
                d_.Source = "Keep"
                d_.Tags = table.clone(el.Tags)
                d2.Text = el.Name
                d3.Text = el.Description
            elseif d_.Mode == "Edit" then
                d_.Mode, d_.Record, d_.Source, d_.Tags = "Publish", nil, false, {}
                d2.Text = ""
                d3.Text = ""
            end
            d1.Text = el and "Edit config" or "Publish a config"
            ec.Text = el and "Save changes" or "Publish"
            d9.Visible = false
            local em = cx()
            d8.Text = em and ("Your name is hidden, so you publish as " .. cd) or ("You publish as " .. j.DisplayName)
            ee()
            ei()
            d0.CanvasPosition = Vector2.zero
            cV(cn.Publish)
        end
        d2:GetPropertyChangedSignal("Text"):Connect(function()
            d9.Visible = false
        end)
        function ce:_submit()
            if d_.Busy then
                return
            end
            local ek = bM(d2.Text)
            if ek == "" then
                ej("Give your config a name")
                return
            end
            local el, em, en = ef(ek)
            if en then
                ej(en)
                return
            end
            if d_.Source ~= "Keep" and (em or 0) == 0 then
                ej("There are no settings to share")
                return
            end
            local eo = d_.Mode == "Edit" and d_.Record or nil
            local ep = eo and bZ.OnUpdate or bZ.OnPublish
            if type(ep) ~= "function" then
                ej(eo and "Editing isn't available" or "Publishing isn't available")
                return
            end
            local eq = cx()
            local er = {
                Name = ek,
                Description = bM(d3.Text),
                Tags = table.clone(d_.Tags),
                Code = el,
                Count = em,
                Folder = b_.ConfigFolder,
                Author = eq and cd or LocalPlayer.DisplayName,
                AuthorId = not eq and LocalPlayer.UserId or nil,
                OwnerId = LocalPlayer.UserId,
                Streamer = eq,
            }
            d_.Busy = true
            ec.Text = eo and "Saving..." or "Publishing..."
            d9.Visible = false
            task.spawn(function()
                local es, et, eu = aK(function()
                    if eo then
                        return ep(cE(eo), er)
                    end
                    return ep(er)
                end)
                d_.Busy = false
                ec.Text = eo and "Save changes" or "Publish"
                if not es or et == false then
                    if not es then
                        warn("[NCT.HUB] cloud publish error: " .. tostring(et))
                    end
                    ej(es and eu and tostring(eu) or "Something went wrong, try again")
                    return
                end
                local ev = table.clone(er)
                ev.Code = el or (eo and eo.Code)
                ev.Updated = os.time()
                if type(et) == "table" then
                    for ew, ex in pairs(et) do
                        ev[ew] = ex
                    end
                end
                if eo then
                    ev.Id = eo.Id
                    cD(ev)
                    if ct[eo.Id] then
                        ct[eo.Id] = cF(eo)
                        cv("CloudFavorites", ct)
                    end
                    dG(eo)
                    cw(true, "Config updated", ek)
                    dE(eo)
                else
                    d2.Text = ""
                    d3.Text = ""
                    d_.Tags = {}
                    d_.Source = false
                    if type(et) == "table" then
                        ev.Mine = true
                        local ew = cD(ev)
                        if cm.Filter == "All" or cm.Filter == "Mine" then
                            table.insert(cf, 1, ew)
                            dJ()
                            dD(nil)
                        end
                        cw(true, "Config published", ek)
                        dE(ew)
                    else
                        cw(true, "Config published", ek)
                        cV(cn.Browse)
                        c7(false)
                    end
                end
            end)
        end
        function ce:Refresh()
            c7(false)
        end
        function ce:LoadMore()
            if not cl then
                c7(true)
            end
        end
        function ce:SetConfigs(ek, el)
            ck += 1
            du(false)
            dC()
            cf = {}
            for em, en in ipairs(type(ek) == "table" and ek or {}) do
                local eo = cD(en)
                if eo then
                    table.insert(cf, eo)
                end
            end
            ci = el == true
            dJ()
            dy.Visible = ci
            dD(#cf == 0 and "empty" or nil, dL())
        end
        function ce:AddConfigs(ek, el)
            ck += 1
            du(false)
            dC()
            for em, en in ipairs(type(ek) == "table" and ek or {}) do
                local eo = cD(en)
                if eo and not table.find(cf, eo) then
                    table.insert(cf, eo)
                    dI(eo, #cf)
                end
            end
            ci = el == true
            dy.Visible = ci
            dD(#cf == 0 and "empty" or nil, dL())
        end
        function ce:UpdateConfig(ek, el)
            local em = cg[tostring(ek)]
            if em and type(el) == "table" then
                local en = table.clone(el)
                en.Id = em.Id
                cD(en)
                dG(em)
            end
        end
        function ce:RemoveConfig(ek)
            local el = cg[tostring(ek)]
            if el then
                dS(el)
                if cq == el and co == cn.Detail then
                    cV(cn.Browse)
                end
            end
        end
        function ce:SetLoading(ek)
            ck += 1
            du(ek == true)
            dC()
            if cl then
                dB(4)
                dD(nil)
            end
        end
        function ce:SetError(ek)
            ck += 1
            du(false)
            dC()
            dD(ek and "error" or nil, tostring(ek or ""))
        end
        function ce:Open(ek)
            local el = cg[tostring(ek)]
            if el then
                b_:SelectTab(b0)
                dE(el)
            end
        end
        function ce:Back()
            cV(cn.Browse)
        end
        function ce:GetQuery()
            return table.clone(cm)
        end
        function ce:GetFavorites()
            local ek = {}
            for el, em in pairs(ct) do
                local en = table.clone(em)
                en.Id = el
                table.insert(ek, en)
            end
            return ek
        end
        function ce:GetInstalled()
            local ek = {}
            for el, em in pairs(cu) do
                table.insert(ek, { Id = el, Name = em.Name, Updated = em.Updated, Record = em.Record })
            end
            return ek
        end
        dO(true)
        cV(cn.Browse)
        local ek = false
        local function el()
            if not ek and b0._page.Visible then
                ek = true
                c7(false)
            end
        end
        b0._page:GetPropertyChangedSignal("Visible"):Connect(el)
        if type(bZ.OnFetch) ~= "function" then
            ek = true
            dD("empty", dL())
        else
            task.defer(el)
        end
        return ce
    end
    a2.CreateCloudConfigs = a2.CloudConfigs
    a2.CloudConfig = a2.CloudConfigs
    a2.CreateCloudConfig = a2.CloudConfigs
    function ElementBase:SetBadge() end
    function ElementBase:GetBadge()
        return nil
    end
    function a2:Dialog(bZ)
        bZ = resolveOptions(bZ, { Text = "Content", Message = "Content" })
        if self._dialog then
            self._dialog.Close()
        end
        local b_ = 300
        local b0 = 18
        local b1 = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 40,
            Parent = self.Body,
        })
        local b2 = Create("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 10),
            Size = UDim2.fromOffset(b_, 120),
            BackgroundColor3 = Theme.Background,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 41,
            Parent = b1,
        })
        AddCorner(b2, UDim.new(0, 10))
        local b3 = AddStroke(b2, Theme.Stroke, 1)
        local b5 = Create("UIScale", { Scale = 0.94, Parent = b2 })
        local b6 = {}
        local b7 = 0
        if bZ.Icon then
            local b8, b9 = aB(b2, bZ.Icon, Theme.Accent, UDim2.new(0, b0, 0, b0 + 9))
            b9.ImageTransparency = 1
            b8.ZIndex = 42
            b9.ZIndex = 42
            table.insert(b6, { b9, "ImageTransparency", 0 })
            b7 = 24
        end
        local b8 = CreateLabel({
            Position = UDim2.fromOffset(b0 + b7, b0),
            Size = UDim2.new(1, -(b0 * 2 + b7), 0, 18),
            Text = bZ.Title or "Are you sure?",
            TextSize = 15,
            TextTransparency = 1,
            ZIndex = 42,
            Parent = b2,
        })
        table.insert(b6, { b8, "TextTransparency", 0 })
        local b9 = 0
        if bZ.Content then
            local ca = CreateLabel({
                Position = UDim2.fromOffset(b0, b0 + 24),
                Size = UDim2.new(1, -b0 * 2, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = bZ.Content,
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextWrapped = true,
                TextTransparency = 1,
                TextTruncate = Enum.TextTruncate.None,
                TextYAlignment = Enum.TextYAlignment.Top,
                ZIndex = 42,
                Parent = b2,
            })
            table.insert(b6, { ca, "TextTransparency", 0 })
            b9 = math.max(ca.TextBounds.Y, 16) + 6
            ca:GetPropertyChangedSignal("TextBounds"):Connect(function()
                local cb = math.max(ca.TextBounds.Y, 16) + 6
                if cb ~= b9 then
                    b9 = cb
                    b2.Size = UDim2.fromOffset(b_, b0 + 24 + b9 + 12 + 34 + b0)
                    local cc = b2:FindFirstChild("ButtonRow")
                    if cc then
                        cc.Position = UDim2.fromOffset(b0, b0 + 24 + b9 + 12)
                    end
                end
            end)
        end
        local ca = Create("Frame", {
            Name = "ButtonRow",
            Position = UDim2.fromOffset(b0, b0 + 24 + b9 + 12),
            Size = UDim2.new(1, -b0 * 2, 0, 34),
            BackgroundTransparency = 1,
            ZIndex = 42,
            Parent = b2,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = ca,
        })
        b2.Size = UDim2.fromOffset(b_, b0 + 24 + b9 + 12 + 34 + b0)
        local cb = {}
        local cc = false
        function cb.Close()
            if cc then
                return
            end
            cc = true
            if self._dialog == cb then
                self._dialog = nil
            end
            tween(b1, { BackgroundTransparency = 1 }, 0.18)
            tween(
                b2,
                { BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 8) },
                0.18,
                Enum.EasingStyle.Quint
            )
            tween(b5, { Scale = 0.96 }, 0.18, Enum.EasingStyle.Quint)
            tween(b3, { Transparency = 1 }, 0.12)
            for cd, ce in ipairs(b6) do
                tween(ce[1], { [ce[2]] = 1 }, 0.12)
            end
            task.delay(0.2, function()
                b1:Destroy()
            end)
        end
        for cd, ce in ipairs(bZ.Buttons or {}) do
            local cf = ce.Variant == "Primary"
            local cg = Create("TextButton", {
                Size = UDim2.fromOffset(0, 34),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = cf and Theme.Accent or Theme.Surface2,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                LayoutOrder = cd,
                ZIndex = 43,
                Parent = ca,
            })
            AddCorner(cg, UDim.new(0, 7))
            local ch = AddStroke(cg, cf and Theme.Accent or Theme.Stroke, 1)
            AddPadding(cg, 14, 14)
            local ci = CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = ce.Title or ce.Name or "OK",
                TextSize = 13,
                TextColor3 = cf and Theme.AccentDark or Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextTransparency = 1,
                ZIndex = 44,
                Parent = cg,
            })
            local cj = cf and 0.12 or 0
            local ck = cf and 0.4 or 0
            table.insert(b6, { cg, "BackgroundTransparency", cj })
            table.insert(b6, { ch, "Transparency", ck })
            table.insert(b6, { ci, "TextTransparency", 0 })
            cg.MouseEnter:Connect(function()
                if cc then
                    return
                end
                if cf then
                    tween(cg, { BackgroundTransparency = 0 }, 0.12)
                    tween(ch, { Transparency = 0 }, 0.12)
                else
                    tween(ch, { Color = Theme.StrokeHover }, 0.12)
                end
            end)
            cg.MouseLeave:Connect(function()
                if cc then
                    return
                end
                if cf then
                    tween(cg, { BackgroundTransparency = cj }, 0.2)
                    tween(ch, { Transparency = ck }, 0.2)
                else
                    tween(ch, { Color = Theme.Stroke }, 0.2)
                end
            end)
            cg.MouseButton1Click:Connect(function()
                cb.Close()
                wrapCallback(ce.Callback)
            end)
        end
        if bZ.CloseOnBackdrop ~= false then
            b1.MouseButton1Click:Connect(function()
                cb.Close()
                wrapCallback(bZ.OnCancel)
            end)
        end
        self._dialog = cb
        tween(b1, { BackgroundTransparency = 0.45 }, 0.25)
        tween(b2, { BackgroundTransparency = 0, Position = UDim2.fromScale(0.5, 0.5) }, 0.3, Enum.EasingStyle.Quint)
        tween(b3, { Transparency = 0 }, 0.25)
        tween(b5, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
        for cd, ce in ipairs(b6) do
            tween(ce[1], { [ce[2]] = ce[3] }, 0.25)
        end
        return cb
    end
    function a2:Confirm(bZ)
        bZ = resolveOptions(bZ, { Text = "Content", Message = "Content" })
        return self:Dialog({
            Title = bZ.Title or "Are you sure?",
            Content = bZ.Content,
            Icon = bZ.Icon,
            OnCancel = bZ.OnCancel,
            Buttons = {
                { Title = bZ.CancelText or "Cancel", Callback = bZ.OnCancel },
                { Title = bZ.ConfirmText or "Confirm", Variant = "Primary", Callback = bZ.Callback },
            },
        })
    end
    function a2:_listen(bZ, b_, b0)
        local b1 = self._inputListeners[bZ]
        table.insert(b1, b_)
        local function b2()
            for b3, b5 in ipairs(b1) do
                if b5 == b_ then
                    table.remove(b1, b3)
                    break
                end
            end
        end
        if b0 then
            b0._listeners = b0._listeners or {}
            table.insert(b0._listeners, b2)
        end
        return b2
    end
    function a2:_indicatorY(bZ)
        local b_ = self._tabStack
        return (bZ._button.AbsolutePosition.Y - b_.AbsolutePosition.Y) / self.Scale.Scale + b_.Position.Y.Offset
    end
    function a2:_placeIndicator(bZ)
        local b_ = self.Indicator
        local b0 = self:_indicatorY(bZ)
        if not b_.Visible then
            b_.Visible = true
            b_.Position = UDim2.fromOffset(8, b0)
            b_.BackgroundTransparency = 1
            tween(b_, { BackgroundTransparency = 0.35 }, 0.3)
        end
        tween(b_, { Position = UDim2.fromOffset(8, b0) }, 0.45, Enum.EasingStyle.Quint)
    end
    function a2:_overflowHint(bZ, b_, b0, b1, b2)
        local b3 = Create(
            "Frame",
            {
                AnchorPoint = b_.AnchorPoint,
                Position = b_.Position,
                Size = b_.Size,
                BackgroundTransparency = 1,
                ZIndex = 3,
                Parent = bZ,
            }
        )
        local function b5()
            b3.Position = b_.Position
            b3.Size = b_.Size
            b3.Visible = b_.Visible
        end
        for b6, b7 in ipairs({ "Position", "Size", "Visible" }) do
            b_:GetPropertyChangedSignal(b7):Connect(b5)
        end
        local function b6(b7)
            return b1 and b7.Y or b7.X
        end
        local function b7()
            return self.Scale and self.Scale.Scale or 1
        end
        local function b8(b9)
            local ca = b6(b_.AbsoluteWindowSize) / b7()
            local cb = math.max(b6(b_.AbsoluteCanvasSize) / b7() - ca, 0)
            local cc = math.clamp(b6(b_.CanvasPosition) + b9 * ca * 0.75, 0, cb)
            tween(
                b_,
                { CanvasPosition = b1 and Vector2.new(0, cc) or Vector2.new(cc, 0) },
                0.35,
                Enum.EasingStyle.Quint
            )
        end
        local b9 = {}
        for ca, cb in ipairs({ -1, 1 }) do
            local cc = cb > 0
            local cd = Create("Frame", {
                AnchorPoint = b1 and Vector2.new(0, cc and 1 or 0) or Vector2.new(cc and 1 or 0, 0),
                Position = b1 and UDim2.fromScale(0, cc and 1 or 0) or UDim2.fromScale(cc and 1 or 0, 0),
                Size = b1 and UDim2.new(1, 0, 0, 34) or UDim2.new(0, 48, 1, 0),
                BackgroundColor3 = b2,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Visible = false,
                Parent = b3,
            })
            Create("UIGradient", {
                Rotation = b1 and (cc and 270 or 90) or (cc and 180 or 0),
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(0.4, 0.2),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = cd,
            })
            local ce = b1 and UDim2.new(0.5, 0, cc and 1 or 0, cc and -5 or 5)
                or UDim2.new(cc and 1 or 0, cc and -2 or 2, 0.5, 0)
            local cf = Create("TextButton", {
                AnchorPoint = b1 and Vector2.new(0.5, cc and 1 or 0) or Vector2.new(cc and 1 or 0, 0.5),
                Position = ce,
                Size = UDim2.fromOffset(0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.Surface3,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Visible = false,
                ZIndex = 2,
                Parent = b3,
            })
            AddCorner(cf, UDim.new(1, 0))
            local cg = AddStroke(cf, Theme.Stroke, 1)
            AddPadding(cf, 7, 7)
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 3),
                Parent = cf,
            })
            local ch = Create("ImageLabel", {
                Size = UDim2.fromOffset(12, 12),
                BackgroundTransparency = 1,
                ImageColor3 = Theme.Accent,
                ImageTransparency = 1,
                ScaleType = Enum.ScaleType.Fit,
                LayoutOrder = 1,
                ZIndex = 2,
                Parent = cf,
            })
            applyIcon(ch, b1 and (cc and "chevron-down" or "chevron-up") or (cc and "chevron-right" or "chevron-left"))
            local ci = "ImageTransparency"
            if ch.Image == "" then
                ch:Destroy()
                ch = CreateLabel({
                    Size = UDim2.fromOffset(10, 20),
                    Text = "\u{203a}",
                    TextSize = 16,
                    TextColor3 = Theme.Accent,
                    TextTransparency = 1,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextTruncate = Enum.TextTruncate.None,
                    Rotation = b1 and (cc and 90 or -90) or (cc and 0 or 180),
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = cf,
                })
                ci = "TextTransparency"
            end
            local cj = CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = "",
                TextSize = 11,
                TextColor3 = Theme.Text,
                TextTransparency = 1,
                TextTruncate = Enum.TextTruncate.None,
                Visible = false,
                LayoutOrder = 2,
                ZIndex = 2,
                Parent = cf,
            })
            cf.MouseEnter:Connect(function()
                if not isLastInputTouch() then
                    tween(cg, { Color = Theme.StrokeHover }, 0.12)
                end
            end)
            cf.MouseLeave:Connect(function()
                tween(cg, { Color = Theme.Stroke }, 0.2)
            end)
            cf.MouseButton1Click:Connect(function()
                b8(cb)
            end)
            b9[cb] = {
                Direction = cb,
                Fade = cd,
                Chip = cf,
                Stroke = cg,
                Arrow = ch,
                ArrowFade = ci,
                Count = cj,
                Home = ce,
                Shown = false,
                Generation = 0,
            }
        end
        local function ca(cb, cc)
            if cb.Shown == cc then
                return
            end
            cb.Shown = cc
            cb.Generation += 1
            local cd = cb.Home + (b1 and UDim2.fromOffset(0, cb.Direction * 6) or UDim2.fromOffset(cb.Direction * 6, 0))
            local ce = cc and 0 or 1
            if cc then
                cb.Fade.Visible = true
                cb.Chip.Visible = true
                cb.Chip.Position = cd
                tween(cb.Chip, { Position = cb.Home, BackgroundTransparency = 0.08 }, 0.3, Enum.EasingStyle.Quint)
            else
                tween(cb.Chip, { Position = cd, BackgroundTransparency = 1 }, 0.2, Enum.EasingStyle.Quint)
                local cf = cb.Generation
                task.delay(0.21, function()
                    if cb.Generation == cf then
                        cb.Fade.Visible = false
                        cb.Chip.Visible = false
                    end
                end)
            end
            tween(cb.Fade, { BackgroundTransparency = ce }, 0.2)
            tween(cb.Stroke, { Transparency = ce }, 0.2)
            tween(cb.Arrow, { [cb.ArrowFade] = ce }, 0.2)
            tween(cb.Count, { TextTransparency = ce }, 0.2)
        end
        local function cb()
            local cc = b6(b_.AbsoluteWindowSize)
            local cd = (b6(b_.AbsoluteCanvasSize) - cc) / b7()
            local ce = b6(b_.CanvasPosition)
            local cf = b6(b_.AbsolutePosition)
            local cg, ch = 0, 0
            for ci, cj in ipairs(b0:GetChildren()) do
                if cj:IsA("GuiObject") and cj.Visible and b6(cj.AbsoluteSize) > 0 then
                    local ck = b6(cj.AbsolutePosition) + b6(cj.AbsoluteSize) / 2 - cf
                    if ck < 0 then
                        cg += 1
                    elseif ck > cc then
                        ch += 1
                    end
                end
            end
            for ci, cj in pairs(b9) do
                local ck = ci < 0 and cg or ch
                cj.Count.Text = tostring(ck)
                cj.Count.Visible = ck > 0
                ca(cj, cd > 1 and (ci < 0 and ce > 1 or ci > 0 and ce < cd - 1))
            end
        end
        for cc, cd in ipairs({ "CanvasPosition", "AbsoluteCanvasSize", "AbsoluteWindowSize" }) do
            b_:GetPropertyChangedSignal(cd):Connect(cb)
        end
        task.defer(cb)
    end
    function a2:_scrollTabIntoView(bZ)
        local b_ = self.TabList
        local b0 = self.Scale.Scale
        local b1 = (bZ._button.AbsolutePosition.Y - b_.AbsolutePosition.Y) / b0 + b_.CanvasPosition.Y
        local b2 = b1 + bZ._button.AbsoluteSize.Y / b0
        local b3 = b_.AbsoluteWindowSize.Y / b0
        local b5 = b_.CanvasPosition.Y
        if b1 - 8 < b5 then
            b5 = b1 - 8
        elseif b2 + 8 > b5 + b3 then
            b5 = b2 + 8 - b3
        else
            return
        end
        tween(b_, { CanvasPosition = Vector2.new(0, math.max(0, b5)) }, 0.35, Enum.EasingStyle.Quint)
    end
    function a2:_closePopups()
        if self._closePopup then
            self._closePopup()
        end
    end
    function a2:_popoutLayer()
        if self._popLayer then
            return self._popLayer
        end
        local bZ = Create(
            "Frame",
            {
                Name = "PopOuts",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                ZIndex = 20,
                Parent = self.Gui,
            }
        )
        local b_ = Create("UIScale", { Parent = bZ })
        self._popLayer = bZ
        self._popPanels = {}
        self:_listen("Render", function()
            local b0 = math.max(self.Scale.Scale, 0.05)
            if math.abs(b_.Scale - b0) > 1e-4 then
                b_.Scale = b0
                bZ.Size = UDim2.fromScale(1 / b0, 1 / b0)
            end
            bZ.Visible = self.Open == true and not self._destroyed
        end)
        return bZ
    end
    function a2:_popupHost(bZ)
        local b_ = self._popLayer
        if b_ and bZ and bZ:IsDescendantOf(b_) then
            return b_
        end
        return self.Body
    end
    function a2:_overPopout(bZ)
        local b_ = self._popLayer
        if not b_ or not b_.Visible then
            return false
        end
        for b0, b1 in ipairs(self._popPanels) do
            if b1.Parent and b1.Visible and getAbsoluteBounds(bZ, b1) then
                return true
            end
        end
        return false
    end
    function a2:_fade(bZ, b_)
        local b0, b1 = self._fader, self.Body
        self._fadeGeneration = (self._fadeGeneration or 0) + 1
        local b2 = self._fadeGeneration
        if b1.Parent ~= b0 then
            b0.GroupTransparency = self._bodyAlpha
            b1.Parent = b0
        end
        b0.Visible = true
        self._bodyAlpha = bZ
        tween(b0, { GroupTransparency = bZ }, b_)
        task.delay(b_ + 0.03, function()
            if self._fadeGeneration == b2 and bZ <= 0 and not self._destroyed then
                b1.Parent = self.Root
                b0.Visible = false
            end
        end)
    end
    function a2:SelectTab(bZ)
        if self.CurrentTab == bZ then
            return
        end
        local b_ = self.CurrentTab
        self:_resetSearch()
        self:_closePopups()
        self.CurrentTab = bZ
        self:_settleTransition()
        local b0 = (self._transitionGeneration or 0) + 1
        self._transitionGeneration = b0
        if b_ then
            tween(b_._label, { TextColor3 = Theme.Muted }, 0.3)
            if b_._icon then
                ar(b_._icon, Theme.Muted, false, 0.3)
            end
            local b1 = self._outLayer
            b_._page.Parent = b1
            self._outPage = b_._page
            b1.GroupTransparency = 0
            b1.Position = UDim2.fromOffset(0, 0)
            b1.Visible = true
            tween(b1, { GroupTransparency = 1, Position = UDim2.fromOffset(0, -6) }, 0.2, Enum.EasingStyle.Quint)
            task.delay(0.18, function()
                if self._transitionGeneration == b0 then
                    self:_settleOut()
                end
            end)
        end
        tween(bZ._button, { BackgroundTransparency = 1 }, 0.2)
        tween(bZ._stroke, { Transparency = 1 }, 0.2)
        tween(bZ._label, { TextColor3 = Theme.Text }, 0.3)
        if bZ._icon then
            ar(bZ._icon, Theme.Text, true, 0.3)
        end
        self:_placeIndicator(bZ)
        self:_scrollTabIntoView(bZ)
        local b1 = bZ._page
        b1.Position = UDim2.fromOffset(0, 0)
        b1.Visible = true
        b1.Parent = self._inLayer
        self._inPage = b1
        bz(self._inLayer)
        task.delay(0.32, function()
            if self._transitionGeneration == b0 then
                self:_settleIn()
            end
        end)
    end
    function a2:_settleOut()
        local bZ = self._outPage
        if bZ then
            bZ.Parent = self.Content
            bZ.Visible = false
            self._outPage = nil
        end
        self._outLayer.Visible = false
    end
    function a2:_settleIn()
        local bZ = self._inPage
        if bZ then
            bZ.Parent = self.Content
            bZ.Position = UDim2.fromOffset(0, 0)
            self._inPage = nil
        end
        self._inLayer.Visible = false
    end
    function a2:_settleTransition()
        self:_settleOut()
        self:_settleIn()
    end
    local bZ = {
        Rain = { Image = "rbxassetid://241868005", Count = 90, Stretch = true },
        Snow = { Image = "rbxassetid://99851851", Count = 60 },
        Ember = { Image = "rbxassetid://242205518", Count = 55 },
        Sakura = { Petal = true, Count = 46, Glow = Color3.fromRGB(255, 150, 190), GlowAmount = 0.1 },
        Fireflies = { Image = Assets.Glow, Count = 34, Glow = Color3.fromRGB(70, 150, 60), GlowAmount = 0.16 },
        Matrix = {
            Text = true,
            Count = 38,
            Glow = Color3.fromRGB(30, 200, 90),
            GlowAmount = 0.07,
            Glyphs = "01234567890123456789\u{30a2}\u{30a4}\u{30a6}\u{30a8}\u{30aa}\u{30ab}\u{30ad}\u{30af}\u{30b1}\u{30b3}\u{30b5}\u{30b7}\u{30b9}\u{30bb}\u{30bd}\u{30bf}\u{30c1}\u{30c4}\u{30c6}\u{30c8}\u{30ca}\u{30cb}\u{30cc}\u{30cd}\u{30ce}\u{30cf}\u{30d2}\u{30d5}\u{30d8}\u{30db}\u{30de}\u{30df}\u{30e0}\u{30e1}\u{30e2}\u{30e4}\u{30e6}\u{30e8}\u{30e9}\u{30ea}\u{30eb}\u{30ec}\u{30ed}\u{30ef}\u{30f3}+-*=<>:",
        },
    }
    local b_ = {
        rain = "Rain",
        snow = "Snow",
        ember = "Ember",
        embers = "Ember",
        fire = "Ember",
        hellfire = "Ember",
        sakura = "Sakura",
        petals = "Sakura",
        cherryblossom = "Sakura",
        firefly = "Fireflies",
        fireflies = "Fireflies",
        matrix = "Matrix",
        matrixrain = "Matrix",
        code = "Matrix",
    }
    local b0 = Vector2.new(7 / 420, 151 / 263)
    local b1 = Random.new()
    local function b2(b3)
        if type(b3) == "string" and ({ ui = true, window = true, inside = true })[b3:lower()] then
            return "UI"
        end
        return "Screen"
    end
    local function b3(b5)
        if type(b5) ~= "string" then
            return "None"
        end
        return b_[(b5:lower():gsub("[%s_%-]", ""))] or "None"
    end
    local function b5(b6, b7)
        return b1:NextNumber(b6, b7)
    end
    local function b6(b7, b8, b9, ca, cb)
        b8.Time = b5(0, 10)
        b8.Phase = b5(0, math.pi * 2)
        if b7 == "Rain" then
            local cc = b5(2, 3.5)
            b8.Size = Vector2.new(cc, b5(26, 52))
            b8.VY = b5(950, 1400)
            b8.VX = b8.VY * 0.12
            b8.Sway, b8.Spin = 0, 0
            b8.Rotation = -math.deg(math.atan2(b8.VX, b8.VY))
            b8.Alpha = b5(0, 0.35)
            b8.X = b5(-0.15 * b9, b9)
            b8.Y = cb and b5(-40, ca) or b5(-120, -b8.Size.Y)
        elseif b7 == "Snow" then
            local cc = b5(6, 17)
            b8.Size = Vector2.new(cc, cc)
            b8.VY = b5(30, 55) * (0.6 + cc / 17)
            b8.VX = b5(-8, 14)
            b8.Sway = b5(12, 38)
            b8.Frequency = b5(0.5, 1.3)
            b8.Spin = b5(-60, 60)
            b8.Rotation = b5(0, 360)
            b8.Alpha = b5(0.05, 0.45)
            b8.X = b5(0, b9)
            b8.Y = cb and b5(-20, ca) or b5(-60, -cc)
        elseif b7 == "Sakura" then
            local cc = b5(7, 14)
            b8.Size = Vector2.new(cc, cc * b5(0.55, 0.75))
            b8.VY = b5(35, 70)
            b8.VX = b5(18, 45)
            b8.Sway = b5(14, 34)
            b8.Frequency = b5(0.6, 1.4)
            b8.Flutter = b5(1.2, 2.6)
            b8.Spin = b5(-90, 90)
            b8.Rotation = b5(0, 360)
            b8.Alpha = b5(0.05, 0.35)
            b8.Color = Color3.fromRGB(255, 205, 220):Lerp(Color3.fromRGB(255, 140, 180), b5(0, 1))
            b8.X = b5(-0.25 * b9, b9)
            b8.Y = cb and b5(-20, ca) or b5(-60, -cc)
        elseif b7 == "Fireflies" then
            local cc = b5(14, 28)
            b8.Size = Vector2.new(cc, cc)
            b8.VY = b5(-14, 8)
            b8.VX = b5(-12, 12)
            b8.Sway = b5(10, 30)
            b8.SwayY = b5(8, 22)
            b8.Frequency = b5(0.3, 0.8)
            b8.Spin, b8.Rotation = 0, 0
            b8.Alpha = b5(0, 0.25)
            b8.Life = b5(5, 11)
            b8.Age = cb and b5(0, b8.Life) or 0
            b8.Pulse = b5(1.5, 3.5)
            b8.Color = Color3.fromRGB(200, 255, 120):Lerp(Color3.fromRGB(255, 230, 120), b5(0, 1))
            b8.X = b5(0, b9)
            b8.Y = b5(ca * 0.15, ca)
        elseif b7 == "Matrix" then
            local cc = bZ.Matrix
            if not cc.List then
                cc.List = {}
                for cd, ce in utf8.codes(cc.Glyphs) do
                    table.insert(cc.List, utf8.char(ce))
                end
            end
            local cd = cc.List
            local ce = math.floor(b5(12, 19))
            local cf = math.floor(b5(8, 20))
            b8.TextSize = ce
            b8.Size = Vector2.new(ce + 6, ce * cf)
            b8.VY = b5(160, 360) * (ce / 15)
            b8.VX, b8.Sway, b8.Spin, b8.Rotation = 0, 0, 0, 0
            b8.Alpha = b5(0, 0.25) + (19 - ce) * 0.04
            b8.X = math.floor(b5(0, b9) / 18) * 18 + 9
            b8.Y = cb and b5(-b8.Size.Y / 2, ca) or -b8.Size.Y / 2 - b5(0, 240)
            b8.Chars = {}
            for cg = 1, cf do
                b8.Chars[cg] = cd[math.random(#cd)]
            end
            b8.Shuffle = b5(0.05, 0.2)
        else
            local cc = b5(4, 12)
            b8.Size = Vector2.new(cc, cc)
            b8.VY = -b5(60, 170)
            b8.VX = b5(-12, 12)
            b8.Sway = b5(8, 28)
            b8.Frequency = b5(1, 2.4)
            b8.Spin = b5(-140, 140)
            b8.Rotation = b5(0, 360)
            b8.Alpha = b5(0, 0.3)
            b8.Color = Color3.fromRGB(255, 70, 20):Lerp(Color3.fromRGB(255, 190, 70), b5(0, 1))
            b8.X = b5(0, b9)
            b8.Y = cb and b5(ca * 0.2, ca + 10) or ca + b5(10, 80)
        end
        local cc = b8.Label
        if b7 == "Rain" then
            cc.Size = UDim2.fromOffset(b8.Size.X / b0.X, b8.Size.Y / b0.Y)
        else
            cc.Size = UDim2.fromOffset(b8.Size.X, b8.Size.Y)
        end
        if b7 == "Matrix" then
            cc.TextSize = b8.TextSize
            cc.Text = table.concat(b8.Chars, "\n")
        elseif b7 == "Sakura" then
            cc.BackgroundColor3 = b8.Color
        else
            cc.ImageColor3 = b8.Color or (b7 == "Rain" and Color3.fromRGB(190, 210, 245) or Color3.new(1, 1, 1))
        end
    end
    function a2:_buildBackdrop(b7)
        local b8 = Create(
            "Frame",
            {
                Name = "Backdrop",
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = 0,
                Parent = self.Gui,
            }
        )
        local b9 = Create("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = b8,
        })
        Create("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0),
                NumberSequenceKeypoint.new(0.5, 0.3),
                NumberSequenceKeypoint.new(1, 0),
            }),
            Parent = b9,
        })
        local ca = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 0.5),
            BackgroundColor3 = Color3.fromRGB(255, 60, 15),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 1,
            Parent = b8,
        })
        Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = ca })
        local cb = Create(
            "Frame",
            {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
                ZIndex = 2,
                Parent = b8,
            }
        )
        ca.Parent = cb
        self._backdrop = b8
        self._backdropTintFrame = b9
        self._backdropHeat = ca
        self._weatherField = cb
        self._weatherParticles = {}
        self._backdropFade = 0
        self._weatherKick = 0
        self._backdropShown = false
        self._backdropEnabled = b7.Enabled ~= false
        self._backdropTint = math.clamp(tonumber(b7.Tint) or 0.45, 0, 1)
        self._backdropDim = b7.Dim ~= false
        self._dimLevel = self._backdropDim and 1 or 0
        self._weatherDensity = math.clamp(tonumber(b7.Density) or 1, 0, 3)
        self._weatherSpeed = math.clamp(tonumber(b7.Speed) or 1, 0.1, 3)
        self.Weather = b3(b7.Weather == nil and "Snow" or b7.Weather)
        self.WeatherMode = "Screen"
        self:SetWeatherMode(b7.Mode)
        self:_rebuildWeather()
        table.insert(self._frameSteps, function(cc)
            self:_stepBackdrop(cc)
        end)
    end
    function a2:_weatherSize()
        if self.WeatherMode == "UI" then
            return Vector2.new(self.Root.Size.X.Offset, self.Root.Size.Y.Offset)
        end
        return self.Gui.AbsoluteSize
    end
    function a2:_rebuildWeather()
        for b7, b8 in ipairs(self._weatherParticles) do
            b8.Label:Destroy()
        end
        self._weatherParticles = {}
        local b7 = bZ[self.Weather]
        if not b7 then
            return
        end
        self._backdropHeat.BackgroundColor3 = b7.Glow or Color3.fromRGB(255, 60, 15)
        local b8 = self:_weatherSize()
        local b9 = b7.Count * self._weatherDensity * (self.WeatherMode == "UI" and 0.45 or 1)
        for ca = 1, math.floor(b9 + 0.5) do
            local cb, cc
            if b7.Text then
                cc = "TextTransparency"
                cb = Create("TextLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Text = "",
                    TextColor3 = Color3.fromRGB(90, 255, 140),
                    TextTransparency = 1,
                    FontFace = Font.fromEnum(Enum.Font.Code),
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    LineHeight = 1,
                    ZIndex = 2,
                    Parent = self._weatherField,
                })
                Create("UIGradient", {
                    Rotation = 90,
                    Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
                        ColorSequenceKeypoint.new(0.88, Color3.new(1, 1, 1)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 255, 240)),
                    }),
                    Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(0.6, 0.45),
                        NumberSequenceKeypoint.new(1, 0),
                    }),
                    Parent = cb,
                })
            elseif b7.Petal then
                cc = "BackgroundTransparency"
                cb = Create("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.fromRGB(255, 190, 210),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 2,
                    Parent = self._weatherField,
                })
                AddCorner(cb, UDim.new(1, 0))
                Create(
                    "UIGradient",
                    {
                        Rotation = 35,
                        Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(235, 200, 215)),
                        Parent = cb,
                    }
                )
            else
                cc = "ImageTransparency"
                cb = Create("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Image = b7.Image,
                    ImageTransparency = 1,
                    ScaleType = b7.Stretch and Enum.ScaleType.Stretch or Enum.ScaleType.Fit,
                    ZIndex = 2,
                    Parent = self._weatherField,
                })
            end
            local cd = { Label = cb, Property = cc }
            b6(self.Weather, cd, b8.X, b8.Y, true)
            table.insert(self._weatherParticles, cd)
        end
    end
    function a2:_stepBackdrop(b7)
        local b8 = self._backdropShown and 1 or 0
        local b9 = self._backdropFade
        if b9 == b8 and b8 == 0 then
            return
        end
        if b9 < b8 then
            b9 = math.min(b9 + b7 / 0.45, b8)
        elseif b9 > b8 then
            b9 = math.max(b9 - b7 / 0.25, b8)
        end
        self._backdropFade = b9
        if b9 <= 0 then
            self._backdrop.Visible = false
            self._weatherField.Visible = false
            return
        end
        local ca = 1 - (1 - b9) ^ 3
        local cb = self.Weather
        local cc = self._dimLevel
        if self._backdropDim then
            cc = math.min(cc + b7 / 0.3, 1)
        else
            cc = math.max(cc - b7 / 0.3, 0)
        end
        self._dimLevel = cc
        self._backdropTintFrame.BackgroundTransparency = 1 - self._backdropTint * ca * cc
        local cd = bZ[cb]
        self._backdropHeat.BackgroundTransparency = cb == "Ember"
                and 1 - (0.22 + math.sin(os.clock() * 2.1) * 0.05) * ca
            or cd and cd.GlowAmount and 1 - (cd.GlowAmount + math.sin(os.clock() * 0.8) * cd.GlowAmount * 0.25) * ca
            or 1
        local ce = self._weatherKick
        self._weatherKick = math.max(ce - b7 * 1.3, 0)
        local cf = self._weatherSpeed * (1 + ce * ce * 2.5)
        local cg = self:_weatherSize()
        local ch, ci = cg.X, cg.Y
        for cj, ck in ipairs(self._weatherParticles) do
            ck.Time += b7
            ck.X += ck.VX * b7 * cf
            ck.Y += ck.VY * b7 * cf
            ck.Rotation += ck.Spin * b7 * cf
            local cl = math.max(ck.Size.X, ck.Size.Y)
            if ck.Life then
                ck.Age += b7
            end
            if
                (ck.Life and ck.Age > ck.Life)
                or (not ck.Life and ((ck.VY > 0 and ck.Y > ci + cl) or (ck.VY < 0 and ck.Y < -cl)))
            then
                b6(cb, ck, ch, ci, false)
            elseif ck.X > ch + cl * 4 then
                ck.X -= ch + cl * 6
            elseif ck.X < -cl * 4 then
                ck.X += ch + cl * 6
            end
            local cm = ck.X
            local cn = 1 - ck.Alpha
            if ck.Sway ~= 0 then
                cm += math.sin(ck.Time * ck.Frequency + ck.Phase) * ck.Sway
            end
            local co = ck.Y
            local cp = ck.Label
            if cb == "Ember" then
                cn *= math.clamp(ck.Y / (ci * 0.85), 0, 1) ^ 0.6
                cn *= 0.75 + math.sin(ck.Time * 9 + ck.Phase) * 0.25
            elseif cb == "Sakura" then
                local cq = math.abs(math.cos(ck.Time * ck.Flutter + ck.Phase))
                cp.Size = UDim2.fromOffset(ck.Size.X * (0.3 + cq * 0.7), ck.Size.Y)
            elseif cb == "Fireflies" then
                co += math.cos(ck.Time * ck.Frequency * 1.3 + ck.Phase) * ck.SwayY
                local cq, cr = ck.Age, ck.Life
                cn *= math.clamp(math.min(cq / 1.2, (cr - cq) / 1.2), 0, 1)
                cn *= 0.5 + math.sin(ck.Time * ck.Pulse + ck.Phase) * 0.5
            elseif cb == "Matrix" then
                ck.Shuffle -= b7 * cf
                if ck.Shuffle <= 0 then
                    ck.Shuffle = b5(0.05, 0.2)
                    local cq = bZ.Matrix.List
                    local cr = ck.Chars
                    cr[math.random(#cr)] = cq[math.random(#cq)]
                    cr[#cr] = cq[math.random(#cq)]
                    cp.Text = table.concat(cr, "\n")
                end
            end
            cp.Position = UDim2.fromOffset(cm, co)
            cp.Rotation = ck.Rotation
            cp[ck.Property or "ImageTransparency"] = 1 - cn * ca
        end
    end
    function a2:_refreshBackdrop(b7)
        if not self._backdrop then
            return
        end
        local b8 = self._backdropEnabled
            and self._introDone
            and self.Open
            and not self.Minimized
            and not self._destroyed
        if b8 and not self._backdropShown then
            self._backdrop.Visible = true
            self._weatherField.Visible = true
            if self._backdropFade <= 0 then
                local b9 = self:_weatherSize()
                for ca, cb in ipairs(self._weatherParticles) do
                    b6(self.Weather, cb, b9.X, b9.Y, true)
                end
            end
            if b7 then
                self._weatherKick = 1
            end
        end
        self._backdropShown = b8 == true
    end
    function a2:SetBackdrop(b7)
        if not self._backdrop then
            return
        end
        self._backdropEnabled = b7 ~= false
        self:_refreshBackdrop(true)
    end
    function a2:SetBackdropTint(b7)
        if not self._backdrop then
            return
        end
        self._backdropTint = math.clamp(tonumber(b7) or 0.45, 0, 1)
    end
    function a2:SetDim(b7)
        if not self._backdrop then
            return
        end
        self._backdropDim = b7 ~= false
    end
    function a2:SetWeatherMode(b7)
        if not self._backdrop then
            return
        end
        b7 = b2(b7)
        local b8 = self._weatherField
        if b7 == "UI" then
            b8.ZIndex = 0
            b8.Parent = self.Body
        else
            b8.ZIndex = 2
            b8.Parent = self._backdrop
        end
        if b7 == self.WeatherMode then
            return
        end
        self.WeatherMode = b7
        self:_rebuildWeather()
        if self._backdropShown then
            self._weatherKick = 1
        end
    end
    function a2:SetWeather(b7)
        if not self._backdrop then
            return
        end
        local b8 = b3(b7)
        if b8 == self.Weather then
            return
        end
        self.Weather = b8
        self:_rebuildWeather()
        if self._backdropShown then
            self._weatherKick = 1
        end
    end
    function a2:SetWeatherDensity(b7)
        if not self._backdrop then
            return
        end
        self._weatherDensity = math.clamp(tonumber(b7) or 1, 0, 3)
        self:_rebuildWeather()
    end
    function a2:SetWeatherSpeed(b7)
        if not self._backdrop then
            return
        end
        self._weatherSpeed = math.clamp(tonumber(b7) or 1, 0.1, 3)
    end
    local b7 = {
        Top = 8,
        Width = IsTouch and 176 or 168,
        Height = IsTouch and 36 or 32,
        Wide = 340,
        Radius = 34,
        Bars = 4,
        Pinned = 6,
    }
    local function b8(b9, ca, cb, cc)
        if b9._ghost then
            b9._ghost:Destroy()
        end
        local cd = Create("Frame", {
            Position = UDim2.fromOffset(ca.X, ca.Y),
            Size = UDim2.fromOffset(cb.X, cb.Y),
            BackgroundColor3 = Theme.Background,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 29,
            Parent = b9.Gui,
        })
        local ce = Library._fixedCorner(cd, UDim.new(0, cc))
        local cf = AddStroke(cd, Theme.Stroke, 1)
        b9._ghost = cd
        return cd, cf, ce
    end
    local function b9(ca, cb, cc, cd, ce, cf)
        tween(
            ca,
            { Position = UDim2.fromOffset(cc.X, cc.Y), Size = UDim2.fromOffset(cd.X, cd.Y) },
            cf,
            Enum.EasingStyle.Quint
        )
        tween(cb, { CornerRadius = UDim.new(0, ce) }, cf, Enum.EasingStyle.Quint)
    end
    local function ca(cb, cc, cd, ce)
        tween(cc, { BackgroundTransparency = 1 }, ce, Enum.EasingStyle.Quad)
        tween(cd, { Transparency = 1 }, ce, Enum.EasingStyle.Quad)
        task.delay(ce + 0.02, function()
            if cb._ghost == cc then
                cb._ghost = nil
            end
            cc:Destroy()
        end)
    end
    function a2:_buildMiniBar()
        if self.MiniBar then
            return self.MiniBar
        end
        local cb = self.Gui
        local cc = Create("CanvasGroup", {
            Name = "Island",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, b7.Top),
            Size = UDim2.fromOffset(b7.Width, b7.Height),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Visible = false,
            ZIndex = 30,
            Parent = cb,
        })
        local cd = Library._fixedCorner(cc, UDim.new(0, b7.Height / 2))
        local ce = Create("UIScale", { Parent = cc })
        self._miniScale = ce
        local cf = Create("NumberValue", { Value = 1 })
        local cg
        self._miniOrb = cc
        local function ch(ci)
            return Create("CanvasGroup", {
                Name = ci,
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.new(0, b7.Wide, 0, 400),
                BackgroundTransparency = 1,
                GroupTransparency = 1,
                Parent = cc,
            })
        end
        local ci = Create("CanvasGroup", {
            Name = "Compact",
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(30, 30, 34),
            BorderSizePixel = 0,
            Parent = cc,
        })
        Create(
            "UIGradient",
            {
                Rotation = 90,
                Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(120, 120, 120)),
                Parent = ci,
            }
        )
        local cj = Create("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 5, 0.5, 0),
            Size = UDim2.fromOffset(b7.Height - 10, b7.Height - 10),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            Parent = ci,
        })
        AddCorner(cj, UDim.new(1, 0))
        local ck = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(16, 16),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            Parent = cj,
        })
        applyIcon(ck, self._logoIcon, true)
        local cl = CreateLabel({
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, b7.Height + 2, 0.5, 0),
            Size = UDim2.new(1, -b7.Height - 2 - 72, 0, 18),
            Text = self.Title,
            TextSize = 13,
            FontFace = Fonts.Bold,
            TextColor3 = Color3.fromRGB(244, 244, 246),
            Parent = ci,
        })
        local cm = Create("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0.5, 0),
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Parent = ci,
        })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 7),
            Parent = cm,
        })
        local cn = Create("Frame", {
            Size = UDim2.fromOffset(b7.Bars * 3 + (b7.Bars - 1) * 2, 16),
            BackgroundTransparency = 1,
            Visible = false,
            LayoutOrder = 1,
            Parent = cm,
        })
        local co = {}
        for cp = 1, b7.Bars do
            local cq = Create("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, (cp - 1) * 5, 0.5, 0),
                Size = UDim2.fromOffset(3, 3),
                BackgroundColor3 = Theme.Muted,
                BorderSizePixel = 0,
                Parent = cn,
            })
            AddCorner(cq, UDim.new(1, 0))
            co[cp] = cq
        end
        local cp = CreateLabel({
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = "",
            TextSize = 13,
            FontFace = Fonts.Bold,
            TextTruncate = Enum.TextTruncate.None,
            Visible = false,
            LayoutOrder = 2,
            Parent = cm,
        })
        local cq = Create(
            "Frame",
            {
                Size = UDim2.fromOffset(6, 6),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                LayoutOrder = -1,
                Parent = cm,
            }
        )
        AddCorner(cq, UDim.new(1, 0))
        local cr = CreateLabel({
            Size = UDim2.fromOffset(0, 18),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = "0s",
            TextSize = 12,
            FontFace = Fonts.Bold,
            TextColor3 = Color3.fromRGB(220, 220, 224),
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = 0,
            Parent = cm,
        })
        local cs = ch("Expanded")
        local ct = Create("Frame", {
            Position = UDim2.fromOffset(16, 14),
            Size = UDim2.new(1, -32, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = cs,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = ct })
        local cu =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = 1, Parent = ct })
        local cv = Create("ImageLabel", {
            Size = UDim2.fromOffset(48, 48),
            BackgroundColor3 = Color3.fromRGB(38, 38, 41),
            BorderSizePixel = 0,
            Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150",
            Parent = cu,
        })
        AddCorner(cv, UDim.new(0, 12))
        local cw = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Muted,
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Parent = cv,
        })
        applyIcon(cw, "user")
        self:_trackAvatar(cv, cw)
        local cx = CreateLabel({
            Position = UDim2.fromOffset(60, 5),
            Size = UDim2.new(1, -150, 0, 20),
            TextSize = 15,
            FontFace = Fonts.Bold,
            TextColor3 = Color3.fromRGB(244, 244, 246),
            Parent = cu,
        })
        self:_trackName(cx, "Display")
        local cy = CreateLabel({
            Position = UDim2.fromOffset(60, 26),
            Size = UDim2.new(1, -150, 0, 15),
            Text = "",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            Parent = cu,
        })
        task.spawn(function()
            cy.Text = aZ()
        end)
        local cz = CreateLabel({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 3),
            Size = UDim2.fromOffset(90, 24),
            Text = "0s",
            TextSize = 20,
            FontFace = Fonts.Bold,
            TextColor3 = Color3.fromRGB(244, 244, 246),
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = cu,
        })
        CreateLabel({
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 27),
            Size = UDim2.fromOffset(90, 14),
            Text = "session",
            TextSize = 11,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = cu,
        })
        local cA =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = 2, Parent = ct })
        local function cB(cC, cD)
            local cE = Create(
                "Frame",
                { Position = cC, Size = UDim2.new(0.5, -10, 1, 0), BackgroundTransparency = 1, Parent = cA }
            )
            local cF = CreateLabel({
                Size = UDim2.new(1, -70, 0, 24),
                Text = "",
                TextSize = 20,
                FontFace = Fonts.Bold,
                TextColor3 = Color3.fromRGB(244, 244, 246),
                RichText = true,
                Parent = cE,
            })
            CreateLabel({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 6),
                Size = UDim2.fromOffset(70, 14),
                Text = cD,
                TextSize = 10,
                TextColor3 = Theme.Muted,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = cE,
            })
            local cG = Create("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 0, 1, -4),
                Size = UDim2.new(1, 0, 0, 3),
                BackgroundColor3 = Color3.fromRGB(38, 38, 42),
                BorderSizePixel = 0,
                Parent = cE,
            })
            AddCorner(cG, UDim.new(1, 0))
            local cH = Create(
                "Frame",
                { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Success, BorderSizePixel = 0, Parent = cG }
            )
            AddCorner(cH, UDim.new(1, 0))
            return cH, cF
        end
        local cC, cD = cB(UDim2.fromScale(0, 0), "FRAME RATE")
        local cE, cF = cB(UDim2.new(0.5, 10, 0, 0), "PING")
        local cG =
            Create("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 3, Parent = ct })
        Create("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = cG,
        })
        local function cH(cI, cJ, cK)
            local cL = Create("Frame", {
                Size = UDim2.fromOffset(0, 30),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Color3.fromRGB(32, 32, 35),
                BorderSizePixel = 0,
                LayoutOrder = cI,
                Parent = cG,
            })
            AddCorner(cL, UDim.new(1, 0))
            AddPadding(cL, 14, 14)
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 7),
                Parent = cL,
            })
            CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = cJ,
                TextSize = 12,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 1,
                Parent = cL,
            })
            return CreateLabel({
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = "",
                TextSize = 12,
                FontFace = Fonts.Bold,
                TextColor3 = cK or Color3.fromRGB(244, 244, 246),
                TextTruncate = Enum.TextTruncate.None,
                LayoutOrder = 2,
                Parent = cL,
            })
        end
        local cI = cH(1, "Players")
        local cJ = cH(2, "Running", Theme.Accent)
        local cK = cH(3, "Tab")
        local cL = Create(
            "Frame",
            { Size = UDim2.new(1, 0, 0, 0), BackgroundTransparency = 1, Visible = false, LayoutOrder = 4, Parent = ct }
        )
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = cL })
        local cM = CreateLabel({
            Size = UDim2.new(1, 0, 0, 15),
            Text = "",
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Color3.fromRGB(200, 200, 206),
            RichText = true,
            Visible = false,
            LayoutOrder = 4,
            Parent = ct,
        })
        local cN = CreateLabel({
            Size = UDim2.new(1, 0, 0, 14),
            TextSize = 11,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            LayoutOrder = 5,
            Parent = ct,
        })
        local cO = self._sessionStart or os.clock()
        local cP, cQ, cR = 0, os.clock(), 60
        self:_listen("Render", function()
            cP += 1
            local cS = os.clock()
            if cS - cQ >= 0.5 then
                cR = math.floor(cP / (cS - cQ) + 0.5)
                cP, cQ = 0, cS
            end
        end)
        local function cS()
            cz.Text = bA(os.clock() - cO)
            cr.Text = cz.Text
            tween(cq, { BackgroundColor3 = Library._healthColor(cR, 50, 30) }, 0.4)
            local cT = '<font size="12" color="#8A8A93"> %s</font>'
            cD.Text = cR .. string.format(cT, "fps")
            tween(
                cC,
                {
                    Size = UDim2.fromScale(math.clamp(cR / 60, 0.05, 1), 1),
                    BackgroundColor3 = Library._healthColor(cR, 50, 30),
                },
                0.4,
                Enum.EasingStyle.Quint
            )
            local cU, cV = pcall(function()
                return math.floor(LocalPlayer:GetNetworkPing() * 1000)
            end)
            cV = cU and cV or 0
            cF.Text = cV .. string.format(cT, "ms")
            tween(cE, {
                Size = UDim2.fromScale(math.clamp(1 - (cV - 40) / 360, 0.05, 1), 1),
                BackgroundColor3 = Library._healthColor(cV, 90, 180, true),
            }, 0.4, Enum.EasingStyle.Quint)
            cI.Text = getServerPlayerCounts()
            local cW = self.CurrentTab
            cK.Text = cW and cW.Name or "-"
        end
        task.spawn(function()
            while cc.Parent do
                if cc.Visible and self.Minimized then
                    cS()
                end
                task.wait(0.5)
            end
        end)
        local cT = ch("Activity")
        local cU = Create("Frame", {
            Position = UDim2.fromOffset(16, 13),
            Size = UDim2.new(1, -32, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = cT,
        })
        local cV = Create("Frame", {
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 0.85,
            BorderSizePixel = 0,
            Parent = cU,
        })
        AddCorner(cV, UDim.new(1, 0))
        local cW = Create("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(17, 17),
            BackgroundTransparency = 1,
            ImageColor3 = Theme.Accent,
            ScaleType = Enum.ScaleType.Fit,
            Parent = cV,
        })
        local cX = Create("Frame", {
            Position = UDim2.fromOffset(46, 0),
            Size = UDim2.new(1, -46, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = cU,
        })
        Create("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1), Parent = cX })
        local cY = CreateLabel({
            Size = UDim2.new(1, 0, 0, 18),
            TextSize = 14,
            FontFace = Fonts.Bold,
            LayoutOrder = 1,
            Parent = cX,
        })
        local cZ = CreateLabel({
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextSize = 12,
            FontFace = Fonts.Regular,
            TextColor3 = Theme.Muted,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            TextYAlignment = Enum.TextYAlignment.Top,
            MaxVisibleGraphemes = 140,
            LayoutOrder = 2,
            Parent = cX,
        })
        local c_ = Create(
            "TextButton",
            {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 10,
                Parent = cc,
            }
        )
        local c0 = { Compact = ci, Expanded = cs, Activity = cT }
        local c1 = "Compact"
        local c2 = 0
        local c3, c4
        local c5, c6 = false, false
        local c7 = 0
        local c8, c9, da, db = nil, nil, false, false
        local dc = 0
        local dd = false
        local function de(df)
            if df == "Expanded" then
                return Vector2.new(b7.Wide, math.floor(ct.AbsoluteSize.Y + 28 + 0.5)), b7.Radius
            elseif df == "Activity" then
                return Vector2.new(b7.Wide, math.floor(math.max(cU.AbsoluteSize.Y, 34) + 26 + 0.5)), b7.Radius
            end
            return Vector2.new(b7.Width, b7.Height), b7.Height / 2
        end
        local df = self:_readConfigSettings().IslandPosition
        if type(df) == "table" and tonumber(df.X) and tonumber(df.Y) then
            self._islandAnchor = Vector2.new(math.clamp(tonumber(df.X), 0, 1), math.clamp(tonumber(df.Y), 0, 1))
        end
        local dg
        local function dh()
            local di = cb.AbsoluteSize
            local dj = self._islandAnchor
            if not dj then
                return Vector2.new(di.X / 2, b7.Top)
            end
            return Vector2.new(dj.X * di.X, dj.Y * di.Y)
        end
        local function di(dj, dk)
            local dl = cb.AbsoluteSize
            local dm = dk or dh()
            local dn = 6
            local dp = math.clamp(dm.X, dj.X / 2 + dn, math.max(dl.X - dj.X / 2 - dn, dj.X / 2 + dn))
            local dq = math.clamp(dm.Y, dn, math.max(dl.Y - dj.Y - dn, dn))
            return Vector2.new(dp, dq)
        end
        local function dj(dk, dl, dm)
            local dn = di(dk)
            if dg then
                dg:Cancel()
                dg = nil
            end
            if dl and dl > 0 then
                dg = tween(cc, { Position = UDim2.fromOffset(dn.X, dn.Y) }, dl, dm or Enum.EasingStyle.Quint)
            else
                cc.Position = UDim2.fromOffset(dn.X, dn.Y)
            end
        end
        self._islandReset = function()
            self._islandAnchor = nil
            if cc.Visible then
                dj(Vector2.new(cc.Size.X.Offset, cc.Size.Y.Offset), 0.35)
            end
        end
        local function dk(dl, dm)
            local dn, dp = de(dl)
            local dq = dl ~= c1
            c1 = dl
            c2 += 1
            local dr = c2
            local ds = Vector2.new(cc.Size.X.Offset, cc.Size.Y.Offset)
            local dt = dn.X > ds.X + 1 or dn.Y > ds.Y + 1
            local du = dm and 0 or (dt and 0.5 or 0.38)
            if c3 then
                c3:Cancel()
            end
            if c4 then
                c4:Cancel()
            end
            dj(dn, du)
            c3 = tween(
                cc,
                { Size = UDim2.fromOffset(dn.X, dn.Y) },
                du,
                dt and Enum.EasingStyle.Back or Enum.EasingStyle.Quint
            )
            c4 = tween(cd, { CornerRadius = UDim.new(0, dp) }, du, Enum.EasingStyle.Quint)
            if dq and not dm and not c6 and not da then
                ce.Scale = dt and 0.96 or 1.03
                tween(ce, { Scale = 1 }, dt and 0.55 or 0.4, Enum.EasingStyle.Back)
            end
            if dq or dm then
                if cg then
                    cg:Cancel()
                    cg = nil
                end
                if dm then
                    cf.Value = dl == "Compact" and 1 or 0
                elseif dl == "Compact" then
                    task.delay(du * 0.55, function()
                        if c2 == dr then
                            cg = tween(cf, { Value = 1 }, 0.6, Enum.EasingStyle.Back)
                        end
                    end)
                else
                    cg = tween(cf, { Value = 0 }, 0.2, Enum.EasingStyle.Quint)
                end
            end
            if not dq and not dm then
                local dv = c0[dl]
                if dv.GroupTransparency > 0 then
                    tween(dv, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
                end
                if dv ~= ci and dv.Position ~= UDim2.fromScale(0.5, 0) then
                    tween(dv, { Position = UDim2.fromScale(0.5, 0) }, 0.32, Enum.EasingStyle.Quint)
                end
                return
            end
            for dv, dw in pairs(c0) do
                if dv ~= dl then
                    tween(dw, { GroupTransparency = 1 }, dm and 0 or 0.14, Enum.EasingStyle.Quad)
                end
            end
            local dv = c0[dl]
            if dm then
                dv.GroupTransparency = 0
                if dv ~= ci then
                    dv.Position = UDim2.fromScale(0.5, 0)
                end
            else
                if dv ~= ci then
                    dv.Position = UDim2.new(0.5, 0, 0, 6)
                end
                task.delay(0.1, function()
                    if c2 == dr then
                        tween(dv, { GroupTransparency = 0 }, 0.22, Enum.EasingStyle.Quad)
                        if dv ~= ci then
                            tween(dv, { Position = UDim2.fromScale(0.5, 0) }, 0.32, Enum.EasingStyle.Quint)
                        end
                    end
                end)
            end
        end
        local function dl()
            if c5 and not IsTouch and not da then
                dk("Expanded")
            elseif dd then
                dk("Activity")
            elseif self.IslandStyle == "Always Show" and not da then
                self:_refreshMini()
                cS()
                dk("Expanded")
            else
                dk("Compact")
            end
        end
        self._islandSettle = function()
            if self.Minimized and cc.Visible and not da then
                dl()
            end
        end
        function self:_miniLand()
            c5, dd = false, false
            dc += 1
            ce.Scale = 1
            dk("Compact", true)
            local dm = Vector2.new(b7.Width, b7.Height)
            local dn = di(dm)
            return Vector2.new(dn.X - dm.X / 2, dn.Y), dm
        end
        c_.MouseEnter:Connect(function()
            if isLastInputTouch() or da then
                return
            end
            c5 = true
            c7 += 1
            local dm = c7
            if c1 == "Expanded" then
                return
            end
            if not c6 then
                tween(ce, { Scale = 1.04 }, 0.18, Enum.EasingStyle.Quint)
            end
            task.delay(0.12, function()
                if c7 == dm and c5 and self.Minimized and not da then
                    self:_refreshMini()
                    cS()
                    dk("Expanded")
                end
            end)
        end)
        c_.MouseLeave:Connect(function()
            c5 = false
            c7 += 1
            local dm = c7
            if not c6 then
                tween(ce, { Scale = 1 }, 0.25, Enum.EasingStyle.Quint)
            end
            task.delay(c1 == "Expanded" and 0.28 or 0.1, function()
                if c7 == dm and not c5 and self.Minimized then
                    dl()
                end
            end)
        end)
        c_.InputBegan:Connect(function(dm)
            if not isMouseButton(dm) then
                return
            end
            c6 = true
            db = false
            tween(ce, { Scale = 0.95 }, 0.12, Enum.EasingStyle.Quad)
            if not self._islandLocked then
                c8 = Vector2.new(dm.Position.X, dm.Position.Y)
                c9 = di(Vector2.new(b7.Width, b7.Height))
            end
        end)
        self:_listen("Changed", function(dm)
            if not c8 or not isMouseMovement(dm) or not self.Minimized then
                return
            end
            local dn = Vector2.new(dm.Position.X, dm.Position.Y) - c8
            if not da then
                if dn.Magnitude < (IsTouch and 10 or 6) then
                    return
                end
                da, db = true, true
                c5 = false
                dk("Compact")
                tween(ce, { Scale = 1.06 }, 0.2, Enum.EasingStyle.Quint)
            end
            local dp = di(Vector2.new(b7.Width, b7.Height), c9 + dn)
            local dq = cb.AbsoluteSize
            self._islandAnchor = Vector2.new(dp.X / math.max(dq.X, 1), dp.Y / math.max(dq.Y, 1))
            if dg then
                dg:Cancel()
                dg = nil
            end
            cc.Position = UDim2.fromOffset(dp.X, dp.Y)
        end)
        table.insert(
            self._connections,
            UserInputService.InputEnded:Connect(function(dm)
                if not isMouseButton(dm) then
                    return
                end
                c8 = nil
                if c6 then
                    c6 = false
                    tween(ce, { Scale = 1 }, 0.35, Enum.EasingStyle.Back)
                end
                if da then
                    da = false
                    local dn = Vector2.new(cb.AbsoluteSize.X / 2, b7.Top)
                    local dp = di(Vector2.new(b7.Width, b7.Height))
                    if (dp - dn).Magnitude < 28 then
                        self._islandAnchor = nil
                        dj(Vector2.new(b7.Width, b7.Height), 0.35, Enum.EasingStyle.Back)
                    end
                    local dq = self._islandAnchor
                    self:_writeConfigSettings({ IslandPosition = dq and { X = dq.X, Y = dq.Y } or false })
                    c5 = not isLastInputTouch() and getAbsoluteBounds(getMousePosition(), cc)
                    task.delay(0.1, function()
                        if self.Minimized and not da then
                            dl()
                        end
                    end)
                end
            end)
        )
        table.insert(
            self._connections,
            cb:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if cc.Visible and not da then
                    dj(Vector2.new(cc.Size.X.Offset, cc.Size.Y.Offset), 0)
                end
            end)
        )
        c_.MouseButton1Click:Connect(function()
            if db then
                db = false
                return
            end
            if self.Minimized then
                self:Restore()
            end
        end)
        self._miniUnhover = function()
            c5, c6, dd = false, false, false
            c8, da = nil, false
            dc += 1
            ce.Scale = 1
            task.delay(0.15, function()
                if not self.Minimized then
                    dk("Compact", true)
                end
            end)
        end
        self._islandActivity = function(dm)
            if not self.Minimized or not cc.Visible then
                return
            end
            local dn = a1[dm.Type] or Theme.Accent
            cY.Text = tostring(dm.Title or "Notification")
            cY.TextColor3 = a1[dm.Type] or Theme.Text
            cZ.Text = tostring(dm.Content or "")
            cZ.Visible = cZ.Text ~= ""
            local dp = dm.Icon
            if dp == nil then
                dp = ({ Success = "circle-check", Warning = "triangle-alert", Error = "circle-x" })[dm.Type] or "bell"
            end
            applyIcon(cW, dp)
            if not cW:GetAttribute("CustomIcon") then
                cW.ImageColor3 = dn
            end
            cV.BackgroundColor3 = dn
            dd = true
            dc += 1
            local dq = dc
            task.defer(function()
                if dc == dq and not c5 and not da then
                    dk("Activity")
                    ce.Scale = 0.96
                    tween(ce, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
                end
            end)
            task.delay(math.clamp(tonumber(dm.Duration) or 3, 1.5, 5), function()
                if dc == dq then
                    dd = false
                    if self.Minimized and not c5 then
                        dl()
                    end
                end
            end)
        end
        local dm = 0
        self:_listen("Render", function()
            if cc.Visible and dm > 0 and c1 == "Compact" then
                local dn = os.clock()
                for dp, dq in ipairs(co) do
                    local dr = 0.5 + 0.5 * math.sin(dn * (6 + dp * 1.4) + dp * 1.9)
                    dq.Size = UDim2.fromOffset(3, math.floor(4 + dr * 11 + 0.5))
                end
            end
        end)
        local dn = CreateLabel({
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0.5, 0),
            Size = UDim2.new(1, -52, 0, 18),
            TextSize = 13,
            FontFace = Fonts.Bold,
            TextXAlignment = Enum.TextXAlignment.Right,
            RichText = true,
            TextTransparency = 1,
            Parent = ci,
        })
        local dp = Create("TextButton", {
            Name = "IslandBubble",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(0, 0),
            BackgroundColor3 = Color3.fromRGB(26, 26, 30),
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            Visible = false,
            ZIndex = 30,
            Parent = cb,
        })
        AddCorner(dp, UDim.new(1, 0))
        local dq = Create("NumberValue", { Value = 0 })
        local dr = false
        local ds = nil
        local function dt(du)
            if du == dr then
                return
            end
            dr = du
            cn.Parent = du and dp or cm
            cn.AnchorPoint = du and Vector2.new(0.5, 0.5) or Vector2.new(0, 0)
            cn.Position = du and UDim2.fromScale(0.5, 0.5) or UDim2.new()
            cm.Visible = not du
            tween(dn, { TextTransparency = du and 0 or 1 }, 0.2, Enum.EasingStyle.Quad)
            tween(
                dq,
                { Value = du and 1 or 0 },
                du and 0.55 or 0.3,
                du and Enum.EasingStyle.Back or Enum.EasingStyle.Quint
            )
            if du then
                ce.Scale = 0.96
                tween(ce, { Scale = 1 }, 0.45, Enum.EasingStyle.Back)
            end
        end
        self:_listen("Render", function()
            local du = dq.Value * cf.Value
            local dv = cc.Visible and du > 0.02 and cc.GroupTransparency < 0.5
            dp.Visible = dv
            if not dv then
                return
            end
            local dw = cb.AbsolutePosition
            local dx, dy = cc.AbsolutePosition - dw, cc.AbsoluteSize
            local dz = math.min(dy.Y, b7.Height)
            local dA = 6
            local dB = dx.X + dy.X + dA + dz <= cb.AbsoluteSize.X
            local dC = dB and dx.X + dy.X or dx.X
            local dD = dB and 1 or -1
            local dE = dC - dD * dz * 0.6
            local dF = dC + dD * (dA + dz / 2)
            local dG = dE + (dF - dE) * du
            local dH = math.clamp(0.35 + 0.65 * du, 0, 1.2)
            local dI = math.sin(math.clamp(du, 0, 1) * math.pi)
            dp.Position = UDim2.fromOffset(dG, dx.Y + dz / 2)
            dp.Size = UDim2.fromOffset(dz * dH * (1 + 0.4 * dI), dz * dH * (1 - 0.18 * dI))
            dp.BackgroundTransparency = cc.GroupTransparency
        end)
        dp.MouseButton1Click:Connect(function()
            if self.Minimized then
                self:Restore()
            end
        end)
        local du = {}
        function self:_refreshMini()
            local dv = 0
            for dw, dx in pairs(Library.Flags) do
                if dx._type == "Toggle" and dx.Value == true then
                    dv += 1
                end
            end
            if dv ~= dm then
                local dw = dv > dm
                dm = dv
                cp.Text = tostring(dv)
                for dx, dy in ipairs(co) do
                    tween(dy, { BackgroundColor3 = dv > 0 and Theme.Accent or Theme.Muted }, 0.25)
                    if dv == 0 then
                        tween(dy, { Size = UDim2.fromOffset(3, 3) }, 0.25)
                    end
                end
                if dw and c1 == "Compact" and cc.Visible then
                    ce.Scale = 1.06
                    tween(ce, { Scale = 1 }, 0.4, Enum.EasingStyle.Back)
                end
            end
            cJ.Text = tostring(dv)
            local dw = {}
            for dx, dy in pairs(Library.Flags) do
                if dy._type == "Toggle" and dy.Value == true and dy._searchName ~= "" then
                    table.insert(dw, dy._searchName)
                end
            end
            table.sort(dw)
            local dx = {}
            for dy = 1, math.min(#dw, 3) do
                dx[dy] = Library._rich(dw[dy])
            end
            local dy = #dw - #dx
            cM.Text = '<font color="#8A8A93">Running </font>'
                .. table.concat(dx, '<font color="#8A8A93"> \u{b7} </font>')
                .. (dy > 0 and string.format('<font color="#8A8A93">  +%d</font>', dy) or "")
            cM.Visible = #dw > 0
            ds = nil
            for dz, dA in ipairs(self._pinned) do
                if not dA._isShown or dA:_isShown() then
                    ds = dA
                    break
                end
            end
            if ds then
                local dz = tostring(ds:Text() or "")
                if dz:gsub("<[^>]*>", ""):match("%S") then
                    dn.Text = dz
                    local dA = ds._shownColor and ds._shownColor() or Theme.Text
                    local dB, dC, dD = dA:ToHSV()
                    dn.TextColor3 = dD < 0.35 and Theme.Text or dA
                else
                    ds = nil
                end
            end
            dt(dm > 0 and ds ~= nil)
            local dz = dm > 0 and not dr
            cq.Visible = not dz
            cr.Visible = not dz
            cp.Visible = dz
            cn.Visible = dm > 0
            cm.Visible = not dr
            cl.Visible = not dr
            local dA = typeof(self.Keybind) == "EnumItem" and keycodeToName(self.Keybind)
            cN.Text = IsTouch and "Tap to open" or (dA and ("Click or press " .. dA .. " to open") or "Click to open")
            local dC = {}
            for dD, dE in ipairs(self._pinned) do
                if (not dE._isShown or dE:_isShown()) and #dC < b7.Pinned then
                    table.insert(dC, dE)
                end
            end
            cL.Visible = false
            for dD = 1, math.max(#dC, #du) do
                local dE = dC[dD]
                local dF = du[dD]
                if dE then
                    if not dF then
                        local dG = Create(
                            "Frame",
                            { Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, LayoutOrder = dD, Parent = cL }
                        )
                        dF = {
                            Frame = dG,
                            Key = CreateLabel({
                                Size = UDim2.new(0.5, -4, 1, 0),
                                TextSize = 12,
                                FontFace = Fonts.Regular,
                                TextColor3 = Theme.Muted,
                                RichText = true,
                                Parent = dG,
                            }),
                            Value = CreateLabel({
                                AnchorPoint = Vector2.new(1, 0),
                                Position = UDim2.fromScale(1, 0),
                                Size = UDim2.new(0.5, -4, 1, 0),
                                TextSize = 12,
                                TextXAlignment = Enum.TextXAlignment.Right,
                                RichText = true,
                                Parent = dG,
                            }),
                        }
                        du[dD] = dF
                    end
                    dF.Frame.Visible = true
                    dF.Key.Text = Library._rich(dE.Name)
                    dF.Value.Text = dE:Text()
                    local dG = dE._shownColor and dE._shownColor() or Theme.Text
                    if dF.Value.TextColor3 ~= dG then
                        tween(dF.Value, { TextColor3 = dG }, 0.2)
                    end
                elseif dF then
                    dF.Frame.Visible = false
                end
            end
            if c1 == "Expanded" and (c5 or self.IslandStyle == "Always Show") then
                task.defer(function()
                    if c1 == "Expanded" and (c5 or self.IslandStyle == "Always Show") and self.Minimized then
                        local dD = de("Expanded")
                        if math.abs(dD.Y - cc.Size.Y.Offset) > 1 then
                            dk("Expanded")
                        end
                    end
                end)
            end
        end
        self.MiniBar = cc
        self.Island = cc
        return cc
    end
    function a2:Minimize()
        if self.Minimized or not self._introDone or not self.Open or self._destroyed then
            return
        end
        self.Minimized = true
        self._minimizeGeneration = (self._minimizeGeneration or 0) + 1
        local cb = self._minimizeGeneration
        self:_closePopups()
        self:_refreshToggleButton()
        self:_refreshBackdrop()
        local cc = self:_buildMiniBar()
        self:_refreshMini()
        local cd = self.Gui
        local ce = self.Root.AbsolutePosition - cd.AbsolutePosition
        local cf = self.Root.AbsoluteSize
        local cg = 1
        if self._ghost then
            ce = self._ghost.AbsolutePosition - cd.AbsolutePosition
            cf = self._ghost.AbsoluteSize
            cg = self._ghost.BackgroundTransparency
        end
        local ch, ci, cj = b8(self, ce, cf, Library._radius(10))
        ch.BackgroundTransparency = cg
        ci.Transparency = cg
        tween(ch, { BackgroundTransparency = 0 }, 0.11, Enum.EasingStyle.Quad)
        tween(ci, { Transparency = 0 }, 0.11, Enum.EasingStyle.Quad)
        tween(self.Scale, { Scale = (self._fitScale or 1) * 0.985 }, 0.11, Enum.EasingStyle.Quad)
        tween(self.Shadow, { ImageTransparency = 1 }, 0.2)
        cc.Visible = true
        cc.GroupTransparency = 1
        task.delay(0.11, function()
            if self._minimizeGeneration ~= cb or self._destroyed then
                return
            end
            self.Root.Visible = false
            self.Scale.Scale = self._fitScale or 1
            local ck, cl = self:_miniLand(ce + cf / 2)
            b9(ch, cj, ck, cl, math.floor(cl.Y / 2), 0.36)
            task.delay(0.3, function()
                if self._minimizeGeneration ~= cb or self._destroyed then
                    return
                end
                self._miniScale.Scale = 0.9
                tween(self._miniScale, { Scale = 1 }, 0.3, Enum.EasingStyle.Quint)
                tween(cc, { GroupTransparency = 0 }, 0.18, Enum.EasingStyle.Quad)
                ca(self, ch, ci, 0.2)
                if self.IslandStyle == "Always Show" then
                    task.delay(0.22, function()
                        if self._minimizeGeneration == cb and self._islandSettle then
                            self._islandSettle()
                        end
                    end)
                end
            end)
        end)
        task.spawn(function()
            while self.Minimized and self._minimizeGeneration == cb and not self._destroyed do
                self:_refreshMini()
                task.wait(0.5)
            end
        end)
    end
    function a2:Restore()
        if not self.Minimized or self._destroyed then
            return
        end
        self.Minimized = false
        self._minimizeGeneration = (self._minimizeGeneration or 0) + 1
        local cb = self._minimizeGeneration
        self:_refreshToggleButton()
        self:_refreshBackdrop(true)
        local cc = self.Gui
        local cd = self.MiniBar
        local ce = self._fitScale or 1
        local cf = Vector2.new(self.Root.Size.X.Offset, self.Root.Size.Y.Offset) * ce
        local cg = self.Root.AbsolutePosition + self.Root.AbsoluteSize / 2 - cc.AbsolutePosition
        local ch = cg - cf / 2
        local ci, cj = ch, cf
        local ck = 1
        if self._ghost then
            ci = self._ghost.AbsolutePosition - cc.AbsolutePosition
            cj = self._ghost.AbsoluteSize
            ck = self._ghost.BackgroundTransparency
        elseif cd and cd.Visible then
            ci = self._miniOrb.AbsolutePosition - cc.AbsolutePosition
            cj = self._miniOrb.AbsoluteSize
        end
        if cd and cd.Visible then
            if self._miniUnhover then
                self._miniUnhover()
            end
            tween(cd, { GroupTransparency = 1 }, 0.12, Enum.EasingStyle.Quad)
            task.delay(0.12, function()
                if self._minimizeGeneration == cb then
                    cd.Visible = false
                end
            end)
        end
        local cl, cm, cn = b8(self, ci, cj, math.floor(math.min(cj.X, cj.Y) / 2))
        cl.BackgroundTransparency = ck
        cm.Transparency = ck
        tween(cl, { BackgroundTransparency = 0 }, 0.1, Enum.EasingStyle.Quad)
        tween(cm, { Transparency = 0 }, 0.1, Enum.EasingStyle.Quad)
        b9(cl, cn, ch, cf, Library._radius(10), 0.4)
        tween(self.Shadow, { ImageTransparency = self._shadowRest }, 0.45)
        task.delay(0.3, function()
            if self._minimizeGeneration ~= cb or self._destroyed then
                return
            end
            self.Scale.Scale = ce
            self.BodyStroke.Transparency = 0
            self.Root.Visible = true
        end)
        task.delay(0.4, function()
            if self._ghost == cl and self._minimizeGeneration == cb then
                ca(self, cl, cm, 0.22)
            end
        end)
    end
    function a2:SetIslandDraggable(cb)
        self._islandLocked = cb == false
    end
    function a2:ResetIslandPosition()
        self._islandAnchor = nil
        if self._islandReset then
            self._islandReset()
        end
        self:_writeConfigSettings({ IslandPosition = false })
    end
    function a2:SetMinimized(cb)
        if cb then
            self:Minimize()
        else
            self:Restore()
        end
    end
    function a2:Toggle(cb)
        if not self._introDone then
            return
        end
        if self.Minimized then
            if cb ~= false then
                self:Restore()
            end
            return
        end
        if cb == nil then
            cb = not self.Open
        end
        if cb == self.Open then
            return
        end
        self.Open = cb
        self:_refreshToggleButton()
        self:_refreshBackdrop(cb)
        self._minimizeGeneration = (self._minimizeGeneration or 0) + 1
        local cc = self._minimizeGeneration
        local cd = self.Gui
        local ce = self._fitScale or 1
        local cf = Vector2.new(self.Root.Size.X.Offset, self.Root.Size.Y.Offset) * ce
        local cg = self.Root.AbsolutePosition + self.Root.AbsoluteSize / 2 - cd.AbsolutePosition
        local ch = cf * 0.94
        local ci, cj, ck
        if self._ghost then
            ci = self._ghost.AbsolutePosition - cd.AbsolutePosition
            cj = self._ghost.AbsoluteSize
            ck = self._ghost.BackgroundTransparency
        end
        if cb then
            local cl, cm, cn = b8(self, ci or cg - ch / 2, cj or ch, Library._radius(10))
            cl.BackgroundTransparency = ck or 1
            cm.Transparency = ck or 1
            tween(cl, { BackgroundTransparency = 0 }, 0.12, Enum.EasingStyle.Quad)
            tween(cm, { Transparency = 0 }, 0.12, Enum.EasingStyle.Quad)
            b9(cl, cn, cg - cf / 2, cf, Library._radius(10), 0.3)
            tween(self.Shadow, { ImageTransparency = self._shadowRest }, 0.3)
            task.delay(0.2, function()
                if self._minimizeGeneration ~= cc or self._destroyed then
                    return
                end
                self.Scale.Scale = ce
                self.BodyStroke.Transparency = 0
                self.Root.Visible = true
            end)
            task.delay(0.3, function()
                if self._ghost == cl and self._minimizeGeneration == cc then
                    ca(self, cl, cm, 0.18)
                end
            end)
        else
            self:_closePopups()
            local cl = ci or self.Root.AbsolutePosition - cd.AbsolutePosition
            local cm = cj or self.Root.AbsoluteSize
            local cn, co, cp = b8(self, cl, cm, Library._radius(10))
            cn.BackgroundTransparency = ck or 1
            co.Transparency = ck or 1
            tween(cn, { BackgroundTransparency = 0 }, 0.08, Enum.EasingStyle.Quad)
            tween(co, { Transparency = 0 }, 0.08, Enum.EasingStyle.Quad)
            tween(self.Shadow, { ImageTransparency = 1 }, 0.16)
            task.delay(0.08, function()
                if self._minimizeGeneration ~= cc or self._destroyed then
                    return
                end
                self.Root.Visible = false
                b9(cn, cp, cg - ch / 2, ch, Library._radius(10), 0.2)
                ca(self, cn, co, 0.16)
            end)
        end
    end
    function a2:SetKeepOnScreen(cb)
        self.KeepOnScreen = cb ~= false
        if self.KeepOnScreen then
            self:_clampToScreen()
        end
    end
    function a2:SetKeybind(cb)
        self.Keybind = cb
        if self._keyChipLabel then
            self._keyChipLabel.Text = keycodeToName(cb)
        end
    end
    function a2:Notify(cb)
        cb = resolveOptions(cb, { Text = "Content", Message = "Content", Image = "Icon" })
        if self.Minimized and self._islandActivity then
            self._islandActivity(cb)
        end
        local cc = cb.Duration or 4
        local cd = a1[cb.Type] or Theme.Text
        self._notifyOrder = self._notifyOrder + 1
        local ce = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1,
                LayoutOrder = self._notifyOrder,
                Parent = self.NotifyHolder,
            }
        )
        local cf = Create("Frame", {
            Position = UDim2.fromOffset(320, 0),
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = ce,
        })
        local cg = Create("ImageLabel", {
            Position = UDim2.fromOffset(-20, -20),
            Size = UDim2.new(1, 40, 1, 40),
            BackgroundTransparency = 1,
            Image = Assets.Shadow,
            ImageColor3 = Color3.new(0, 0, 0),
            ImageTransparency = 1,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            ZIndex = 0,
            Parent = cf,
        })
        local ch = Create("CanvasGroup", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Background,
            BorderSizePixel = 0,
            GroupTransparency = 1,
            Parent = cf,
        })
        AddCorner(ch, UDim.new(0, 10))
        local ci = AddStroke(ch, Theme.Stroke)
        CreateFrame(ch)
        CreateImage(ch, UDim2.fromOffset(260, 120), UDim2.new(1, -10, 0, -10), 0.86, 90)
        local cj = Create(
            "Frame",
            {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = ch,
            }
        )
        AddPadding(cj, 16, 16, 14, 24)
        local ck = 0
        if cb.Icon then
            aB(cj, cb.Icon, cd == Theme.Text and Theme.Accent or cd, UDim2.new(0, 0, 0, 8))
            ck = 24
        end
        CreateLabel({
            Position = UDim2.fromOffset(ck, 0),
            Size = UDim2.new(1, -28 - ck, 0, 16),
            Text = cb.Title or "Notification",
            TextSize = 14,
            TextColor3 = cd,
            Parent = cj,
        })
        local cl = Create("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 6, 0, -5),
            Size = UDim2.fromOffset(24, 24),
            BackgroundTransparency = 1,
            Text = "\u{d7}",
            TextColor3 = Theme.Muted,
            TextSize = 22,
            FontFace = Fonts.Bold,
            AutoButtonColor = false,
            Parent = cj,
        })
        cl.MouseEnter:Connect(function()
            tween(cl, { TextColor3 = Theme.Text }, 0.15)
        end)
        cl.MouseLeave:Connect(function()
            tween(cl, { TextColor3 = Theme.Muted }, 0.2)
        end)
        if cb.Content then
            CreateLabel({
                Position = UDim2.fromOffset(ck, 21),
                Size = UDim2.new(1, -ck, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Text = cb.Content,
                TextSize = 13,
                FontFace = Fonts.Regular,
                TextColor3 = Theme.Muted,
                TextWrapped = true,
                TextTruncate = Enum.TextTruncate.None,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = cj,
            })
        end
        local cm = Create("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 16, 1, -8),
            Size = UDim2.new(1, -32, 0, 3),
            BackgroundColor3 = Theme.Surface3,
            BorderSizePixel = 0,
            Parent = ch,
        })
        AddCorner(cm, UDim.new(1, 0))
        local cn = Create(
            "Frame",
            { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Theme.Accent, BorderSizePixel = 0, Parent = cm }
        )
        AddCorner(cn, UDim.new(1, 0))
        task.defer(function()
            if ce.Parent then
                tween(ce, { Size = UDim2.new(1, 0, 0, ch.AbsoluteSize.Y) }, 0.3, Enum.EasingStyle.Quint)
            end
        end)
        tween(cf, { Position = UDim2.fromOffset(0, 0) }, 0.5, Enum.EasingStyle.Back)
        tween(ch, { GroupTransparency = 0 }, 0.3)
        tween(cg, { ImageTransparency = 0.6 }, 0.4)
        tween(cn, { Size = UDim2.fromScale(0, 1) }, cc, Enum.EasingStyle.Linear)
        local co = false
        local function cp()
            if co then
                return
            end
            co = true
            for cq, cr in ipairs(self._toasts) do
                if cr == cp then
                    table.remove(self._toasts, cq)
                    break
                end
            end
            tween(cf, { Position = UDim2.fromOffset(320, 0) }, 0.3, Enum.EasingStyle.Quint)
            tween(ch, { GroupTransparency = 1 }, 0.2)
            tween(ci, { Transparency = 1 }, 0.15)
            tween(cg, { ImageTransparency = 1 }, 0.2)
            task.delay(0.22, function()
                ce.ClipsDescendants = true
                tween(ce, { Size = UDim2.new(1, 0, 0, -4) }, 0.22, Enum.EasingStyle.Quint)
                task.delay(0.24, function()
                    ce:Destroy()
                end)
            end)
        end
        task.delay(cc, cp)
        cl.MouseButton1Click:Connect(cp)
        table.insert(self._toasts, cp)
        while #self._toasts > self.MaxNotifications do
            local cq = table.remove(self._toasts, 1)
            cq()
        end
        return { Dismiss = cp }
    end
    function a2:Destroy()
        if self._destroyed then
            return
        end
        self._destroyed = true
        for cb, cc in ipairs(Library.Windows) do
            if cc == self then
                table.remove(Library.Windows, cb)
                break
            end
        end
        for cb, cc in ipairs(self._connections) do
            pcall(function()
                cc:Disconnect()
            end)
        end
        self._connections = {}
        self._inputListeners = { Began = {}, Changed = {}, Ended = {}, Render = {} }
        self._frameSteps = {}
        if self._pendingFlags then
            self._pendingFlags = {}
        end
        for cb, cc in pairs(Library.Flags) do
            if cc._window == self and cc._type == "Toggle" and cc.Value == true then
                task.spawn(pcall, cc.Set, cc, false)
            end
        end
        local cb = Library._registry()
        if cb and cb[self._registryKey] == self then
            cb[self._registryKey] = nil
        end
        local cc = self.Gui
        local cd = false
        local function ce()
            if cd then
                return
            end
            cd = true
            if not pcall(cc.Destroy, cc) then
                pcall(function()
                    cc.Enabled = false
                end)
            end
        end
        local cf, cg = pcall(function()
            if self._dialog then
                self._dialog.Close()
            end
            self:_closePopups()
            local cf = self._fitScale or 1
            tween(self.Scale, { Scale = cf * 0.92 }, 0.22, Enum.EasingStyle.Quint)
            self:_fade(1, 0.2)
            tween(self.BodyStroke, { Transparency = 1 }, 0.12)
            tween(self.Shadow, { ImageTransparency = 1 }, 0.2)
            if self.MiniBar and self.MiniBar.Visible then
                tween(self.MiniBar, { GroupTransparency = 1 }, 0.18)
            end
            if self._backdrop then
                self._weatherField.Visible = false
                tween(self._backdropTintFrame, { BackgroundTransparency = 1 }, 0.2)
                tween(self._backdropHeat, { BackgroundTransparency = 1 }, 0.2)
            end
            for cg, ch in ipairs({ self.ToggleButton, self.OpenButton }) do
                if typeof(ch) == "Instance" and ch:IsA("GuiObject") then
                    tween(ch, { Size = UDim2.fromOffset(0, 0) }, 0.2, Enum.EasingStyle.Quint)
                end
            end
        end)
        if not cf then
            warn([[[NCT.HUB] unload animation failed, removing the window directly: ]] .. tostring(cg))
            ce()
            return
        end
        task.delay(0.24, ce)
    end
    a2.Unload = a2.Destroy
    function Library:Destroy()
        for cb = #k.Windows, 1, -1 do
            local cc = k.Windows[cb]
            if cc then
                cc:Destroy()
            end
        end
    end
    Library.Unload = Library.Destroy
    local cb = getthreadidentity or getidentity or get_thread_identity or (syn and syn.get_thread_identity)
    local cc = setthreadidentity or setidentity or set_thread_identity or (syn and syn.set_thread_identity)
    local cd = nil
    if cb then
        local ce, cf = pcall(cb)
        if ce and type(cf) == "number" then
            cd = cf
        end
    end
    local function ce()
        local cf = Library.Windows[#Library.Windows]
        local cg = cf and cf.Gui
        if typeof(cg) ~= "Instance" then
            return false
        end
        return not pcall(function()
            return cg.Name
        end)
    end
    local cf = {}
    RunService.Heartbeat:Connect(function()
        if #cf == 0 then
            return
        end
        local cg = cf
        cf = {}
        for ch, ci in ipairs(cg) do
            ci()
        end
    end)
    local function cg(ch, ...)
        local ci = table.pack(...)
        local cj = nil
        table.insert(cf, function()
            cj = table.pack(pcall(ch, table.unpack(ci, 1, ci.n)))
        end)
        while cj == nil do
            task.wait()
        end
        if not cj[1] then
            error(cj[2], 0)
        end
        return table.unpack(cj, 2, cj.n)
    end
    local ch = setmetatable({}, { __mode = "k" })
    local ci
    local function cj(ck)
        return function(...)
            if ce() then
                if cc then
                    pcall(cc, cd or 8)
                end
                if ce() then
                    return ci(cg(ck, ...))
                end
            end
            return ci(ck(...))
        end
    end
    function ci(...)
        for ck = 1, select("#", ...) do
            local cl = select(ck, ...)
            if type(cl) == "table" and not ch[cl] then
                local cm = getmetatable(cl)
                if cm ~= a2 and cm ~= ElementBase then
                    ch[cl] = true
                    for cn, co in pairs(cl) do
                        if type(cn) == "string" and type(co) == "function" and cn:sub(1, 1) ~= "_" then
                            cl[cn] = cj(co)
                        elseif type(cn) == "number" and type(co) == "table" then
                            ci(co)
                        end
                    end
                end
            end
        end
        return ...
    end
    for ck, cl in ipairs({ Library, a2, ElementBase }) do
        for cm, cn in pairs(cl) do
            if type(cm) == "string" and type(cn) == "function" and cm:sub(1, 1) ~= "_" then
                cl[cm] = cj(cn)
            end
        end
    end
    return Library
end)()
return NCTHUB
