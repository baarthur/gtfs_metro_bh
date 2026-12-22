# Failures here represent semantic configuration errors or broken release guarantees.
suppressPackageStartupMessages({ library(sf); library(dplyr) })
for (file in c("geometry", "network", "audit", "feed", "service_spec", "release_spec", "release")) {
  source(paste0("R/", file, ".R"))
}
fails <- function(expr) stopifnot(inherits(try(force(expr), silent = TRUE), "try-error"))
spec <- service_spec()
check_service_spec(spec)
broken <- spec
broken$periods$start_date[2] <- "20260210"
fails(check_service_spec(broken))
broken <- spec
broken$periods$l2_mode[2] <- "unknown"
fails(check_service_spec(broken))
broken <- release_spec()
broken$feeds$main$periods <- "missing"
fails(check_release_spec(broken, spec))
# Prove immutability and identical rebuild/recovery without touching real releases.
check_release_guard <- function() {
  old <- getwd()
  work <- tempfile("release-test-")
  dir.create(work)
  on.exit({setwd(old); unlink(work, recursive = TRUE)}, add = TRUE)
  setwd(work)
  writeLines("source", "source.R")
  writeLines("feed", "feed.zip")
  writeLines("{}", "renv.lock")
  release <- list(release_id = "1.0", feeds = list(), limitations = "fixture")
  make <- function() finalize_release(release, list(), data.frame(), "feed.zip", character(),
                                      character(), "source.R", character(), "renv.lock")
  first <- make()
  stopifnot(all(file.exists(first)), identical(first, make()))
  unlink(first[1])
  stopifnot(identical(first, make()), all(file.exists(first)))
  writeLines("changed", "feed.zip")
  fails(make())
}
check_release_guard()
paths <- list.files("output/build/segments", pattern = "[.]gpkg$", full.names = TRUE)
stopifnot(length(paths) == nrow(spec$periods))
for (path in paths) {
  segments <- sf::st_read(path, quiet = TRUE)
  stopifnot(sf::st_crs(segments)$epsg == 31983, all(segments$distance_m > 0),
            max(segments$from_offset_m, segments$to_offset_m) <= 100,
            all(abs(as.numeric(sf::st_length(segments)) - segments$distance_m) < 0.01))
}
cat("Scenario validation and release immutability/recovery tests OK\n")
