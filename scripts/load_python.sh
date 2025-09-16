#!/usr/bin/env bash
# Measure peak memory and time for loading each H5AD in data/manifest.tsv

#!/usr/bin/env bash
# Measure peak memory and time for loading each H5AD listed in data/manifest.tsv

set -u

MANIFEST="data/manifest.tsv"
OUT="results/load_python.tsv"

TMP_TIMEFILE=$(mktemp)
trap 'rm -f "$TMP_TIMEFILE"' EXIT

# Ensure results dir exists and write header with real tabs
mkdir -p "$(dirname "$OUT")"
printf 'filename\tmax_rss_kb\tcpu_percent\telapsed\texit_code\n' > "$OUT"

# Skip header, read TSV (tab-separated)
tail -n +2 "$MANIFEST" | while IFS=$'\t' read -r filename _series _n_obs _n_vars _density _nnz; do
  filepath="data/$filename"

  echo "Loading: $filename"

  # Run python to load the file; use /usr/bin/time to measure peak RSS and elapsed
  /usr/bin/time -f "%M\t%P\t%E" -o "$TMP_TIMEFILE" python - "$filepath" <<'PY'
import anndata, sys
path = sys.argv[1]
try:
    anndata.read_h5ad(path)
    sys.exit(0)
except Exception:
    import traceback
    traceback.print_exc()
    sys.exit(2)
PY
  exit_code=$?

  # Read time output: MaxRSS (KB), CPU percent, Elapsed
  read -r max_rss cpu elapsed < <(cat "$TMP_TIMEFILE") || true

  printf '%s\t%s\t%s\t%s\t%s\n' \
    "$filename" "$max_rss" "$cpu" "$elapsed" "$exit_code" >> "$OUT"
done

echo "Results written to $OUT"
