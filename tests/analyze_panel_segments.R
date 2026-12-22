# Compare displayed arrival forecasts with distances in the current static feed.
# Run from the project root after building output/metro_bh.zip.
library(dplyr)
library(purrr)

observations <- read.csv("tests/fixtures/painel_trechos_20261217.csv",
                         colClasses = "character") |>
  mutate(eta = as.POSIXct(paste("2026-12-17", eta_displayed),
                          format = "%Y-%m-%d %H:%M", tz = "America/Sao_Paulo"))
stopifnot(!anyNA(observations$eta),
          !anyDuplicated(observations[c("station", "direction", "train_number")]))

times <- read.csv(unz("output/metro_bh.zip", "stop_times.txt"),
                  colClasses = "character")
distances <- times |>
  filter(trip_id == "current_L1_0_weekday") |>
  transmute(station = sub("^L1_", "", stop_id),
            distance_m = as.numeric(shape_dist_traveled))

segments <- tibble::tribble(
  ~from, ~to,
  "CPR", "LGA",
  "STZ", "HFL",
  "SIN", "JCS"
)

details <- map(seq_len(nrow(segments)), function(i) {
  pair <- segments[i, ]
  map(c("NEL_VRO", "VRO_NEL"), function(direction_value) {
    from <- if (direction_value == "NEL_VRO") pair$from else pair$to
    to <- if (direction_value == "NEL_VRO") pair$to else pair$from
    length_km <- abs(diff(distances$distance_m[match(c(from, to), distances$station)])) / 1000
    stopifnot(length(length_km) == 1, !is.na(length_km), length_km > 0)
    origin <- observations |> filter(station == from, direction == direction_value)
    destination <- observations |> filter(station == to, direction == direction_value)
    inner_join(origin, destination, by = c("direction", "train_number"),
               suffix = c("_from", "_to")) |>
      transmute(from, to, direction, train_number, length_km,
                minutes = as.numeric(difftime(eta_to, eta_from, units = "mins")))
  }) |> list_rbind()
}) |> list_rbind() |>
  mutate(kmh = if_else(minutes > 0, 60 * length_km / minutes, NA_real_))

stopifnot(all(details$minutes > 0))
print(tibble::as_tibble(details), n = Inf)
details |>
  group_by(from, to) |>
  summarise(n = n(), length_km = first(length_km),
            median_minutes = median(minutes),
            kmh_at_median_time = 60 * first(length_km) / median(minutes),
            .groups = "drop") |>
  print(n = Inf)
