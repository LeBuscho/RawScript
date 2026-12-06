local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local enabled = false

local gui = Instance.new("ScreenGui")
gui.Name = "SimpleToggle"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 150, 0, 50)
button.Position = UDim2.new(0.5, -75, 0.5, -25)
button.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
button.TextColor3 = Color3.new(1, 1, 1)
button.TextSize = 20
button.Font = Enum.Font.GothamBold
button.Text = "AUS"
button.Parent = gui

button.MouseButton1Click:Connect(function()
    enabled = not enabled

    if enabled then
        button.Text = "AN"
        button.BackgroundColor3 = Color3.fromRGB(50, 180, 70)
    else
        button.Text = "AUS"
        button.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    end
end)

task.spawn(function()
    while true do
        if enabled then
            print("Loop aktiv")
            task.wait(3.2)
        else
            task.wait(0.1)
        end
    end
end)