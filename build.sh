#!/usr/bin/env bash
# Regenerate the HTML docs and validate the example against the shapes.
# Needs: pip install rdflib pyshacl pylode
set -euo pipefail
cd "$(dirname "$0")"
pylode -p ontpub kb.ttl -o kb/index.html
python3 - <<'PY'
from rdflib import Graph
from pyshacl import validate
o = Graph().parse("kb.ttl")
s = Graph().parse("shapes/kb-shapes.ttl")
d = Graph().parse("examples/example.ttl")
ok, _, report = validate(d + o, shacl_graph=s, inference="none")
print("example conforms:", ok)
if not ok:
    print(report)
    raise SystemExit(1)
PY
