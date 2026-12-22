# Run from the project root: Rscript R/build_gtfs.R
# During development, tar_make(names = ...) can rebuild staging artifacts without finalizing.
if (!requireNamespace("targets", quietly = TRUE)) {
  stop("Install targets and the dependencies listed in README.md before building")
}
targets::tar_make()
