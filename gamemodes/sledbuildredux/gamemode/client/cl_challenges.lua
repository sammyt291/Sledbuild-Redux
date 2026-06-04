SBR.Client = SBR.Client or {}
SBR.Client.Challenge = "none"
SBR.Client.SledStats = nil

net.Receive("SBR_Challenge", function()
    SBR.Client.Challenge = net.ReadString()
end)

net.Receive("SBR_SledStats", function()
    SBR.Client.SledStats = {
        root = net.ReadEntity(),
        mins = net.ReadVector(),
        maxs = net.ReadVector(),
        mass = net.ReadFloat(),
        count = net.ReadUInt(16),
        valid = net.ReadBool(),
        message = net.ReadString(),
        expires = CurTime() + 8
    }
end)

local function drawAABB(mins, maxs, color)
    render.DrawWireframeBox(vector_origin, angle_zero, mins, maxs, color, true)
end

hook.Add("PostDrawTranslucentRenderables", "SBR_ChallengeOverlays", function()
    local stats = SBR.Client.SledStats
    if not stats or stats.expires < CurTime() then return end
    if SBR.Client.Challenge == "micro" then
        local color = stats.valid and Color(80, 255, 80) or Color(255, 60, 60)
        render.SetColorMaterial()
        drawAABB(stats.mins, stats.maxs, color)
        local size = stats.maxs - stats.mins
        local center = (stats.mins + stats.maxs) / 2
        local volume = math.max(math.abs(size.x * size.y * size.z), 1)
        local targetVolume = GetConVar("sbr_micro_max_volume") and GetConVar("sbr_micro_max_volume"):GetFloat() or 1400000
        local scale = math.pow(targetVolume / volume, 1 / 3)
        drawAABB(center - size * scale / 2, center + size * scale / 2, Color(255, 255, 255))
    elseif SBR.Client.Challenge == "featherweight" or SBR.Client.Challenge == "heavyweight" then
        local pos = stats.maxs + Vector(0, 0, 28)
        local ang = EyeAngles()
        ang:RotateAroundAxis(ang:Right(), 90)
        ang:RotateAroundAxis(ang:Up(), -90)
        cam.Start3D2D(pos, ang, 0.2)
            draw.SimpleText(stats.message, "DermaLarge", 0, 0, stats.valid and Color(120, 255, 120) or Color(255, 80, 80), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end)
