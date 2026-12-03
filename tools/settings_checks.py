"""Ordinary Android settings and service-fallback checks; reads saves but never writes them."""
import sys,time,json
from android_qa import adb,observe,input_cmd,capture,LOG,PKG,APK
S,OX,OY,FIT=map(float,sys.argv[1:5])
def tap(x,y):input_cmd(['tap',str(round(OX+x*S)),str(round(OY+y*S))]);time.sleep(1)
def back():input_cmd(['keyevent','4']);time.sleep(1)
def profile():return json.loads(adb(['shell','run-as',PKG,'cat','files/keeper-v1.json']))
def ready():
 for _ in range(40):
  try:
   if observe()['screen']=='home':time.sleep(3);return
  except Exception:pass
  time.sleep(1)
 raise AssertionError('Home did not become ready')
if observe()['screen']=='settings':back()
assert observe()['screen']=='home'
tap(270,771*FIT+26);assert observe()['screen']=='settings';old=profile();keys=['music','sound','calm','motion']
for i,k in enumerate(keys):
 tap(270,256+i*85);new=profile();assert new[k]!=old[k],(k,'single tap failed to toggle',new[k]);print(k,'single tap toggled',flush=True)
adb(['shell','am','force-stop',PKG]);adb(['shell','am','start','-n',PKG+'/com.godot.game.GodotApp']);time.sleep(10);ready()
for k in keys:assert profile()[k]!=old[k]
tap(270,771*FIT+26);assert observe()['screen']=='settings'
for i,k in enumerate(keys):tap(270,256+i*85);assert profile()[k]==old[k]
tap(270,614);assert observe()['screen']=='settings';tap(270,685);assert observe()['screen']=='settings';capture('corrected-native-settings-fallback');back()
report={'settings_single_tap_persist_restore':True,'privacy_signin_fallback_no_crash':True,'apk_sha256':__import__('hashlib').sha256(APK.read_bytes()).hexdigest()}
(LOG/'corrected-settings-checks.json').write_text(json.dumps(report,indent=2));print(json.dumps(report),flush=True)