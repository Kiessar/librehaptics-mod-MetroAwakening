# Metro Awakening EventTap — tuning state (0.1.0-beta)

## Status

- **Staged, not yet launched.** No reflection dump exists yet, so only the generic engine hooks fire
  (`Actor:TakeDamage` -> UE.Damage, `Character:OnLanded` -> UE.Land, `K2_OnStartCrouch` -> UE.Crouch;
  PlayerController filter on the pawn/instigator). `TakeDamage` hit rate in shipping titles is
  unverified (`Actor:ReceiveAnyDamage` gave 0 hits on the Metro pilot); OnLanded / K2_OnStartCrouch are
  proven on Metro Awakening.
- First launch = DISCOVERY run: reflection scan (~20 s), synthetic smoke burst (~30 s), dumps (~45 s).
  Then read `ue4ss/UE4SS.log`, `Mods/LhUE4SS/lhue4ss.log`, `Mods/LhUE4SS/bin/bridge.log`, `hooks-scan.txt`
  and the dumps, and add game-specific hooks from the game's own reflection.

## Target

- **Metro Awakening** Steam appid 2669410, `MetroAwakening-Win64-Shipping.exe`, install folder `MetroAwakening`,
  Win64 dir `MetroAwakening/Impact/Binaries/Win64`, active game `pc-MetroAwakening`, loader UE4SS v4.0.0.

## Rules (19, generic `UE.*` contract)

| # | event | when | effect tag | intensity | fill/position | decay ms | cooldown ms |
|---|---|---|---|---|---|---|---|
| 1 | `UE.Damage` | dir >= 0.5 | `MetroDamageDirectional` | `clamp(0.35 + 0.65 * amount, 0.3, 1)` | ux,0.2,uz | 200 | 80 |
| 2 | `UE.Damage` | dir < 0.5 | `MetroDamageNoDirection` | `clamp(0.35 + 0.65 * amount, 0.3, 1)` | both | 200 | 80 |
| 3 | `UE.Death` | — | `MetroPlayerDeath` | `clamp(0.4 + 0.4 * amount, 0.4, 0.8)` | both | 700 | 1500 |
| 4 | `UE.Heal` | — | `MetroHealing` | `clamp(0.2 + 0.3 * amount, 0.15, 0.5)` | both | 400 | 400 |
| 5 | `UE.HeartBeat` | — | `MetroHeartBeat` | `0.30` | front | 100 | 400 |
| 6 | `UE.Land` | hardness < 0.75 | `MetroLanding` | `clamp(0.15 + 0.4 * hardness, 0.1, 0.6)` | both | 140 | 250 |
| 7 | `UE.Land` | hardness >= 0.75 | `MetroLandingDamage` | `0.95` | both | 600 | 400 |
| 8 | `UE.Darkness` | — | `MetroDarknessAttack` | `1.0` | both | 200 | 400 |
| 9 | `UE.Explosion` | — | `MetroExplosion` | `1.0` | both | 300 | 300 |
| 10 | `UE.Shot` | side <= 0 | `MetroShotLeft` | `clamp(0.3 + 0.45 * power, 0.25, 0.8)` | front | 100 | 40 |
| 11 | `UE.Shot` | side > 0 | `MetroShotRight` | `clamp(0.3 + 0.45 * power, 0.25, 0.8)` | front | 100 | 40 |
| 12 | `UE.Grab` | side <= 0 | `MetroGrabLeft` | `0.40` | front | 200 | 100 |
| 13 | `UE.Grab` | side > 0 | `MetroGrabRight` | `0.40` | front | 200 | 100 |
| 14 | `UE.Interact` | side <= 0 | `MetroInteractLeft` | `0.30` | front | 100 | 120 |
| 15 | `UE.Interact` | side > 0 | `MetroInteractRight` | `0.30` | front | 100 | 120 |
| 16 | `UE.Slot` | front >= 0.5 | `MetroSlotItemFront` | `0.40` | front | 250 | 150 |
| 17 | `UE.Slot` | front < 0.5 | `MetroSlotItemBack` | `0.45` | back | 300 | 150 |
| 18 | `UE.Impact` | side <= 0 | `MetroImpactLeft` | `1.0` | front | 110 | 60 |
| 19 | `UE.Impact` | side > 0 | `MetroImpactRight` | `1.0` | front | 110 | 60 |

## Rebuild / re-tune

- Edit `mapping.json` (mod folder or repo root), copy into `<game>/MetroAwakening/Impact/Binaries/Win64/ue4ss/Mods/LhUE4SS/mapping.json`,
  restart the game (the bridge reads the mapping at start).
- After `Scripts/main.lua` or `mapping.json` changes: re-copy into the game dir, then
  `./scripts/build_release.sh <version>` for a new asset.
- Offline mapping check: `python -m lhmodengine validate mapping.json`.

## Open items

- Discovery launch: confirm UE4SS loads, hook registration lines, dump files present.
- Add game-specific hooks (from the dump) for shot/reload/grab/interact/hit/death; replace provisional
  generic numbers after the first capture.
- Confirm TakeDamage firing (capture counts) - fall back to a game-specific health component hook.
