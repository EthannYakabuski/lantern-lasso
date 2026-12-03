"""Check tracked source for accidental keys, private paths and plugin drift."""
from pathlib import Path
import subprocess,json,hashlib,re
R=Path(__file__).resolve().parents[1]
files=subprocess.check_output(['git','ls-files','-z'],cwd=R).decode().split('\0')
failures=[];count=0
for name in filter(None,files):
 p=R/name;count+=1
 if any(x in name for x in ['.private.','.keystore','.jks','.env','build/gradle','build/signing']):failures.append(name+': private path')
 if p.stat().st_size<2000000 and p.suffix.lower() in ['.gd','.py','.json','.md','.txt','.yml','.cfg','.godot']:
  text=p.read_text(errors='replace')
  if re.search(r'gh[pousr]_[A-Za-z0-9]{30,}|sk-[A-Za-z0-9]{32,}|BEGIN (RSA |EC )?PRIVATE KEY',text):failures.append(name+': credential-like bytes')
  if re.search(r'[A-Z]:[/\\]Users[/\\][^/\\\s]+',text):failures.append(name+': local home path')
for item in json.loads((R/'platform/plugin-binaries.json').read_text())['libraries']:
 p=R/item['path']
 if hashlib.sha256(p.read_bytes()).hexdigest()!=item['sha256']:failures.append(item['path']+': plugin hash drift')
config=json.loads((R/'platform/config.json').read_text())
assert config['admob']['test_mode'] and not config['play_games']['enabled']
assert all(not x for sec in ['achievements','leaderboards'] for x in config['play_games'][sec].values())
print(json.dumps(dict(files=count,failures=failures,scope='Tracked-source pattern scan and retained plugin hashes')))
raise SystemExit(bool(failures))
