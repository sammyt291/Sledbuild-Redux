SBR.Sleds = SBR.Sleds or {}

local function getRootFromPlayer(ply)
    if not IsValid(ply) or not ply:InVehicle() then return nil end
    local vehicle = ply:GetVehicle()
    if not IsValid(vehicle) then return nil end
    return vehicle
end

function SBR.Sleds.GetEntities(root)
    if not IsValid(root) then return {} end
    local found = { root }
    local seen = { [root] = true }
    local queue = { root }

    while #queue > 0 do
        local ent = table.remove(queue, 1)
        local constrained = constraint.GetAllConstrainedEntities(ent) or {}
        for candidate in pairs(constrained) do
            if IsValid(candidate) and not seen[candidate] then
                seen[candidate] = true
                table.insert(queue, candidate)
            end
        end
    end

    local result = {}
    for ent in pairs(seen) do
        if IsValid(ent) then table.insert(result, ent) end
    end
    return result
end

function SBR.Sleds.GetStats(root)
    local entities = SBR.Sleds.GetEntities(root)
    local mins, maxs
    local mass = 0
    for _, ent in ipairs(entities) do
        local entMins, entMaxs = ent:WorldSpaceAABB()
        mins = mins and Vector(math.min(mins.x, entMins.x), math.min(mins.y, entMins.y), math.min(mins.z, entMins.z)) or entMins
        maxs = maxs and Vector(math.max(maxs.x, entMaxs.x), math.max(maxs.y, entMaxs.y), math.max(maxs.z, entMaxs.z)) or entMaxs
        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then mass = mass + phys:GetMass() end
    end
    mins = mins or vector_origin
    maxs = maxs or vector_origin
    return { root = root, entities = entities, mins = mins, maxs = maxs, mass = mass, count = #entities }
end

function SBR.Sleds.GetSeatedRacersInStart()
    local racers = {}
    for _, ply in ipairs(player.GetAll()) do
        local root = getRootFromPlayer(ply)
        if IsValid(root) and SBR.Map.PointInAnyZone(root:WorldSpaceCenter(), SBR.Map.StartZones) then
            racers[ply] = SBR.Sleds.GetStats(root)
        end
    end
    return racers
end

function SBR.Sleds.Launch(stats)
    if not stats or not IsValid(stats.root) then return end
    local target = SBR.Map.GetLaunchTarget()
    local direction = (target - stats.root:WorldSpaceCenter())
    if direction:LengthSqr() <= 1 then direction = stats.root:GetForward() end
    direction:Normalize()

    local force = GetConVar("sbr_launch_force"):GetFloat()
    for _, ent in ipairs(stats.entities or {}) do
        local phys = IsValid(ent) and ent:GetPhysicsObject() or nil
        if IsValid(phys) then
            phys:Wake()
            phys:ApplyForceCenter(direction * force * math.max(phys:GetMass(), 1))
        end
    end
end
