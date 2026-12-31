"""Summarize real Rev3/Rev4 log counters. No claim about visual completion."""
from collections import Counter
import re
import sys
from pathlib import Path
lines = Path(sys.argv[1]).read_text(encoding="utf-8", errors="replace").splitlines()
counts, operations, maxima = Counter(), Counter(), Counter()
native = 0
for line in lines:
    if line.startswith("EXECUTOR done=1 native=1"):
        native += 1
    m = re.match(r"(RAISE|LOWER|FLATTEN|SMOOTH|SLOPE|RESET|UNDO|REDO|RESTORE) status=0\b", line)
    if m:
        operations[m.group(1)] += 1
    if line.startswith("MERGED published="):
        for k, v in re.findall(r"(\w+)=(\d+)", line):
            if k.endswith("Ms") or k == "pending":
                maxima[k] = max(maxima[k], int(v))
            else:
                counts[k] += int(v)
print("lines:", len(lines), "successful native terrain calls:", native)
print("operations:", dict(operations))
print("event sums:", dict(counts))
print("interval maxima:", dict(maxima))
