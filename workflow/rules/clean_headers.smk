from pathlib import Path

rule clean_headers:
    input:
        fasta=lambda wc: (
            str(Path(IN_DIR) / wc.relpath) + ".gz"
            if Path(str(Path(IN_DIR) / wc.relpath) + ".gz").exists()
            else str(Path(IN_DIR) / wc.relpath)
        )
    output:
        fasta=str(Path(OUT_CLEAN_HEADERS) / "{relpath}")
    log:
        str(Path(LOGS_DIR) / "clean_headers" / "{relpath}.log")
    shell:
        r"""
        mkdir -p "$(dirname {output.fasta})" "$(dirname {log})"
        python - <<'PY' 1> {log} 2>&1
import re, gzip
from pathlib import Path

in_path = "{input.fasta}"
out_fa  = Path("{output.fasta}")

ALLOWED_KEYS = ("OS", "OX", "GN", "PE", "SV", "chain", "range")
key_re = re.compile(r"\b(" + "|".join(map(re.escape, ALLOWED_KEYS)) + r")=")

def sanitize_value(v: str) -> str:
    v = v.strip()
    v = v.replace("|", "_")
    v = v.replace("(", "").replace(")", "")
    v = v.replace("/", "_")
    v = re.sub(r"[ \t]+", "_", v)
    v = re.sub(r"_+", "_", v)
    return v.strip("_")

def find_structured_start(rest: str):
    best = None
    for k in ALLOWED_KEYS:
        i = rest.find(k + "=")
        if i != -1:
            best = i if best is None else min(best, i)
    return best

def parse_kv_fields(s: str):
    matches = list(key_re.finditer(s))
    fields = []
    for i, m in enumerate(matches):
        key = m.group(1)
        val_start = m.end()
        val_end = matches[i+1].start() if i+1 < len(matches) else len(s)
        val = s[val_start:val_end]
        fields.append(key + "=" + sanitize_value(val))
    return fields

def opener(path: str):
    if path.endswith(".gz"):
        return gzip.open(path, "rt", encoding="utf-8", errors="replace")
    return open(path, "rt", encoding="utf-8", errors="replace")

out_fa.parent.mkdir(parents=True, exist_ok=True)

with opener(in_path) as fin, out_fa.open("w", encoding="utf-8") as fout:
    for line in fin:
        if not line.startswith(">"):
            fout.write(line)
            continue

        hdr = line[1:].rstrip("\n").rstrip(";").rstrip(".")
        parts = hdr.split(None, 1)
        id_part = parts[0]
        rest = parts[1] if len(parts) > 1 else ""

        start = find_structured_start(rest)
        if start is None:
            fout.write(">" + id_part + "\n")
            continue

        kv_fields = parse_kv_fields(rest[start:].strip())
        if not kv_fields:
            fout.write(">" + id_part + "\n")
            continue

        fout.write(">" + "|".join([id_part] + kv_fields) + "\n")

print("OK: wrote " + str(out_fa))
PY
        """