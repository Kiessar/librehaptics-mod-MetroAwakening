-- LhUE4SS pilot config (Metro Awakening VR, Steam appid 2669410)
return {
    game_id = "pc-MetroAwakening",     -- must equal the catalogue manifest id (SendSetActiveGame)
    port = 19800,                      -- LH Native UDP port (Player setting LocalUdpEventPort)
    shm = true,                         -- use the Windows SHM ring when the Player exposes it (UDP fallback)
    log_effects = true,                 -- bridge logs [fx] rule#N -> N packet(s) in bin/bridge.log
    emit_debug = true,                  -- log every emitted event line in Mods/LhUE4SS/lhue4ss.log
    metro_hooks = true,                 -- Metro Awakening hooks (VGHealthComponent OnAnyDamage/OnFatalDamage/OnBeginHealthRegeneration)
    diag_hooks = true,                  -- DIAG logging of PullTrigger / OnGripInput object chains (no events)
    -- Self-running pilot schedule (keybinds only work when the game window has desktop focus, which
    -- is not guaranteed in VR). Seconds after mod load:
    event_sink = "bridge",            -- bundled bin/LhUe4ssBridge.exe -> LH Native (UDP 127.0.0.1:19800 / SHM)
    modengine_capture = "",              -- empty = <mod folder>/events.jsonl
    auto_schedule = true,
    auto_scan_at = 0,                   -- 0 = skip (reflection already dumped: hooks-scan.txt + *.jmap)
    auto_smoke_at = 30,                 -- synthetic smoke burst (Lua -> bridge -> LH Native)
    auto_dump_at = 0,                   -- 0 = skip (UE4SS_ObjectDump.txt + *.jmap already written)
}
