"""Cross-check one minimum-witness contract against integer arithmetic and Z3."""
from pathlib import Path
import json,sys,z3
sys.path.insert(0,str(Path.cwd()/"scripts"))
import national_z3_sweep as sweep
r=next(x for x in json.load(open(sweep.OUT_JSON))["findings"] if x["id"]=="5ae7d687730c")
inv,=sweep.scan_class_a_sentence(r["words"])[0]
assert (inv["subkind"],inv["prop_hi"],inv["fix_hi_fen"])==("zero_fallback_inversion",10,50000000)
# Independently restate this model's minimum, in fen, without reusing Optimize.
x=z3.Int('x')
def inversion(v):return z3.And(v>=100,10*v<50000000)
checks=[]
for v in [0,1,99,100,101,4999999,5000000,5000001]:
    feasible=z3.is_true(z3.simplify(inversion(v)))
    s=z3.Solver()
    s.add(inversion(x),x<v)
    result=s.check()
    assert result!=z3.unknown
    minimal=feasible and result==z3.unsat
    assert feasible==(100<=v<5000000)
    assert minimal==(v==inv["z3"]["witness_x_fen"])
    checks.append(dict(fen=v,feasible=feasible,minimum=minimal,ceiling=10*v))
print(checks)
Path("minimum.json").write_text(json.dumps(checks,indent=2))
