local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if game.CreatorType ~= Enum.CreatorType.User
    or player.UserId ~= game.CreatorId then
    return
end

local purple = Color3.fromRGB(155, 75, 255)
local dark = Color3.fromRGB(15, 15, 22)
local white = Color3.fromRGB(240, 240, 255)

local gui = Instance.new("ScreenGui")
gui.Name = "SpectralHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 100
gui.Parent = playerGui

local function round(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = obj
end

local function outline(obj)
    local s = Instance.new("UIStroke")
    s.Color = purple
    s.Thickness = 1.5
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
end

local function tween(obj, duration, properties)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(duration, Enum.EasingStyle.Quart),
        properties
    )
    t:Play()
    return t
end

local function label(parent, text, y, size)
    local l = Instance.new("TextLabel")
    l.Parent = parent
    l.Size = UDim2.new(1, 0, 0, 32)
    l.Position = UDim2.fromOffset(0, y)
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = white
    l.TextSize = size
    l.Font = Enum.Font.GothamBold
    return l
end

-- LOADING

local loading = Instance.new("Frame")
loading.Parent = gui
loading.AnchorPoint = Vector2.new(0.5, 0.5)
loading.Position = UDim2.fromScale(0.5, 0.5)
loading.Size = UDim2.fromOffset(290, 155)
loading.BackgroundColor3 = dark
loading.BorderSizePixel = 0
round(loading, 18)
outline(loading)

local logo = label(loading, "SPECTRAL HUB", 18, 25)
logo.TextColor3 = purple

local status = label(loading, "Loading... 0%", 60, 14)

local track = Instance.new("Frame")
track.Parent = loading
track.Position = UDim2.new(0.08, 0, 0, 104)
track.Size = UDim2.new(0.84, 0, 0, 8)
track.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
track.BorderSizePixel = 0
round(track, 8)

local bar = Instance.new("Frame")
bar.Parent = track
bar.Size = UDim2.fromScale(0, 1)
bar.BackgroundColor3 = purple
bar.BorderSizePixel = 0
round(bar, 8)

local version = label(loading, "MOBILE  •  V1.0", 119, 11)
version.TextColor3 = Color3.fromRGB(140, 140, 160)

for i = 0, 90, 2 do
    status.Text = "Loading... " .. i .. "%"
    bar.Size = UDim2.fromScale(i / 100, 1)
    task.wait(0.035)
end

status.Text = "Connecting to server..."

local remote = RS:WaitForChild("SpectralWeapons", 8)

if not remote or not remote:IsA("RemoteEvent") then
    status.Text = "Server script missing"
    status.TextColor3 = Color3.fromRGB(255, 85, 85)
    return
end

tween(bar, 0.35, {
    Size = UDim2.fromScale(1, 1)
})

status.Text = "Loaded! 100%"
status.TextColor3 = Color3.fromRGB(80, 255, 150)

task.wait(0.7)
loading:Destroy()

-- MAIN MENU

local main = Instance.new("Frame")
main.Parent = gui
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.fromOffset(0, 0)
main.BackgroundColor3 = dark
main.BorderSizePixel = 0
main.ClipsDescendants = true
round(main, 18)
outline(main)

tween(main, 0.45, {
    Size = UDim2.fromOffset(290, 235)
})

local title = label(main, "SPECTRAL HUB", 10, 21)
title.TextColor3 = purple

local username = label(main, "@" .. player.Name, 43, 13)
username.TextColor3 = Color3.fromRGB(160, 160, 180)

local function createButton(text, y)
    local b = Instance.new("TextButton")
    b.Parent = main
    b.Size = UDim2.new(1, -32, 0, 45)
    b.Position = UDim2.fromOffset(16, y)
    b.BackgroundColor3 = Color3.fromRGB(32, 30, 46)
    b.TextColor3 = white
    b.TextSize = 14
    b.Font = Enum.Font.GothamBold
    b.Text = text
    b.BorderSizePixel = 0
    round(b, 10)
    outline(b)
    return b
end

local weapons = createButton("GET ALL WEAPONS", 83)
local hide = createButton("MINIMIZE", 140)

local info = label(main, "OWNER ACCESS", 193, 12)
info.TextColor3 = Color3.fromRGB(80, 255, 150)

-- FLOATING BUTTON

local open = Instance.new("TextButton")
open.Parent = gui
open.Position = UDim2.new(0, 15, 0.35, 0)
open.Size = UDim2.fromOffset(55, 55)
open.BackgroundColor3 = dark
open.Text = "S"
open.Font = Enum.Font.GothamBlack
open.TextSize = 28
open.TextColor3 = purple
open.Visible = false
round(open, 28)
outline(open)

hide.Activated:Connect(function()
    main.Visible = false
    open.Visible = true
end)

open.Activated:Connect(function()
    open.Visible = false
    main.Visible = true
    main.Size = UDim2.fromOffset(0, 0)

    tween(main, 0.35, {
        Size = UDim2.fromOffset(290, 235)
    })
end)

-- WEAPONS

local busy = false

weapons.Activated:Connect(function()
    if busy then return end
    busy = true

    weapons.Text = "GETTING WEAPONS..."
    weapons.TextColor3 = purple

    remote:FireServer()

    task.delay(5, function()
        if busy then
            weapons.Text = "SERVER TIMEOUT"
            weapons.TextColor3 = Color3.fromRGB(255, 90, 90)
            task.wait(1)
            weapons.Text = "GET ALL WEAPONS"
            weapons.TextColor3 = white
            busy = false
        end
    end)
end)

remote.OnClientEvent:Connect(function(count)
    if typeof(count) ~= "number" then return end

    weapons.Text = "RECEIVED " .. count .. " WEAPONS"
    weapons.TextColor3 = Color3.fromRGB(80, 255, 150)

    task.wait(2)

    weapons.Text = "GET ALL WEAPONS"
    weapons.TextColor3 = white
    busy = false
end)
