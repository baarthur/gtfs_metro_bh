# Reuse the same historical network for every operational phase and annual feed.
historical_geometry <- function(network) {
  list(select_line(network$L1, setdiff(network$L1$ids, c("NEL", "NVS"))))
}

historical_feed <- function(lines, schedule, network, spec) {
  line <- lines[[1]]
  paths <- unique(do.call(rbind, lapply(schedule$plans, function(plan) plan[c("from", "to")])))
  templates <- list()
  line$speed <- spec$routes$speed_kmh[match("L1", spec$routes$route_id)]
  for (i in seq_len(nrow(paths))) {
    endpoints <- match(unlist(paths[i, ]), line$ids)
    stopifnot(!anyNA(endpoints), diff(endpoints) > 0)
    partial <- select_line(line, line$ids[seq(endpoints[1], endpoints[2])])
    partial$speed <- line$speed
    pattern <- paste(paths$from[i], paths$to[i], sep = "_")
    template_spec <- spec
    template_spec$windows <- data.frame(day = "template", start_time = "05:15:00",
                                        end_time = "23:00:00", headway_secs = 900L)
    templates[[pattern]] <- lapply(0:1, function(direction) {
      build_direction(partial, direction, paste0("h", schedule$year, "_", pattern),
                      network$nvs_platforms, template_spec)
    })
  }
  trips <- stop_times <- frequencies <- list()
  k <- 0L
  for (service in names(schedule$plans)) {
    plan <- schedule$plans[[service]]
    for (i in seq_len(nrow(plan))) {
      row <- plan[i, ]
      pattern <- paste(row$from, row$to, sep = "_")
      for (direction in 0:1) {
        k <- k + 1L
        base <- templates[[pattern]][[direction + 1L]]
        id <- paste(service, pattern, direction, sprintf("w%02d", i), sep = "_")
        trips[[k]] <- transform(base$trips, trip_id = id, service_id = service)
        stop_times[[k]] <- transform(base$stop_times, trip_id = id)
        frequencies[[k]] <- data.frame(trip_id = id, start_time = fmt_time(row$start + row$offset),
                                        end_time = fmt_time(row$end), headway_secs = as.integer(row$headway),
                                        exact_times = 1L)
      }
    }
  }
  collect <- function(table) {
    dplyr::bind_rows(lapply(templates, function(directions) {
      dplyr::bind_rows(lapply(directions, `[[`, table))
    }))
  }
  dates <- schedule$dates
  service_ids <- names(schedule$plans)
  calendar <- data.frame(service_id = service_ids, monday = 0L, tuesday = 0L,
                          wednesday = 0L, thursday = 0L, friday = 0L, saturday = 0L, sunday = 0L,
                          start_date = paste0(schedule$year, "0101"), end_date = paste0(schedule$year, "1231"))
  list(stops = distinct_consistent(collect("stops"), "stop_id"),
       shapes = collect("shapes"), trips = dplyr::bind_rows(trips),
       stop_times = dplyr::bind_rows(stop_times), frequencies = dplyr::bind_rows(frequencies),
       calendar = calendar,
       transfers = data.frame(from_stop_id = character(), to_stop_id = character(), transfer_type = integer(),
                              min_transfer_time = integer()),
       calendar_dates = transform(dates, exception_type = 1L)[c("service_id", "date", "exception_type")])
}

historical_metadata <- function(tables, spec, release, year) {
  tables <- feed_metadata(tables, spec, release, paste0("historical_", year))
  tables$routes$route_long_name <- "Eldorado - Vilarinho"
  tables
}

write_historical_diagnostics <- function(schedule, tables) {
  folder <- file.path("output/build", paste0("historical_", schedule$year))
  dir.create(folder, recursive = TRUE, showWarnings = FALSE)
  plans <- dplyr::bind_rows(lapply(names(schedule$plans), function(id) {
    cbind(service_id = id, schedule$plans[[id]])
  }))
  # The rate is aggregate over all patterns sharing a segment. July's 450 s
  # aggregate is a mean, not a promise of equal spacing in the estimated timetable.
  ids <- c("ELD", "CIL", "VOE", "GAM", "CAL", "CPR", "LGA", "CTL", "SEF", "STZ",
           "HFL", "SIN", "JCS", "MSH", "SGB", "PMA", "WLB", "FLR", "VRO")
  coverage <- lapply(names(schedule$plans), function(id) {
    plan <- schedule$plans[[id]]
    cuts <- sort(unique(c(plan$start, plan$end)))
    dplyr::bind_rows(lapply(seq_len(length(cuts) - 1L), function(j) {
      active <- plan[plan$start <= cuts[j] & plan$end >= cuts[j + 1L], ]
      rates <- vapply(seq_len(length(ids) - 1L), function(s) {
        covers <- match(active$from, ids) <= s & match(active$to, ids) > s
        sum(3600 / active$headway[covers])
      }, numeric(1))
      stopifnot(all(rates > 0))
      data.frame(service_id = id, start_time = fmt_time(cuts[j]), end_time = fmt_time(cuts[j + 1L]),
                 from_stop = head(ids, -1), to_stop = tail(ids, -1),
                 trains_per_hour_per_direction = rates, mean_headway_secs = 3600 / rates)
    }))
  })
  paths <- file.path(folder, c("resolved_windows.csv", "active_dates.csv", "segment_offer.csv"))
  for (i in seq_along(paths)) {
    utils::write.csv(list(plans, schedule$dates, dplyr::bind_rows(coverage))[[i]], paths[i], row.names = FALSE)
  }
  # Validate before writing; metadata is already attached at this stage.
  stopifnot(!anyDuplicated(tables$calendar_dates[c("service_id", "date")]))
  paths
}
