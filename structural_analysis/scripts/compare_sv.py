import csv
import re
import subprocess
from collections import Counter
from pathlib import Path

base = Path("structural_analysis")
out = base / "results/sv_comparison"
out.mkdir(parents=True, exist_ok=True)

inputs = {
    "DELLY": base / "results/delly/delly_somatic_PASS.bcf",
    "Manta": base / "results/manta/manta_somatic_PASS.vcf.gz",
}

def chrom_name(chrom):
    return chrom[3:] if chrom.startswith("chr") else chrom

def parse_info(text):
    result = {}
    for field in text.split(";"):
        if "=" in field:
            key, value = field.split("=", 1)
            result[key] = value
    return result

def get_partner(chrom, pos, alt, info, svtype):
    # Breakend partner coordinates are usually encoded in ALT.
    m = re.search(r"[\[\]]([^:\[\]]+):(\d+)[\[\]]", alt)
    if m:
        return chrom_name(m.group(1)), int(m.group(2))

    end = info.get("END")
    chrom2 = info.get("CHR2", chrom)

    if end and end.isdigit():
        return chrom_name(chrom2), int(end)

    return None

def event_key(record):
    endpoints = [record["first"], record["second"]]
    return tuple(sorted(endpoints)) if record["second"] else None

def load(tool, path):
    result = subprocess.run(
        ["bcftools", "view", "-H", str(path)],
        stdout=subprocess.PIPE, stderr=subprocess.PIPE, universal_newlines=True, check=True
    )

    records = []
    for line in result.stdout.splitlines():
        f = line.split("\t")
        info = parse_info(f[7])

        chrom = chrom_name(f[0])
        pos = int(f[1])
        svtype = info.get("SVTYPE", "UNKNOWN")
        partner = get_partner(chrom, pos, f[4], info, svtype)

        records.append({
            "tool": tool,
            "chrom": chrom,
            "pos": pos,
            "id": f[2],
            "type": svtype,
            "qual": f[5],
            "first": (chrom, pos),
            "second": partner,
        })

    return records

def same_event(a, b, tolerance=1000):
    if a["type"] != b["type"]:
        return False
    if a["second"] is None or b["second"] is None:
        return False

    def close(x, y):
        return x[0] == y[0] and abs(x[1] - y[1]) <= tolerance

    return (
        close(a["first"], b["first"]) and
        close(a["second"], b["second"])
    ) or (
        close(a["first"], b["second"]) and
        close(a["second"], b["first"])
    )

def unique_events(records):
    seen = set()
    unique = []

    for r in records:
        # Collapse duplicate representations of the same BND pair.
        if r["type"] == "BND" and r["second"]:
            key = (r["type"], event_key(r))
            if key in seen:
                continue
            seen.add(key)

        unique.append(r)

    return unique

def coordinate(point):
    return f"{point[0]}:{point[1]}" if point else "NA"

data = {
    tool: load(tool, path)
    for tool, path in inputs.items()
}

events = {
    tool: unique_events(records)
    for tool, records in data.items()
}

with open(out / "sv_events.tsv", "w", newline="") as f:
    writer = csv.writer(f, delimiter="\t")
    writer.writerow([
        "tool", "svtype", "chrom", "pos",
        "partner", "qual", "record_id"
    ])

    for tool, records in events.items():
        for r in records:
            writer.writerow([
                tool, r["type"], r["chrom"], r["pos"],
                coordinate(r["second"]), r["qual"], r["id"]
            ])

matches = []
for d in events["DELLY"]:
    for m in events["Manta"]:
        if same_event(d, m):
            matches.append((d, m))

with open(out / "matched_sv.tsv", "w", newline="") as f:
    writer = csv.writer(f, delimiter="\t")
    writer.writerow([
        "svtype", "delly_position", "delly_partner",
        "manta_position", "manta_partner"
    ])

    for d, m in matches:
        writer.writerow([
            d["type"],
            coordinate(d["first"]),
            coordinate(d["second"]),
            coordinate(m["first"]),
            coordinate(m["second"])
        ])

print("=== DELLY vs Manta ===")
for tool in inputs:
    print(f"\n{tool}")
    print("PASS records:", len(data[tool]))
    print("Events after exact BND-pair deduplication:",
          len(events[tool]))
    print("SV types:", dict(Counter(r["type"] for r in events[tool])))

print("\nPotential matches (same SV type, both endpoints +/-1 kb):",
      len(matches))

for d, m in matches:
    print(
        d["type"],
        coordinate(d["first"]),
        coordinate(d["second"]),
        "<=>",
        coordinate(m["first"]),
        coordinate(m["second"])
    )

print("\nSaved:")
print(out / "sv_events.tsv")
print(out / "matched_sv.tsv")
