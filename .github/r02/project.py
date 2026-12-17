from pathlib import Path
import sys,json
r=Path.cwd()
sys.path.insert(0,str(r/'scripts'))
import build_review as br,review_ledger as rl,review_impact as im,review_exchange as ex
assert br.ROOT==rl.ROOT==r
q='896a74238945'
read=lambda f:json.loads((r/f).read_bytes())
edition=read('reports/national_300_skeleton_index.json')['pinned_mirror_commit']
items=read('results/unified_defects_ledger.json')['items']
sem,_,events=br.semantic_records(r,edition)
rows=[x for x in items if x['source_channels']==['national_semantic_300'] and len(x['source_ids'])==1]
ids={x['primary_id'] for x in rows}
assert q in ids
groups=br.questions({'items':rows},[s for s in sem if s['id'] in ids],[],[],[])
for x in groups[0]:
 x.update(edition=edition,issue=br.ISSUE.get(x['dep'],1599))
linked={i for path in (r/'docs/review/links').glob('*.jsonl') for link in br.rows(path) for i in link['ids']}
assert q not in linked
groups[0]=[x for x in groups[0] if x['id'] not in linked]
byid={x['id']:x for x in groups[0]}
br.attach_events(byid,{k:v for k,v in events.items() if k in byid})
for x in groups[0]:x['key']=br.question_key(x)
data=dict(groups=groups,edition=edition)
s=im.decode(im.encode(im.snapshot(data,sys.argv[1])))
pk={x['id']:x for x in ex.packets(data)}
item=next(x for x in rows if x['primary_id']==q)
print(len(rows),len(pk),q in pk,pk.get(q,{}).get('key'),s['questions'][q]['theorems'],flush=True)
assert set(item['lean_theorems'])==im.roots(s['questions'][q])
out=Path(sys.argv[2])
(out/'snapshot.json').write_text(im.encode(s))
(out/'packet.jsonl').write_text(br.canonical(pk[q])+'\n')
(out/'row.json').write_text(br.canonical(item)+'\n')
