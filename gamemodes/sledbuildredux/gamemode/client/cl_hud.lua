SBR.Client = SBR.Client or {}
SBR.Client.UnitMode = CreateClientConVar("sbr_ui_units", "metric", true, false, "Sledbuild Redux UI units.")
SBR.Client.RoundState = SBR.RoundState.BUILD
SBR.Client.StateEndsAt = 0
SBR.Client.RaceRows = {}
SBR_AllTimeRows = SBR_AllTimeRows or {}

net.Receive("SBR_RoundState", function()
    SBR.Client.RoundState = net.ReadUInt(3)
    SBR.Client.StateEndsAt = net.ReadFloat()
    SBR.Client.RoundNumber = net.ReadUInt(16)
end)

net.Receive("SBR_RaceLeaderboard", function()
    local rows = {}
    for i = 1, net.ReadUInt(5) do
        rows[i] = { name = net.ReadString(), time = net.ReadFloat(), progress = net.ReadFloat(), finished = net.ReadBool() }
    end
    SBR.Client.RaceRows = rows
end)

net.Receive("SBR_AllTimeLeaderboard", function()
    local rows = {}
    for i = 1, net.ReadUInt(4) do
        rows[i] = { name = net.ReadString(), time = net.ReadFloat() }
    end
    SBR_AllTimeRows = rows
end)

net.Receive("SBR_Chat", function()
    local color = net.ReadColor()
    local message = net.ReadString()
    chat.AddText(color, "[Sledbuild] ", color_white, message)
end)

local function localSpeed()
    local ply = LocalPlayer()
    if not IsValid(ply) then return 0 end
    local ent = ply:InVehicle() and ply:GetVehicle() or ply
    return ent:GetVelocity():Length()
end

local function drawSpeedometer(x, y)
    local units = SBR.GetUnitMode(SBR.Client.UnitMode:GetString())
    local speed = localSpeed() * units.speedScale
    local radius = 72
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawCircle(x, y, radius, Color(0, 0, 0, 180))
    draw.NoTexture()
    surface.SetDrawColor(20, 25, 35, 220)
    surface.DrawPoly({ {x=x, y=y-radius}, {x=x+radius, y=y}, {x=x, y=y+radius}, {x=x-radius, y=y} })
    for i = 0, 10 do
        local a = math.rad(225 - i * 27)
        local sx, sy = x + math.cos(a) * (radius - 12), y - math.sin(a) * (radius - 12)
        draw.SimpleText(tostring(i * 20), "DermaDefault", sx, sy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    local needle = math.rad(225 - math.Clamp(speed / 200, 0, 1) * 270)
    surface.SetDrawColor(255, 70, 70, 255)
    surface.DrawLine(x, y, x + math.cos(needle) * (radius - 18), y - math.sin(needle) * (radius - 18))
    draw.SimpleText(string.format("%3.0f", speed), "DermaLarge", x, y + 18, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText(units.speed, "DermaDefaultBold", x, y + 42, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawProgress()
    local rows = SBR.Client.RaceRows or {}
    local x, y, w, h = 24, 24, 280, 18
    surface.SetDrawColor(0, 0, 0, 160)
    surface.DrawRect(x, y, w, h)
    local best = rows[1] and rows[1].progress or 0
    surface.SetDrawColor(80, 180, 255, 230)
    surface.DrawRect(x, y, w * best, h)
    draw.SimpleText(string.format("Track progress %.0f%%", best * 100), "DermaDefaultBold", x + w / 2, y + h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawCountdown()
    if SBR.Client.RoundState ~= SBR.RoundState.COUNTDOWN then return end
    local remaining = math.max(0, math.ceil((SBR.Client.StateEndsAt or 0) - CurTime()))
    draw.SimpleText("Race starts in " .. remaining, "Trebuchet24", ScrW() / 2, 54, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    if LocalPlayer():InVehicle() then
        draw.SimpleText(tostring(remaining), "DermaLarge", ScrW() / 2, ScrH() / 2 - 90, Color(255, 230, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

local function drawRaceLeaderboard()
    if SBR.Client.RoundState ~= SBR.RoundState.RACING then return end
    local x, y = ScrW() - 310, 80
    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(x, y, 286, 26 + #SBR.Client.RaceRows * 22)
    draw.SimpleText("Current Race", "DermaDefaultBold", x + 143, y + 14, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    for i, row in ipairs(SBR.Client.RaceRows) do
        local text = row.finished and string.format("%d. %s %s", i, row.name, SBR.FormatTime(row.time)) or string.format("%d. %s %.0f%%", i, row.name, row.progress * 100)
        draw.SimpleText(text, "DermaDefault", x + 10, y + 24 + i * 22, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

hook.Add("HUDPaint", "SBR_HUD", function()
    drawProgress()
    drawSpeedometer(110, ScrH() - 115)
    drawCountdown()
    drawRaceLeaderboard()
end)
