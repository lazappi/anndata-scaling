#!/usr/bin/env python3
"""Generate synthetic AnnData H5AD files with sparse X matrices

- Series A: 20,000 variables, varying observations [1k,5k,10k,50k,100k,200k,...]
- Series B: 50,000 observations, varying variables [1k,5k,10k,20k,50k,...]
"""

from __future__ import annotations

import csv
from pathlib import Path

import anndata as ad
import numpy as np
import scipy.sparse as sp

OUTDIR = Path("data")
DENSITY = 0.15
SEED = 1


def short_num(n: int) -> str:
    """Return a compact string for large integers using 'k' for thousands."""
    if n >= 1000:
        if n % 1000 == 0:
            return f"{n // 1000}k"
        else:
            v = n / 1000
            return f"{v:.1f}k"
    return str(n)


def generate_h5ad(
    n_obs: int,
    n_vars: int,
    density: float,
    outpath: Path,
    seed: int | None = None,
    series: str = "",
):
    rng = np.random.default_rng(seed)

    print(
        f"Generating H5AD with sparse X: obs={n_obs:,}, vars={n_vars:,}, density={density:.3f}"
    )

    mat = sp.random(
        n_obs,
        n_vars,
        density=density,
        format="csr",
        dtype=np.float32,
        random_state=rng,
        data_rvs=lambda k: rng.standard_normal(k).astype(np.float32),
    )

    # Create AnnData
    adata = ad.AnnData(X=mat)
    adata.var_names = [f"gene_{i}" for i in range(n_vars)]
    adata.obs_names = [f"cell_{i}" for i in range(n_obs)]

    # Overwrite if exists
    if outpath.exists():
        outpath.unlink()

    # Save to H5AD
    adata.write_h5ad(outpath)
    print(f"  Written to {outpath}")

    # Record metadata to manifest TSV
    manifest = OUTDIR / "manifest.tsv"
    with manifest.open("a", newline="") as mf:
        writer = csv.writer(mf, delimiter="\t")
        writer.writerow(
            [outpath.name, series, n_obs, n_vars, float(density), int(mat.nnz)]
        )


def main():
    # Series A: fixed variables, vary observations
    series_a_vars = 20_000
    series_a_obs = [1_000, 5_000, 10_000, 50_000, 100_000, 200_000]

    # Series B: fixed observations, vary variables
    series_b_obs = 50_000
    series_b_vars = [1_000, 5_000, 10_000, 20_000, 50_000]

    tasks = []
    for n_obs in series_a_obs:
        tasks.append((n_obs, series_a_vars, "A"))
    for n_vars in series_b_vars:
        tasks.append((series_b_obs, n_vars, "B"))

    # Ensure output directory exists and recreate manifest header
    OUTDIR.mkdir(parents=True, exist_ok=True)
    manifest = OUTDIR / "manifest.tsv"
    with manifest.open("w", newline="") as mf:
        writer = csv.writer(mf, delimiter="\t")
        writer.writerow(["filename", "series", "n_obs", "n_vars", "density", "nnz"])

    for n_obs, n_vars, series in tasks:
        filename = (
            OUTDIR
            / f"adata_obs{short_num(n_obs)}_vars{short_num(n_vars)}_dens{int(DENSITY * 100)}.h5ad"
        )
        generate_h5ad(n_obs, n_vars, DENSITY, filename, seed=SEED, series=series)


if __name__ == "__main__":
    main()
