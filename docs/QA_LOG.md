# Runtime review log — 3 December 2026

The prototype was tested through its Android APK and exported Web entry points. No progress saves or reward callbacks were injected during runtime journeys. Debug observations are read-only and ordinary touch events drive Android play.

## Bugs found and corrected

- JSON-loaded numbers normalized before progression calculations; model save/reload tests cover this.
- Exactly closed gestures removed their duplicate terminal point before polygon intersection checks.
- Duplicate achievement artwork corrected before ZIP validation; all 20 PNGs are distinct.
- Runtime target counts displayed as integers, with a symmetric HUD margin.
- Result-screen Back/Escape settles the result before returning home. Removed a drawn-but-inactive Home control on results.
- Music resumes on focus return outside a paused round.
- Badge textures retained in a resource cache; transient per-frame resources could disappear before rendering.
- Trail/journal rows adapt above the native banner reserve; secondary-screen footnotes no longer overlap the Home button.

## Observed Android evidence before final presentation rebuild

Android 11 / Pixel 3a AVD, read-only/no-snapshot, host GPU with GLESDynamicVersion, serial emulator-5570. The initial software/host launches exposed ES2 and failed before Godot startup; enabling the prior proven launch-only ES3 flag resolved this without changing the AVD configuration.

- Actual touch loops completed glades 1 and 2. Three total settled wins; 24 catches, keeper level 2, 132 XP and five campaign stars.
- Timeout, optional Google rewarded test ad, earned callback, dismissal and explicit paused continuation verified. Twenty-five seconds restored; the continued first glade won.
- Google banner shown on menus. A Google interstitial test ad presented after the third settled round, at the home transition; dismissal returned home.
- All six secondary menus opened and returned. Daily gift added 40 dew once; repeated tap added none. A 120-dew equipment upgrade succeeded. Force-stop/relaunch retained the same progression and currency.
- Receipts bind screenshots to installed APK SHA-256. Earlier artifacts are diagnostic evidence, not final store screenshots.

## Observed Web evidence

Windows Microsoft Edge, local HTTP /play/ entry. Generated loading art and game rendered. Start, an invalid straight drag, pause, finish, result, home, daily gift and actual browser Refresh exercised. An unavailable rewarded-ad request granted no reward and left free retry available. The 40-dew gift survived Refresh (80 to 120 dew). The exposed native browser API supports only straight drags; a successful closed mouse loop was not verified there. Android closed-loop play was verified separately. Audio-playing state observed; subjective listening is not claimed.

## Limits

Production IDs/backend, regional consent variants, physical-device performance, Play-delivered AAB and human difficulty/listening remain unverified. The prototype has local persistence and pending achievement/score submissions, not cloud save synchronization. Full campaign solvability is model-tested; all 36 stages were not individually played on a device. No Play publication or achievement import.

## Final APK regression evidence

Final APK SHA-256: 985448607c5b63b742a60c11b05e9ce935c4027a7a9bee9a33ecb50f9d697b47. Home controls now fit above the banner reserve on shorter phones; centered labels shrink to their available width. Final actual journal and home captures show the corrected layout and cached badges. Ordinary glade-3 loops gathered eight fireflies; the connection interruption ended the QA driver and the round timed out. Back then paid exactly once. Offline restart preserved the same state. Background/resume and unavailable-reward assertions passed on the final binary. Final store captures use this binary, distinct from earlier successful rewarded/interstitial journeys.
Final Web presentation export (PCK SHA-256 7b5d92a8d572f3d3bf8de4ebe45ef9d3b449c64bdc807dd4bf1f19b057b43232) was reloaded through Edge's actual toolbar Refresh. The final home screen rendered correctly and retained the 120-dew browser profile.
Final successful native regression: ordinary closed touch gestures completed glade 3 on the final APK at the 10-inch logical profile. Twelve catches, 1080 score, three hearts, two stars and 18.97 seconds remaining. Result settled to 200 dew, 196 XP, three completed campaign glades and seven total stars. Screenshot receipt `build/qa/touch-win-3.json` binds the win to the final APK. The interrupted earlier attempt remains documented.

All 18 actual store screenshots passed RGB dimensions/CRC/hash provenance validation and pixel-equality conversion. HTML review was opened in Edge: title/key art, typography, real phone gallery and switching to the 10-inch gallery rendered correctly. Review assembler filename handling and UTF-8 text were repaired before publication.