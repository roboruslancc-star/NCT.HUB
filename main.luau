
-- NCT.HUB Tutorial
-- Basic UI Example

local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/roboruslancc-star/NCT.HUB/main/lib.luau"
))()

-- Create Window
local Window = Library:Window({
    Title = "My First Script",
    Icon = "house",
    Keybind = Enum.KeyCode.RightControl,
    Size = UDim2.fromOffset(650, 450),
    Theme = "Midnight",
})

-- Create Tab
local Tab = Window:Tab({
    Name = "Main",
    Icon = "house",
})

-- Create Groupbox
local Group = Tab:Groupbox({
    Name = "General",
    Side = "Left",
})

-- Label
Group:Label({
    Text = "Welcome to NCT.HUB!",
})

-- Button
Group:Button({
    Name = "Click Me",
    Callback = function()
        Library:Notify({
            Title = "Hello!",
            Content = "Button clicked successfully.",
            Type = "Success",
            Duration = 3,
        })
    end,
})

-- Toggle
Group:Toggle({
    Name = "Example Toggle",
    Default = false,
    Callback = function(value)
        print("Toggle:", value)
    end,
})

-- Slider
Group:Slider({
    Name = "Example Slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Callback = function(value)
        print("Slider:", value)
    end,
})

-- Dropdown
Group:Dropdown({
    Name = "Example Dropdown",
    Options = {
        "Option 1",
        "Option 2",
        "Option 3",
    },
    Default = "Option 1",
    Callback = function(value)
        print("Selected:", value)
    end,
})

-- Input
Group:Input({
    Name = "Example Input",
    Placeholder = "Enter text...",
    Callback = function(value)
        print("Input:", value)
    end,
})

print("NCT.HUB loaded successfully!")
