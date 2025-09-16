#!/usr/bin/env python3
"""Measure in-memory size of AnnData objects"""

from __future__ import annotations

import csv
import traceback
from pathlib import Path

import anndata as ad
from pympler import asizeof

MANIFEST = Path("data/manifest.tsv")
OUT = Path("results/inmemory_python.tsv")


def main() -> int:
    OUT.parent.mkdir(parents=True, exist_ok=True)

    with MANIFEST.open("r", newline="") as mf, OUT.open("w", newline="") as of:
        reader = csv.reader(mf, delimiter="\t")
        writer = csv.writer(of, delimiter="\t")

        # Write header
        writer.writerow(["filename", "size_kb", "error"])

        # Skip header
        _ = next(reader, None)

        for row in reader:
            filename = row[0]
            filepath = Path("data") / filename

            print(f"Measuring: {filename}")

            try:
                adata = ad.read_h5ad(filepath)
                size_kb = asizeof.asizeof(adata) / 1000.0
                if size_kb >= 10:
                    size_out = f"{int(size_kb)}"
                else:
                    size_out = f"{size_kb:.1f}"
                writer.writerow([filename, size_out, ""])
            except Exception:
                tb = traceback.format_exc().splitlines()[-1]
                writer.writerow([filename, "", tb])

    print(f"Results written to {OUT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
