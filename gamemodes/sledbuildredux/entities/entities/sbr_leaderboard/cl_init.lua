include("shared.lua")

local function drawRows(rows)
    draw.SimpleText("All-Time Fastest Sleds", "DermaLarge", 0, -130, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    for i, row in ipairs(rows or {}) do
        local text = string.format("%02d. %s - %s", i, row.name or "Unknown", SBR.FormatTime(row.time or 0))
        draw.SimpleText(text, "DermaDefaultBold", -135, -95 + (i - 1) * 22, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

function ENT:Draw()
    self:DrawModel()
    local pos = self:GetPos() + self:GetUp() * 2
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)
    cam.Start3D2D(pos, ang, 0.15)
        surface.SetDrawColor(10, 15, 25, 230)
        surface.DrawRect(-160, -150, 320, 300)
        drawRows(SBR_AllTimeRows or {})
    cam.End3D2D()
end
