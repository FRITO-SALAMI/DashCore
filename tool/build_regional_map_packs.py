"""Build indexed offline road packages from an OSM PBF. Desktop build tool only.

Keeps OSM directionality and node-via turn restrictions. Geometry is read in
small viewport queries on Android; the complete country never becomes a Dart
object graph. OSM data remains subject to ODbL (see assets/maps/NOTICE.txt).
"""
import argparse, collections, gzip, hashlib, json, math, pathlib, sqlite3, unicodedata, pickle
import osmium
from shapely.geometry import shape, Point
from shapely.prepared import prep

KINDS = {'motorway','trunk','primary','secondary','tertiary','unclassified','residential','living_street','service',
         'motorway_link','trunk_link','primary_link','secondary_link','tertiary_link'}
REGIONS = [
 ('republica_dominicana', 'República Dominicana', 'country', [17.45,-72.03,19.96,-68.2], [18.4861,-69.9312]),
 ('santiago', 'Santiago de los Caballeros', 'city', [19.32,-70.82,19.57,-70.56], [19.4517,-70.697]),
 ('punta_cana', 'Punta Cana y Bávaro', 'city', [18.43,-68.58,18.83,-68.27], [18.65,-68.42]),
 ('puerto_plata', 'Puerto Plata', 'city', [19.68,-70.83,19.86,-70.54], [19.795,-70.688]),
 ('la_romana', 'La Romana', 'city', [18.34,-69.10,18.52,-68.84], [18.427,-68.973]),
 ('san_cristobal', 'San Cristóbal', 'city', [18.31,-70.20,18.52,-70.02], [18.418,-70.109]),
]
def distance(a,b):
 return math.hypot((a[0]-b[0])*111320,(a[1]-b[1])*105600)
def normal(s):
 return ''.join(c for c in unicodedata.normalize('NFKD',s.lower()) if not unicodedata.combining(c))
def cells(points):
 # Sample long segments too so a viewport cannot miss a road crossing it.
 out=set()
 for a,b in zip(points,points[1:]):
  steps=max(1,math.ceil(max(abs(a[0]-b[0]),abs(a[1]-b[1]))*200))
  for i in range(steps+1):
   t=i/steps;out.add(f'{math.floor((a[0]+(b[0]-a[0])*t)*100)}:{math.floor((a[1]+(b[1]-a[1])*t)*100)}')
 return out

