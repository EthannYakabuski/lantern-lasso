# Verified prototype handoff - 3 December 2026

Lantern Lasso is a test-configured Android prototype with a playable Web export. Model: GPT-6-Astra; configured effort High accepted on task admission, with no generation helpers. No supported per-task token/credit measurement was exposed; no account-wide usage has been attributed to this run.

## Exact local artifacts

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `build/android/lantern-lasso-test.apk` | 272214199 | `6db959553dcbe9df544f48e43576baedfb3b4666b06671d37ef990dcbe228a8e` |
| `build/android/lantern-lasso-debug.aab` | 99609537 | `bb4cb741109627115286fd1489c3e7a41780c485d643d47fc52a95f7ac0451cd` |
| `build/site/play/index.pck` | 8762320 | `0ab261e2b6f2f50f68318f541707fab987fc38c2215246936c2eca9dd9550e5c` |
| `marketing/play-games-achievements/lantern-lasso-achievements-google-play.zip` | 1718907 | `109f80c264d0336d9f2b9c352fee4637076bfeb74ac19250014595fd9e81fe5b` |

The APK is signed with a disposable Android Debug certificate and verified by apksigner v2. The development AAB is unsigned and is not a Play-ready release. Both contain arm64-v8a/x86_64 libraries with 16KB ELF LOAD alignment; this static check does not establish 16KB-device execution or Play acceptance. No Windows executable was produced.

## Test results

- Headless model/progression suite: **659 checks, zero failures**. All 36 campaign stages solved using baseline equipment without forced damage; this is simulation, not 36 device playthroughs. Final startup smoke passed.
- Android 11 read-only emulator: genuine closed touch loops completed glades 1 and 2, including timeout -> Google rewarded test ad -> earned callback -> paused continuation -> win. Banner and third-settled-round interstitial presentation/dismissal observed. Gift idempotency, equipment purchase and force-stop persistence passed. These service/win journeys used an earlier build before presentation and Back fixes; see QA log.
- Final corrected APK: ordinary closed touch gestures won glade 4 (24 catches, 1770 score, three hearts intact, three stars, 27.1 seconds left). Saved totals: four campaign glades, 10 stars, 370 dew and 300 XP. All four settings toggled once per tap, persisted across force-stop/restart and restored correctly; privacy/sign-in fallback stayed functional. Earlier artifact regression also established result Back settlement, daily-goal +80 once, board fallbacks, offline restart and background pause. Final profile capture journeys passed background pause, unavailable rewarded continuation and result settlement on the delivered APK.
- Web: actual Edge `/play/` loaded and rendered, with start, invalid straight gesture, pause, finish, result, free retry availability, daily gift and persistence across actual Refresh. All four journal pages rendered their 20 icons after the cache fix; Play Games fallback appeared. Closed mouse-loop success was not verified because the exposed native browser API only supports straight drags. Actual Android loop success was verified separately. The corrected final Web export was loaded again and a single mouse music toggle changed ON to OFF and back correctly.
- Exported Web byte validation passed: 485 PCK entries with all checksums verified; exact runtime JSON, 11 audio resources and no unintended payload. This static validator does not claim browser execution. Subjective listening is not claimed.
- Achievement import: 22 ZIP entries, 20 distinct 512px icons, 11 standard/9 incremental achievements, 745 points. Metadata/mapping/schema/content validation and 33 adversarial validation tests passed. Default en-US; no unnecessary localization file. Google's documentation has singular/plural mapping filename differences; the proven Beacon plural convention is documented. No Console upload validation/import performed.

## Acceptance and A-E package

The initial vector is preserved in `INITIAL_VECTOR_PROMPT.txt`. Delivered scope includes 36 glades/six chapters, matching colour-and-shape loops, moth risk, combo feedback, three-star grading, daily seeded mode, two-minute Midnight mode, keeper XP, three upgrade tracks, seven-day gifts and daily gathering goal. Local persistence is versioned, validated and backed up. Twenty achievements and three leaderboard definitions/icons are wired to disabled production PGS mappings. Test AdMob, consent handling, reserved menu banners, every-third-round interstitial opportunity and opt-in earned-only continuation are implemented. Retries remain free.

Artwork, app icon, store feature image, listing copy/tags, achievement/leaderboard assets, actual phone/tablet profile captures and the styled review are included. Screenshots are bound to the final installed APK in `marketing/screenshots/provenance.json`; RGB encoding is lossless with pixel-equality validation. Tablet labels describe logical emulator profiles, not physical hardware. Review entry: `review/index.html` (source tree) or `build/site/review/index.html` (served review and Web package).

## Remaining owner checks

Supply production app/ad-unit IDs, PGS app/achievement/leaderboard mappings and signing/account setup as documented in `docs/PLATFORM_SETUP.md`. Verify regional consent flows, production service backends, Play-delivered AAB, physical phone/tablet performance/thermal/haptics, human listening and difficulty. Local progression and durable pending score/achievement submission are implemented; cloud save synchronization is not. No app/achievement publication, import, purchase, paid runner or Pages activation was performed. The Pages workflow is prepared but remains guarded.

CI is tracked separately in `docs/CI_STATUS.md`; local checks are not represented as hosted CI success. Final delivery archive contains a checksum manifest. No unsupported token-to-credit estimate is provided.