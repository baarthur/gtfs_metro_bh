source("R/panel_times.R")

relative <- read_panel_round("data-raw/painel/round_20261222_0736.csv")
absolute <- read_panel_round("data-raw/painel/round_20261217_0605.csv")
stopifnot(
  nrow(relative) > 0, nrow(absolute) > 0,
  all(!is.na(relative$eta)), all(!is.na(absolute$eta)),
  all(grepl("^[0-9]{4}$", relative$train_number)),
  abs(as.numeric(difftime(relative$eta[1], relative$observed_at[1], units = "mins"))) < 1e-8,
  format(absolute$eta[1], "%H:%M", tz = "America/Sao_Paulo") == absolute$eta_displayed[1]
)
files <- list.files("data-raw/painel", pattern = "^round_.*[.]csv$", full.names = TRUE)
stopifnot(all(vapply(files, function(path) is.data.frame(read_panel_round(path)), logical(1))))

# The same instant must not move between collection windows because of CSV timezone syntax.
stamps <- parse_panel_time(c("2026-12-22 07:00:00", "2026-12-22T07:00:00",
                             "2026-12-22T07:00:00-03:00", "2026-12-22T10:00:00Z"))
stopifnot(length(unique(as.numeric(stamps))) == 1L,
          all(panel_period(stamps) == "pico_manha"))
for (invalid in c("2026-12-22T10:00:00+02:00", "2026-12-22T10:00:00Z extra",
                  "2026-12-22T10:00:00+0000", "2026-02-30 07:00:00", "2026-12-22 25:00:00")) {
  stopifnot(inherits(try(parse_panel_time(invalid), silent = TRUE), "try-error"))
}

check_utc_predictions <- function() {
  path <- tempfile(fileext = ".csv")
  on.exit(unlink(path), add = TRUE)
  write.csv(data.frame(
    station = "CTL", observed_at = c("2026-12-22T10:00:00Z", "2026-12-23T02:00:00Z"),
    direction = "NEL_VRO", train_number = c("0228", "0229"),
    eta_displayed = c("2 min", "23:05")
  ), path, row.names = FALSE)
  x <- read_panel_round(path)
  stopifnot(
    format(x$observed_at[1], "%H:%M", tz = "America/Sao_Paulo") == "07:00",
    format(x$eta[1], "%H:%M", tz = "America/Sao_Paulo") == "07:02",
    format(x$observed_at[2], "%Y-%m-%d %H:%M", tz = "America/Sao_Paulo") == "2026-12-22 23:00",
    format(x$eta[2], "%Y-%m-%d %H:%M", tz = "America/Sao_Paulo") == "2026-12-22 23:05"
  )
}
check_utc_predictions()

# A checkout containing only supported products must not need the obsolete current ZIP.
check_main_feed_reference <- function() {
  main <- normalizePath("output/metro_bh.zip")
  future <- normalizePath("output/metro_bh_future.zip")
  work <- tempfile("panel-feed-test-")
  dir.create(file.path(work, "output"), recursive = TRUE)
  old <- getwd()
  on.exit({setwd(old); unlink(work, recursive = TRUE)}, add = TRUE)
  stopifnot(file.copy(main, file.path(work, "output", "metro_bh.zip")),
            file.copy(future, file.path(work, "output", "future.zip")))
  setwd(work)
  distances <- panel_distances()
  stopifnot(nrow(distances) == 21L, !anyDuplicated(distances$station),
            "NVS" %in% distances$station, all(is.finite(distances$distance_m)),
            all(diff(distances$distance_m) > 0))
  error <- tryCatch(panel_distances("output/future.zip"), error = identity)
  stopifnot(inherits(error, "error"),
            grepl("current_L1_0_weekday", conditionMessage(error), fixed = TRUE))
}
check_main_feed_reference()
cat("Panel import, timezone conversion and main-feed reference tests OK\n")
