"""Bounded ordinary-touch acceptance journeys. Never changes game state or saves."""
from android_qa import adb,observe,capture,input_cmd,LOG
import math,time,json,sys
S=float(sys.argv[2]) if len(sys.argv)>2 else 2.0
OX=float(sys.argv[3]) if len(sys.argv)>3 else 0.0
OY=float(sys.argv[4]) if len(sys.argv)>4 else 117.0
def tap(x,y):input_cmd(['tap',str(round(OX+x*S)),str(round(OY+y*S))]);time.sleep(.7)
def loop(cx,cy,r=78):
 pts=[(round(OX+(cx+r*math.cos(math.tau*i/20))*S),round(OY+(cy+r*math.sin(math.tau*i/20))*S)) for i in range(21)]
 commands=['input motionevent DOWN %d %d'%pts[0]]+['input motionevent MOVE %d %d'%p for p in pts[1:]]+['input motionevent UP %d %d'%pts[-1]]
 (LOG/('action-'+str(time.time_ns())+'.json')).write_text(json.dumps(dict(kind='ordinary gesture',points=pts)))
 adb(['shell','; '.join(commands)]);time.sleep(.6)
def win():
 obs=observe()
 if obs['screen']=='pause':tap(270,465)
 elif obs['screen']=='home':tap(270,430)
 elif obs['screen']=='result':tap(270,677)
 for n in range(9):
  obs=observe()
  if obs['ad']['active']:raise RuntimeError('Ad needs visible close; stopping input')
  if obs['screen']=='result':break
  assert obs['screen']=='play',obs['screen']
  groups=[[m for m in obs['motes'] if m['color']==c] for c in range(3)]
  candidates=[]
  for group in groups:
   if len(group)<2:continue
   cx=sum(p['x'] for p in group)/len(group);cy=sum(p['y'] for p in group)/len(group)
   if any(math.hypot(m['x']-cx,m['y']-cy)<100 for m in obs['moths']):continue
   candidates.append((cx,cy))
  if not candidates:time.sleep(1);continue
  loop(*candidates[0])
  print(json.dumps({k:v for k,v in observe().items() if k not in ['motes','moths']}),flush=True)
 capture('touch-win-'+str(observe()['stage']))
 assert observe()['status']=='won','Live ordinary-input round did not win'
if sys.argv[1]=='win':win()
elif sys.argv[1]=='menus':
 assert observe()['screen']=='home'
 for name,xy in [('glades',(150,565)),('workshop',(150,642)),('journal',(150,720)),('records',(380,720)),('daily',(380,565)),('settings',(270,797))]:
  tap(*xy);capture('phone-'+name);assert observe()['screen']==name
  input_cmd(['keyevent','4']);time.sleep(.5);assert observe()['screen']=='home'
else:raise SystemExit('Unknown journey')
