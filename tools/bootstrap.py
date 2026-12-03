from pathlib import Path
import shutil,json
ROOT=Path.cwd(); BASE=ROOT.parent.parent; OLD=ROOT.parent/'skylatch-courier'; AS=BASE/'AllOfKennysAssets'
def cp(src,dst):
 dst=ROOT/dst;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst)
shutil.copytree(OLD/'addons',ROOT/'addons',ignore=shutil.ignore_patterns('*.import','*.uid','__pycache__'),dirs_exist_ok=True)
for name in ['services.gd','prepare_android.py','plugin-binaries.json']: cp(OLD/'platform'/name,'platform/'+name)
p=ROOT/'platform/services.gd';p.write_text(p.read_text().replace('skylatch','lantern_lasso'),encoding='utf-8')
cp(OLD/'LICENSE','LICENSE')
for name in ['Poing-AdMob.txt','GodotPlayGameServices.txt']: cp(OLD/'LICENSES'/name,'LICENSES/'+name)
for pack,key in [('kenney_ui-pack','ui'),('kenney_particle-pack','particles'),('kenney_interface-sounds','audio')]: cp(AS/pack/'License.txt','LICENSES/Kenney-'+key+'.txt')
for src,dst in [('star.png','star.png'),('star_outline.png','star-empty.png'),('button_rectangle_depth_gradient.png','button.png'),('panel_rectangle.png','panel.png')]:
 f=AS/'kenney_ui-pack/PNG/Yellow/Double'/src
 if f.exists(): cp(f,'assets/ui/'+dst)
cp(AS/'kenney_ui-pack/Font/Kenney Future.ttf','assets/ui/font.ttf')
for name in ['light_02.png','spark_01.png','circle_01.png']: cp(AS/'kenney_particle-pack/PNG (Transparent)'/name,'assets/particles/'+name)
for src,dst in [('click_003.ogg','click.ogg'),('confirmation_001.ogg','catch.ogg'),('error_001.ogg','error.ogg'),('maximize_001.ogg','win.ogg')]:
 f=AS/'kenney_interface-sounds/Audio'/src
 if f.exists(): cp(f,'assets/audio/'+dst)
project=(OLD/'project.godot').read_text().replace('Skylatch Courier','Lantern Lasso').replace('Hold to swing. Lift to fly. Land to deliver.','Circle the light. Wake the woodland.').replace('splash-portrait.png','forest.png').replace('window/stretch/aspect="expand"','window/stretch/aspect="keep"')
(ROOT/'project.godot').write_text(project,encoding='utf-8')
presets=(OLD/'export_presets.cfg').read_text().replace('skylatch-courier','lantern-lasso').replace('skylatchcourier','lanternlasso').replace('Skylatch Courier','Lantern Lasso')
(ROOT/'export_presets.cfg').write_text(presets,encoding='utf-8')
(ROOT/'build/.gdignore').touch()
(ROOT/'.gitignore').write_text('.godot/\nbuild/\nandroid/build/\nandroid/.build_version\n*.private.*\n*.log\n__pycache__/\n*.keystore\n*.jks\n.env*\n',encoding='utf-8')
(ROOT/'.gitattributes').write_text('* text=auto\n*.png binary\n*.ogg binary\n*.wav binary\n*.aar binary\n*.zip binary\n*.ttf binary\n*.csv -text\nLICENSES/* -text\n',encoding='utf-8')
(ROOT/'scenes/main.tscn').write_text('[gd_scene load_steps=2 format=3]\n[ext_resource type="Script" path="res://game/main.gd" id="1"]\n[node name="LanternLasso" type="Node2D"]\nscript = ExtResource("1")\n',encoding='utf-8')
(ROOT/'NOTICE').write_text('Lantern Lasso. Original work licensed Apache-2.0.\nKenney UI Pack, Particle Pack and Interface Sounds: CC0, notices in LICENSES.\nPoing AdMob and Godot Play Games Services retain original licenses.\nTest-only platform adapter adapted from Skylatch Courier (Apache-2.0). No game data or credentials copied.\n',encoding='utf-8')
print('Prepared licensed assets, isolated plugins and exports.')
