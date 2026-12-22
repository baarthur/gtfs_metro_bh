# Operational assumptions for the modeled GTFS scenarios.
service_spec <- function() {
  list(
    periods = data.frame(
      label = c("l1_only", "nova_suica", "assisted", "commercial_weekday", "current", "future"),
      start_date = c("20260210", "20260703", "20260704", "20261001", "20261101", "20280101"),
      end_date = c("20260702", "20260703", "20260930", "20261031", "20271231", "20311231"),
      l1_nvs = c(FALSE, TRUE, TRUE, TRUE, TRUE, TRUE),
      l2_mode = c("none", "none", "assisted", "weekday", "daily", "full"),
      l2_headway_secs = rep(900L, 6),
      nature = c("historical_model", "historical_model", "historical_model", "historical_model",
                 "historical_and_projection", "projection")
    ),
    routes = data.frame(
      route_id = c("L1", "L2"), route_short_name = c("1", "2"),
      route_long_name = c("Novo Eldorado - Vilarinho", "Linha 2 do Metrô BH"),
      route_color = c("EC780A", "2B1975"), speed_kmh = c(39.5, 38),
      speed_source = "Model assumption inherited from the BH prototype"
    ),
    dwell_secs = 30L,
    dwell_source = "Hipótese de modelagem para paradas intermediárias",
    windows = data.frame(
      day = c(rep("weekday", 5), "weekend"),
      start_time = c("05:15:00", "06:00:00", "08:30:00", "16:30:00", "19:00:00", "05:15:00"),
      end_time = c("06:00:00", "08:30:00", "16:30:00", "19:00:00", "23:00:00", "23:00:00"),
      headway_secs = c(900L, 450L, 900L, 450L, 900L, 900L),
      source = "Model assumption inherited from the BH prototype"
    ),
    platforms = data.frame(
      stop_id = c("NVS_L1_0", "NVS_L1_1", "NVS_L2_0", "NVS_L2_1"),
      platform_code = as.character(1:4), side = c(1L, 2L, 1L, 2L),
      offset_m = c(-4, 4, -12, 12)
    ),
    transfers = list(same_side_secs = 30L, other_side_secs = 60L,
                     source = "Estimated from the user sketch and OSM station area")
  )
}

check_service_spec <- function(spec) {
  p <- spec$periods
  stopifnot(!anyNA(p), !anyDuplicated(p$label),
            all(grepl("^[a-z][a-z0-9_]*$", p$label)),
            all(p$start_date <= p$end_date),
            all(p$l2_mode %in% c("none", "assisted", "weekday", "daily", "full")),
            all(is.finite(p$l2_headway_secs)), all(p$l2_headway_secs > 0),
            is.logical(p$l1_nvs),
            !anyNA(as.Date(p$start_date, "%Y%m%d")),
            !anyNA(as.Date(p$end_date, "%Y%m%d")))
  p <- p[order(p$start_date), ]
  if (nrow(p) > 1) stopifnot(all(head(p$end_date, -1) < tail(p$start_date, -1)))
  stopifnot(all(spec$routes$speed_kmh > 0), all(spec$windows$headway_secs > 0),
            length(spec$dwell_secs) == 1, is.finite(spec$dwell_secs), spec$dwell_secs >= 0,
            !anyDuplicated(spec$platforms$stop_id))
  w <- spec$windows[order(spec$windows$day, spec$windows$start_time), ]
  stopifnot(all(w$start_time < w$end_time))
  purrr::walk(unique(w$day), function(day) {
    window <- w[w$day == day, ]
    if (nrow(window) > 1) stopifnot(all(head(window$end_time, -1) <= tail(window$start_time, -1)))
  })
  invisible(spec)
}

# Windows are route-specific. L1 retains the prototype's modeled peak windows.
# L2's 15-minute interval is reported for its initial phases; extending it is a hypothesis.
route_windows <- function(spec, route_id, period) {
  if (route_id == "L1") return(spec$windows)
  days <- if (period$l2_mode %in% c("daily", "full")) c("weekday", "weekend") else "weekday"
  data.frame(day = days,
             start_time = if (period$l2_mode == "assisted") "09:00:00" else "05:15:00",
             end_time = if (period$l2_mode == "assisted") "16:00:00" else "23:00:00",
             headway_secs = period$l2_headway_secs,
             source = "Hoje em Dia 2026-09-21; later extension modeled")
}
