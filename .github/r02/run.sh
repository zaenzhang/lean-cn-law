set -euo pipefail
repo="$1"
work=$(mktemp -d)
out=$PWD/replay97
a=390e699a98e6eb8d73b3ae15485c841d999d2d59
b=3c7ceb62ab78f73d95ffc3ee9ab1d4d8dc4e5080
tool=dbd8067789bc256815ee0cc6a978b8291a6a6ddd
test "$(git -C "$repo" rev-parse "$b^1")" = "$a"
for sha in "$a" "$b"; do
  mkdir "$work/$sha"
  git -C "$repo" archive "$sha" reports results docs/review CnLaw | tar -x -C "$work/$sha"
  git -C "$repo" archive "$tool" scripts | tar -x -C "$work/$sha"
  script=$PWD/.github/r02/project.py
  (cd "$work/$sha"; python3 -I -B "$script" "$sha" .)
done
python3 -I -B - "$work/$a" "$work/$b" "$out" <<'PY'
import json, sys
from pathlib import Path
x,y,out=map(Path,sys.argv[1:])
sys.path.insert(0,str(y/'scripts'))
import review_impact as impact, review_queue as queue
a,b=[impact.decode((p/'snapshot.json').read_text()) for p in (x,y)]
old,new=[json.loads((p/'packet.jsonl').read_bytes()) for p in (x,y)]
assert old['id']==new['id']=='896a74238945' and old['edition']==new['edition']
assert set(a['questions'])==set(b['questions']) and len(a['questions'])==351
report=impact.compare(a,b)
assert list(report['affected'])==[new['id']]
manifest,packets=queue.build_bundle(a,b,report,[new])
assert packets==[new] and not manifest['excluded']
assert not queue.build_bundle(a,b,report,[old])[1]
queue.write_bundle(out,manifest,packets)
PY
(cd "$out"; sha256sum -c - <<'HASH'
9f2dc726cf042ea658a6a7721933827009f70f32ebb77f66adca68bd3dc0ecec  manifest.json
415ae3750cd701a675cfddc12931be505b1629a8f4510b100fd12b8c24e64a49  questions.jsonl
HASH
)
