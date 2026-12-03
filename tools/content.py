"""Deterministic original levels, achievement catalog, vector badges and music."""
from pathlib import Path
import json,math,wave,struct,random
R=Path(__file__).resolve().parents[1]
def write(name,text):
 p=R/name;p.parent.mkdir(parents=True,exist_ok=True);p.write_text(text,encoding='utf-8')
chapters=['First Glow','Moss Hollow','Fernfall','Moon Orchard','Silver Rain','Aurora Grove']
names=['A Spark at Dusk','Two Little Lights','The Golden Clearing','Mint Among Moss','A Gentle Duet','Lantern on the Path','The Thorn Visitor','A Circle of Friends','Across the Ferns','Three Colours Home','Under the Old Oak','Hollow Celebration','A Breeze Arrives','Thread the Gap','The Dancing Pair','Bright Little Islands','Twilight Chorus','Fernfall Festival','Moonlit Diamonds','Silver Wing Waltz','The Orchard Gate','Around the Watchers','Moonrise Gathering','The Orchard Wakes','Rain on the Leaves','Under Three Shadows','A Pocket of Warmth','The Patient Keeper','Midnight Lanterns','Shelter in the Storm','Aurora Invitation','The Light Between','A Ribbon of Stars','Last Light Before Dawn','The Long Embrace','The Woodland Awakes']
levels=[]
for i,name in enumerate(names):
 chapter=i//6; number=i+1
 colors=1 if i<3 else 2 if i<9 else 3
 count=8+4*(i%6//2)+chapter*4
 targets=[count if c<colors else 0 for c in range(3)]
 levels.append(dict(id=number,name=name,chapter=chapters[chapter],seed=120300+number*7919,targets=targets,seconds=80+chapter*10,moths=0 if i<6 else min(3,1+chapter//2),speed=0.48+chapter*.15+(i%6)*.025,wind=chapter>=2))
write('game/levels.json',json.dumps(levels,indent=2))
entries=[
 ('first_light','First Light','Light your first glade.','wins',1,False,5),
 ('six_lanterns','Six Lanterns','Complete six different campaign glades.','campaign',6,False,20),
 ('woodland_keeper','Woodland Keeper','Complete all 36 campaign glades.','campaign',36,False,100),
 ('little_gathering','Little Gathering','Gather 40 fireflies across finished rounds.','catches',40,True,10),
 ('golden_hundred','Golden Hundred','Gather 100 fireflies across finished rounds.','catches',100,True,20),
 ('night_of_lights','Night of Lights','Gather 1000 fireflies across finished rounds.','catches',1000,True,75),
 ('circle_maker','Circle Maker','Close 25 successful loops.','loops',25,True,15),
 ('silken_habit','Silken Habit','Close 250 successful loops.','loops',250,True,50),
 ('perfect_circle','Perfect Circle','Gather four fireflies in a single loop.','best_group',4,False,10),
 ('chain_reaction','Chain Reaction','Reach a chain of five loops in one round.','best_combo',5,False,20),
 ('ribbon_of_light','Ribbon of Light','Reach a chain of twelve loops in one round.','best_combo',12,False,50),
 ('gentle_hands','Gentle Hands','Win five rounds without catching a thorn moth.','clean',5,True,20),
 ('three_little_stars','Three Little Stars','Earn three stars in one campaign glade.','perfect',1,False,10),
 ('constellation','Constellation','Earn 72 campaign stars.','total_stars',72,False,75),
 ('well_equipped','Well Equipped','Purchase five keeper upgrades.','upgrades',5,True,25),
 ('keeper_apprentice','Keeper Apprentice','Reach keeper level five.','level',5,False,30),
 ('keeper_master','Keeper Master','Earn 5000 keeper experience.','xp',5000,True,75),
 ('daily_spark','Daily Spark','Complete a daily glade.','daily',1,False,10),
 ('seven_evenings','Seven Evenings','Complete daily glades on seven dates.','daily',7,True,50),
 ('midnight_magic','Midnight Magic','Score 5000 in one Midnight run.','endless_best',5000,False,75)]
ach=[dict(id=k,name=n,description=d,metric=m,threshold=t,type='INCREMENTAL' if inc else 'STANDARD',steps=t if inc else 0,revealed=True,points=p) for k,n,d,m,t,inc,p in entries]
boards=[dict(id='woodland_stars',name='Woodland Stars',description='Total best campaign stars out of 108.',metric='total_stars'),dict(id='midnight_light',name='Midnight Light',description='Best score in one Midnight run.',metric='endless_best'),dict(id='keeper_experience',name='Keeper Experience',description='Lifetime keeper experience.',metric='xp')]
for b in boards: b.update(order='LARGER_IS_BETTER',format='NUMERIC')
write('game/catalog.json',json.dumps(dict(schema=1,points_status='Proposed prototype points. Not imported to Play Console.',achievements=ach,leaderboards=boards),indent=2))
write('platform/config.json',json.dumps(dict(schema_version=1,admob=dict(test_mode=True,app_id='ca-app-pub-3940256099942544~3347511713',banner_unit_id='',interstitial_unit_id='',rewarded_unit_id='',tag_for_under_age_of_consent=False),play_games=dict(enabled=False,game_id='',achievements={a['id']:'' for a in ach},leaderboards={b['id']:'' for b in boards})),indent=2))
palette=['#ffc967','#80e5c3','#c3b1ff']
for i,a in enumerate(ach+boards):
 color=palette[i%3]; petals=''
 leaf_count=8+2*(i//12)
 for j in range(leaf_count):
  angle=j*math.tau/leaf_count; x=256+153*math.cos(angle); y=256+153*math.sin(angle)
  petals+=f'<ellipse cx="{x:.1f}" cy="{y:.1f}" rx="10" ry="24" fill="{color}" opacity=".5" transform="rotate({j*360/leaf_count+90} {x} {y})"/>'
 motif=''
 for j in range(1+i%4):
  x=256+(j-(i%4)/2)*43;y=228+(18 if j%2 else 0)
  motif+=f'<path d="M{x} {y-23} Q{x-39} {y-65} {x-27} {y-9} M{x} {y-23} Q{x+39} {y-65} {x+27} {y-9}" stroke="#fff3ca" stroke-width="9" fill="none"/><ellipse cx="{x}" cy="{y}" rx="13" ry="25" fill="{color}"/>'
 outline=['M170 343 Q256 295 342 343','M170 343 L256 308 L342 343','M176 340 Q256 400 336 340'][i//4%3]
 svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><defs><radialGradient id="bg"><stop stop-color="#295967"/><stop offset="1" stop-color="#081d2b"/></radialGradient><linearGradient id="gold" x2="1" y2="1"><stop stop-color="#ffebb1"/><stop offset=".5" stop-color="#cb9140"/><stop offset="1" stop-color="#fff3cc"/></linearGradient></defs><rect width="512" height="512" rx="104" fill="#0b2633"/><circle cx="256" cy="256" r="224" fill="url(#bg)" stroke="url(#gold)" stroke-width="13"/><circle cx="256" cy="256" r="197" fill="none" stroke="{color}" opacity=".4" stroke-width="3"/>{petals}<path d="M180 145 Q256 82 332 145 L350 352 Q256 395 162 352Z" fill="#09242f" stroke="url(#gold)" stroke-width="11"/><path d="M190 154 L322 154 M183 356 L329 356" stroke="{color}" stroke-width="6"/>{motif}<path d="{outline}" fill="none" stroke="{color}" stroke-width="9" stroke-linecap="round"/><circle cx="256" cy="101" r="17" fill="none" stroke="url(#gold)" stroke-width="8"/></svg>'
 write('assets/badges/'+a['id']+'.svg',svg)
# Original soft mallet motifs and pads; no external music or licenses needed.
rate=22050; length=16
for track in range(7):
 rng=random.Random(track+30); notes=[196,246.94,293.66,329.63,392,493.88]; root=2**((track%3-1)*2/12)
 samples=[]
 for j in range(rate*length):
  t=j/rate;beat=int(t*2);age=t-beat/2;freq=notes[(beat*3+track)%len(notes)]*root
  melody=math.sin(2*math.pi*freq*age)*math.exp(-age*9)*.11
  pad=sum(math.sin(2*math.pi*f*root*t) for f in [98,146.83,196])*.018
  env=min(1,t/.25,(length-t)/.25)
  samples.append(int(max(-1,min(1,(melody+pad)*env))*32767))
 p=R/f'assets/audio/music-{track}.wav'
 with wave.open(str(p),'wb') as f: f.setnchannels(1);f.setsampwidth(2);f.setframerate(rate);f.writeframes(struct.pack('<'+'h'*len(samples),*samples))
write('docs/ASSETS.md','Kenney CC0 UI Pack (font/buttons/stars), Particle Pack (firefly glow), Interface Sounds (click/capture/error/win). Original notices preserved in LICENSES. Seven original 16-second synthesized mallet/pad loops generated by tools/content.py. Original vector lantern badge family generated from this script. Forest illustration: OpenAI built-in imagegen, December 3, 2026; portrait quiet teal woodland framed by trees and warm hanging lanterns, no text.\n')
print('Created 36 glades, 20 achievements, 3 boards, 23 SVG badges and 7 original music loops.')
