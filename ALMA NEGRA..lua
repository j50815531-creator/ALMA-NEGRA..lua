--[[
ALMA NEGRA V2 — MM2
DELTA EXECUTOR | LUAU | MOBILE
Versão: 2.0 ULTIMATE
Jogo: Murder Mystery 2
Executor: Delta Android
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TextButton = game:GetService("TextButton")
local Selection = game:GetService("Selection")
local Workspace = workspace
local Camera = Workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- Configurações
local Config = {
    Aimbot = {
        Enabled = false,
        FOV = 150,
        FOVColor = Color3.fromRGB(180, 0, 255),
        Smoothness = 0.2,
        AimPart = "Head"
    },
    ESP = {
        Enabled = true,
        PlayerESP = true,
        MurdererESP = true,
        SheriffESP = true,
        WeaponESP = true,
        Nicknames = true,
        Distances = true,
        Colors = {
            Innocent = Color3.fromRGB(0, 255, 0),
            Murderer = Color3.fromRGB(255, 0, 0),
            Sheriff = Color3.fromRGB(255, 255, 0),
            Weapon = Color3.fromRGB(150, 0, 255)
        }
    },
    Movement = {
        Fly = false,
        NoClip = false,
        InfiniteJump = false,
        Speed = 16,
        SuperJump = false,
        TeleportToPlayer = false,
        TeleportToMapLocation = false
    },
    Visual = {
        GhostMode = false,
        RemoveEffects = false,
        CustomCrosshair = true,
        CrosshairColor = Color3.fromRGB(255, 0, 0)
    },
    UI = {
        Theme = {
            Black = Color3.fromRGB(10, 10, 10),
            Purple = Color3.fromRGB(100, 0, 150),
            Red = Color3.fromRGB(255, 0, 50)
        }
    }
}

-- Estado global
local State = {
    AimTarget = nil,
    ESPObjects = {},
    Connections = {},
    UIElements = {},
    GameInfo = {
        Murderer = nil,
        Sheriff = nil,
        Innocents = {}
    }
}

-- Funções auxiliares
local function CreateUI(className, properties, children)
    local obj = Instance.new(className)
    for k, v in pairs(properties or {}) do
        obj[k] = v
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    return obj
end

local function CreateFrame(properties, children)
    return CreateUI("Frame", properties, children)
end

local function CreateTextLabel(properties, children)
    return CreateUI("TextLabel", properties, children)
end

local function CreateTextButton(properties, children)
    return CreateUI("TextButton", properties, children)
end

local function CreateImageLabel(properties, children)
    return CreateUI("ImageLabel", properties, children)
end

local function CreateScrollingFrame(properties, children)
    return CreateUI("ScrollingFrame", properties, children)
end

local function CreateCanvasGroup(properties, children)
    return CreateUI("CanvasGroup", properties, children)
end

-- Interface principal
local function CreateInterface()
    local ScreenGui = CreateUI("ScreenGui", {
        Name = "ALMANEGRAGui",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = PlayerGui
    })

    local MainFrame = CreateFrame({
        Name = "MainFrame",
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(400, 600),
        BackgroundColor3 = Config.UI.Theme.Black,
        BorderSizePixel = 0,
        Active = true,
        Draggable = true,
        Parent = ScreenGui
    })

    -- Título
    local Title = CreateTextLabel({
        Name = "Title",
        Position = UDim2.fromScale(0, 0),
        Size = UDim2.fromOffset(400, 40),
        BackgroundColor3 = Config.UI.Theme.Purple,
        BorderSizePixel = 0,
        Text = "ALMA NEGRA V2",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        Font = Enum.Font.GothamBold,
        Parent = MainFrame
    })

    -- Botões de controle
    local MinimizeButton = CreateTextButton({
        Name = "MinimizeButton",
        Position = UDim2.fromOffset(320, 5),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Config.UI.Theme.Red,
        BorderSizePixel = 0,
        Text = "—",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        Parent = Title
    })

    local CloseButton = CreateTextButton({
        Name = "CloseButton",
        Position = UDim2.fromOffset(355, 5),
        Size = UDim2.fromOffset(30, 30),
        BackgroundColor3 = Color3.new(1, 0, 0),
        BorderSizePixel = 0,
        Text = "X",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        Parent = Title
    })

    -- Abas
    local Tabs = CreateFrame({
        Name = "Tabs",
        Position = UDim2.fromOffset(0, 40),
        Size = UDim2.fromOffset(400, 40),
        BackgroundColor3 = Config.UI.Theme.Black,
        BorderSizePixel = 0,
        Parent = MainFrame
    })

    local TabButtons = {}
    local TabNames = {"AIMBOT", "ESP", "MOVEMENT", "VISUAL", "INFO"}
    for i, tabName in ipairs(TabNames) do
        local TabButton = CreateTextButton({
            Name = "Tab" .. i,
            Position = UDim2.new(0, (i-1) * 80, 0, 0),
            Size = UDim2.fromOffset(80, 40),
            BackgroundColor3 = Config.UI.Theme.Purple,
            BorderSizePixel = 0,
            Text = tabName,
            TextColor3 = Color3.new(1, 1, 1),
            TextScaled = true,
            Font = Enum.Font.GothamBold,
            Parent = Tabs
        })
        table.insert(TabButtons, TabButton)
    end

    -- Conteúdo das abas
    local Content = CreateFrame({
        Name = "Content",
        Position = UDim2.fromOffset(0, 80),
        Size = UDim2.fromOffset(400, 520),
        BackgroundColor3 = Config.UI.Theme.Black,
        BorderSizePixel = 0,
        Parent = MainFrame
    })

    -- Criar abas de conteúdo
    local TabContents = {}
    for i, tabName in ipairs(TabNames) do
        local TabContent = CreateFrame({
            Name = "TabContent" .. i,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Config.UI.Theme.Black,
            BorderSizePixel = 0,
            Visible = i == 1,
            Parent = Content
        })
        table.insert(TabContents, TabContent)
    end

    -- Preencher abas com conteúdo
    local function AddToggleButton(parent, label, configPath, initialValue)
        local Toggle = CreateTextButton({
            Name = "Toggle" .. label,
            Position = UDim2.new(0, 10, 0, 10),
            Size = UDim2.new(1, -20, 0, 30),
            BackgroundColor3 = Config.UI.Theme.Purple,
            BorderSizePixel = 0,
            Text = label .. " (" .. tostring(initialValue) .. ")",
            TextColor3 = Color3.new(1, 1, 1),
            TextScaled = true,
            Font = Enum.Font.GothamBold,
            Parent = parent
        })

        Toggle.MouseButton1Click:Connect(function()
            local currentPath = configPath
            local currentKey = currentPath[#currentPath]
            local currentTable = Config
            for i = 1, #currentPath - 1 do
                currentTable = currentTable[currentPath[i]]
            end
            currentTable[currentKey] = not currentTable[currentKey]
            Toggle.Text = label .. " (" .. tostring(currentTable[currentKey]) .. ")"
            -- Aplicar mudanças
            ApplySettings()
        end)

        return Toggle
    end

    local function AddSlider(parent, label, configPath, minValue, maxValue, step, initialValue)
        local SliderFrame = CreateFrame({
            Name = "Slider" .. label,
            Position = UDim2.new(0, 10, 0, 10),
            Size = UDim2.new(1, -20, 0, 50),
            BackgroundColor3 = Config.UI.Theme.Purple,
            BorderSizePixel = 0,
            Parent = parent
        })

        local SliderLabel = CreateTextLabel({
            Name = "SliderLabel",
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromOffset(200, 20),
            BackgroundColor3 = Config.UI.Theme.Black,
            BorderSizePixel = 0,
            Text = label .. ": " .. tostring(initialValue),
            TextColor3 = Color3.new(1, 1, 1),
            TextScaled = true,
            Font = Enum.Font.GothamBold,
            Parent = SliderFrame
        })

        local SliderButton = CreateTextButton({
            Name = "SliderButton",
            Position = UDim2.fromOffset(200, 5),
            Size = UDim2.new(0, 180, 0, 40),
            BackgroundColor3 = Config.UI.Theme.Red,
            BorderSizePixel = 0,
            Text = "Ajustar",
            TextColor3 = Color3.new(1, 1, 1),
            TextScaled = true,
            Font = Enum.Font.GothamBold,
            Parent = SliderFrame
        })

        local function AdjustSlider(delta)
            local currentPath = configPath
            local currentKey = currentPath[#currentPath]
            local currentTable = Config
            for i = 1, #currentPath - 1 do
                currentTable = currentTable[currentPath[i]]
            end
            local newValue = math.clamp(currentTable[currentKey] + delta, minValue, maxValue)
            currentTable[currentKey] = newValue
            SliderLabel.Text = label .. ": " .. tostring(newValue)
            ApplySettings()
        end

        SliderButton.MouseButton1Click:Connect(function()
            AdjustSlider(step)
        end)
        SliderButton.MouseButton1Down:Connect(function()
            local connection
            connection = UserInputService.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 and not input.Position then
                    connection:Disconnect()
                end
            end)
        end)

        return SliderFrame
    end

    -- Preencher aba Aimb
    local AimbotTab = TabContents[1]
    AddToggleButton(AimbotTab, "Aimlock", {"Aimbot", "Enabled"}, Config.Aimbot.Enabled)
    AddSlider(AimbotTab, "FOV", {"Aimbot", "FOV"}, 50, 300, 10, Config.Aimbot.FOV)
    AddSlider(AimbotTab, "Smoothness", {"Aimbot", "Smoothness"}, 0.1, 1.0, 0.1, Config.Aimbot.Smoothness)

    -- Preencher aba ESP
    local ESPTab = TabContents[2]
    AddToggleButton(ESPTab, "Player ESP", {"ESP", "PlayerESP"}, Config.ESP.PlayerESP)
    AddToggleButton(ESPTab, "Murderer ESP", {"ESP", "MurdererESP"}, Config.ESP.MurdererESP)
    AddToggleButton(ESPTab, "Sheriff ESP", {"ESP", "SheriffESP"}, Config.ESP.SheriffESP)
    AddToggleButton(ESPTab, "Weapon ESP", {"ESP", "WeaponESP"}, Config.ESP.WeaponESP)
    AddToggleButton(ESPTab, "Nicknames", {"ESP", "Nicknames"}, Config.ESP.Nicknames)
    AddToggleButton(ESPTab, "Distances", {"ESP", "Distances"}, Config.ESP.Distances)

    -- Preencher aba Movimento
    local MovementTab = TabContents[3]
    AddToggleButton(MovementTab, "Fly", {"Movement", "Fly"}, Config.Movement.Fly)
    AddToggleButton(MovementTab, "NoClip", {"Movement", "NoClip"}, Config.Movement.NoClip)
    AddToggleButton(MovementTab, "Infinite Jump", {"Movement", "InfiniteJump"}, Config.Movement.InfiniteJump)
    AddSlider(MovementTab, "Speed", {"Movement", "Speed"}, 16, 100, 1, Config.Movement.Speed)
    AddToggleButton(MovementTab, "Super Jump", {"Movement", "SuperJump"}, Config.Movement.SuperJump)

    -- Preencher aba Visual
    local VisualTab = TabContents[4]
    AddToggleButton(VisualTab, "Ghost Mode", {"Visual", "GhostMode"}, Config.Visual.GhostMode)
    AddToggleButton(VisualTab, "Remove Effects", {"Visual", "RemoveEffects"}, Config.Visual.RemoveEffects)
    AddToggleButton(VisualTab, "Custom Crosshair", {"Visual", "CustomCrosshair"}, Config.Visual.CustomCrosshair)

    -- Preencher aba Info
    local InfoTab = TabContents[5]
    local FPSLabel = CreateTextLabel({
        Name = "FPSLabel",
        Position = UDim2.new(0, 10, 0, 10),
        Size = UDim2.new(1, -20, 0, 30),
        BackgroundColor3 = Config.UI.Theme.Purple,
        BorderSizePixel = 0,
        Text = "FPS: 0",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        Parent = InfoTab
    })

    local PingLabel = CreateTextLabel({
        Name = "PingLabel",
        Position = UDim2.new(0, 10, 0, 50),
        Size = UDim2.new(1, -20, 0, 30),
        BackgroundColor3 = Config.UI.Theme.Purple,
        BorderSizePixel = 0,
        Text = "Ping: 0 ms",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        Parent = InfoTab
    })

    local PlayerCountLabel = CreateTextLabel({
        Name = "PlayerCountLabel",
        Position = UDim2.new(0, 10, 0, 90),
        Size = UDim2.new(1, -20, 0, 30),
        BackgroundColor3 = Config.UI.Theme.Purple,
        BorderSizePixel = 0,
        Text = "Players: 0",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        Parent = InfoTab
    })

    local GameInfoLabel = CreateTextLabel({
        Name = "GameInfoLabel",
        Position = UDim2.new(0, 10, 0, 130),
        Size = UDim2.new(1, -20, 0, 30),
        BackgroundColor3 = Config.UI.Theme.Purple,
        BorderSizePixel = 0,
        Text = "Murderer: N/A | Sheriff: N/A",
        TextColor3 = Color3.new(1, 1, 1),
        TextScaled = true,
        Font = Enum.Font.GothamBold,
        Parent = InfoTab
    })

    -- Navegação entre abas
    local currentTab = 1
    for i, tabButton in ipairs(TabButtons) do
        tabButton.MouseButton1Click:Connect(function()
            for j, tabContent in ipairs(TabContents) do
                tabContent.Visible = (j == i)
            end
            currentTab = i
        end
