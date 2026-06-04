SBR.Votes = SBR.Votes or {}
SBR.Votes.Active = nil

local function votePassCount()
    return math.ceil(#player.GetAll() * GetConVar("sbr_skip_vote_threshold"):GetFloat())
end

function SBR.Votes.StartSkip(ply)
    if GetConVar("sbr_skip_vote_enabled"):GetBool() == false and IsValid(ply) and not ply:IsAdmin() then
        ply:ChatPrint("Skip voting is disabled.")
        return
    end
    if SBR.Votes.Active and SBR.Votes.Active.endsAt > CurTime() then
        ply:ChatPrint("A skip vote is already running. Type !skip to vote yes.")
        return
    end
    SBR.Votes.Active = { yes = {}, endsAt = CurTime() + 30 }
    SBR.Net.SendChat((IsValid(ply) and ply:Nick() or "Console") .. " started a vote to skip the current round. Type !skip to vote yes.")
    SBR.Votes.CastSkip(ply)
    timer.Simple(30, function()
        if SBR.Votes.Active and SBR.Votes.Active.endsAt <= CurTime() then
            SBR.Net.SendChat("Skip vote failed.")
            SBR.Votes.Active = nil
        end
    end)
end

function SBR.Votes.CastSkip(ply)
    if not IsValid(ply) then return end
    if not SBR.Votes.Active then SBR.Votes.StartSkip(ply) return end
    SBR.Votes.Active.yes[ply:SteamID64() or ply:SteamID()] = true
    local yes = table.Count(SBR.Votes.Active.yes)
    local needed = votePassCount()
    SBR.Net.SendChat(string.format("Skip vote: %d/%d yes votes.", yes, needed))
    if yes >= needed then
        SBR.Net.SendChat("Skip vote passed.")
        SBR.Votes.Active = nil
        SBR.Rounds.EndRace()
    end
end

concommand.Add("sbr_skip", function(ply)
    SBR.Votes.CastSkip(ply)
end, nil, "Start or vote yes on skipping the current Sledbuild round.")

hook.Add("PlayerSay", "SBR_SkipVoteChat", function(ply, text)
    text = string.lower(string.Trim(text or ""))
    if text == "!skip" or text == "/skip" then
        SBR.Votes.CastSkip(ply)
        return ""
    end
end)
