GM.Name = "Sledbuild Redux"
GM.Author = "Sledbuild Redux Contributors"
GM.Email = ""
GM.Website = ""

DeriveGamemode("sandbox")
DEFINE_BASECLASS("gamemode_sandbox")

SBR = SBR or {}
SBR.Version = "0.1.0"

SBR.RoundState = {
    BUILD = 0,
    COUNTDOWN = 1,
    RACING = 2,
    POST = 3
}

SBR.UnitModes = {
    metric = { label = "Metric", speed = "km/h", distance = "m", speedScale = 0.06858, distanceScale = 0.01905 },
    imperial = { label = "Imperial", speed = "mph", distance = "ft", speedScale = 0.04261, distanceScale = 0.0625 },
    source = { label = "Source", speed = "uu/s", distance = "uu", speedScale = 1, distanceScale = 1 }
}

SBR.ChallengeModes = {
    none = {
        name = "Standard",
        description = "Classic Sledbuild rules. Build anything that survives the track."
    },
    micro = {
        name = "Micro-Sleds",
        description = "Contraptions must fit inside a capped bounding-box volume.",
        maxVolume = 1400000
    },
    featherweight = {
        name = "Featherweight",
        description = "Keep total contraption mass under the target weight.",
        maxMass = 850
    },
    heavyweight = {
        name = "Heavyweight",
        description = "Every sled must meet a minimum total mass before launch.",
        minMass = 2200
    },
    no_thrusters = {
        name = "No Thrusters",
        description = "Thruster entities are disallowed for the round."
    },
    budget = {
        name = "Budget Build",
        description = "Limits each sled to a small number of constrained entities.",
        maxEntities = 12
    }
}

function SBR.FormatTime(seconds)
    seconds = tonumber(seconds) or 0
    local minutes = math.floor(seconds / 60)
    local remain = seconds - (minutes * 60)
    return string.format("%02d:%05.2f", minutes, remain)
end

function SBR.GetChallenge(id)
    return SBR.ChallengeModes[id or "none"] or SBR.ChallengeModes.none
end

function SBR.GetUnitMode(id)
    return SBR.UnitModes[id or "metric"] or SBR.UnitModes.metric
end
