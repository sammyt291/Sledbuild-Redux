SBR.Config = SBR.Config or {}

function SBR.Config.Initialize()
    CreateConVar("sbr_countdown_time", "10", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Countdown seconds before launching seated sleds.", 3, 60)
    CreateConVar("sbr_build_time", "180", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Seconds before an automatic race starts when racers are queued.", 30, 900)
    CreateConVar("sbr_race_time", "180", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Maximum race duration in seconds.", 30, 900)
    CreateConVar("sbr_launch_force", "220000", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Normalized impulse force applied to each launched sled.", 10000, 1000000)
    CreateConVar("sbr_gate_reclose_delay", "1.5", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Seconds after launch before restoring the start gate.", 0, 10)
    CreateConVar("sbr_skip_vote_enabled", "1", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Allow players to vote to skip the current round.", 0, 1)
    CreateConVar("sbr_skip_vote_threshold", "0.60", FCVAR_ARCHIVE + FCVAR_NOTIFY, "Fraction of players required to pass a skip vote.", 0.05, 1)
    CreateConVar("sbr_micro_max_volume", tostring(SBR.ChallengeModes.micro.maxVolume), FCVAR_ARCHIVE + FCVAR_NOTIFY, "Maximum current AABB volume for Micro-Sleds.", 10000, 20000000)
    CreateConVar("sbr_featherweight_max_mass", tostring(SBR.ChallengeModes.featherweight.maxMass), FCVAR_ARCHIVE + FCVAR_NOTIFY, "Maximum sled mass for Featherweight rounds.", 1, 100000)
    CreateConVar("sbr_heavyweight_min_mass", tostring(SBR.ChallengeModes.heavyweight.minMass), FCVAR_ARCHIVE + FCVAR_NOTIFY, "Minimum sled mass for Heavyweight rounds.", 1, 100000)
    CreateConVar("sbr_budget_max_entities", tostring(SBR.ChallengeModes.budget.maxEntities), FCVAR_ARCHIVE + FCVAR_NOTIFY, "Maximum constrained entity count for Budget Build rounds.", 1, 200)
end
