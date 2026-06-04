SBR.Rounds = SBR.Rounds or {}
SBR.Rounds.State = SBR.RoundState.BUILD
SBR.Rounds.RoundNumber = 0
SBR.Rounds.Racers = {}
SBR.Rounds.CurrentLeaderboard = {}

function SBR.Rounds.Initialize()
    timer.Create("SBR_RoundThink", 0.25, 0, SBR.Rounds.Think)
    SetGlobalInt("SBR_RoundState", SBR.Rounds.State)
end

function SBR.Rounds.SetState(state, duration)
    SBR.Rounds.State = state
    SBR.Rounds.StateEndsAt = duration and (CurTime() + duration) or 0
    SetGlobalInt("SBR_RoundState", state)
    SetGlobalFloat("SBR_StateEndsAt", SBR.Rounds.StateEndsAt)
    SBR.Net.BroadcastRoundState()
end

function SBR.Rounds.BeginCountdown()
    if SBR.Rounds.State ~= SBR.RoundState.BUILD then return end
    local racers = SBR.Sleds.GetSeatedRacersInStart()
    if table.Count(racers) < 1 then return end
    SBR.Rounds.Racers = racers
    SBR.Map.CloseGates()
    SBR.Rounds.SetState(SBR.RoundState.COUNTDOWN, GetConVar("sbr_countdown_time"):GetFloat())
    SBR.Net.SendChat("Sledbuild countdown started!")
end

function SBR.Rounds.StartRace()
    SBR.Rounds.RoundNumber = SBR.Rounds.RoundNumber + 1
    SBR.Rounds.CurrentLeaderboard = {}
    SBR.Map.OpenGates()
    local validRacers = {}
    for ply, stats in pairs(SBR.Rounds.Racers or {}) do
        if IsValid(ply) and IsValid(stats.root) then
            local valid, message = SBR.Challenges.Validate(stats)
            stats.valid = valid
            stats.message = message
            SBR.Net.SendSledStats(ply, stats)
            if valid then
                validRacers[ply] = stats
                stats.startedAt = CurTime()
                SBR.Sleds.Launch(stats)
            else
                ply:ChatPrint("Sled failed challenge validation: " .. message)
            end
        end
    end
    SBR.Rounds.Racers = validRacers
    SBR.Rounds.SetState(SBR.RoundState.RACING, GetConVar("sbr_race_time"):GetFloat())
    timer.Simple(GetConVar("sbr_gate_reclose_delay"):GetFloat(), function()
        if SBR.Rounds.State == SBR.RoundState.RACING then SBR.Map.CloseGates() end
    end)
end

function SBR.Rounds.FinishPlayer(ply)
    local stats = SBR.Rounds.Racers[ply]
    if not stats or stats.finished then return end
    stats.finished = true
    stats.finishedAt = CurTime()
    local elapsed = stats.finishedAt - (stats.startedAt or stats.finishedAt)
    SBR.Leaderboards.RecordTime(ply, elapsed)
    SBR.Net.SendChat(ply:Nick() .. " finished in " .. SBR.FormatTime(elapsed) .. "!")
end

function SBR.Rounds.EndRace()
    SBR.Map.CloseGates()
    SBR.Rounds.Racers = {}
    SBR.Rounds.CurrentLeaderboard = {}
    SBR.Rounds.SetState(SBR.RoundState.BUILD, nil)
    SBR.Net.SendChat("Race ended. Build phase resumed.")
end

function SBR.Rounds.UpdateLeaderboard()
    local rows = {}
    for ply, stats in pairs(SBR.Rounds.Racers or {}) do
        if IsValid(ply) and IsValid(stats.root) then
            local progress = SBR.Map.GetTrackProgress(stats.root:WorldSpaceCenter())
            if progress >= 0.995 then SBR.Rounds.FinishPlayer(ply) end
            table.insert(rows, {
                name = ply:Nick(),
                time = stats.finishedAt and (stats.finishedAt - (stats.startedAt or stats.finishedAt)) or (CurTime() - (stats.startedAt or CurTime())),
                progress = progress,
                finished = stats.finished or false
            })
        end
    end
    table.sort(rows, function(a, b)
        if a.finished ~= b.finished then return a.finished end
        if a.finished then return a.time < b.time end
        return a.progress > b.progress
    end)
    SBR.Rounds.CurrentLeaderboard = rows
    SBR.Net.BroadcastRaceLeaderboard()
end

function SBR.Rounds.Think()
    if SBR.Rounds.State == SBR.RoundState.BUILD then
        if table.Count(SBR.Sleds.GetSeatedRacersInStart()) >= 1 then
            SBR.Rounds.BeginCountdown()
        end
    elseif SBR.Rounds.State == SBR.RoundState.COUNTDOWN then
        if CurTime() >= (SBR.Rounds.StateEndsAt or 0) then
            SBR.Rounds.StartRace()
        end
    elseif SBR.Rounds.State == SBR.RoundState.RACING then
        SBR.Rounds.UpdateLeaderboard()
        if CurTime() >= (SBR.Rounds.StateEndsAt or 0) or table.Count(SBR.Rounds.Racers) == 0 then
            SBR.Rounds.EndRace()
        end
    end
end

hook.Add("PlayerLeaveVehicle", "SBR_RecheckCountdown", function()
    if SBR.Rounds.State == SBR.RoundState.COUNTDOWN and table.Count(SBR.Sleds.GetSeatedRacersInStart()) < 1 then
        SBR.Rounds.SetState(SBR.RoundState.BUILD, nil)
        SBR.Net.SendChat("Countdown cancelled; no racers remain in the start area.")
    end
end)
