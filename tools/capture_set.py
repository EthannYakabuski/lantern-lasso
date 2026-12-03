"""Capture a bounded set of actual UI screens; offline environment, ordinary input only."""
from android_qa import adb,observe,capture,input_cmd,LOG
import sys,time,json
kind=sys.argv[1];S,OX,OY,FIT=map(float,sys.argv[2:6])
def tap(x,y):input_cmd(['tap',str(round(OX+x*S)),str(round(OY+y*S))]);time.sleep(.8)
def back():input_cmd(['keyevent','4']);time.sleep(.8)
def shot(name):capture(kind+'-store-'+name)
def home():
 if observe()['screen']=='play':tap(450,864)
 if observe()['screen']=='pause':tap(270,552)
 if observe()['screen']=='result':
  before=observe();back();after=observe()
  assert after['profile'].get('rounds',0)==before['profile'].get('rounds',0)+1, 'Back must settle exactly once'
 assert observe()['screen']=='home',observe()['screen']
def menu(name,x,y):
 assert observe()['screen']=='home';tap(x,y*FIT+31);assert observe()['screen']==name
home();shot('04-woodland')
for name,x,y in [('glades',150,535),('workshop',150,611),('journal',150,687),('daily',380,535),('settings',270,771)]:
 menu(name,x,y)
 if name in ['workshop','journal']:shot('05-workshop' if name=='workshop' else '06-journal')
 else:capture(kind+'-qa-'+name)
 back();assert observe()['screen']=='home'
tap(270,395*FIT+36);assert observe()['screen']=='play'
if kind=='phone':
 before=observe();input_cmd(['keyevent','3']);time.sleep(1)
 adb(['shell','am','start','-n','com.piledrivegames.lanternlasso/com.godot.game.GodotApp']);time.sleep(1)
 paused=observe();assert paused['screen']=='pause' and paused['time']>=before['time']-2
 capture('final-native-background-paused');tap(270,465)
shot('01-campaign')
if kind=='phone':
 tap(450,864);tap(270,552);assert observe()['screen']=='result'
 before=observe();tap(270,550);after=observe()
 assert after['screen']=='result' and after['status']=='lost' and not after['ad']['active'] and after['dew']==before['dew']
 capture('final-native-reward-unavailable')
home()
tap(380,611*FIT+31);assert observe()['mode']=='endless' and observe()['screen']=='play';shot('02-midnight');home()
menu('daily',380,535);tap(270,654);assert observe()['mode']=='daily' and observe()['screen']=='play';shot('03-daily');home()
(LOG/(kind+'-capture-complete.json')).write_text(json.dumps(dict(profile=kind,ordinary_input=True,store_screens=6,final=observe()),indent=2))
print(kind+' SIX_SCREEN_SET_PASS',flush=True)
