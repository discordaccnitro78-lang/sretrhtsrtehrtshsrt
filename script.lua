local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local Parried = false
local AutoParryEnabled = true

-- 🔹 OPTIMIZER (FPS + smoother timing)
pcall(function()
    -- lower graphics to minimum
    settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    
    -- disable 3D rendering briefly then re-enable (helps stabilize)
    RunService:Set3dRenderingEnabled(false)
    task.wait()
    RunService:Set3dRenderingEnabled(true)
    
    -- reduce lighting load
    local lighting = game:GetService("Lighting")
    lighting.GlobalShadows = false
    lighting.FogEnd = 1e10

    -- remove unnecessary visual effects
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("ParticleEmitter") 
        or v:IsA("Trail") 
        or v:IsA("Beam") then
            v.Enabled = false
        end
    end
end)

-- 🔹 Loader Message
pcall(function()
    game.StarterGui:SetCore("SendNotification", {
        Title = "Loader",
        Text = "Optimized + Script loaded",
        Duration = 3
    })
end)

-- 🔹 Toggle with "P"
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.P then
        AutoParryEnabled = not AutoParryEnabled

        pcall(function()
            game.StarterGui:SetCore("SendNotification", {
                Title = "Auto Parry",
                Text = AutoParryEnabled and "Enabled" or "Disabled",
                Duration = 2
            })
        end)
    end
end)

local function GetRealBall()
    local balls = workspace:FindFirstChild("Balls")
    if not balls then return nil end
    for _, ball in ipairs(balls:GetChildren()) do
        if ball:IsA("Part") and ball:GetAttribute("realBall") == true then
            return ball
        end
    end
    return nil
end

workspace.Balls.ChildAdded:Connect(function()
    task.wait(0.12)
    Parried = false
end)

RunService.PreSimulation:Connect(function()
    if not AutoParryEnabled then return end

    local ball = GetRealBall()
    if not ball then return end

    local character = Player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end

    local hrp = character.HumanoidRootPart
    local distance = (hrp.Position - ball.Position).Magnitude

    local velocity = ball:FindFirstChild("zoomies") and ball.zoomies.VectorVelocity.Magnitude or ball.Velocity.Magnitude
    if velocity < 35 then return end

    local target = ball:GetAttribute("target")
    if target ~= Player.Name then 
        Parried = false 
        return 
    end

    local timeToImpact = distance / (velocity + 6)

    if not Parried and timeToImpact <= 0.50 then
        -- ⬇️ ICI : on simule l'appui sur la touche F (au lieu du clic souris)
        VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
        task.wait(0.012)
        VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)

        Parried = true

        task.delay(0.50, function()
            Parried = false
        end)
    end
end)
