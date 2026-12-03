from android_qa import adb,observe,capture,input_cmd,LOG,PKG
import time,json
def tap(x,y):input_cmd(['tap',str(x),str(y)]);time.sleep(.6)
def back():input_cmd(['keyevent','4']);time.sleep(.6)
tap(1010,68)
assert observe()['screen']=='home' and not observe()['ad']['active']
base=observe()['dew'];tap(780,1247);assert observe()['screen']=='daily';tap(540,811)
assert observe()['dew']==base+40
first=observe()['dew'];tap(540,811);assert observe()['dew']==first
capture('native-gift-once');back();tap(300,1400);assert observe()['screen']=='workshop';tap(766,810)
assert observe()['profile']['upgrades']==1 and observe()['dew']==first-120
capture('native-upgrade');back()
before=observe();adb(['shell','am','force-stop',PKG]);adb(['shell','am','start','-n',PKG+'/com.godot.game.GodotApp'])
for i in range(20):
 time.sleep(1)
 try:
  after=observe()
  if after['screen']=='home':break
 except Exception:pass
assert after['dew']==before['dew'] and after['profile']==before['profile']
(LOG/'native-progress-check.json').write_text(json.dumps(dict(gift_once=True,upgrade_purchase=True,cold_restart_same_profile=True,before=before,after=after),indent=2))
capture('native-cold-restart');print('NATIVE_GIFT_UPGRADE_RESTART_PASS',flush=True)
