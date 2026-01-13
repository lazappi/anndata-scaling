#!/usr/bin/env Rscript
# Measure in-memory size of AnnData objects

manifest_path <- file.path("data", "manifest.tsv")
out_path <- file.path("results", "inmemory_r.tsv")

dir.create(dirname(out_path), recursive = TRUE, showWarnings = FALSE)

manifest <- utils::read.delim(manifest_path, header = TRUE, sep = "\t", stringsAsFactors = FALSE)

con <- file(out_path, open = "w")
writeLines("filename\tsize_kb\terror", con = con)

for (i in seq_len(nrow(manifest))) {
  filename <- manifest$filename[i]
  filepath <- file.path("data", filename)
  cat("Measuring:", filename, "\n")

  res <- tryCatch({
    adata <- anndataR::read_h5ad(filepath)
    size_kb <- as.numeric(lobstr::obj_size(adata)) / 1000
    size_str <- if (is.na(size_kb)) {
      ""
    } else if (size_kb >= 10) {
      sprintf("%d", as.integer(size_kb))
    } else {
      sprintf("%.1f", size_kb)
    }
    writeLines(paste(filename, size_str, "", sep = "\t"), con = con)
  }, error = function(e) {
    writeLines(paste(filename, "", gsub("\n", " ", e$message), sep = "\t"), con = con)
  })
}

close(con)
cat("Results written to", out_path, "\n")
