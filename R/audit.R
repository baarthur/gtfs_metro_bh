# Collapse identical records only. Conflicting rows with the same key require review.
distinct_consistent <- function(x, keys) {
  unique_rows <- unique(x)
  if (anyDuplicated(unique_rows[keys])) {
    stop("Conflicting GTFS records for key: ", paste(keys, collapse = ", "))
  }
  unique_rows
}

# Validate table relationships and spatial/time ordering before writing a feed.
gtfs_audit <- function(tables) {
  s <- tables$stops
  t <- tables$trips
  st <- tables$stop_times
  sh <- tables$shapes
  f <- tables$frequencies
  tr <- tables$transfers
  orphan <- function(child, parent) length(setdiff(unique(child), unique(parent)))
  duplicates <- function(x, keys) sum(duplicated(x[keys]))
  ordered <- function(x, group, sequence, value) {
    groups <- split(x, x[[group]])
    sum(purrr::map_lgl(groups, function(g) {
      g <- g[order(g[[sequence]]), , drop = FALSE]
      anyNA(g[[value]]) || any(diff(g[[value]]) < 0)
    }))
  }
  seconds <- function(x) {
    parts <- strsplit(as.character(x), ":", fixed = TRUE)
    purrr::map_dbl(parts, function(p) {
      if (length(p) != 3) return(NA_real_)
      sum(as.numeric(p) * c(3600, 60, 1))
    })
  }
  st$arrival_secs <- seconds(st$arrival_time)
  st$departure_secs <- seconds(st$departure_time)
  parents <- s$parent_station[!is.na(s$parent_station) & nzchar(s$parent_station)]
  station_ids <- s$stop_id[s$location_type == 1]
  platforms <- s$stop_id[s$location_type == 0]
  max_shape <- purrr::map_dbl(split(sh$shape_dist_traveled, sh$shape_id), max)
  trip_shape <- stats::setNames(t$shape_id, t$trip_id)
  shape_limit <- unname(max_shape[trip_shape[st$trip_id]])
  bad_distance <- is.na(shape_limit) | is.na(st$shape_dist_traveled) |
    st$shape_dist_traveled < 0 | st$shape_dist_traveled > shape_limit + 0.01
  bad_dates <- is.na(as.Date(tables$calendar$start_date, "%Y%m%d")) |
    is.na(as.Date(tables$calendar$end_date, "%Y%m%d")) |
    tables$calendar$start_date > tables$calendar$end_date
  dates <- tables$calendar_dates
  if (is.null(dates)) dates <- data.frame(service_id = character(), date = character(), exception_type = integer())
  date_start <- tables$calendar$start_date[match(dates$service_id, tables$calendar$service_id)]
  date_end <- tables$calendar$end_date[match(dates$service_id, tables$calendar$service_id)]
  checks <- c(
    stop_distance_outside_shape = sum(bad_distance),
    invalid_calendar_dates = sum(bad_dates),
    duplicate_service_id = duplicates(tables$calendar, "service_id"),
    orphan_calendar_exception = orphan(dates$service_id, tables$calendar$service_id),
    duplicate_calendar_exception = duplicates(dates, c("service_id", "date")),
    invalid_calendar_exception = sum(is.na(as.Date(dates$date, "%Y%m%d")) |
                                      !dates$exception_type %in% c(1L, 2L)),
    exception_outside_period = sum(is.na(date_start) | dates$date < date_start | dates$date > date_end),
    duplicate_stop_id = duplicates(s, "stop_id"),
    duplicate_trip_id = duplicates(t, "trip_id"),
    duplicate_route_id = duplicates(tables$routes, "route_id"),
    duplicate_stop_sequence = duplicates(st, c("trip_id", "stop_sequence")),
    duplicate_shape_sequence = duplicates(sh, c("shape_id", "shape_pt_sequence")),
    duplicate_frequency_start = duplicates(f, c("trip_id", "start_time")),
    orphan_route = orphan(t$route_id, tables$routes$route_id),
    orphan_service = orphan(t$service_id, tables$calendar$service_id),
    orphan_shape = orphan(t$shape_id, sh$shape_id),
    orphan_stop_time_trip = orphan(st$trip_id, t$trip_id),
    invalid_stop_time_platform = orphan(st$stop_id, platforms),
    orphan_parent_station = orphan(parents, station_ids),
    orphan_frequency_trip = orphan(f$trip_id, t$trip_id),
    orphan_transfer_from = orphan(tr$from_stop_id, platforms),
    orphan_transfer_to = orphan(tr$to_stop_id, platforms),
    duplicate_transfer = duplicates(tr, c("from_stop_id", "to_stop_id")),
    unordered_shape_distance = ordered(sh, "shape_id", "shape_pt_sequence", "shape_dist_traveled"),
    unordered_stop_distance = ordered(st, "trip_id", "stop_sequence", "shape_dist_traveled"),
    unordered_arrival = ordered(st, "trip_id", "stop_sequence", "arrival_secs"),
    invalid_dwell = sum(is.na(st$arrival_secs) | is.na(st$departure_secs) |
                          st$departure_secs < st$arrival_secs),
    invalid_transfer_time = sum(is.na(tr$min_transfer_time) | tr$min_transfer_time < 0),
    invalid_frequency = sum(is.na(f$headway_secs) | f$headway_secs <= 0 |
                              seconds(f$end_time) <= seconds(f$start_time))
  )
  data.frame(check = names(checks), issues = as.integer(checks), row.names = NULL)
}

assert_gtfs <- function(tables, audit_path = NULL) {
  result <- gtfs_audit(tables)
  if (!is.null(audit_path)) {
    dir.create(dirname(audit_path), recursive = TRUE, showWarnings = FALSE)
    utils::write.csv(result, audit_path, row.names = FALSE)
  }
  if (any(result$issues > 0)) {
    stop("GTFS audit failed: ", paste(result$check[result$issues > 0], collapse = ", "))
  }
  invisible(result)
}
