AddCSLuaFile("shared.lua")
AddCSLuaFile("cl_init.lua")
include("shared.lua")

function ENT:Initialize()
    self:SetModel("models/hunter/plates/plate2x3.mdl")
    self:SetMaterial("models/debug/debugwhite")
    self:SetColor(Color(35, 45, 60))
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)
    self:SetBoardTitle("All-Time Fastest Sleds")
    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:EnableMotion(false) end
    timer.Simple(0, function()
        if IsValid(self) and SBR and SBR.Leaderboards then SBR.Leaderboards.RegisterBoard(self) end
    end)
end

function ENT:UpdateTransmitState()
    return TRANSMIT_ALWAYS
end
