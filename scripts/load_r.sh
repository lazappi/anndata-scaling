#!/usr/bin/env bash
# Measure peak memory and time for loading each H5AD using R
set -u

MANIFEST="data/manifest.tsv"
OUT="results/load_r.tsv"

if [ ! -f "$MANIFEST" ]; then
  echo "Manifest not found: $MANIFEST" >&2
  exit 1
fi

TMP_TIMEFILE=$(mktemp)
trap 'rm -f "$TMP_TIMEFILE"' EXIT

# Ensure results dir exists and write header with real tabs
mkdir -p "$(dirname "$OUT")"
printf 'filename\tmax_rss_kb\tcpu_percent\telapsed\texit_code\n' > "$OUT"

# Skip header, read TSV (tab-separated). Manifest already contains file metadata.
tail -n +2 "$MANIFEST" | while IFS=$'\t' read -r filename _series _n_obs _n_vars _density _nnz; do
  filepath="data/$filename"
  if [ ! -f "$filepath" ]; then
    # file missing
    printf '%s\t%s\t%s\t%s\t%s\n' "$filename" "MISSING" "" "" "1" >> "$OUT"
    continue
  fi

  # Print progress
  echo "Loading: $filename"

  # Run Rscript to load the file; use /usr/bin/time to measure peak RSS and elapsed
  /usr/bin/time -f "%M\t%P\t%E" -o "$TMP_TIMEFILE" \
    Rscript -e "library(anndataR); adata <- read_h5ad(commandArgs(trailingOnly=TRUE)[1])" "$filepath"
  exit_code=$?

  # Read time output: MaxRSS (KB), CPU percent, Elapsed
  read -r max_rss cpu elapsed < <(cat "$TMP_TIMEFILE") || true

  printf '%s\t%s\t%s\t%s\t%s\n' \
    "$filename" "$max_rss" "$cpu" "$elapsed" "$exit_code" >> "$OUT"
done

echo "Results written to $OUT"
