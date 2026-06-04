SBR.Map = SBR.Map or {}

SBR.Map.GateTargetNames = {
    "sbr_gate",        -- SledBuild Remastered ports use this targetname on a brush gate.
    "sledbuild_gate",
    "sled_gate",
    "start_gate",
    "gate",
    "door"
}

SBR.Map.GateClasses = {
    func_brush = true,
    func_door = true,
    func_movelinear = true,
    prop_dynamic = true,
    prop_physics = true
}

SBR.Map.ZoneNames = {
    start = { "sbr_start_zone", "sledbuild_start", "sled_start", "start_zone", "build_start" },
    finish = { "sbr_finish_zone", "sledbuild_finish", "sled_finish", "finish_zone", "race_finish" }
}

function SBR.Map.Initialize()
    SBR.Map.Gates = {}
    SBR.Map.StartZones = {}
    SBR.Map.FinishZones = {}
end

local function addUnique(list, ent)
    if not IsValid(ent) then return end
    for _, existing in ipairs(list) do
        if existing == ent then return end
    end
    table.insert(list, ent)
end

function SBR.Map.CacheEntities()
    SBR.Map.Gates = {}
    SBR.Map.StartZones = {}
    SBR.Map.FinishZones = {}

    for _, targetName in ipairs(SBR.Map.GateTargetNames) do
        for _, ent in ipairs(ents.FindByName(targetName)) do
            addUnique(SBR.Map.Gates, ent)
        end
    end

    for _, ent in ipairs(ents.GetAll()) do
        local name = string.lower(ent:GetName() or "")
        local class = ent:GetClass()
        if SBR.Map.GateClasses[class] then
            for _, targetName in ipairs(SBR.Map.GateTargetNames) do
                if name == targetName or string.find(name, targetName, 1, true) then
                    addUnique(SBR.Map.Gates, ent)
                    break
                end
            end
        end
    end

    for _, zoneName in ipairs(SBR.Map.ZoneNames.start) do
        for _, ent in ipairs(ents.FindByName(zoneName)) do addUnique(SBR.Map.StartZones, ent) end
        for _, ent in ipairs(ents.FindByClass(zoneName)) do addUnique(SBR.Map.StartZones, ent) end
    end

    for _, zoneName in ipairs(SBR.Map.ZoneNames.finish) do
        for _, ent in ipairs(ents.FindByName(zoneName)) do addUnique(SBR.Map.FinishZones, ent) end
        for _, ent in ipairs(ents.FindByClass(zoneName)) do addUnique(SBR.Map.FinishZones, ent) end
    end
end

function SBR.Map.OpenGate(gate)
    if not IsValid(gate) then return end
    local class = gate:GetClass()
    if class == "func_brush" then
        gate:Fire("Disable", "", 0)
    elseif class == "func_door" or class == "func_movelinear" then
        gate:Fire("Open", "", 0)
    else
        gate:SetNoDraw(true)
        gate:SetNotSolid(true)
    end
    gate:SetPos(gate:GetPos() + Vector(0.001, 0.001, 0.001))
    timer.Simple(0, function()
        if IsValid(gate) then gate:SetPos(gate:GetPos() - Vector(0.001, 0.001, 0.001)) end
    end)
end

function SBR.Map.CloseGate(gate)
    if not IsValid(gate) then return end
    local class = gate:GetClass()
    if class == "func_brush" then
        gate:Fire("Enable", "", 0)
    elseif class == "func_door" or class == "func_movelinear" then
        gate:Fire("Close", "", 0)
    else
        gate:SetNoDraw(false)
        gate:SetNotSolid(false)
    end
end

function SBR.Map.OpenGates()
    for _, gate in ipairs(SBR.Map.Gates or {}) do SBR.Map.OpenGate(gate) end
end

function SBR.Map.CloseGates()
    for _, gate in ipairs(SBR.Map.Gates or {}) do SBR.Map.CloseGate(gate) end
end

function SBR.Map.GetLaunchTarget()
    if IsValid((SBR.Map.Gates or {})[1]) then
        return SBR.Map.Gates[1]:WorldSpaceCenter()
    end
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then return ply:GetPos() + ply:GetForward() * 2048 end
    end
    return vector_origin
end

function SBR.Map.PointInAnyZone(pos, zones)
    for _, zone in ipairs(zones or {}) do
        if IsValid(zone) then
            local localPos = zone:WorldToLocal(pos)
            local mins, maxs = zone:OBBMins(), zone:OBBMaxs()
            if localPos.x >= mins.x and localPos.x <= maxs.x and localPos.y >= mins.y and localPos.y <= maxs.y and localPos.z >= mins.z and localPos.z <= maxs.z then
                return true
            end
        end
    end
    return #zones == 0
end

function SBR.Map.GetTrackProgress(pos)
    local startPos = IsValid((SBR.Map.StartZones or {})[1]) and SBR.Map.StartZones[1]:WorldSpaceCenter() or pos
    local finishPos = IsValid((SBR.Map.FinishZones or {})[1]) and SBR.Map.FinishZones[1]:WorldSpaceCenter() or SBR.Map.GetLaunchTarget()
    local track = finishPos - startPos
    local lenSqr = track:LengthSqr()
    if lenSqr <= 1 then return 0 end
    return math.Clamp((pos - startPos):Dot(track) / lenSqr, 0, 1)
end
