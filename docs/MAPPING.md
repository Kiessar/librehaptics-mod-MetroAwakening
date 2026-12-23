# Metro Awakening EventTap — mapping (0.1.0-beta)

`mapping.json` (LHFX v1.1, 19 rules -> 19 effect tags) for **Metro Awakening** (`pc-MetroAwakening`, Steam appid 2669410).

First-pass original design: each rule fires one LHFX effect on one hook (`on`, plus optional `when` condition and `cooldown_ms`/`mutex`). Edit in the LH Mapper / LH Editor; verify offline with `python -m lhmodengine validate mapping.json` and `python -m lhmodengine dispatch mapping.json <Event> k=v --dry-run`.

## Rules

| # | event (`on`) | when | effect tag | effect name | bus | intensity | zone/fill | decay ms | cooldown ms | mutex |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | `UE.Damage` | dir >= 0.5 | `MetroDamageDirectional` | Damage from a direction | CRITICAL_IMPACT | `clamp(0.35 + 0.65 * amount, 0.3, 1)` | Torso/`ux,0.2,uz` | 200 | 80 | damage |
| 2 | `UE.Damage` | dir < 0.5 | `MetroDamageNoDirection` | Damage no direction | CRITICAL_IMPACT | `clamp(0.35 + 0.65 * amount, 0.3, 1)` | Torso/`both` | 200 | 80 | damage |
| 3 | `UE.Death` | — | `MetroPlayerDeath` | Player death | PLAYER_VITALS | `clamp(0.4 + 0.4 * amount, 0.4, 0.8)` | Torso/`both` | 700 | 1500 | — |
| 4 | `UE.Heal` | — | `MetroHealing` | Healing | PLAYER_VITALS | `clamp(0.2 + 0.3 * amount, 0.15, 0.5)` | Torso/`both` | 400 | 400 | — |
| 5 | `UE.HeartBeat` | — | `MetroHeartBeat` | Heartbeat | PLAYER_VITALS | `0.30` | Torso/`front` | 100 | 400 | — |
| 6 | `UE.Land` | hardness < 0.75 | `MetroLanding` | Landing | ENVIRONMENT | `clamp(0.15 + 0.4 * hardness, 0.1, 0.6)` | Torso/`both` | 140 | 250 | — |
| 7 | `UE.Land` | hardness >= 0.75 | `MetroLandingDamage` | Heavy landing | CRITICAL_IMPACT | `0.95` | Torso/`both` | 600 | 400 | damage |
| 8 | `UE.Darkness` | — | `MetroDarknessAttack` | Darkness attack | CRITICAL_IMPACT | `1.0` | Torso/`both` | 200 | 400 | damage |
| 9 | `UE.Explosion` | — | `MetroExplosion` | Explosion | CRITICAL_IMPACT | `1.0` | Torso/`both` | 300 | 300 | damage |
| 10 | `UE.Shot` | side <= 0 | `MetroShotLeft` | Left hand shot | WEAPON_RECOIL | `clamp(0.3 + 0.45 * power, 0.25, 0.8)` | HandLeft/`front` | 100 | 40 | — |
| 11 | `UE.Shot` | side > 0 | `MetroShotRight` | Right hand shot | WEAPON_RECOIL | `clamp(0.3 + 0.45 * power, 0.25, 0.8)` | HandRight/`front` | 100 | 40 | — |
| 12 | `UE.Grab` | side <= 0 | `MetroGrabLeft` | Left hand grab | UI_FEEDBACK | `0.40` | HandLeft/`front` | 200 | 100 | — |
| 13 | `UE.Grab` | side > 0 | `MetroGrabRight` | Right hand grab | UI_FEEDBACK | `0.40` | HandRight/`front` | 200 | 100 | — |
| 14 | `UE.Interact` | side <= 0 | `MetroInteractLeft` | Left hand interact | UI_FEEDBACK | `0.30` | HandLeft/`front` | 100 | 120 | — |
| 15 | `UE.Interact` | side > 0 | `MetroInteractRight` | Right hand interact | UI_FEEDBACK | `0.30` | HandRight/`front` | 100 | 120 | — |
| 16 | `UE.Slot` | front >= 0.5 | `MetroSlotItemFront` | Item moved to slot (front) | UI_FEEDBACK | `0.40` | Torso/`front` | 250 | 150 | — |
| 17 | `UE.Slot` | front < 0.5 | `MetroSlotItemBack` | Item moved to slot (back) | UI_FEEDBACK | `0.45` | Torso/`back` | 300 | 150 | — |
| 18 | `UE.Impact` | side <= 0 | `MetroImpactLeft` | Left hand impact | CRITICAL_IMPACT | `1.0` | HandLeft/`front` | 110 | 60 | damage |
| 19 | `UE.Impact` | side > 0 | `MetroImpactRight` | Right hand impact | CRITICAL_IMPACT | `1.0` | HandRight/`front` | 110 | 60 | damage |

## Effect tags (LHFX `metadata.id`, `.lhfxpack` override keys)

| effect tag | hooks | bus | tags |
|---|---|---|---|
| `MetroDamageDirectional` | `UE.Damage` | CRITICAL_IMPACT | damage, directional |
| `MetroDamageNoDirection` | `UE.Damage` | CRITICAL_IMPACT | damage |
| `MetroPlayerDeath` | `UE.Death` | PLAYER_VITALS | death |
| `MetroHealing` | `UE.Heal` | PLAYER_VITALS | heal, vitals |
| `MetroHeartBeat` | `UE.HeartBeat` | PLAYER_VITALS | vitals |
| `MetroLanding` | `UE.Land` | ENVIRONMENT | movement, landing |
| `MetroLandingDamage` | `UE.Land` | CRITICAL_IMPACT | damage, landing |
| `MetroDarknessAttack` | `UE.Darkness` | CRITICAL_IMPACT | darkness, damage |
| `MetroExplosion` | `UE.Explosion` | CRITICAL_IMPACT | explosion |
| `MetroShotLeft` | `UE.Shot` | WEAPON_RECOIL | weapon, fire |
| `MetroShotRight` | `UE.Shot` | WEAPON_RECOIL | weapon, fire |
| `MetroGrabLeft` | `UE.Grab` | UI_FEEDBACK | interaction, grab |
| `MetroGrabRight` | `UE.Grab` | UI_FEEDBACK | interaction, grab |
| `MetroInteractLeft` | `UE.Interact` | UI_FEEDBACK | interaction |
| `MetroInteractRight` | `UE.Interact` | UI_FEEDBACK | interaction |
| `MetroSlotItemFront` | `UE.Slot` | UI_FEEDBACK | inventory |
| `MetroSlotItemBack` | `UE.Slot` | UI_FEEDBACK | inventory |
| `MetroImpactLeft` | `UE.Impact` | CRITICAL_IMPACT | impact |
| `MetroImpactRight` | `UE.Impact` | CRITICAL_IMPACT | impact |
