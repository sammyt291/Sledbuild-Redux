ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Sledbuild All-Time Leaderboard"
ENT.Author = "Sledbuild Redux Contributors"
ENT.Category = "Sledbuild Redux"
ENT.Spawnable = true
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "BoardTitle")
end
