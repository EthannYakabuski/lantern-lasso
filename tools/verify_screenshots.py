"""Validate screenshot delivery bytes, provenance and conservative store dimensions."""
from pathlib import Path
import json,hashlib,struct
from build_achievement_import import validate_png
R=Path(__file__).resolve().parents[1]
expected=json.loads((R/'build/android/lantern-lasso-test.apk.json').read_text())['sha256']
items=[]
for kind in ['phone','tablet-7','tablet-10']:
 files=sorted((R/'marketing/screenshots'/kind).glob('*.png'))
 assert len(files)==6,(kind,len(files))
 for p in files:
  b=p.read_bytes();validate_png(b,p.name,None);w,h=struct.unpack('>II',b[16:24])
  assert b[24:26]==bytes([8,2]) and min(w,h)>=320 and max(w,h)<=3840 and max(w,h)<=2*min(w,h)
  source=R/'build/qa'/f'{kind}-store-{p.name}'
  receipt=json.loads(source.with_suffix('.json').read_text())
  assert receipt['apk_sha256']==expected
  assert receipt['png_sha256']==hashlib.sha256(source.read_bytes()).hexdigest()
  assert receipt['observation']['screen'] in ['home','play','workshop','journal']
  item=dict(file=p.relative_to(R).as_posix(),width=w,height=h,sha256=hashlib.sha256(b).hexdigest(),captured_apk_sha256=expected,source_png_sha256=receipt['png_sha256'],capture_utc=receipt['utc'],screen=receipt['observation']['screen'],mode=receipt['observation']['mode'],encoding='24-bit RGB; lossless conversion of opaque framebuffer pixels',alt=p.stem[3:].replace('-',' ')+' in Lantern Lasso')
  items.append(item)
report=dict(result='PASS',count=len(items),apk_sha256=expected,physical_devices_tested=False,profiles='Logical read-only Android emulator profiles',store_reference='https://support.google.com/googleplay/android-developer/answer/9866151?hl=en',items=items)
(R/'marketing/screenshots/provenance.json').write_text(json.dumps(report,indent=2))
print(json.dumps(dict(result='PASS',screenshots=len(items),apk_sha256=expected)))
