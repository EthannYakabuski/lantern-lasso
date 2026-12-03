"""Create and CRC-check a bounded handoff archive without caches, keys or raw saves."""
from pathlib import Path
import subprocess,hashlib,json,zipfile,datetime
R=Path(__file__).resolve().parents[1]
out=R/'build/delivery';out.mkdir(parents=True,exist_ok=True)
tracked=subprocess.check_output(['git','ls-files','-z'],cwd=R).decode().split('\0')
files={n:R/n for n in tracked if n}
for folder in ['build/site','build/android']:
 for p in (R/folder).rglob('*'):
  if p.is_file():files[p.relative_to(R).as_posix()]=p
for name in ['model-tests.json','web-validation.json','screenshots-conversion.json']:
 p=R/'build'/name
 if p.exists():files['build/'+name]=p
for n in files:
 assert not any(x in n for x in ['.private.','.keystore','.jks','.git/','build/signing','build/gradle','__pycache__']),n
manifest={'created_utc':datetime.datetime.now(datetime.timezone.utc).isoformat(),'commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=R).decode().strip(),'files':[{'file':n,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()} for n,p in sorted(files.items())]}
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
pkg=out/'lantern-lasso-review-package.zip'
with zipfile.ZipFile(pkg,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for n,p in sorted(files.items()):z.write(p,n)
 z.write(out/'manifest.json','DELIVERY_MANIFEST.json')
with zipfile.ZipFile(pkg) as z:
 assert z.testzip() is None
 assert len(z.namelist())==len(files)+1
report={'file':pkg.relative_to(R).as_posix(),'bytes':pkg.stat().st_size,'sha256':hashlib.sha256(pkg.read_bytes()).hexdigest(),'entries':len(files)+1,'crc_pass':True,'commit':manifest['commit']}
(out/'package-receipt.json').write_text(json.dumps(report,indent=2));print(json.dumps(report))