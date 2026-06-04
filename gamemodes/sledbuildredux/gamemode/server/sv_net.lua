SBR.Net = SBR.Net or {}

util.AddNetworkString("SBR_RoundState")
util.AddNetworkString("SBR_RaceLeaderboard")
util.AddNetworkString("SBR_Challenge")
util.AddNetworkString("SBR_SledStats")
util.AddNetworkString("SBR_AllTimeLeaderboard")
util.AddNetworkString("SBR_Chat")

function SBR.Net.BroadcastRoundState()
    net.Start("SBR_RoundState")
    net.WriteUInt(SBR.Rounds.State or SBR.RoundState.BUILD, 3)
    net.WriteFloat(SBR.Rounds.StateEndsAt or 0)
    net.WriteUInt(SBR.Rounds.RoundNumber or 0, 16)
    net.Broadcast()
end

function SBR.Net.SendChat(message, color)
    net.Start("SBR_Chat")
    net.WriteColor(color or Color(120, 210, 255))
    net.WriteString(message)
    net.Broadcast()
end

function SBR.Net.BroadcastChallenge()
    net.Start("SBR_Challenge")
    net.WriteString(SBR.Challenges.Active or "none")
    net.Broadcast()
end

function SBR.Net.BroadcastRaceLeaderboard()
    local rows = SBR.Rounds.CurrentLeaderboard or {}
    net.Start("SBR_RaceLeaderboard")
    net.WriteUInt(math.min(#rows, 16), 5)
    for i = 1, math.min(#rows, 16) do
        net.WriteString(rows[i].name or "Unknown")
        net.WriteFloat(rows[i].time or 0)
        net.WriteFloat(rows[i].progress or 0)
        net.WriteBool(rows[i].finished or false)
    end
    net.Broadcast()
end

function SBR.Net.SendSledStats(ply, stats)
    net.Start("SBR_SledStats")
    net.WriteEntity(stats.root or NULL)
    net.WriteVector(stats.mins or vector_origin)
    net.WriteVector(stats.maxs or vector_origin)
    net.WriteFloat(stats.mass or 0)
    net.WriteUInt(stats.count or 0, 16)
    net.WriteBool(stats.valid or false)
    net.WriteString(stats.message or "")
    net.Send(ply)
end

function SBR.Net.BroadcastAllTimeLeaderboard()
    local rows = SBR.Leaderboards and SBR.Leaderboards.GetTop(10) or {}
    net.Start("SBR_AllTimeLeaderboard")
    net.WriteUInt(#rows, 4)
    for _, row in ipairs(rows) do
        net.WriteString(row.name or "Unknown")
        net.WriteFloat(row.time or 0)
    end
    net.Broadcast()
end

hook.Add("PlayerInitialSpawn", "SBR_SendAllTimeLeaderboard", function(ply)
    timer.Simple(2, function()
        if IsValid(ply) and SBR.Net.BroadcastAllTimeLeaderboard then
            SBR.Net.BroadcastAllTimeLeaderboard()
        end
    end)
end)
