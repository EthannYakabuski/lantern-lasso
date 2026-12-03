# Runtime review log - 3 December 2026

All native journeys use ordinary Android input. No saves, progress or ad callbacks are injected. Debug observations are read-only; the QA reader retries a transient empty JSON read if it overlaps the game's half-second observation write.

## Bugs corrected and retested

JSON numeric normalization; exactly closed polygon duplicate endpoint; duplicate badge art; integer HUD counters; result Back/Escape settlement; music focus return; retained badge texture cache; responsive journal/trail/footer positions; shorter-phone home layout; bounded centered text. Final control regression found touch plus emulated mouse toggling Android settings twice. Both pointing emulations are now explicitly disabled because the game handles touch and mouse directly. Actual single-tap/persist/restore regression passed for all four settings. Passive ad-load failures no longer show raw SDK errors; explicit presentation failures have player-facing notices.

The HTML assembler's filename handling and UTF-8 text were repaired before publication. Review artwork, typography and actual phone/10-inch gallery switching were checked in Edge.

## Earlier native service and progression journeys

Android 11, read-only Pixel 3a AVD, host GPU with launch-only GLESDynamicVersion, serial emulator-5570. Initial ES2 launches failed before game startup; the previously proven launch flag resolved ES3 support without editing persistent AVD configuration.

Earlier APKs completed glades 1-3, showed actual Google test banner/rewarded/interstitial ads, earned and dismissed a rewarded continuation before explicit Resume, and showed the interstitial after the third settled round. Gift +40 once, a 120-dew upgrade and force-stop persistence passed. APK 985448607c5b63b742a60c11b05e9ce935c4027a7a9bee9a33ecb50f9d697b47 passed glade 3, Back settlement, background pause, offline unavailable reward, daily-goal +80 once and all three local board fallback buttons. These are pre-input-correction service/progression evidence, not the final screenshot artifact.

## Corrected final native artifact

APK SHA-256: 6db959553dcbe9df544f48e43576baedfb3b4666b06671d37ef990dcbe228a8e.

All four settings toggled exactly once, survived restart and were restored. Offline privacy and PGS sign-in controls returned safely. A closed-touch glade-4 win gathered 24 fireflies for 1770 score, three stars and three intact hearts, with 27.1 seconds left. Saved totals reached four campaign glades, ten stars, 370 dew and 300 XP. An earlier slow 20-sample ADB gesture attempt timed out; reducing ordinary gesture samples to eight removed command-launch overhead without changing rules, timer or state. Model solvability and human difficulty remain distinct.

Store captures are six actual screens per logical profile: phone 1080x1920, tablet-7 1200x1920 and tablet-10 1600x2560. See provenance JSON for final binary binding. They are not physical-device tests; opaque RGBA pixels are losslessly encoded to RGB with equality verification.

## Web evidence

Windows Edge at local HTTP /play/: loading art and game rendered; start, invalid straight drag, pause, finish, result, home, gift, unavailable reward and actual Refresh exercised. Gift persisted (80 to 120 dew). Four journal pages rendered all 20 badges after caching fix. PGS fallback appeared. Final corrected PCK 0ab261e2b6f2f50f68318f541707fab987fc38c2215246936c2eca9dd9550e5c loaded and a single mouse music toggle changed ON to OFF and back. Audio-playing state observed; subjective listening is not claimed. The available native browser API only supports straight drags, so successful closed mouse-loop capture was not verified. Android closed-loop play was verified.

## Limits

Production IDs/backend, regional consent variants, production signing, Play-delivered AAB, physical-device performance and human difficulty/listening remain unverified. Local persistence and pending score/achievement submissions are implemented, not cloud save synchronization. All 36 stages passed baseline model solvability; not all were individually played on device. No Play publication or achievement import. Hosted CI is blocked by existing OAuth workflow scope; public source and inactive templates are published, active workflows retained locally.

Minor presentation limitation: long optional service notices are shortened to 65 characters; the unconfigured-Play-Games notice can end mid-sentence. Its first sentence and the persistent local-progress footer communicate the fallback. This does not block local play, records or settings.