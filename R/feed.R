# GTFS table construction. Requires sf, dplyr, purrr and geometry.R.
fmt_time <- function(s) {
  s <- as.integer(round(s))
  sprintf("%02d:%02d:%02d", s %/% 3600, (s %% 3600) %/% 60, s %% 60)
}

# Build one direction at a time so each shape and platform has a consistent ID.
build_direction <- function(line, direction, label, nvs_platforms, spec) {
  ids <- line$ids
  idx <- if (direction == 0) seq_along(ids) else rev(seq_along(ids))
  stop_ids <- paste0(line$route, "_", ids)
  nvs <- match("NVS", ids)
  points <- line$points
  if (!is.na(nvs)) {
    stop_ids[nvs] <- paste0("NVS_", line$route, "_", direction)
    points[nvs] <- nvs_platforms[stop_ids[nvs]]
  }

  xy <- st_coordinates(st_transform(points, 4326))
  stops <- data.frame(
    stop_id = stop_ids, stop_name = line$names, stop_lon = xy[, 1], stop_lat = xy[, 2],
    location_type = 0L, parent_station = ifelse(ids == "NVS", "NVS", ""),
    platform_code = ""
  )
  if (!is.na(nvs)) {
    stops$stop_name[nvs] <- "Nova Suíça"
    stops$platform_code[nvs] <- spec$platforms$platform_code[
      match(stop_ids[nvs], spec$platforms$stop_id)
    ]
  }

  shape_id <- paste(label, line$route, direction, sep = "_")
  coord <- st_coordinates(line$shape)[, 1:2, drop = FALSE]
  dist <- c(0, cumsum(sqrt(rowSums(diff(coord)^2))))
  geo <- st_coordinates(st_transform(line$shape, 4326))[, 1:2, drop = FALSE]
  ord <- if (direction == 0) seq_along(dist) else rev(seq_along(dist))
  sd <- if (direction == 0) dist else max(dist) - dist[ord]
  shapes <- data.frame(
    shape_id, shape_pt_lat = geo[ord, 2], shape_pt_lon = geo[ord, 1],
    shape_pt_sequence = seq_along(ord), shape_dist_traveled = round(sd, 2)
  )

  loc <- project_points(line$shape, points)
  stopifnot(all(diff(loc) > 0))
  td <- if (direction == 0) loc[idx] else line_length(line$shape) - loc[idx]
  # Commercial speed includes intermediate dwell. Allocate the remaining time
  # proportionally to distance, preserving the terminal-to-terminal duration.
  dwell <- c(0, rep(spec$dwell_secs, length(td) - 2L), 0)
  total_secs <- (td[length(td)] - td[1]) / (line$speed / 3.6)
  running_secs <- total_secs - sum(dwell)
  stopifnot(running_secs > 0)
  secs <- (td - td[1]) / (td[length(td)] - td[1]) * running_secs +
    c(0, head(cumsum(dwell), -1))

  services <- purrr::map(unique(spec$windows$day), function(day) {
    service_id <- paste(label, line$route, day, sep = "_")
    trip_id <- paste(shape_id, day, sep = "_")
    windows <- spec$windows[spec$windows$day == day,
                            c("start_time", "end_time", "headway_secs"), drop = FALSE]
    stopifnot(nrow(windows) > 0)
    list(
      trips = data.frame(
        route_id = line$route, service_id, trip_id,
        trip_headsign = line$names[tail(idx, 1)], direction_id = direction, shape_id
      ),
      stop_times = data.frame(
        trip_id, arrival_time = fmt_time(secs), departure_time = fmt_time(secs + dwell),
        stop_id = stop_ids[idx], stop_sequence = seq_along(idx),
        shape_dist_traveled = round(td, 2)
      ),
      frequencies = cbind(trip_id, windows)
    )
  })
  list(
    stops = stops, shapes = shapes,
    trips = purrr::list_rbind(purrr::map(services, "trips")),
    stop_times = purrr::list_rbind(purrr::map(services, "stop_times")),
    frequencies = purrr::list_rbind(purrr::map(services, "frequencies"))
  )
}

