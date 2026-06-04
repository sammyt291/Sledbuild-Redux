# Sledbuild Redux

Sledbuild Redux is a Garry's Mod gamemode scaffold for remaking the classic Sledbuild loop: build a contraption in the start area, sit down, wait for the countdown, and get launched through the start gate onto the track.

## Repository layout

This repository is structured as a Garry's Mod addon/gamemode:

```text
addon.json
README.md
gamemodes/
  sledbuildredux/
    sledbuildredux.txt
    gamemode/
      shared.lua
      init.lua
      cl_init.lua
      server/
      client/
    entities/
      entities/
        sbr_leaderboard/
```

Install by placing the repository in `garrysmod/addons/Sledbuild-Redux` and selecting **Sledbuild Redux** as the active gamemode.

## Implemented features

### Core race loop

- Sandbox-derived gamemode so players retain prop spawning, tools, and construction workflows.
- Race starts when at least one player is seated in a sled/vehicle inside the detected start area.
- Countdown state is networked to clients:
  - small top-center countdown for everyone;
  - large central countdown for players currently seated in a vehicle.
- Gates are forced closed during countdown, briefly opened for launch, restored after launch, and closed when a race ends.
- When the countdown reaches zero, valid sleds receive a normalized launch impulse toward the detected gate position so the same impulse policy is applied to every sled.
- The current race leaderboard is broadcast while a race is running and ranks racers by finish time first, then track progress.

### Existing map support

- The gamemode scans common Sledbuild map targetnames and classes at map load.
- SledBuild Remastered map ports use the `sbr_gate` targetname; Sledbuild Redux treats that as the primary gate name.
- Gate handling supports brush gates (`func_brush`) through `Enable`/`Disable`, moving doors (`func_door`/`func_movelinear`) through `Open`/`Close`, and fallback prop-style gates through solidity/visibility toggles.
- Start and finish zones are detected by common names/classes such as `sbr_start_zone`, `sbr_finish_zone`, `sled_start`, and `sled_finish`.

### HUD and UI

- HUD track progress bar.
- Analogue speedometer.
- Context/spawnmenu option to choose HUD units:
  - Metric: km/h and meters;
  - Imperial: mph and feet;
  - Source units: uu/s and uu.

### Challenge mode rounds

Admins can run `sbr_challenge <mode>` to set the active challenge mode.

Included modes:

- `none` — classic Sledbuild rules.
- `micro` — Micro-Sleds mode validates total sled AABB volume. The client overlay draws:
  - current sled AABB in green when valid;
  - current sled AABB in red when too large;
  - target max AABB in white, scaled using the current sled ratio.
- `featherweight` — caps total contraption mass and shows the current/target weight as 3D2D text.
- `heavyweight` — requires a minimum total contraption mass and shows the current/target weight as 3D2D text.
- `no_thrusters` — rejects sleds containing thruster-class entities.
- `budget` — caps the constrained entity count for each sled.

### Skip votes

- Players can start or join a skip vote with `!skip`, `/skip`, or `sbr_skip`.
- Admins can configure:
  - `sbr_skip_vote_enabled` — enable/disable player skip votes;
  - `sbr_skip_vote_threshold` — required fraction of online players.
- Admins can still force challenge/admin flow with server console commands even when player voting is disabled.

### All-time leaderboard SENT

- Spawnable SENT: **Sledbuild All-Time Leaderboard** (`sbr_leaderboard`).
- Displays the all-time fastest sled times for the current map.
- Persists placed leaderboard boards to `data/sledbuildredux/<map>.json` and respawns them on the next map load.
- Race finishes are saved to the same map-scoped data file.

## Important ConVars

| ConVar | Default | Purpose |
| --- | ---: | --- |
| `sbr_countdown_time` | `10` | Countdown seconds after a seated racer is detected. |
| `sbr_build_time` | `180` | Reserved build phase duration. |
| `sbr_race_time` | `180` | Maximum race duration. |
| `sbr_launch_force` | `220000` | Normalized sled launch impulse multiplier. |
| `sbr_gate_reclose_delay` | `1.5` | Seconds after launch before restoring the start gate. |
| `sbr_skip_vote_enabled` | `1` | Enables player skip votes. |
| `sbr_skip_vote_threshold` | `0.60` | Fraction of players needed to pass skip votes. |
| `sbr_micro_max_volume` | `1400000` | Micro-Sleds max AABB volume. |
| `sbr_featherweight_max_mass` | `850` | Featherweight max mass. |
| `sbr_heavyweight_min_mass` | `2200` | Heavyweight minimum mass. |
| `sbr_budget_max_entities` | `12` | Budget Build entity cap. |

## Recommended future features to review

- Map setup/admin tool to manually mark start zones, finish zones, gates, and launch vectors for maps that do not expose useful targetnames.
- Ghost replay of the all-time fastest sled.
- Per-map challenge playlists with automatic random challenge selection.
- Sled validation preview during build phase instead of only at launch.
- Optional collision rules: classic no-collide racing, battle-sled collision rounds, and team lanes.
- Award categories beyond fastest time, such as lightest finisher, fewest props, biggest crash, and best airtime.
- Workshop collection manifest for required map textures and recommended construction tools.
