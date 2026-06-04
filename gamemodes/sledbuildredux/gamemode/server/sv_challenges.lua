SBR.Challenges = SBR.Challenges or {}
SBR.Challenges.Active = "none"

function SBR.Challenges.Set(mode, ply)
    if IsValid(ply) and not ply:IsAdmin() then return false end
    if not SBR.ChallengeModes[mode] then return false end
    SBR.Challenges.Active = mode
    SetGlobalString("SBR_Challenge", mode)
    SBR.Net.BroadcastChallenge()
    SBR.Net.SendChat("Challenge mode set to " .. SBR.GetChallenge(mode).name .. ".")
    return true
end

function SBR.Challenges.Validate(stats)
    local mode = SBR.Challenges.Active or "none"
    if mode == "none" then return true, "" end
    if mode == "micro" then
        local size = stats.maxs - stats.mins
        local volume = math.abs(size.x * size.y * size.z)
        local maxVolume = GetConVar("sbr_micro_max_volume"):GetFloat()
        return volume <= maxVolume, string.format("AABB volume %.0f / %.0f", volume, maxVolume)
    elseif mode == "featherweight" then
        local maxMass = GetConVar("sbr_featherweight_max_mass"):GetFloat()
        return stats.mass <= maxMass, string.format("Mass %.0f / %.0f", stats.mass, maxMass)
    elseif mode == "heavyweight" then
        local minMass = GetConVar("sbr_heavyweight_min_mass"):GetFloat()
        return stats.mass >= minMass, string.format("Mass %.0f / %.0f minimum", stats.mass, minMass)
    elseif mode == "no_thrusters" then
        for _, ent in ipairs(stats.entities or {}) do
            if string.find(string.lower(ent:GetClass()), "thruster", 1, true) then
                return false, "Thrusters are disabled this round"
            end
        end
        return true, "No thrusters detected"
    elseif mode == "budget" then
        local maxEntities = GetConVar("sbr_budget_max_entities"):GetInt()
        return stats.count <= maxEntities, string.format("Entities %d / %d", stats.count, maxEntities)
    end
    return true, ""
end

concommand.Add("sbr_challenge", function(ply, _, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    SBR.Challenges.Set(args[1] or "none", ply)
end, function()
    local options = {}
    for id in pairs(SBR.ChallengeModes) do table.insert(options, "sbr_challenge " .. id) end
    return options
end, "Admin: set the active Sledbuild challenge mode.")
