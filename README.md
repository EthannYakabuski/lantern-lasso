# Lantern Lasso

**Circle the light. Wake the woodland.** A portrait Android arcade game about gathering matching fireflies with one continuous finger gesture.

Draw around two or more fireflies of the same colour and shape, return near your starting spark, then release. Golden circles, mint triangles and lavender diamonds illuminate the forest. Keep thorn moths outside your loop. Small accurate loops build chains; crossing or mixed loops waste time without taking a heart. A final single firefly can always be collected.

The prototype includes 36 campaign glades in six woodland chapters, a date-seeded daily challenge, a two-minute Midnight score mode, three bounded equipment upgrades, keeper XP, seven-day gifts, a daily gathering goal, 20 local achievements and three record boards. Music, effects, calmer firefly movement and sparkle effects have separate settings. Progress stays on the device without an account.

## Run and build

Use Godot **4.5.1**, Compatibility renderer, and Python 3.12 or newer. Open `project.godot` and press Play. This is source/editor execution; no Windows executable distribution is produced.

Set `GODOT` to your installed Godot executable if it is not at the default location. Install the matching export templates. Android builds require JDK 17 and the SDK paths configured in Godot's editor settings.

```text
python tools/engine.py import --editor --import --quit
python tools/engine.py model --script tests/test_game.gd
python tools/engine.py smoke --quit-after 60
python tools/build_achievement_import.py --check
python tools/build.py "Android Test APK"
python tools/build.py Android
python tools/build.py Web
```

The Android build script generates an isolated disposable development key under ignored `build/signing/`. Never use that key for production. APK: `build/android/lantern-lasso-test.apk`. Development AAB: `build/android/lantern-lasso-debug.aab`. Web: `build/site/play/index.html`; serve its directory over HTTP, for example `python -m http.server 8765 --directory build/site` and open `/play/`.

`tools/content.py` reproducibly creates level/catalog definitions, editable SVG badge sources and original audio. `tools/rasterize.gd` converts the SVG badges into the runtime PNGs. Generated artwork is retained separately; it is not passed off as a screenshot.

## Android services

Poing AdMob and Godot Play Games Services are included with their licenses. Google sample app/ad-unit IDs are active; production Play Games is disabled with blank mappings. Banner ads appear on menu/results screens with reserved space. Every third settled round creates one interstitial opportunity at the next/retry/home transition. After failure, a rewarded ad is an optional once-per-round continuation; only an earned native callback followed by dismissal restores a heart and at least 25 seconds. No Web ad simulator grants rewards.

See [service setup](docs/PLATFORM_SETUP.md) for the exact configuration points. No app or achievements were submitted to Google Play. Pages deployment is prepared as a manual workflow and is not enabled by this project.

## Evidence and deliverables

Public source: https://github.com/EthannYakabuski/lantern-lasso . Hosted CI activation is blocked by the existing GitHub credential lacking workflow scope; see [exact status and prepared templates](docs/CI_STATUS.md).

See [verification](docs/VERIFICATION.md) for artifact-specific results and limitations. The illustrated review is `build/site/review/index.html`. Store metadata and genuine screenshots live under `marketing/`. The achievement import ZIP is `marketing/play-games-achievements/lantern-lasso-achievements-google-play.zip`; [schema notes](docs/ACHIEVEMENT_IMPORT.md) explain the naming discrepancy in Google's guides.

Local progress is versioned and validated before committing, with a backup for recovery. Duplicate result settlement, gifts and daily claims are guarded. Completed progress persists; an unfinished glade is not a cloud save and may be lost if the process is killed. Calmer motion is an accessibility option and does not segregate rewards or records. Human difficulty, listening and physical-device checks are distinct from the automated test results.

Future expansion concept: **Moonwater Marsh**, with moving reflective ponds and duet lanterns. This is a plan, not included content.

## License

Original code and original procedural assets: Apache-2.0. Kenney assets: CC0. Plugin notices remain in `addons/` and `LICENSES/`. See `NOTICE` and [asset provenance](docs/ASSETS.md).
