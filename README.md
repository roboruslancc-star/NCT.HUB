# NCT.HUB — UI Library for Roblox (Documentation)

An island-UI-style interface library (floating window with a mini-island, mesh/notch effects), formerly known as **AirFlow**, renamed and unpacked. Works on mobile devices (`Library.Touch` is detected automatically) and supports themes, configurations, keybinds, and approximately 20 types of UI elements.

---

## Table of Contents
1. [Initialization](#1-initialization)
2. [Quick Start](#2-quick-start)
3. [Creating a Window `Library.Window(...)`](#3-creating-a-window)
4. [Window Methods](#4-window-methods)
5. [Tabs and Sub-Tabs](#5-tabs-and-sub-tabs)
6. [Groupbox and Section](#6-groupbox-and-section)
7. [UI Controls](#7-ui-controls)
8. [Common Methods for All Elements](#8-common-methods-for-all-elements)
9. [Flags and Saving Values](#9-flags-and-saving-values)
10. [Configurations: ConfigManager and Window Methods](#10-configurations)
11. [Themes: ThemeManager and Theme API](#11-themes)
12. [Notifications and Dialogs](#12-notifications-and-dialogs)
13. [Window Appearance](#13-window-appearance)
14. [Icons and Fonts](#14-icons-and-fonts)
15. [Full Example](#15-full-example)
16. [Unloading](#16-unloading)

---

## 1. Initialization

The module returns a single table — `NCTHUB` (this is the `Library`):

```lua
local NCTHUB = loadstring(game:HttpGet("https://raw.githubusercontent.com/roboruslancc-star/NCT.HUB/refs/heads/main/lib.luau"))()

-- Or load it from a file (for executors with readfile support):
local NCTHUB = loadstring(readfile("lib.luau"))()
```

After loading, the following global fields are available:

| Field | Type | Description |
|---|---|---|
| `Library.Flags` | `table` | Registry of values by `Flag` (for configurations and quick access) |
| `Library.Windows` | `table` | List of created windows |
| `Library.Theme` | `table` | Current palette (read-only; change it using `:SetTheme`) |
| `Library.ThemePresets` | `table` | Built-in themes: `Midnight`, `Ocean`, `Rose` |
| `Library.ThemeName` | `string` | Current theme name (default: `"Midnight"`) |
| `Library.Fonts` | `table` | Registered fonts |
| `Library.Touch` | `boolean` | `true` on mobile devices (TouchEnabled and not KeyboardEnabled) |
| `Library.Density` | `string` | UI density (`"Default"` / `"Compact"`) |
| `Library.Roundness` | `number` | Corner roundness (1 = maximum; changed using `:SetCornerRadius`) |

Frequently used API methods:

```lua
Library.Window(...)           -- Create a window (alias: Library.CreateWindow)
Library:Notify{...}            -- Show a notification in the last created window
Library:Confirm{...}           -- Show a confirmation dialog
Library:Dialog{...}            -- Show a custom dialog
Library:SetTheme(...)          -- Change the theme
Library:SetDensity(...)        -- "Default" | "Compact"
Library:SetCornerRadius(...)   -- Set corner roundness
Library:PreloadIcons()          -- Preload the Lucide icon cache
Library:LoadFont(...)           -- Register a font
Library:Colorize(...)           -- Color utility
Library:Destroy()               -- Unload (alias: Library.Unload)
```

---

## 2. Quick Start

```lua
local NCTHUB = loadstring(game:HttpGet("..."))()

local Window = NCTHUB:Window({
    Title = "NCT.HUB",
    Icon = "sparkles",                   -- Lucide icon
    Keybind = Enum.KeyCode.RightControl, -- Toggle key (RightControl by default)
    Size = UDim2.fromOffset(760, 520),
    Theme = "Midnight",                  -- Theme on startup
    ConfigurationSaving = {
        FolderName = "NCT.HUB",          -- Configuration folder
        FileName = "my-game",            -- Default configuration name
    },
})

local Tab = Window:Tab({ Name = "Main", Icon = "sliders-horizontal" })
local Box = Tab:Groupbox({ Name = "Settings", Side = "Left" })

Box:Toggle({
    Name = "Auto Farm",
    Flag = "AutoFarm",
    Default = false,
    Callback = function(value)
        print("AutoFarm:", value)
    end,
})

Box:Slider({
    Name = "Speed",
    Min = 16, Max = 200, Step = 1, Suffix = " studs/s",
    Default = 50,
    Flag = "Speed",
    Callback = function(value) end,
})

NCTHUB:Notify({ Title = "Done", Content = "Script loaded", Type = "Success", Duration = 3 })
```

> `:Window(...)` can be called using either a colon or a dot: `Library.Window(t)` == `Library:Window(t)`.

---

## 3. Creating a Window

```lua
local Window = NCTHUB:Window(options)
```

All parameters are optional and have sensible defaults. Parameter name aliases are supported: `Name→Title`, `LoadingSubtitle→Subtitle`, `ToggleUIKeybind→Keybind`.

| Parameter | Type | Default | Description |
|---|---|---|---|
| `Title` | `string` | `"NCT.HUB"` | Window title |
| `Name` | `string` | `"NCT.HUB"` | ScreenGui name (alias for Title) |
| `Icon` | `string`/`id` | logo | Window icon (Lucide name or rbxassetid) |
| `Size` | `UDim2` | `760×520` | Window size |
| `Keybind` | `Enum.KeyCode`/`string` | `RightControl` | Key used to show/hide the window (string example: `"RightControl"`) |
| `Theme` / `DefaultTheme` | `string`/`table` | `"Midnight"` | Theme used on startup |
| `ConfigurationSaving` | `table` | `{FolderName="NCT.HUB"}` | `{ FolderName, FileName }` configuration settings |
| `UIScale` | `number` | `1` | UI scale, clamped to `0.6…1.5` |
| `Density` | `string` | — | `"Default"` / `"Compact"` |
| `CornerRadius` | `number` | — | Corner roundness |
| `DragStyle` | `string` | `"Outline"` | `Outline`/`Brackets`/`Ghost`/`Frame`/`Off` |
| `DragSkeleton` | `boolean` | `true` | Show a "skeleton" while dragging |
| `AdaptiveSize` | `boolean` | `true` | Adapt the size to the device |
| `IslandDraggable` | `boolean` | `true` | Allow the mini-island to be dragged |
| `Subtitle` | `string` | `"Subtitle"` | Subtitle displayed on the loading screen |
| `LoadingDuration` | `number` | `0.5` | Loading animation duration |

---

## 4. Window Methods

### Navigation and State

| Method | Description |
|---|---|
| `Window:Tab(opts)` | Create a tab |
| `Window:SelectTab(tab)` | Switch to a tab (object or index) |
| `Window:Toggle(state?)` | Show/hide the window (toggles if no argument is provided) |
| `Window:Minimize()` / `Window:Restore()` | Minimize to the mini-island / restore |
| `Window:SetMinimized(bool)` | Same operation, with an explicit state |
| `Window:Destroy()` | Destroy the window and all connections |
| `Window:GetSize()` / `Window:SetSize(UDim2)` | Get/set the window size |
| `Window:SetKeybind(KeyCode)` | Change the toggle key |
| `Window:SetToggleButtonIcon(icon)` | Set the toggle button icon |
| `Window:SetToggleButtonPlatform(...)` | Set the toggle button platform |
| `Window:SetKeepOnScreen(bool)` | Prevent the window from moving off-screen |
| `Window:ResetIslandPosition()` | Move the mini-island back to the corner |

### Appearance

| Method | Description |
|---|---|
| `Window:SetTransparent(bool)` / `GetTransparent()` | Set/get transparent background mode |
| `Window:SetBackgroundTransparency(n)` | Set background transparency from 0 to 1 |
| `Window:SetBackground(name)` / `GetBackground()` / `ListBackgrounds()` | Set/get/list background images |
| `Window:SetBackdropTint(color)` | Set the backdrop tint |
| `Window:SetDim(bool)` / `SetDim(...)` | Dim the game background |
| `Window:SetIslandStyle(style)` / `GetIslandStyle()` | Set/get the mini-island style (`"Default"`, `"Plain"`, etc.) |
| `Window:SetIslandDraggable(bool)` | Enable/disable dragging of the mini-island |
| `Window:SetDragStyle(style)` / `GetDragStyle()` | Set/get the drag outline style |
| `Window:SetUIScale(n)` / `GetUIScale()` | Set/get the UI scale |
| `Window:SetDensity(s)` / `GetDensity()` | Set/get the UI density |
| `Window:SetAdaptiveSize(bool)` / `GetAdaptiveSize()` | Enable/disable adaptive sizing |
| `Window:SetCornerRadius(n)` | Set corner roundness |
| `Window:SetWeather(...)` / `SetWeatherMode(...)` / `SetWeatherSpeed(...)` / `SetWeatherDensity(...)` | Decorative weather effects |
| `Window:SetHideName(bool)` / `SetHideAvatar(bool)` | Hide the player's name/avatar in the window |

### Configurations and Utilities

| Method | Description |
|---|---|
| `Window:SaveConfig(name)` / `LoadConfig(name)` | Save/load a configuration (all `Flag` values) |
| `Window:ListConfigs()` | List configurations in the folder |
| `Window:ConfigExists(name)` / `DeleteConfig(name)` / `RenameConfig(a, b)` / `ResetConfig(name?)` | Manage configuration files |
| `Window:SetAutoload(name)` / `GetAutoload()` / `LoadAutoload()` / `SetAutoloadMode(mode)` / `GetAutoloadMode()` | Configuration auto-loading |
| `Window:ExportConfig(name)` / `ImportConfig(...)` / `DecodeConfig(str)` | Exchange configurations as strings |
| `Window:OnConfigChanged(fn)` | Subscribe to configuration changes |
| `Window:SetIgnoreFlags(list)` / `Window._ignoreFlags` | Exclude specified flags from saving |
| `Window:CopyToClipboard(text)` | Copy text to the clipboard |
| `Window:Rejoin()` / `Window:ServerHop()` / `Window:JoinLowestServer()` | Server utilities |
| `Window:ShowFeatures(bool)` | Show/hide the feature overview |
| `Window:CloudConfigs(...)` | Cloud configurations |

---

## 5. Tabs and Sub-Tabs

```lua
local Tab = Window:Tab({ Name = "Main", Icon = "sliders-horizontal" })
-- Aliases: Name→Title, Desc→Description; an icon can also be passed as the second argument:
local Tab2 = Window:Tab("Combat", "sword")
```

Tab options: `Name` (title), `Icon` (Lucide name), `Description`.

Tab methods (a tab is an `ElementBase`; all elements below can be attached to it):

```lua
Tab:SubTab({ Name = "Aim" })  -- Create a sub-tab inside the tab
Tab:SelectSubTab(subTab)      -- Switch to a sub-tab
-- Switch between main tabs: Window:SelectTab(tab)
```

---

## 6. Groupbox and Section

```lua
local Left = Tab:Groupbox({ Name = "Movement", Side = "Left" })  -- Side: "Left"(1) / "Right"(2)
Left:Section({ Name = "Speed" })   -- Subheading inside the groupbox
```

- `Groupbox` is a titled card that contains UI elements; columns are distributed automatically (`Side` can be omitted).
- `Section` is a text subheading/divider inside a groupbox.
- `Divider` is a horizontal separator line.

---

## 7. UI Controls

All controls are created by calling their constructors on a groupbox or tab. Common options: `Name` (aliases `Text`/`Title` are supported), `Description`/`Desc`, `Flag`, `Default`, `Callback`, `Disabled`, `DependsOn`, `Visible`, `Tooltip`, `Confirm`/`HoldToConfirm`.

### Toggle

```lua
Box:Toggle({
    Name = "AutoFarm",
    Flag = "AutoFarm",
    Default = false,
    Callback = function(value) end,   -- Called whenever the value changes
})
```

Methods: `:Set(bool)` (does not call Callback; use the `:Set(value, true)` signature if you need silent behavior), `:Get()`, `:SetDisabled(bool)`.

### Button / ButtonRow

```lua
Box:Button({
    Name = "Kill All",
    Style = "Primary",          -- Highlighted button
    Confirm = true,             -- Show a confirmation dialog before running
    -- HoldToConfirm = true,    -- Use press-and-hold instead of Confirm
    Callback = function() end,
})

Box:ButtonRow({ Buttons = { { Name = "A", Callback = f }, { Name = "B", Callback = g } } })
```

### Slider

```lua
Box:Slider({
    Name = "WalkSpeed",
    Min = 16, Max = 200,        -- Range (default: 0..100)
    Step = 1,                   -- Step size (alias: Increment)
    Suffix = " ws",             -- Unit suffix
    Default = 50,
    Flag = "WalkSpeed",
    Callback = function(value) end,
    OnRelease = function(value) end,  -- Called when the mouse button is released
})
```

Methods: `:Set(number)`, `:Get()`.

### Dropdown

```lua
Box:Dropdown({
    Name = "Weapon",
    Options = { "Sword", "Bow", "Magic" },  -- Alias: Values
    Default = "Sword",           -- Can be a table when Multi = true
    Multi = false,               -- Multiple selection (alias: MultipleOptions)
    Flag = "Weapon",
    Callback = function(value) end,
})
```

Methods: `:Set(value)`, `:Get()`, `:Refresh()`, `:SetOptions(list)`, `:SetSearch(bool)`.

### Input (Text Field)

```lua
Box:Input({
    Name = "Username",
    Placeholder = "Enter text",  -- Alias: PlaceholderText
    Default = "",
    Numeric = false,              -- Numbers only
    Flag = "Nickname",
    Callback = function(text) end,
})
```

### Keybind

```lua
Box:Keybind({
    Name = "Hotkey",
    Default = Enum.KeyCode.E,   -- Or the string "E"
    Flag = "Hotkey",
    Callback = function(KeyCode) end, -- Called when the keybind is pressed
    OnChanged = function(newKey) end, -- Called when the keybind itself changes
})
```

### ColorPicker

```lua
Box:ColorPicker({
    Name = "ESP Color",
    Default = Color3.fromRGB(255, 0, 0),
    Flag = "EspColor",
    Callback = function(color) end,
})
```

### Stepper

```lua
Box:Stepper({
    Name = "Step",
    Min = 0, Max = 100, Step = 5,
    Default = 25,
    Callback = function(value) end,
})
```

### Progress (Progress Bar)

```lua
local P = Box:Progress({
    Name = "Loading",
    Desc = "Optional description",
    Default = 0,          -- 0..1 (or 0..100, depending on Format)
    Format = "%.0f%%",    -- Text format
    Color = Color3.fromRGB(128, 160, 246),
})

P:Set(0.5)
```

### OrderList (Prioritized List)

```lua
Box:OrderList({
    Name = "Target Priorities",
    Items = { "Tank", "Healer", "DPS" },
    MaxRows = 6,
    Numbered = true,   -- Show numbers
    Arrows = true,     -- Show move buttons
    Callback = function(orderedList) end,
})
```

### Table

```lua
Box:Table({
    Name = "Players",
    Rows = {                       -- Alias: Data
        { Name = "Alice", Value = 10 },
        { Name = "Bob",   Value = 20 },
    },
    OnRowClick = function(row) end,  -- Alias: Callback
})
```

Methods: `:SetRows(list)`, `:Refresh()`, `:SetMaxRows(n)`.

### Log

```lua
local L = Box:Log({
    Name = "Event Log",
    MaxEntries = 100,     -- Alias: Limit
})

L:Push("started")         -- Add a line (alias: :Add)
L:Clear()                 -- Clear the log
```

### Status / StatusList / Statuses (Indicators)

```lua
local S = Box:Status({ Name = "Status", Text = "OK", Visible = true })
S:Set("Done")              -- Change the text/value
S:SetTone("Success")      -- Tone (Success / Warning / Error / neutral)
S:SetColor(Color3.fromRGB(0, 255, 120))
S:SetName("FPS")          -- Change the title
S:SetUpdateRate(0.5)      -- Automatic update interval (if Update is provided)

local SL = Box:StatusList({ Name = "Statuses" })  -- Create a status list
Box:Statuses({ ... })                             -- Create multiple statuses at once
```

Status methods: `:Set(v, silent?)`, `:Get()`, `:SetTone(x)`, `:SetColor(x)`, `:SetName(x)`, `:SetUpdateRate(n)`, `:SetVisible(bool)`.

### Image / Viewport (Media)

```lua
Box:Image({
    Name = "Preview",
    Image = "rbxassetid://...",
    ImageTransparency = 0,
    ScaleType = Enum.ScaleType.Fit,
})

Box:Viewport({ Name = "3D Preview", Model = someModel })  -- 3D viewport
```

Image methods: `:SetImage(id)`, `:SetScaleType(...)`, `:SetLoading(bool)`.

### Label / Paragraph

```lua
Box:Label({ Text = "Simple text line" })             -- Aliases Name/Title→Text
Box:Paragraph({ Title = "Block title", Text = "Description..." })
```

### Divider

```lua
Box:Divider()   -- Horizontal separator line
```

---

## 8. Common Methods for All Elements

Each element returned by a constructor inherits the following common methods:

| Method | Description |
|---|---|
| `:Set(value, silent?)` | Set the value (visually and in `Flags`); `silent = true` prevents the Callback from being called |
| `:Get()` | Get the current value |
| `:SetTitle(text)` / `:SetName(text)` | Change the title |
| `:SetDesc(text)` | Change the description |
| `:SetVisible(bool)` | Show/hide the element (also available as the `Visible` option) |
| `:SetDisabled(bool)` | Disable the element (grayed out and non-interactive; also available as the `Disabled` option) |
| `:SetTooltip(text)` | Set the hover tooltip (also available as the `Tooltip` option) |
| `:SetDependsOn(elementOrFlag)` | Keep the element active while its dependency is enabled (also available as the `DependsOn` option) |
| `:Refresh()` | Refresh/redraw the element |
| `:Destroy()` | Remove the element |
| `:SetBadge(badge)` / `:GetBadge()` | Set/get the element badge |

Object fields: `._type` (`"Toggle"`, `"Slider"`, etc.), `.Flag`, `.Value`, `.Window` — useful for debugging.

---

## 9. Flags and Saving Values

- Each element with `Flag = "Name"` stores its current value in `Library.Flags["Name"]` and is automatically included in configurations.
- Changing a flag at runtime (for example, when loading a configuration) also updates the element's visual state.
- `Window:SetIgnoreFlags({ "Flag1", "Flag2" })` excludes the specified flags from saving.
- `Window:OnConfigChanged(function(name) end)` lets you respond when a configuration is loaded.

```lua
print(Library.Flags.AutoFarm)     -- Current value
Window:SetIgnoreFlags({ "Session" })
```

---

## 10. Configurations

Configurations are enabled through `ConfigurationSaving` when creating a window. All values associated with a `Flag` are serialized into the `FolderName` folder.

```lua
local Window = NCTHUB:Window({
    Title = "NCT.HUB",
    ConfigurationSaving = { FolderName = "NCT.HUB", FileName = "default" },
})
```

The built-in configuration management panel can be added as an element:

```lua
ConfigBox:ConfigManager({ Name = "Configs" })
-- Alias: ConfigBox:CreateConfigManager(...)
```

The panel provides: configuration selection, saving, loading, deletion, an autoload toggle, and error notifications.

Window methods (`SaveConfig`, `LoadConfig`, `ExportConfig`, etc.) are described in [Section 4](#4-window-methods).

---

## 11. Themes

Three built-in presets are available: **Midnight** (dark blue), **Ocean** (turquoise), and **Rose** (pink). To change the theme:

```lua
Library:SetTheme("Ocean")                     -- Use a preset by name
Library:SetTheme({                            -- Or provide your own color table
    Background = Color3.fromRGB(15, 18, 26),
    Accent    = Color3.fromRGB(128, 160, 246),
    -- Remaining keys are taken from the current theme
})

Window:SetDefaultTheme("Ocean")               -- Set this window's default theme
```

Palette keys (`Library.Theme` object):

| Key | Purpose |
|---|---|
| `Background` | Window background |
| `Surface`, `Surface2`, `Surface3` | Panels, cards, and hover states |
| `Stroke`, `StrokeHover` | Borders |
| `Accent`, `AccentDark` | Accent colors (buttons, toggles) |
| `Text` / `Muted` | Primary / muted text |
| `Warning`, `Success`, `Error` | Status colors |

`ThemeManager` is a ready-made panel for selecting and saving themes:

```lua
ThemeBox:ThemeManager({ Name = "Themes" })
-- Alias: ThemeBox:CreateThemeManager(...)
```

---

## 12. Notifications and Dialogs

```lua
-- Notification (aliases: Text/Message→Content, Image→Icon)
Window:Notify({
    Title = "Title",
    Content = "Notification text",
    Type = "Success",        -- "Success" | "Error" | nil (neutral)
    Duration = 4,             -- Seconds (4 by default)
    Icon = "check-circle",
})

-- Dialog with custom buttons
Window:Dialog({
    Title = "Choose an action",
    Content = "What would you like to do?",
    Buttons = {
        { Title = "Cancel",   Callback = function() end },
        { Title = "Continue", Variant = "Primary", Callback = function() end },
    },
})

-- Confirmation dialog (wrapper around Dialog)
Window:Confirm({
    Title = "Delete configuration?",
    Content = "This action cannot be undone",
    ConfirmText = "Delete",
    CancelText = "Cancel",
    Callback = function() end,      -- Called on Confirm
    OnCancel = function() end,      -- Called on Cancel
})
```

`NCTHUB:Notify{...}` (called on the library itself) sends a notification to the most recently created window.

---

## 13. Window Appearance

```lua
Window:SetDragStyle("Ghost")          -- Outline | Brackets | Ghost | Frame | Off
Window:SetIslandStyle("Default")      -- Mini-island style
Window:SetWeather("Snow")             -- Decorative weather effect
Window:SetWeatherMode("Night")        -- Weather mode
Window:SetWeatherSpeed(1.5)
Window:SetDensity("Compact")          -- Compact density (alias: Library:SetDensity)
Window:SetUIScale(1.1)
Window:SetCornerRadius(12)            -- Library.Roundness will be recalculated
Window:SetTransparent(true)           -- Transparent mode
Window:SetBackground("Aurora")        -- Background image (list: ListBackgrounds())
Window:SetHideName(true)              -- Hide username
Window:SetHideAvatar(true)            -- Hide avatar
```

---

## 14. Icons and Fonts

- **Icons** — Lucide icon set, fetched from GitHub (`Footagesus/Icons`) on first use and cached. Preload them in advance: `Library:PreloadIcons()`. Set an icon using its name as a string: `"sparkles"`, `"sword"`, `"sliders-horizontal"`, `"check-circle"`, etc. Unknown names are logged using `warn("[NCT.HUB] unknown lucide icon: ...")`.
- **Fonts** — `BuilderSans` (rbxasset) is used by default, while `ValleySans` is downloaded from GitHub and requires `writefile`/`isfile`/`getcustomasset`. To register a custom font:

```lua
Library:LoadFont({
    Name = "MyFont",
    Sources = { Regular = "https://.../Regular.ttf", Bold = "https://.../Bold.ttf" },
})
-- Use it with: { Font = "MyFont", Weight = "Bold" } in text element options
```

If the executor does not have filesystem permissions, the library will display a warning:
`[NCT.HUB] custom fonts need writefile, isfile and getcustomasset`.

---

## 15. Full Example

```lua
local NCTHUB = loadstring(game:HttpGet("https://raw.githubusercontent.com/roboruslancc-star/NCT.HUB/refs/heads/main/lib.luau"))()

local Window = NCTHUB:Window({
    Title = "NCT.HUB | Demo Game",
    Icon = "sparkles",
    Keybind = Enum.KeyCode.RightControl,
    Size = UDim2.fromOffset(780, 540),
    Theme = "Midnight",
    ConfigurationSaving = { FolderName = "NCT.HUB", FileName = "demo" },
})

local Main = Window:Tab({ Name = "Main", Icon = "sliders-horizontal" })
local Visual = Window:Tab({ Name = "Visual", Icon = "eye" })

local FarmBox = Main:Groupbox({ Name = "Farming", Side = "Left" })
FarmBox:Toggle({ Name = "Auto Farm", Flag = "AutoFarm", Default = false, Callback = function(v)
    print("AutoFarm:", v)
end })
FarmBox:Slider({ Name = "Delay", Min = 0, Max = 5, Step = 0.1, Default = 1, Suffix = "s", Flag = "FarmDelay" })
FarmBox:Dropdown({ Name = "Target", Options = { "Mobs", "Bosses", "Resources" }, Default = "Mobs", Flag = "FarmTarget" })
FarmBox:Button({ Name = "Start Now", Style = "Primary", Confirm = true, Callback = function()
    NCTHUB:Notify({ Title = "Farming", Content = "Started", Type = "Success" })
end })

local EspBox = Visual:Groupbox({ Name = "ESP", Side = "Left" })
EspBox:Toggle({ Name = "Enable ESP", Flag = "Esp", Default = false })
EspBox:ColorPicker({ Name = "Color", Default = Color3.fromRGB(128, 160, 246), Flag = "EspColor" })
EspBox:Keybind({ Name = "Show/Hide ESP", Default = Enum.KeyCode.H, Flag = "EspKey" })
EspBox:Label({ Text = "ESP supports players and NPCs" })

local UtilBox = Main:Groupbox({ Name = "Utilities", Side = "Right" })
UtilBox:Input({ Name = "Command", Placeholder = "Example: !heal", Flag = "ChatCmd" })
UtilBox:Table({ Name = "Players", Rows = {}, OnRowClick = function(row) print(row.Name) end })
UtilBox:Log({ Name = "Log", MaxEntries = 50 })

local ConfigBox = Main:Groupbox({ Name = "Configurations", Side = "Right" })
ConfigBox:ConfigManager({ Name = "Configs" })
local ThemeBox = Visual:Groupbox({ Name = "Themes", Side = "Right" })
ThemeBox:ThemeManager({ Name = "Themes" })

NCTHUB:Notify({ Title = "NCT.HUB", Content = "Successfully loaded", Type = "Success", Duration = 3 })
```

---

## 16. Unloading

```lua
Library:Destroy()   -- Or Library.Unload()
```

Removes all windows, connections (`RenderStepped`, `InputBegan`, etc.), the configuration registry, and the object from `Library.Windows`. Creating another `Library.Window` with the same title and configuration folder automatically destroys the old window (registry key: `NCT.HUB:<folder>:<title>`).

---

## Appendix: One-Line Signatures

```lua
Library.Window(opts) -> Window
Window:Tab(opts) -> Tab
Tab:Groupbox(opts) -> Groupbox
Groupbox:Section(opts) / :Divider()
Groupbox:Toggle|Button|ButtonRow|Slider|Dropdown|Input|Keybind|ColorPicker|Stepper|
         Progress|OrderList|Table|Log|Status|StatusList|Statuses|Image|Viewport|
         Label|Paragraph|Divider|SubTab|ConfigManager|ThemeManager (opts) -> Element
Element:Set(v, silent?) :Get() :SetTitle(t) :SetDesc(d) :SetVisible(b) :SetDisabled(b)
        :SetTooltip(t) :SetDependsOn(x) :Refresh() :Destroy() :SetBadge(b) :GetBadge()
Window:Notify(t) :Confirm(t) :Dialog(t) :SaveConfig(n) :LoadConfig(n) :ListConfigs()
      :Destroy() :Toggle() :Minimize() :Restore() :SetTheme(t) ...
Library:Notify(t) :Confirm(t) :Dialog(t) :SetTheme(t) :SetDensity(s) :SetCornerRadius(n)
       :PreloadIcons() :LoadFont(t) :Destroy()
```
