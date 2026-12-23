# Analysis of displayed forecasts. These are not measured arrival events.
library(dplyr)
library(purrr)

panel_period <- function(time) {
  day <- as.integer(format(time, "%u", tz = "America/Sao_Paulo"))
  hm <- format(time, "%H:%M", tz = "America/Sao_Paulo")
  case_when(
    day <= 5 & hm >= "06:30" & hm < "07:30" ~ "pico_manha",
    day <= 5 & hm >= "12:00" & hm < "13:00" ~ "entrepico",
    day <= 5 & hm >= "17:00" & hm < "18:00" ~ "pico_tarde",
    day > 5 & hm >= "09:00" & hm < "10:00" ~ "fim_semana_manha",
    day > 5 & hm >= "15:00" & hm < "16:00" ~ "fim_semana_tarde",
    TRUE ~ "fora_janela"
  )
}

# Parse only declared formats, preserving instants when an explicit timezone is supplied.
parse_panel_time <- function(x) {
  zone <- "America/Sao_Paulo"
  stamp <- sub("T", " ", x, fixed = TRUE)
  base <- "[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}"
  local <- grepl(paste0("^", base, "$"), stamp)
  offset <- grepl(paste0("^", base, "-03:00$"), stamp)
  utc <- grepl(paste0("^", base, "Z$"), stamp)
  if (anyNA(x) || !all(local | offset | utc)) {
    stop("observed_at: use YYYY-MM-DD HH:MM:SS, offset -03:00 ou UTC Z")
  }
  result <- as.POSIXct(rep(NA_real_, length(x)), origin = "1970-01-01", tz = zone)
  for (explicit in c(FALSE, TRUE)) {
    selected <- if (explicit) offset | utc else local
    if (!any(selected)) next
    value <- sub("(-03:00|Z)$", "", stamp[selected])
    parse_zone <- if (explicit) "UTC" else zone
    parsed <- as.POSIXct(value, tz = parse_zone, format = "%Y-%m-%d %H:%M:%S")
    if (anyNA(parsed) || any(format(parsed, "%Y-%m-%d %H:%M:%S", tz = parse_zone) != value)) {
      stop("observed_at: data ou horário inválido")
    }
    if (explicit) parsed <- parsed + ifelse(offset[selected], 3 * 3600, 0)
    result[selected] <- parsed
  }
  result
}

read_panel_round <- function(path) {
  x <- read.csv(path, colClasses = "character", fileEncoding = "UTF-8", na.strings = c("", "NA"))
  required <- c("station", "observed_at", "direction", "train_number", "eta_displayed")
  stopifnot(all(required %in% names(x)))
  # Remote table extractions can include rows recording a failed panel query.
  x <- x |>
    select(all_of(required)) |>
    filter(!is.na(station), !is.na(observed_at), !is.na(train_number),
           !is.na(eta_displayed))
  stopifnot(all(x$direction %in% c("NEL_VRO", "VRO_NEL")))
  x$observed_at <- parse_panel_time(x$observed_at)
  stopifnot(!anyNA(x$observed_at), all(grepl("^[0-9]+([.]0+)?$", x$train_number)))
  x$train_number <- sprintf("%04d", as.integer(sub("[.]0+$", "", x$train_number)))
  stopifnot(!anyDuplicated(x[c("station", "direction", "train_number")]))
  relative <- grepl("^[0-9]+ min$", x$eta_displayed)
  stopifnot(all(relative | grepl("^[0-9]{2}:[0-9]{2}$", x$eta_displayed)))
  eta <- as.POSIXct(rep(NA_real_, nrow(x)), origin = "1970-01-01", tz = "America/Sao_Paulo")
  eta[relative] <- x$observed_at[relative] +
    60 * as.numeric(sub(" min$", "", x$eta_displayed[relative]))
  eta[!relative] <- as.POSIXct(
    paste(format(x$observed_at[!relative], "%Y-%m-%d", tz = "America/Sao_Paulo"),
          x$eta_displayed[!relative]),
    format = "%Y-%m-%d %H:%M", tz = "America/Sao_Paulo"
  )
  x |>
    mutate(round = basename(path), eta = eta)
}

panel_segments <- function(observations, stations, distances, max_gap_secs = 30) {
  stopifnot(!anyDuplicated(stations$station), !anyDuplicated(stations$order),
            !anyDuplicated(distances$station),
            all(observations$station %in% stations$station),
            !anyNA(observations$observed_at), !anyNA(observations$eta))
  ids <- stations |> arrange(order) |> pull(station)
  pairs <- tibble(a = head(ids, -1), b = tail(ids, -1))
  map(c("NEL_VRO", "VRO_NEL"), function(dir) {
    directed <- if (dir == "NEL_VRO") transmute(pairs, from = a, to = b) else
      transmute(pairs, from = b, to = a)
    map(seq_len(nrow(directed)), function(i) {
      a <- directed$from[i]
      b <- directed$to[i]
      length_km <- abs(diff(distances$distance_m[match(c(a, b), distances$station)])) / 1000
      stopifnot(length(length_km) == 1, is.finite(length_km), length_km > 0)
      origin <- observations |> filter(station == a, direction == dir)
      destination <- observations |> filter(station == b, direction == dir)
      inner_join(origin, destination, by = c("round", "direction", "train_number"),
                 suffix = c("_from", "_to"), relationship = "one-to-one") |>
        transmute(round, direction, train_number, from = a, to = b, length_km,
                  observed_at = observed_at_from, eta_from, eta_to = eta_to,
                  gap_secs = abs(as.numeric(difftime(observed_at_to, observed_at_from, units = "secs"))),
                  minutes = as.numeric(difftime(eta_to, eta_from, units = "mins")),
                  horizon_min = as.numeric(difftime(eta_from, observed_at_from, units = "mins")),
                  period = panel_period(observed_at_from),
                  terminal = a %in% c(ids[1], tail(ids, 1)) | b %in% c(ids[1], tail(ids, 1)),
                  usable = gap_secs <= max_gap_secs & minutes > 0 & minutes <= 15 & !terminal,
                  kmh = if_else(minutes > 0, 60 * length_km / minutes, NA_real_))
    }) |> list_rbind()
  }) |> list_rbind()
}

panel_distances <- function(feed = "output/metro_bh.zip") {
  reference_trip <- "current_L1_0_weekday"
  times <- read.csv(unz(feed, "stop_times.txt"), colClasses = "character") |>
    filter(trip_id == reference_trip)
  if (nrow(times) == 0L) {
    stop("Viagem de referência ", reference_trip, " ausente no feed: ", feed)
  }
  times |>
    transmute(station = if_else(stop_id == "NVS_L1_0", "NVS", sub("^L1_", "", stop_id)),
              distance_m = as.numeric(shape_dist_traveled))
}

summarise_panel <- function(details) {
  details |>
    filter(usable) |>
    group_by(from, to, period) |>
    summarise(n_pairs = n(), n_days = n_distinct(as.Date(observed_at, tz = "America/Sao_Paulo")),
              length_km = first(length_km), median_min = median(minutes),
              p10_min = quantile(minutes, 0.1), p90_min = quantile(minutes, 0.9),
              kmh_at_median = 60 * first(length_km) / median(minutes), .groups = "drop")
}
