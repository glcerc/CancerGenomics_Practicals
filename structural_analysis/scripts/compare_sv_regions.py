import csv
from pathlib import Path

base = Path("structural_analysis/results/sv_comparison")

with open(base / "sv_events.tsv") as f:
    events = list(csv.DictReader(f, delimiter="\t"))

def endpoints(record):
    result = [(record["chrom"], int(record["pos"]))]

    partner = record["partner"]
    if partner != "NA":
        chrom, pos = partner.rsplit(":", 1)
        result.append((chrom, int(pos)))

    return result

delly = [r for r in events if r["tool"] == "DELLY"]
manta = [r for r in events if r["tool"] == "Manta"]

matches = []

for d in delly:
    for m in manta:
        for a in endpoints(d):
            for b in endpoints(m):
                if a[0] != b[0]:
                    continue

                distance = abs(a[1] - b[1])

                if distance <= 100000:
                    matches.append({
                        "delly_type": d["svtype"],
                        "delly_position": "{}:{}".format(*a),
                        "manta_type": m["svtype"],
                        "manta_position": "{}:{}".format(*b),
                        "distance_bp": distance,
                    })

output = base / "nearby_breakpoints_100kb.tsv"

with open(output, "w", newline="") as f:
    writer = csv.DictWriter(
        f,
        fieldnames=[
            "delly_type", "delly_position",
            "manta_type", "manta_position", "distance_bp"
        ],
        delimiter="\t"
    )
    writer.writeheader()
    writer.writerows(matches)

print("=== Nearby breakpoints: +/-100 kb ===")
print("Matches:", len(matches))

for match in matches:
    print(
        match["delly_type"],
        match["delly_position"],
        "<=>",
        match["manta_type"],
        match["manta_position"],
        "distance:", match["distance_bp"], "bp"
    )

print("Saved:", output)
