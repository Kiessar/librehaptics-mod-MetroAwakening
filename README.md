# Metro Awakening EventTap (clean-room LibreHaptics haptics, UE4SS)

Clean-room **0.1.0-beta** haptics mod for **Metro Awakening** (Steam appid 2669410, Unreal Engine).
UE4SS Lua mod `LhUE4SS` + bundled `bin/LhUe4ssBridge.exe` (EventForge runtime) speaking the
**LibreHaptics LH Native ABI** (64-byte `LH_EventPacket` over UDP 127.0.0.1:19800 + Windows SHM ring,
`SendSetActiveGame("pc-MetroAwakening")`). The LibreHaptics Player forwards packets to the vest.

`mapping.json`: 19 LHFX rules, 19 effect tags on the shared `UE.*` event
contract (generic engine hooks: `Actor:TakeDamage`, `Character:OnLanded`, `Character:K2_OnStartCrouch`;
first-pass numbers, clean-room, original design - the game is not in the TrueGear catalogue).

## Install

- **LibreHaptics Player (MODS tab, catalogue):** install the release asset; it extracts
  `ue4ss/Mods/LhUE4SS/` into `<game>/MetroAwakening/Impact/Binaries/Win64/`.
- **Manual:** extract the release zip into `<game>/MetroAwakening/Impact/Binaries/Win64/`.
- **Requires UE4SS v4.0.0** installed in `<game>/MetroAwakening/Impact/Binaries/Win64/` (`dwmapi.dll` + `ue4ss/`). The zip does
  not bundle UE4SS (it would overwrite the user's `mods.txt`). The mod enables itself via `enabled.txt`.
- No .NET runtime needed (the bridge is a self-contained single-file exe). Config: `config.lua` in the
  mod folder (`game_id`, `port`, `shm`, `event_sink = "bridge"`, hooks). Logs: `Mods/LhUE4SS/lhue4ss.log`
  (events), `Mods/LhUE4SS/bin/bridge.log` (rule -> packet), `ue4ss/UE4SS.log` (loader).

## First launch = discovery run

The mod registers the generic engine hooks immediately (no dump needed: damage taken, landing, crouch).
At ~20 s it scans reflection (`hooks-scan.txt`), at ~30 s emits a synthetic smoke burst (5 pulses; proves
Lua -> bridge -> Player), at ~45 s writes `DumpAllObjects()` + `DumpJMAP()`. Game-specific hooks are then
chosen from the game's own dump and added to `Scripts/main.lua` + `mapping.json`.

## Effect tags (LHFX `metadata.id`, `.lhfxpack` override keys)

| effect tag | hooks (game events) | bus | intensity | fill/position | decay ms |
|---|---|---|---|---|---|
| `MetroDamageDirectional` | `UE.Damage` | CRITICAL_IMPACT | `clamp(0.35 + 0.65 * amount, 0.3, 1)` | `ux,0.2,uz` | 200 |
| `MetroDamageNoDirection` | `UE.Damage` | CRITICAL_IMPACT | `clamp(0.35 + 0.65 * amount, 0.3, 1)` | `both` | 200 |
| `MetroPlayerDeath` | `UE.Death` | PLAYER_VITALS | `clamp(0.4 + 0.4 * amount, 0.4, 0.8)` | `both` | 700 |
| `MetroHealing` | `UE.Heal` | PLAYER_VITALS | `clamp(0.2 + 0.3 * amount, 0.15, 0.5)` | `both` | 400 |
| `MetroHeartBeat` | `UE.HeartBeat` | PLAYER_VITALS | `0.30` | `front` | 100 |
| `MetroLanding` | `UE.Land` | ENVIRONMENT | `clamp(0.15 + 0.4 * hardness, 0.1, 0.6)` | `both` | 140 |
| `MetroLandingDamage` | `UE.Land` | CRITICAL_IMPACT | `0.95` | `both` | 600 |
| `MetroDarknessAttack` | `UE.Darkness` | CRITICAL_IMPACT | `1.0` | `both` | 200 |
| `MetroExplosion` | `UE.Explosion` | CRITICAL_IMPACT | `1.0` | `both` | 300 |
| `MetroShotLeft` | `UE.Shot` | WEAPON_RECOIL | `clamp(0.3 + 0.45 * power, 0.25, 0.8)` | `front` | 100 |
| `MetroShotRight` | `UE.Shot` | WEAPON_RECOIL | `clamp(0.3 + 0.45 * power, 0.25, 0.8)` | `front` | 100 |
| `MetroGrabLeft` | `UE.Grab` | UI_FEEDBACK | `0.40` | `front` | 200 |
| `MetroGrabRight` | `UE.Grab` | UI_FEEDBACK | `0.40` | `front` | 200 |
| `MetroInteractLeft` | `UE.Interact` | UI_FEEDBACK | `0.30` | `front` | 100 |
| `MetroInteractRight` | `UE.Interact` | UI_FEEDBACK | `0.30` | `front` | 100 |
| `MetroSlotItemFront` | `UE.Slot` | UI_FEEDBACK | `0.40` | `front` | 250 |
| `MetroSlotItemBack` | `UE.Slot` | UI_FEEDBACK | `0.45` | `back` | 300 |
| `MetroImpactLeft` | `UE.Impact` | CRITICAL_IMPACT | `1.0` | `front` | 110 |
| `MetroImpactRight` | `UE.Impact` | CRITICAL_IMPACT | `1.0` | `front` | 110 |

## Install on the Player side

Start the LibreHaptics Player (LH Native transport) before the game. Rule table: `docs/MAPPING.md`;
state and open items: `docs/TUNING.md`. Offline checks:

    python -m lhmodengine validate mapping.json
    python -m lhmodengine dispatch mapping.json UE.Damage amount=0.6 --dry-run

## Release build

    ./scripts/build_release.sh 0.1.0-beta    # deterministic zip of mod/ue4ss/Mods/LhUE4SS -> dist/pc-MetroAwakening-0.1.0-beta.zip

## Status

`0.1.0-beta`: staged, mapping validated, **playtest pending** (first launch = discovery run).
