--[[
    Elevator Speed Mod v11
    - Elevators: 250 -> 1000 (4x faster) with button cooldown fix
    - Rail Trams: 500 -> 2500 (5x faster)
    - Containment Lift (vertical tram): 75 -> 600 (8x faster)
]]

local SPEED = 1000.0
local SPEED_MULTIPLIER = SPEED / 250.0 -- 4x
local TRAM_SPEED = 2500.0 -- Rail tram
local TRAM_SPEED_UNATTENDED = 3750.0 -- Rail tram unattended
local LIFT_SPEED = 600.0 -- Containment lift
local LIFT_SPEED_UNATTENDED = 600.0 -- Containment lift unattended
local MOD_NAME = "[ElevatorSpeedMod]"

local function log(msg)
    print(MOD_NAME .. " " .. msg .. "\n")
end

-- Set ElevatorSpeed on a single elevator
local function setElevatorSpeed(elevator)
    if not elevator or not elevator:IsValid() then return false end
    elevator.ElevatorSpeed = SPEED
    return true
end

-- Fix button cooldown on a single button to match new speed
local function fixButtonCooldown(btn)
    if not btn or not btn:IsValid() then return end
    local cooldown = btn.ButtonCooldown
    -- Scale the cooldown by inverse of speed multiplier
    -- Original: 7.5s cooldown at 250 speed -> 1.875s at 1000 speed
    local newCooldown = cooldown / SPEED_MULTIPLIER
    if newCooldown < 1.0 then newCooldown = 1.0 end
    btn.ButtonCooldown = newCooldown
end

-- Reset button cooldown timer so it becomes pressable immediately
local function resetButtonCooldown(btn)
    if not btn or not btn:IsValid() then return end
    btn.TimeOfLastButtonPress = -999.0
    -- Also make sure it's not disabled
    if btn.ButtonDisabled then
        btn.ButtonDisabled = false
        pcall(function() btn:OnRep_ButtonDisabled() end)
    end
end

-- Fix cooldowns on all buttons for an elevator
local function fixElevatorButtonCooldowns(elevator)
    if not elevator or not elevator:IsValid() then return end

    pcall(function()
        local topButtons = elevator.Buttons_Top
        if topButtons and topButtons:IsValid() then
            topButtons:ForEach(function(index, elem)
                local btn = elem:get()
                if btn and btn:IsValid() then
                    fixButtonCooldown(btn)
                end
            end)
        end
    end)

    pcall(function()
        local bottomButtons = elevator.Buttons_Bottom
        if bottomButtons and bottomButtons:IsValid() then
            bottomButtons:ForEach(function(index, elem)
                local btn = elem:get()
                if btn and btn:IsValid() then
                    fixButtonCooldown(btn)
                end
            end)
        end
    end)
end

-- Reset cooldown timers on all buttons for an elevator (makes them pressable now)
local function resetElevatorButtonCooldowns(elevator)
    if not elevator or not elevator:IsValid() then return end

    pcall(function()
        local topButtons = elevator.Buttons_Top
        if topButtons and topButtons:IsValid() then
            topButtons:ForEach(function(index, elem)
                local btn = elem:get()
                if btn and btn:IsValid() then
                    resetButtonCooldown(btn)
                end
            end)
        end
    end)

    pcall(function()
        local bottomButtons = elevator.Buttons_Bottom
        if bottomButtons and bottomButtons:IsValid() then
            bottomButtons:ForEach(function(index, elem)
                local btn = elem:get()
                if btn and btn:IsValid() then
                    resetButtonCooldown(btn)
                end
            end)
        end
    end)
end

-- Process all existing elevators (speed + button cooldowns)
local function processAllElevators()
    local elevators = FindAllOf("Elevator_ParentBP_C")
    if not elevators then return 0 end
    local count = 0
    for _, elevator in ipairs(elevators) do
        if elevator:IsValid() then
            setElevatorSpeed(elevator)
            fixElevatorButtonCooldowns(elevator)
            count = count + 1
        end
    end
    return count
end

-- ============================================================
-- CONTAINMENT LIFT (vertical tram)
-- ============================================================

local function setLiftSpeed(tram)
    if not tram or not tram:IsValid() then return false end
    tram.TramSpeed = LIFT_SPEED
    tram.TramSpeedUnattended = LIFT_SPEED_UNATTENDED
    return true
end

local function processAllLifts()
    local lifts = FindAllOf("Tram_ContainmentLift_C")
    if not lifts then return 0 end
    local count = 0
    for _, lift in ipairs(lifts) do
        if lift:IsValid() then
            setLiftSpeed(lift)
            count = count + 1
        end
    end
    return count
end

-- Hook new containment lift objects
NotifyOnNewObject("/Game/Blueprints/Tram/Tram_ContainmentLift.Tram_ContainmentLift_C", function(lift)
    pcall(function()
        if lift and lift:IsValid() then
            setLiftSpeed(lift)
            log("New containment lift spawned, speed set to " .. LIFT_SPEED)
        end
    end)
end)

-- ============================================================
-- RAIL TRAMS (horizontal trams on tracks)
-- ============================================================

local function setTramSpeed(tram)
    if not tram or not tram:IsValid() then return false end
    tram.TramSpeed = TRAM_SPEED
    tram.TramSpeedUnattended = TRAM_SPEED_UNATTENDED
    return true
end

