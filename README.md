# AnnData scaling

Compare the scaling of Python and R `AnnData` implementations.
Measures peak memory usage and in-memory object size across different dataset dimensions.

## Steps

1. Generate datasets

```shell
python scripts/generate_h5ads.py
```

Generates test matrices with two series:
- Series A: 20,000 variables, varying observations (1k–200k)
- Series B: 50,000 observations, varying variables (1k–50k)

2. Measure peak memory usage

```shell
bash scripts/load_python.sh
bash scripts/load_r.sh
```

3. Measure in-memory object size

```shell
python scripts/inmemory_python.py
Rscript scripts/inmemory_r.R
```

4. Generate analysis report

```shell
quarto render analysis/report.qmd
```

## Results

Results are saved to `results/` as TSV files:
- `load_python.tsv`, `load_r.tsv` – Peak memory (RSS in KB)
- `inmemory_python.tsv`, `inmemory_r.tsv` – In-memory object size (KB)

## Output

- `analysis/report.html` – Analysis report with plots and comparisons
