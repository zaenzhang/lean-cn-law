"""Run in the fork on the pinned candidate tree. No tracked output writes."""
import hashlib, json, sys, tempfile, subprocess, types, copy, collections
from pathlib import Path
sys.path.insert(0,str(Path.cwd()/"scripts"))
import national_z3_sweep as z, evaluate_elements as e
base="d3f8cb27fe1615457c188b341a5dfe42ee421fc2"
def module(name):
    m=types.ModuleType(name)
    m.__file__=str(Path("scripts", name+".py").resolve())
    exec(subprocess.check_output(["git","show",base+":scripts/"+name+".py"]),m.__dict__)
    return m
oldz,olde=module("national_z3_sweep"),module("evaluate_elements")
records=[]
def record(case,expect,a,b):
    print(case,expect,str(a)[:120],str(b)[:120],flush=True)
    records.append(dict(case=case,expected=expect,base=a,candidate=b))
original=json.loads(z.OUT_JSON.read_bytes())
def check(m,case):
    p=copy.deepcopy(original)
    s,fs=p["summary"],p["findings"]
    f=next(x for x in fs if x["id"]=="5ae7d687730c")
    w=json.loads(f["z3_witness"])
    with tempfile.TemporaryDirectory() as tmp:
        for k in ("OUT_JSON","OUT_REPORT","OUT_CSV"):
            setattr(m,k,Path(tmp)/getattr(m,k).name)
        backup={}
        if case.startswith("missing:") or case.startswith("empty:"):
            k=case.split(":")[1]
            backup[k]=getattr(m,k)
            setattr(m,k,Path(tmp)/"source.jsonl")
            if case.startswith("empty"):getattr(m,k).write_bytes(b"")
        if case in ["drop","drop+counts"]:
            fs.remove(f)
            dist,n=m._finding_statistics(fs)
            s.update(dist,total_findings=len(fs),z3_only_missed_by_dual_llm=n)
        if case=="drop+counts":
            for k in keys:s[k]=1 if k in keys[:2] else 0
        if case in keys:s[case]+=1
        if case=="bool":s["tension_period_pairs_screened"]=True
        if case=="remove key":del w["base_x_fen"]
        if case=="false as int":w["base_x_fen"]=False
        if case=="wrong value":w["base_x_fen"]+=1
        if case in ["remove key","false as int","wrong value"]:f["z3_witness"]=json.dumps(w)
        if case.startswith("json:"):f["z3_witness"]=case[5:]
        for path,text in [(m.OUT_JSON,m.render_json_text(p)),(m.OUT_CSV,m.render_csv_text(fs)),(m.OUT_REPORT,m.render_report_md(p))]:
            path.write_bytes(text.encode())
        try:return m.check_committed_outputs()
        finally:
            for k,v in backup.items():setattr(m,k,v)
keys=["articles_scanned","paragraphs_scanned","numeric_catalog_rows_ingested","tension_candidates_screened","tension_period_pairs_screened"]
for c in ["control","drop","drop+counts","bool","remove key","false as int","wrong value",*keys,
          *["json:"+x for x in ["null","{}","[]","false","0",'"x"',"not-json"]],
          *[a+":"+k for k in ("NUMERIC_CATALOG_PATH","TENSION_CATALOG_PATH","SEMANTIC_SURVIVED_PATH") for a in ("missing","empty")]]:
    expect="accept" if c=="control" else "limit" if c in ("drop","wrong value","empty:SEMANTIC_SURVIVED_PATH") else "reject"
    record(c,expect,check(oldz,c),check(z,c))
ss=json.loads(e.INDEX.read_bytes())["statutes"]
laws={r["law_id"]:r for r in ss}
dump=e.export(ss)
print("Lean export SHA256",hashlib.sha256(dump).hexdigest())
pred=e.read_export(dump,laws,json.loads(e.COVERAGE.read_bytes()))
rows=e.load_reference(e.REF.read_bytes(),laws)
print("corpus",len(laws),len(pred),sum(map(len,pred.values())),len(rows))
def score(m,i,change,blank):
    r=rows.copy()
    r[i]=dict(r[i],**change)
    try:
        checked=m.load_reference(("\n".join(map(json.dumps,r))).encode(),laws)
        g=m.evaluate(checked,{} if blank else pred,laws)[0]["core"]
        return {k:g[k] for k in ("paragraphs","predicted_rules","uncovered_paragraphs")}
    except ValueError as ex:return str(ex)
supp=next(i for i,r in enumerate(rows) if r["split"]=="supplement")
for c,i,x in [("real",0,{}),("no predictions",0,{}),("article",0,dict(article="999999")),("insert",0,dict(article="1221-99999")),("para",0,dict(para=999999)),("supplement",supp,dict(para=999999)),("zero",0,dict(para=0)),("wrong source",0,dict(mirror_path="法律/民法典/第1条.md")),("edition",0,dict(effective_date="1900-01-01")),("duplicate",0,dict(rows[1])),("bad law",0,dict(law_id="cn_99_999"))]:
    def run(m):
        try:return score(m,i,x,c=="no predictions")
        except KeyError as ex:return "KeyError "+str(ex)
    record(c,"reject" if x else "accept",run(olde),run(e))
Path("results-cloud.json").write_text(json.dumps(records,ensure_ascii=False,indent=2))
for r in records:
    a=r["candidate"]
    if r["expected"]!="limit":assert (a==[] or isinstance(a,dict))==(r["expected"]=="accept"),r