class Extract(osmium.SimpleHandler):
 def __init__(self,boundary):
  super().__init__();self.boundary=prep(shape(boundary).buffer(.0001));self.ways=[];self.places=[];self.turns=[];self.chains=[]
 def node(self,n):
  name=n.tags.get('name');street=n.tags.get('addr:street');number=n.tags.get('addr:housenumber')
  if not name and not street:return
  if not self.boundary.covers(Point(n.location.lon,n.location.lat)):return
  label=f'{street} {number or ""}'.strip() if street else name
  if label:self.places.append((label,n.location.lat,n.location.lon))
 def way(self,w):
  if w.tags.get('highway') not in KINDS:return
  if w.tags.get('motor_vehicle',w.tags.get('vehicle',w.tags.get('access','yes'))) in ('no','private'):return
  pts=[]
  for n in w.nodes:
   if not n.location.valid():return
   pts.append((n.ref,round(n.lat,7),round(n.lon,7)))
  if len(pts)<2:return
  # Border-crossing ways are split into country-only stretches.
  stretches=[];current=[]
  for p in pts:
   if self.boundary.covers(Point(p[2],p[1])):current.append(p)
   else:
    if len(current)>1:stretches.append(current)
    current=[]
  if len(current)>1:stretches.append(current)
  one=w.tags.get('oneway','yes' if w.tags.get('junction')=='roundabout' or w.tags.get('highway')=='motorway' else 'no')
  direction=-1 if one=='-1' else 1 if one in ('yes','1','true') else 0
  name=w.tags.get('name','');kind=w.tags.get('highway')
  for pts in stretches:self.ways.append((w.id,name,kind,direction,pts))
  if name and stretches:
   p=stretches[0][len(stretches[0])//2];self.places.append((name,p[1],p[2]))
 def relation(self,r):
  if r.tags.get('type')!='restriction':return
  kind=r.tags.get('restriction:motorcar',r.tags.get('restriction',''))
  if not kind.startswith(('no_','only_')):return
  members={m.role:(m.type,m.ref) for m in r.members}
  if any(k not in members for k in ('from','to','via')):return
  if members['via'][0]!='n':
   sequence=[members['from'][1]]+[m.ref for m in r.members if m.role=='via' and m.type=='w']+[members['to'][1]]
   self.chains.append((sequence,int(kind.startswith('only_'))));return
  self.turns.append((members['via'][1],members['from'][1],members['to'][1],int(kind.startswith('only_'))))

def build(region,ways,places,turns,chains,out):
 id,name,kind,bounds,center=region;s,w,n,e=bounds
 selected=[]
 for way in ways:
  # Cities include a small approach margin; metadata retains the exact coverage.
  if kind=='country' or any(s<=p[1]<=n and w<=p[2]<=e for p in way[4]):selected.append(way)
 counts=collections.Counter(p[0] for way in selected for p in way[4])
 via={t[0] for t in turns};wayids={way[0] for way in selected}
 path=out/f'{id}-v1.sqlite';path.unlink(missing_ok=True)
 db=sqlite3.connect(path);db.executescript('''
 PRAGMA journal_mode=OFF; PRAGMA synchronous=OFF;
 CREATE TABLE metadata(key TEXT PRIMARY KEY,value TEXT NOT NULL);
 CREATE TABLE nodes(id INTEGER PRIMARY KEY,lat REAL,lon REAL,cell TEXT);
 CREATE INDEX node_cell ON nodes(cell);
 CREATE TABLE edges(id INTEGER PRIMARY KEY,src INTEGER,dst INTEGER,way INTEGER,length REAL,geometry TEXT);
 CREATE INDEX outgoing ON edges(src);
 CREATE TABLE restrictions(via INTEGER,from_way INTEGER,to_way INTEGER,only_turn INTEGER);
 CREATE INDEX turn_at ON restrictions(via,from_way);
 CREATE TABLE restriction_chains(sequence TEXT,only_turn INTEGER);
 CREATE TABLE ways(id INTEGER PRIMARY KEY,name TEXT,kind TEXT,geometry TEXT);
 CREATE TABLE way_cells(cell TEXT,way INTEGER,PRIMARY KEY(cell,way)) WITHOUT ROWID;
 CREATE TABLE places(name TEXT,normalized TEXT,lat REAL,lon REAL);
 CREATE INDEX place_name ON places(normalized);
 ''')
 for k,v in {'bounds':bounds,'center':center,'name':name,'format':'dcmap-sqlite-v1','attribution':'© OpenStreetMap contributors · ODbL'}.items():db.execute('INSERT INTO metadata VALUES(?,?)',(k,json.dumps(v,ensure_ascii=False)))
 graphnodes={}
 for index,(wid,label,roadkind,direction,pts) in enumerate(selected):
  coords=[[p[1],p[2]] for p in pts]
  db.execute('INSERT INTO ways VALUES(?,?,?,?)',(index,label,roadkind,json.dumps(coords,separators=(',',':'))))
  db.executemany('INSERT OR IGNORE INTO way_cells VALUES(?,?)',((c,index) for c in cells(coords)))
  start=0;length=0.
  for j in range(1,len(pts)):
   length+=distance(coords[j-1],coords[j])
   if j==len(pts)-1 or counts[pts[j][0]]>1 or pts[j][0] in via or length>=150:
    a,b=pts[start],pts[j];seg=coords[start:j+1]
    graphnodes[a[0]]=a[1:];graphnodes[b[0]]=b[1:]
    if direction>=0:db.execute('INSERT INTO edges(src,dst,way,length,geometry) VALUES(?,?,?,?,?)',(a[0],b[0],wid,length,json.dumps(seg,separators=(',',':'))))
    if direction<=0:db.execute('INSERT INTO edges(src,dst,way,length,geometry) VALUES(?,?,?,?,?)',(b[0],a[0],wid,length,json.dumps(seg[::-1],separators=(',',':'))))
    start=j;length=0.
 db.executemany('INSERT INTO nodes VALUES(?,?,?,?)',((id,a,b,f'{math.floor(a*100)}:{math.floor(b*100)}') for id,(a,b) in graphnodes.items()))
 db.executemany('INSERT INTO restrictions VALUES(?,?,?,?)',(t for t in turns if t[0] in graphnodes and t[1] in wayids and t[2] in wayids))
 db.executemany('INSERT INTO restriction_chains VALUES(?,?)',((json.dumps(seq),only) for seq,only in chains if all(w in wayids for w in seq)))
 seen=set();rows=[]
 for label,a,b in places:
  key=(label,round(a,4),round(b,4))
  if key in seen or not(s<=a<=n and w<=b<=e):continue
  seen.add(key);rows.append((label,normal(label),a,b))
 db.executemany('INSERT INTO places VALUES(?,?,?,?)',rows);db.commit()
 assert db.execute('PRAGMA integrity_check').fetchone()[0]=='ok'
 print(id,len(selected),'ways',len(graphnodes),'junctions',len(rows),'places',flush=True)
 db.close();archive=path.with_suffix('.sqlite.gz')
 with path.open('rb') as src,archive.open('wb') as dst:
  with gzip.GzipFile(filename='',mode='wb',fileobj=dst,mtime=0) as gz:
   while chunk:=src.read(1024*1024):gz.write(chunk)
 return dict(id=id,name=name,region_type=kind,bounds=bounds,center=center,version=1,archive_bytes=archive.stat().st_size,
             installed_bytes=path.stat().st_size,sha256=hashlib.sha256(archive.read_bytes()).hexdigest(),filename=archive.name,format='dcmap-sqlite-v1')

if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('pbf');p.add_argument('boundary');p.add_argument('output');args=p.parse_args()
 out=pathlib.Path(args.output);out.mkdir(parents=True,exist_ok=True)
 cache=out/'extraction.pickle'
 if cache.exists():ways,places,turns,chains=pickle.loads(cache.read_bytes())
 else:
  h=Extract(json.loads(pathlib.Path(args.boundary).read_text()));h.apply_file(args.pbf,locations=True,idx='flex_mem')
  ways,places,turns,chains=h.ways,h.places,h.turns,h.chains
  cache.write_bytes(pickle.dumps((ways,places,turns,chains)))
 print('Extracted',len(ways),'roads;',len(chains),'restriction chains',flush=True)
 catalog=[build(r,ways,places,turns,chains,out) for r in REGIONS]
 (out/'catalog.json').write_text(json.dumps(catalog,ensure_ascii=False,indent=2),encoding='utf-8')
 print(json.dumps(catalog,ensure_ascii=False),flush=True)
