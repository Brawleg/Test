-- Touch Fling для Roblox Executor (Synapse/Krnl/Fluxus и т.д.)
-- При касании персонажа игроком он отбрасывается с огромной силой

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Создаём невидимый блок-триггер, который будет летать за курсором
local flingPart = Instance.new("Part")
flingPart.Size = Vector3.new(4, 1, 4)
flingPart.Transparency = 1
flingPart.CanCollide = false
flingPart.Anchored = true
flingPart.BrickColor = BrickColor.new("Really black")
flingPart.Material = Enum.Material.SmoothPlastic
flingPart.Parent = workspace

-- Добавляем силу (BodyVelocity)
local bodyVel = Instance.new("BodyVelocity")
bodyVel.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
bodyVel.Velocity = Vector3.new(0, 0, 0)
bodyVel.Parent = flingPart

-- Таймер для перезарядки (чтобы не спамило)
local cooldown = false

-- Обработка касания
flingPart.Touched:Connect(function(hit)
    if cooldown then return end
    local humanoid = hit.Parent:FindFirstChild("Humanoid")
    if humanoid and hit.Parent:FindFirstChild("HumanoidRootPart") then
        local targetRoot = hit.Parent.HumanoidRootPart
        local direction = (targetRoot.Position - flingPart.Position).unit
        -- Огромный импульс вверх + в сторону
        bodyVel.Velocity = direction * 350 + Vector3.new(0, 150, 0)
        cooldown = true
        task.wait(0.2)
        bodyVel.Velocity = Vector3.new(0, 0, 0)
        task.wait(1)
        cooldown = false
    end
end)

-- Движение блока за курсором мыши (наведение)
UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        local mousePos = UserInputService:GetMouseLocation()
        local ray = workspace.CurrentCamera:ScreenPointToRay(mousePos.X, mousePos.Y)
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Blacklist
        rayParams.FilterDescendantsInstances = {character, flingPart}
        local hitResult = workspace:Raycast(ray.Origin, ray.Direction * 500, rayParams)
        if hitResult then
            flingPart.Position = hitResult.Position
        else
            flingPart.Position = ray.Origin + ray.Direction * 50
        end
    end
end)

-- Если персонаж умер — пересоздаём триггер
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoidRootPart = character:WaitForChild("HumanoidRootPart")
end)

print("Touch Fling активирован! Наведи блок на игрока — он улетит.")
