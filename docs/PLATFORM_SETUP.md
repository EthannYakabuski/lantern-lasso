# Test configuration and owner follow-up

The native integrations are Poing AdMob 5.1.0 and Godot Play Games Services 3.4.0, reused from the existing verified local integration. Their source, licenses and original AARs are preserved. `platform/plugin-binaries.json` records the original library hashes. The retained Poing exporter pins Google ads-mobile-sdk 1.6.0 and registers installed Android dependencies without an iOS download. The PGS exporter avoids a missing game-ID reference when no ID is configured. No production IDs, account data, signing keys or saves were copied.

Configuration points:

- `project.godot`: AdMob sample application ID `ca-app-pub-3940256099942544~3347511713`.
- `platform/config.json`: keep `admob.test_mode=true` for this prototype. Production banner, interstitial and rewarded IDs are blank. The adapter uses official Google sample units when test mode is true or the build is debug.
- `platform/config.json`: `play_games.enabled=false`, blank `game_id`, and per-catalog achievement/leaderboard mappings. Supply actual IDs only after creating the backend game configuration.
- `export_presets.cfg`: blank `godot_play_game_services/game_id` in both Android presets. This must match the backend game ID when enabled. Package identity is `com.piledrivegames.lanternlasso`.
- Achievement ID/points and leaderboard worksheets are next to the import ZIP. Names and incremental totals come from `game/catalog.json`.

The adapter requests UMP consent status and any required form before loading ads. Settings exposes privacy options. Ads and PGS failures keep local play available. Fullscreen presentation freezes play; a restored game requires explicit Resume. The app does not display banner ads in the active playfield. Interstitial cadence is every third settled round, consumed once even when no ad is available; there is no hidden time-based substitute.

Before release the owner must supply the backend IDs, configure OAuth/package/signing certificate associations and tester access, use a production signing key, verify ads and achievements with the real backend, review regional consent behavior and store privacy/data-safety declarations, and complete physical-device checks. The development AAB and disposable key are not a production release package.

The game stores progress locally. Play Games achievements and scores use durable pending submissions; this is not a cloud save synchronization implementation. Web retains local play and reports native service unavailability without fake rewards.
