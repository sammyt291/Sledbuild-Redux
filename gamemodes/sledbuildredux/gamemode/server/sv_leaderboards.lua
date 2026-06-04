SBR.Leaderboards = SBR.Leaderboards or {}
SBR.Leaderboards.Data = { times = {}, boards = {} }

local function dataDir()
    return "sledbuildredux"
end

local function dataPath()
    return dataDir() .. "/" .. game.GetMap() .. ".json"
end

function SBR.Leaderboards.Initialize()
    if not file.Exists(dataDir(), "DATA") then file.CreateDir(dataDir()) end
    SBR.Leaderboards.Load()
end

function SBR.Leaderboards.Load()
    if file.Exists(dataPath(), "DATA") then
        SBR.Leaderboards.Data = util.JSONToTable(file.Read(dataPath(), "DATA") or "") or { times = {}, boards = {} }
    end
    SBR.Leaderboards.Data.times = SBR.Leaderboards.Data.times or {}
    SBR.Leaderboards.Data.boards = SBR.Leaderboards.Data.boards or {}
end

function SBR.Leaderboards.Save()
    file.Write(dataPath(), util.TableToJSON(SBR.Leaderboards.Data, true))
end

function SBR.Leaderboards.RecordTime(ply, elapsed)
    local row = {
        name = IsValid(ply) and ply:Nick() or "Unknown",
        steamid = IsValid(ply) and (ply:SteamID64() or ply:SteamID()) or "",
        time = elapsed,
        date = os.time()
    }
    table.insert(SBR.Leaderboards.Data.times, row)
    table.sort(SBR.Leaderboards.Data.times, function(a, b) return (a.time or math.huge) < (b.time or math.huge) end)
    while #SBR.Leaderboards.Data.times > 25 do table.remove(SBR.Leaderboards.Data.times) end
    SBR.Leaderboards.Save()
    if SBR.Net and SBR.Net.BroadcastAllTimeLeaderboard then SBR.Net.BroadcastAllTimeLeaderboard() end
end

function SBR.Leaderboards.GetTop(limit)
    local rows = {}
    for i = 1, math.min(limit or 10, #(SBR.Leaderboards.Data.times or {})) do
        rows[i] = SBR.Leaderboards.Data.times[i]
    end
    return rows
end

function SBR.Leaderboards.RegisterBoard(ent)
    if not IsValid(ent) then return end
    local id = ent.SBRBoardID or tostring(util.CRC(tostring(ent:GetPos()) .. tostring(ent:GetAngles())))
    ent.SBRBoardID = id
    SBR.Leaderboards.Data.boards[id] = {
        pos = { ent:GetPos().x, ent:GetPos().y, ent:GetPos().z },
        ang = { ent:GetAngles().p, ent:GetAngles().y, ent:GetAngles().r }
    }
    SBR.Leaderboards.Save()
end

function SBR.Leaderboards.UnregisterBoard(ent)
    if not IsValid(ent) or not ent.SBRBoardID then return end
    SBR.Leaderboards.Data.boards[ent.SBRBoardID] = nil
    SBR.Leaderboards.Save()
end

function SBR.Leaderboards.SpawnPersistedBoards()
    for id, info in pairs(SBR.Leaderboards.Data.boards or {}) do
        local exists = false
        for _, ent in ipairs(ents.FindByClass("sbr_leaderboard")) do
            if ent.SBRBoardID == id then exists = true break end
        end
        if not exists and istable(info.pos) and istable(info.ang) then
            local board = ents.Create("sbr_leaderboard")
            if IsValid(board) then
                board.SBRBoardID = id
                board:SetPos(Vector(info.pos[1], info.pos[2], info.pos[3]))
                board:SetAngles(Angle(info.ang[1], info.ang[2], info.ang[3]))
                board:Spawn()
            end
        end
    end
end
