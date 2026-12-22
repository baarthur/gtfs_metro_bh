# Verify assumed intermediate dwell and total commercial time in generated feeds.
source("R/service_spec.R")
spec <- service_spec()
seconds <- function(x) {
  parts <- do.call(rbind, strsplit(x, ":", fixed = TRUE))
  as.numeric(parts[, 1]) * 3600 + as.numeric(parts[, 2]) * 60 + as.numeric(parts[, 3])
}
check_dwell <- function(path) {
  times <- read.csv(unz(path, "stop_times.txt"), colClasses = "character")
  trips <- read.csv(unz(path, "trips.txt"), colClasses = "character")
  purrr::walk(split(times, times$trip_id), function(trip) {
    trip <- trip[order(as.integer(trip$stop_sequence)), ]
    dwell <- seconds(trip$departure_time) - seconds(trip$arrival_time)
    stopifnot(all(dwell == c(0, rep(spec$dwell_secs, nrow(trip) - 2L), 0)),
              all(diff(seconds(trip$arrival_time)) > 0))
    route <- trips$route_id[match(trip$trip_id[1], trips$trip_id)]
    speed <- spec$routes$speed_kmh[match(route, spec$routes$route_id)]
    distance <- as.numeric(tail(trip$shape_dist_traveled, 1)) - as.numeric(trip$shape_dist_traveled[1])
    total <- tail(seconds(trip$arrival_time), 1) - seconds(trip$departure_time)[1]
    stopifnot(abs(total - distance / (speed / 3.6)) < 1.1)
  })
}
purrr::walk(c("output/metro_bh_future.zip", "output/metro_bh.zip"), check_dwell)
cat("Dwell tests OK\n")
