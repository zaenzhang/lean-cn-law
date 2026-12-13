"""Fork-only experiment: check derived artifacts against a pinned parent or fresh replay."""
import json,sys,copy,subprocess,hashlib,tempfile
from pathlib import Path
from unittest.mock import patch
sys.path.insert(0,str(Path.cwd()/"scripts"))
import national_z3_sweep as z
from sweep_reports import VERDICT_ZH
from china_law_mirror import verify_pinned_mirror, PINNED_COMMIT
from collections import Counter
import z3
base="d3f8cb27fe1615457c188b341a5dfe42ee421fc2"
def canonical(r):return json.dumps(r,sort_keys=True,ensure_ascii=False,separators=(',',':'),allow_nan=False)
def digest(b):return hashlib.sha256(b).hexdigest()
def pinned(path):return subprocess.check_output(['git','show',base+':'+path.relative_to(z.ROOT).as_posix()])
def select(rows):return [r for r in rows if r.get("verdict") in VERDICT_ZH and not r.get("skeptic_error")]
def read(b):return [json.loads(l) for l in b.splitlines() if l.strip()]
def diff(exp,got):
    if got is None:return "missing input"
    if len(set(r['id'] for r in got))!=len(got):return "duplicate"
    if {r['id'] for r in exp}!={r['id'] for r in got}:return "identity"
    if {canonical(r) for r in exp}!={canonical(r) for r in got}:return "content"
    return "accept"
data={}
def test(name,actual,expected,old=None):
    data[name]=dict(observed=actual,expected=expected,offline=old)
    print(name,actual,expected,old,flush=True)
def write():
    Path('evidence.json').write_text(json.dumps(data,ensure_ascii=False,indent=2))
parent=z.SEMANTIC_SURVIVED_PATH.with_name("all_screened.jsonl")
rows=read(pinned(parent))
expected=select(rows)
actual=z.load_semantic_audit_records()
assert len(set(x['id'] for x in rows))==len(rows)
data["inputs"]=dict(base=base,mirror=PINNED_COMMIT,z3=z3.get_version_string(),screened=len(rows),selected=len(expected),parent_sha=digest(pinned(parent)),counts=dict(Counter(r['verdict'] for r in rows)))
def review(source,output):
    if source is None or digest(source)!=data["inputs"]["parent_sha"]:return "untrusted parent"
    return diff(select(read(source)),output)
source=parent.read_bytes()
outs=[('normal',actual,'accept'),('reorder',actual[::-1],'accept'),('empty',[],'identity'),('missing',None,'missing input'),('duplicate',actual[:-1]+actual[:1],'duplicate'),('swap',actual[:-1]+[next(x for x in rows if x not in expected)],'identity'),('edit',[dict(actual[0],quote='changed')]+actual[1:],'content')]
for name,out,expect in outs:test('review '+name,review(source,out),expect)
test('parent and output cleared',review(b'',[]),'untrusted parent')
test('missing parent',review(None,[]),'untrusted parent')
negative=[x for x in rows if x['verdict']=='DISPROVED_FALSE_POSITIVE']
test('legitimate empty from negative subset',diff(select(negative),[]),'accept')
assert negative
data['negative_subset']=len(negative)
write()
verify_pinned_mirror(Path(sys.argv[1]),scopes=('宪法','法律','决定'))
replayed=z.run_national_z3_sweep(Path(sys.argv[1]))
gold=replayed['findings']
orig=json.loads(z.OUT_JSON.read_bytes())
fs=orig['findings']
data['replay']={str(path.name):dict(exact=path.read_bytes()==text.encode(),sha=digest(text.encode())) for path,text in [(z.OUT_JSON,z.render_json_text(replayed)),(z.OUT_CSV,z.render_csv_text(gold)),(z.OUT_REPORT,z.render_report_md(replayed))]}
data['scope']={k:replayed['summary'][k] for k in ['live_statutes_scanned','articles_scanned','paragraphs_scanned','total_findings']}
print(data['replay'],data['scope'],flush=True)
write()
def compare(rs):
    def normalized(r):return dict(r,z3_witness=json.loads(r['z3_witness']))
    return diff(list(map(normalized,gold)),list(map(normalized,rs)))
def offline(rs):
    p=copy.deepcopy(orig);p['findings']=rs
    dist,n=z._finding_statistics(rs)
    p['summary'].update(dist,total_findings=len(rs),z3_only_missed_by_dual_llm=n)
    with tempfile.TemporaryDirectory() as d,patch.multiple(z,OUT_JSON=Path(d)/'a',OUT_CSV=Path(d)/'b',OUT_REPORT=Path(d)/'c'):
        for path,text in [(z.OUT_JSON,z.render_json_text(p)),(z.OUT_CSV,z.render_csv_text(rs)),(z.OUT_REPORT,z.render_report_md(p))]:path.write_bytes(text.encode())
        return z.check_committed_outputs()
test("real",compare(fs),"accept",offline(fs))
test("order",compare(fs[::-1]),"accept")
test("duplicate",compare(fs[:-1]+fs[:1]),"duplicate")
i=next(i for i,f in enumerate(fs) if f['id']=='5ae7d687730c')
for label,vals in [('remove only',fs[:i]+fs[i+1:]),('same count new id',fs[:i]+[dict(fs[i],id='111111111111')]+fs[i+1:])]:
    test(label,compare(vals),'identity',offline(vals))
w=json.loads(fs[i]['z3_witness'])
for x in [99,100,101,0,5000000]:
    vals=copy.deepcopy(fs)
    vals[i]['z3_witness']=json.dumps(dict(w,base_x_fen=x),sort_keys=True)
    test('x='+str(x),compare(vals),'accept' if x==100 else 'content',offline(vals))
mut=Counter()
details=[]
for j,r in enumerate(fs):
    verdict=compare(fs[:j]+fs[j+1:])
    mut['drop '+verdict]+=1
    details.append(dict(id=r["id"],kind=r["kind"],change="delete",verdict=verdict))
    obj=json.loads(r['z3_witness'])
    for k,v in obj.items():
        new=not v if type(v)==bool else v+1 if type(v) in (float,int) else v+'1' if type(v)==str else v+v if isinstance(v,list) else 0
        if new==v:continue
        row=dict(r,z3_witness=json.dumps(dict(obj,**{k:new})))
        verdict=compare(fs[:j]+[row]+fs[j+1:])
        mut['edit '+verdict]+=1
        details.append(dict(id=r["id"],kind=r["kind"],change=k,before=v,after=new,verdict=verdict))
data['details']=details
data['mutations']=dict(mut)
print(mut)
write()
assert all(x['exact'] for x in data['replay'].values())
assert all(v['observed']==v['expected'] for v in data.values() if isinstance(v,dict) and 'expected' in v)
assert set(mut)=={'drop identity','edit content'}
