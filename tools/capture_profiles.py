"""Recapture three verified logical display profiles after a final APK correction."""
import subprocess,sys,time
from android_qa import adb,PKG,observe
profiles=[('tablet-10','1600x2560','300','2.5260416667','117.96875','45','1'),('tablet-7','1200x1920','320','1.85','100.5','48','0.99'),('phone','1080x1920','440','1.79375','55.6875','66','0.934')]
for kind,size,density,s,x,y,fit in profiles:
 adb(['shell','wm','size',size]);adb(['shell','wm','density',density])
 adb(['shell','am','force-stop',PKG]);started=int(adb(['shell','date','+%s']).strip())
 adb(['shell','am','start','-n',PKG+'/com.godot.game.GodotApp'])
 for _ in range(60):
  time.sleep(1)
  try:
   changed=int(adb(['shell','run-as',PKG,'stat','-c','%Y','files/runtime-observation.json']).strip())
   if changed>started+2 and observe()['screen']=='home':break
  except Exception:pass
 else:raise AssertionError('Fresh home observation never arrived: '+kind)
 time.sleep(4)
 subprocess.run([sys.executable,'tools/capture_set.py',kind,s,x,y,fit],check=True)
 print('FINAL_PROFILE_PASS',kind,flush=True)