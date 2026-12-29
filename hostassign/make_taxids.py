"""Write the hostassign input: every taxid in data/vv-clade-counts.tsv.gz (except root).

Names come from data/vv-taxonomy.tsv.gz. Output: hostassign/vv_taxids.tsv
"""

import csv
import gzip
from pathlib import Path

repo = Path(__file__).resolve().parent.parent
data = repo / "data"

taxids = set()
with gzip.open(data / "vv-clade-counts.tsv.gz", "rt") as fh:
    for r in csv.DictReader(fh, delimiter="\t"):
        taxids.add(r["taxid"])
taxids.discard("1")

names = {}
with gzip.open(data / "vv-taxonomy.tsv.gz", "rt") as fh:
    for r in csv.DictReader(fh, delimiter="\t"):
        names[r["taxid"]] = (r["name"], r["rank"])

out = repo / "hostassign" / "vv_taxids.tsv"
with open(out, "w", newline="") as fh:
    w = csv.writer(fh, delimiter="\t")
    w.writerow(["taxid", "tax_name", "rank"])
    for t in sorted(taxids, key=int):
        name, rank = names.get(t, ("", ""))
        w.writerow([t, name, rank])
print(f"wrote {len(taxids)} taxids to {out}")