-- Process all trams (parent class covers Tram_Default etc, but NOT containment lifts
-- since we override those separately)
local function processAllTrams()
    local trams = FindAllOf("Tram_ParentBP_C")
    if not trams then return 0 end
    local count = 0
    for _, tram in ipairs(trams) do
        if tram:IsValid() then
            -- Check if this is a containment lift (skip - handled separately)
            local isLift = false
            pcall(function()
                local name = tram:GetFullName()
                if string.find(name, "ContainmentLift") then
                    isLift = true
                end
            end)
            if not isLift then
                setTramSpeed(tram)
                count = count + 1
            end
        end
    end
    return count
end

-- Hook new tram objects (parent class catches all tram types)
NotifyOnNewObject("/Game/Blueprints/Tram/Tram_ParentBP.Tram_ParentBP_C", function(tram)
    pcall(function()
        if tram and tram:IsValid() then
            local name = tram:GetFullName()
            if not string.find(name, "ContainmentLift") then
                setTramSpeed(tram)
                log("New rail tram spawned, speed set to " .. TRAM_SPEED)
            end
        end
    end)
end)

-- ============================================================
-- SHARED HOOKS
-- ============================================================

-- Hook new elevator objects
NotifyOnNewObject("/Game/Blueprints/Elevators/Elevator_ParentBP.Elevator_ParentBP_C", function(elevator)
    pcall(function()
        if elevator and elevator:IsValid() then
            setElevatorSpeed(elevator)
            log("New elevator spawned, speed set to " .. SPEED)
        end
    end)
end)

-- Set speed + fix cooldowns when player loads in
RegisterHook("/Script/Engine.PlayerController:ClientRestart", function()
    ExecuteWithDelay(3000, function()
        local elevCount = processAllElevators()
        local tramCount = processAllTrams()
        local liftCount = processAllLifts()
        log("Player loaded - " .. elevCount .. " elevators, " .. tramCount .. " trams, " .. liftCount .. " lifts")
    end)
end)

-- Hook TryPressTopButton - ensure speed is set before blueprint processes
pcall(function()
    RegisterHook("/Game/Blueprints/Elevators/Elevator_ParentBP.Elevator_ParentBP_C:TryPressTopButton", function(Context)
        pcall(function()
            local elevator = Context:get()
            if elevator:IsValid() then
                setElevatorSpeed(elevator)
            end
        end)
    end)
    log("Hooked TryPressTopButton")
end)

-- Hook TryPressBottomButton
pcall(function()
    RegisterHook("/Game/Blueprints/Elevators/Elevator_ParentBP.Elevator_ParentBP_C:TryPressBottomButton", function(Context)
        pcall(function()
            local elevator = Context:get()
            if elevator:IsValid() then
                setElevatorSpeed(elevator)
            end
        end)
    end)
    log("Hooked TryPressBottomButton")
end)

-- Track previous elevator positions to detect when movement stops
local prevPositions = {}

-- Position-based movement detection + button cooldown reset
LoopAsync(300, function()
    pcall(function()
        local elevators = FindAllOf("Elevator_ParentBP_C")
        if not elevators then return end

        for _, elevator in ipairs(elevators) do
            if elevator:IsValid() then
                -- Ensure speed stays set
                if elevator.ElevatorSpeed ~= SPEED then
                    elevator.ElevatorSpeed = SPEED
                    fixElevatorButtonCooldowns(elevator)
                end

                local addr = elevator:GetAddress()
                local key = tostring(addr)

                local currentZ = nil
                pcall(function()
                    local pos = elevator.ElevatorServerRelativePosition
                    currentZ = pos.Z
                end)

                if currentZ then
                    local prev = prevPositions[key]
                    if prev then
                        local wasMoving = prev.moving
                        local isMoving = math.abs(currentZ - prev.z) > 0.1

                        if wasMoving and not isMoving then
                            -- Elevator just stopped - reset all button cooldowns
                            resetElevatorButtonCooldowns(elevator)
                            log("Elevator arrived at Z=" .. string.format("%.1f", currentZ) .. " - reset button cooldowns")
                        end

                        prev.z = currentZ
                        prev.moving = isMoving
                    else
                        prevPositions[key] = { z = currentZ, moving = false }
                    end
                end
            end
        end
    end)

    -- Enforce rail tram speed (all Tram_ParentBP_C except containment lifts)
    pcall(function()
        local trams = FindAllOf("Tram_ParentBP_C")
        if not trams then return end
        for _, tram in ipairs(trams) do
            if tram:IsValid() and tram.TramSpeed ~= TRAM_SPEED and tram.TramSpeed ~= LIFT_SPEED then
                local isLift = false
                pcall(function()
                    if string.find(tram:GetFullName(), "ContainmentLift") then isLift = true end
                end)
                if not isLift then
                    setTramSpeed(tram)
                end
            end
        end
    end)

    -- Enforce containment lift speed (overrides after tram pass)
    pcall(function()
        local lifts = FindAllOf("Tram_ContainmentLift_C")
        if not lifts then return end
        for _, lift in ipairs(lifts) do
            if lift:IsValid() then
                if lift.TramSpeed ~= LIFT_SPEED then
                    setLiftSpeed(lift)
                end
            end
        end
    end)

    return false
end)

log("Loaded v11 - elevators=" .. SPEED .. " | trams=" .. TRAM_SPEED .. " | lift=" .. LIFT_SPEED)
