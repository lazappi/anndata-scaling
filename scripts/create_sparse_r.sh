#!/usr/bin/env bash
# Measure peak memory and time for creating sparse matrices in R
set -u

OUT="results/create_sparse_r.tsv"

TMP_TIMEFILE=$(mktemp)
trap 'rm -f "$TMP_TIMEFILE"' EXIT

# Ensure results dir exists and write header with real tabs
mkdir -p "$(dirname "$OUT")"
printf 'series\tn_obs\tn_vars\tdensity\tmax_rss_kb\tcpu_percent\telapsed\texit_code\n' > "$OUT"

# Define matrix sizes - matching generate_h5ads.py
# Series A: fixed variables (20k), varying observations
declare -a series_a_obs=(1000 5000 10000 50000 100000 200000)
series_a_vars=20000

# Series B: fixed observations (50k), varying variables
series_b_obs=50000
declare -a series_b_vars=(1000 5000 10000 20000 50000)

density=0.15
seed=1

# Generate Series A tasks
for n_obs in "${series_a_obs[@]}"; do
  n_vars=$series_a_vars
  label="A_obs${n_obs}_vars${n_vars}"
  
  echo "Creating sparse matrix: Series A, obs=$n_obs, vars=$n_vars"
  
  /usr/bin/time -f "%M\t%P\t%E" -o "$TMP_TIMEFILE" \
    Rscript - "$n_obs" "$n_vars" "$density" "$seed" <<'EOF'
library(Matrix)

args <- commandArgs(trailingOnly = TRUE)
n_obs <- as.integer(args[1])
n_vars <- as.integer(args[2])
density <- as.numeric(args[3])
seed <- as.integer(args[4])

set.seed(seed)
nnz <- round(n_obs * n_vars * density)
mat <- Matrix::rsparsematrix(n_obs, n_vars, nnz = nnz)
EOF
  exit_code=$?

  read -r max_rss cpu elapsed < <(cat "$TMP_TIMEFILE") || true

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "A" "$n_obs" "$n_vars" "$density" "$max_rss" "$cpu" "$elapsed" "$exit_code" >> "$OUT"
done

# Generate Series B tasks
for n_vars in "${series_b_vars[@]}"; do
  n_obs=$series_b_obs
  label="B_obs${n_obs}_vars${n_vars}"
  
  echo "Creating sparse matrix: Series B, obs=$n_obs, vars=$n_vars"
  
  /usr/bin/time -f "%M\t%P\t%E" -o "$TMP_TIMEFILE" \
    Rscript - "$n_obs" "$n_vars" "$density" "$seed" <<'EOF'
library(Matrix)

args <- commandArgs(trailingOnly = TRUE)
n_obs <- as.integer(args[1])
n_vars <- as.integer(args[2])
density <- as.numeric(args[3])
seed <- as.integer(args[4])

set.seed(seed)
nnz <- round(n_obs * n_vars * density)
mat <- Matrix::rsparsematrix(n_obs, n_vars, nnz = nnz)
EOF
  exit_code=$?

  read -r max_rss cpu elapsed < <(cat "$TMP_TIMEFILE") || true

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "B" "$n_obs" "$n_vars" "$density" "$max_rss" "$cpu" "$elapsed" "$exit_code" >> "$OUT"
done

echo "Results written to $OUT"
