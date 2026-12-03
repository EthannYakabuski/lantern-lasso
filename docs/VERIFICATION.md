# Verified prototype handoff - 3 December 2026

Lantern Lasso is a test-configured Android prototype with a playable Web export. Model: GPT-6-Astra; configured effort High accepted on task admission, with no generation helpers. No supported per-task token/credit measurement was exposed; no account-wide usage has been attributed to this run.

## Exact local artifacts

| Artifact | Bytes | SHA-256 |
| --- | ---: | --- |
| `build/android/lantern-lasso-test.apk` | 272214159 | `985448607c5b63b742a60c11b05e9ce935c4027a7a9bee9a33ecb50f9d697b47` |
| `build/android/lantern-lasso-debug.aab` | 99609529 | `2aa0df23226442cffd7c1c2233aa0abcfa2e93b17c4aa5201e80b78a5f324e9e` |
| `build/site/play/index.pck` | 8762256 | `7b5d92a8d572f3d3bf8de4ebe45ef9d3b449c64bdc807dd4bf1f19b057b43232` |
| `marketing/play-games-achievements/lantern-lasso-achievements-google-play.zip` | 1718907 | `109f80c264d0336d9f2b9c352fee4637076bfeb74ac19250014595fd9e81fe5b` |

The APK is signed with a disposable Android Debug certificate and verified by apksigner v2. The development AAB is unsigned and is not a Play-ready release. Both contain arm64-v8a/x86_64 libraries with 16KB ELF LOAD alignment; this static check does not establish 16KB-device execution or Play acceptance. No Windows executable was produced.

## Test results

- Headless model/progression suite: **659 checks, zero failures**. All 36 campaign stages solved using baseline equipment without forced damage; this is simulation, not 36 device playthroughs. Final startup smoke passed.
- Android 11 read-only emulator: genuine closed touch loops completed glades 1 and 2, including timeout -> Google rewarded test ad -> earned callback -> paused continuation -> win. Banner and third-settled-round interstitial presentation/dismissal observed. Gift idempotency, equipment purchase and force-stop persistence passed. These service/win journeys used an earlier build before presentation and Back fixes; see QA log.
- Final APK: a complete ordinary-touch glade-3 win passed (12 catches, 1080 score, three hearts intact, two stars, rewards saved). An earlier interrupted attempt gathered eight fireflies and later timed out. Result Back settled exactly once (+8 dew/XP). Offline force-stop/restart retained progress. Background/resume paused gameplay without consuming the timer; unavailable rewarded request granted nothing and preserved the failed result. All menu areas and all three modes exercised.
- Web: actual Edge `/play/` loaded and rendered, with start, invalid straight gesture, pause, finish, result, free retry availability, daily gift and persistence across actual Refresh. All four journal pages rendered their 20 icons after the cache fix; Play Games fallback appeared. Closed mouse-loop success was not verified because the exposed native browser API only supports straight drags. Actual Android loop success was verified separately.
- Exported Web byte validation passed: 485 PCK entries with all checksums verified; exact runtime JSON, 11 audio resources and no unintended payload. This static validator does not claim browser execution. Subjective listening is not claimed.
- Achievement import: 22 ZIP entries, 20 distinct 512px icons, 11 standard/9 incremental achievements, 745 points. Metadata/mapping/schema/content validation and 33 adversarial validation tests passed. Default en-US; no unnecessary localization file. Google's documentation has singular/plural mapping filename differences; the proven Beacon plural convention is documented. No Console upload validation/import performed.

## Acceptance and A-E package

The initial vector is preserved in `INITIAL_VECTOR_PROMPT.txt`. Delivered scope includes 36 glades/six chapters, matching colour-and-shape loops, moth risk, combo feedback, three-star grading, daily seeded mode, two-minute Midnight mode, keeper XP, three upgrade tracks, seven-day gifts and daily gathering goal. Local persistence is versioned, validated and backed up. Twenty achievements and three leaderboard definitions/icons are wired to disabled production PGS mappings. Test AdMob, consent handling, reserved menu banners, every-third-round interstitial opportunity and opt-in earned-only continuation are implemented. Retries remain free.

Artwork, app icon, store feature image, listing copy/tags, achievement/leaderboard assets, actual phone/tablet profile captures and the styled review are included. Screenshots are bound to the final installed APK in `marketing/screenshots/provenance.json`; RGB encoding is lossless with pixel-equality validation. Tablet labels describe logical emulator profiles, not physical hardware. Review entry: `review/index.html` (source tree) or `build/site/review/index.html` (served review and Web package).

## Remaining owner checks

Supply production app/ad-unit IDs, PGS app/achievement/leaderboard mappings and signing/account setup as documented in `docs/PLATFORM_SETUP.md`. Verify regional consent flows, production service backends, Play-delivered AAB, physical phone/tablet performance/thermal/haptics, human listening and difficulty. Local progression and durable pending score/achievement submission are implemented; cloud save synchronization is not. No app/achievement publication, import, purchase, paid runner or Pages activation was performed. The Pages workflow is prepared but remains guarded.

CI is tracked separately in `docs/CI_STATUS.md`; local checks are not represented as hosted CI success. Final delivery archive contains a checksum manifest. No unsupported token-to-credit estimate is provided.