from pathlib import Path
import shutil
R=Path(__file__).resolve().parents[1];old=R.parent/'skylatch-courier'
src=(old/'tools/build_achievement_import.py').read_text()
src=src.replace('Skylatch Courier','Lantern Lasso').replace('skylatch-courier','lantern-lasso').replace('2026-11-25','2026-12-03')
src=src.replace("f\"res://assets/{'achievements' if kind == 'achievement' else 'leaderboards'}/{key}.png\"",'f"res://assets/badges/{key}.png"')
src=src.replace('ROOT / "assets" / "achievements"','ROOT / "assets" / "badges"')
(R/'tools/build_achievement_import.py').write_text(src,encoding='utf-8')
for name in ['install_ci_godot.py','verify_native_alignment.py','verify_web_export.py']:
 shutil.copy2(old/'tools'/name,R/'tools'/name)
(R/'docs/ACHIEVEMENT_IMPORT.md').write_text('''# Achievement package

Twenty actual game achievements: names, descriptions, metrics and incremental targets are sourced from game/catalog.json. Generated PNG badges are the exact game icons. Proposed points and blank Play IDs remain for owner configuration. No import or publication was performed.

Schema checked December 3, 2026: https://developer.android.com/games/pgs/integrate-achievements . This current developer guide specifies AchievementsIconsMappings.csv (plural Icons), matching the owner-confirmed Beacon Breakwater package. The separate Console Help page https://support.google.com/googleplay/android-developer/answer/2990418 still says AchievementsIconMappings.csv (singular Icon). The ZIP follows the developer guide and proven Beacon convention. It uses the stricter intersection of published file size/count limits.

The archive is flat, contains headerless seven-column AchievementsMetadata.csv, two-column AchievementsIconsMappings.csv, and twenty mapped 512x512 PNG icons. English is the default language; no redundant default-locale localization file is included. Validation checks metadata, integer targets, points, exact icon mappings, PNG chunks/CRC/dimensions, ZIP CRC, paths and reproducible bytes. Local validation cannot prove future Console acceptance. If the Console changes its filename requirement, regenerate the mapping name deliberately; do not add duplicate CSV variants blindly.
''',encoding='utf-8')
print('Prepared reusable validated achievement packager and build verifiers.')
