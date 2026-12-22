# Run from the project root after building the feeds.
source("R/audit.R")
names <- c("stops", "trips", "stop_times", "shapes", "frequencies", "transfers", "calendar", "calendar_dates", "routes")
tables <- purrr::map(names, function(name) {
  read.csv(unz("output/metro_bh_future.zip", paste0(name, ".txt")), stringsAsFactors = FALSE,
           colClasses = if (name == "calendar") c(start_date = "character", end_date = "character") else NA,
           check.names = FALSE)
})
names(tables) <- names
stopifnot(all(gtfs_audit(tables)$issues == 0))
broken <- tables
broken$stop_times$stop_id[1] <- "missing"
audit <- gtfs_audit(broken)
stopifnot(audit$issues[audit$check == "invalid_stop_time_platform"] > 0)
stopifnot(inherits(try(distinct_consistent(data.frame(id = c("a", "a"), value = 1:2), "id"),
                         silent = TRUE), "try-error"))
cat("GTFS audit tests OK\n")

broken <- tables
broken$calendar_dates <- data.frame(service_id = "missing", date = "20280101", exception_type = 2L)
stopifnot(gtfs_audit(broken)$issues[gtfs_audit(broken)$check == "orphan_calendar_exception"] == 1L)