build_feed <- function(lines, start_date, end_date, label, osm_station, nvs_platforms, spec) {
  directions <- purrr::map(lines, function(line) {
    purrr::map(0:1, function(direction) {
      build_direction(line, direction, label, nvs_platforms, spec)
    })
  }) |> purrr::list_flatten()

  collect <- function(table) purrr::list_rbind(purrr::map(directions, table))
  xy <- st_coordinates(st_transform(osm_station, 4326))
  parent <- data.frame(
    stop_id = "NVS", stop_name = "Nova Suíça", stop_lon = xy[1, 1],
    stop_lat = xy[1, 2], location_type = 1L, parent_station = "", platform_code = ""
  )
  stops <- distinct_consistent(collect("stops"), "stop_id")
  if (any(stops$parent_station == "NVS")) stops <- bind_rows(stops, parent)
  used_platforms <- stops$stop_id[stops$parent_station == "NVS"]
  pairs <- expand.grid(from_stop_id = used_platforms, to_stop_id = used_platforms,
                       stringsAsFactors = FALSE) |> filter(from_stop_id != to_stop_id)
  side <- stats::setNames(spec$platforms$side, spec$platforms$stop_id)
  pairs <- pairs |> mutate(transfer_type = 2L, min_transfer_time = ifelse(
    side[from_stop_id] == side[to_stop_id],
    spec$transfers$same_side_secs, spec$transfers$other_side_secs
  ))
  calendars <- purrr::map(lines, function(line) {
    days <- unique(spec$windows$day)
    data.frame(
      service_id = paste(label, line$route, days, sep = "_"),
      monday = as.integer(days == "weekday"), tuesday = as.integer(days == "weekday"),
      wednesday = as.integer(days == "weekday"), thursday = as.integer(days == "weekday"),
      friday = as.integer(days == "weekday"), saturday = as.integer(days == "weekend"),
      sunday = as.integer(days == "weekend"), start_date, end_date
    )
  })
  calendar <- dplyr::bind_rows(calendars)
  list(stops = stops, shapes = collect("shapes"), trips = collect("trips"),
       stop_times = collect("stop_times"), frequencies = collect("frequencies"),
       calendar = calendar, transfers = pairs)
}

# Each route gets its own service calendar and frequency windows within a period.
period_feed <- function(lines, period, network, spec, exceptions) {
  parts <- purrr::map(lines, function(line) {
    route_spec <- spec
    route_spec$windows <- spec$windows_by_route[[line$route]]
    line$speed <- spec$routes$speed_kmh[match(line$route, spec$routes$route_id)]
    tables <- build_feed(list(line), period$start_date, period$end_date, period$label,
                         network$osm_station, network$nvs_platforms, route_spec)
    dates <- exceptions[exceptions$route_id == line$route &
                          exceptions$date >= period$start_date &
                          exceptions$date <= period$end_date, , drop = FALSE]
    calendar_dates <- data.frame(service_id = character(), date = character(), exception_type = integer())
    if (nrow(dates)) {
      # Exceptions apply only to the weekday-only L2 phases in this edition.
      stopifnot(line$route == "L2", period$l2_mode %in% c("assisted", "weekday"))
      calendar_dates <- data.frame(service_id = paste(period$label, line$route, "weekday", sep = "_"),
                                   date = dates$date, exception_type = dates$exception_type)
    }
    tables$calendar_dates <- calendar_dates
    tables
  })
  tables <- combine_feed_tables(parts)
  # Recompute across routes: route-local construction cannot create L1 <-> L2 pairs.
  used_platforms <- tables$stops$stop_id[tables$stops$parent_station == "NVS"]
  pairs <- expand.grid(from_stop_id = used_platforms, to_stop_id = used_platforms,
                       stringsAsFactors = FALSE) |> filter(from_stop_id != to_stop_id)
  side <- stats::setNames(spec$platforms$side, spec$platforms$stop_id)
  tables$transfers <- pairs |> mutate(transfer_type = 2L, min_transfer_time = ifelse(
    side[from_stop_id] == side[to_stop_id],
    spec$transfers$same_side_secs, spec$transfers$other_side_secs
  ))
  tables
}

combine_feed_tables <- function(feeds) {
  stopifnot(length(feeds) > 0L)
  keys <- list(stops = "stop_id", transfers = c("from_stop_id", "to_stop_id"))
  result <- lapply(names(feeds[[1]]), function(table) {
    rows <- dplyr::bind_rows(lapply(feeds, `[[`, table))
    if (table %in% names(keys)) distinct_consistent(rows, keys[[table]]) else rows
  })
  stats::setNames(result, names(feeds[[1]]))
}
