# Operational assumptions for the modeled GTFS scenarios.
service_spec <- function() {
  list(
    historical = list(years = c(2024L, 2025L),
                      default_service = "Habitual BH, assumed where evidence is absent",
                      extra_returns = "Estimated symmetric service; not an observed timetable"),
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

# Historical reconstruction, not a complete record of observed operation.
# The evidence inventory is documentary; executable rules stay explicit here.
historical_holidays <- function(year) {
  fixed <- c("01-01", "04-21", "05-01", "08-15", "09-07", "10-12", "11-02",
             "11-15", "11-20", "12-08", "12-25")
  movable <- if (year == 2024L) c("03-29", "05-30") else c("04-18", "06-19")
  # National + BH religious holidays. Applying BH's day type line-wide is a
  # modelling assumption; municipal office closures are not transit calendars.
  as.Date(paste(year, c(fixed, movable), sep = "-"))
}

historical_offer <- function(start, end, headway, from = "ELD", to = "VRO",
                             source = "habitual", offset = 0) {
  data.frame(start = start, end = end, from = from, to = to,
             headway = headway, offset = offset, source = source)
}

# Replace a window rather than adding exceptional service over the baseline.
historical_override <- function(plan, start, end, offer) {
  before <- plan[plan$start < start, , drop = FALSE]
  before$end <- pmin(before$end, start)
  after <- plan[plan$end > end, , drop = FALSE]
  after$start <- pmax(after$start, end)
  offer$start <- start
  offer$end <- end
  rbind(before, offer, after)
}

historical_day <- function(date, holidays) {
  date <- as.Date(date)
  day <- as.integer(format(date, "%u"))
  holiday <- date %in% holidays
  weekday <- day <= 5L && !holiday
  opening <- 5L * 3600L + 15L * 60L
  closing <- 23L * 3600L
  peak <- c(6 * 3600, 8.5 * 3600, 16.5 * 3600, 19 * 3600)
  plan <- historical_offer(opening, closing, 900)
  if (weekday || (day == 6L && !holiday)) {
    plan <- historical_override(plan, peak[1], peak[2], historical_offer(0, 0, 450))
  }
  if (weekday) plan <- historical_override(plan, peak[3], peak[4], historical_offer(0, 0, 450))
  in_range <- function(a, b) date >= as.Date(a) && date <= as.Date(b)
  all_day <- function(h, source) historical_offer(opening, closing, h, source = source)
  split_offer <- function(h, source, transfer = "", extra = "", extra_h = h, offset = h / 2) {
    if (nzchar(transfer)) {
      offer <- rbind(historical_offer(0, 0, h, "ELD", transfer, source),
                     historical_offer(0, 0, h, transfer, "VRO", source))
    } else offer <- historical_offer(0, 0, h, source = source)
    if (nzchar(extra)) {
      ends <- strsplit(extra, ":", fixed = TRUE)[[1]]
      offer <- rbind(offer, historical_offer(0, 0, extra_h, ends[1], ends[2], source, offset))
    }
    offer
  }
  phase <- function(low, high, source, transfer = "", extra = "", extra_h = high,
                     morning = 6 * 3600, off_transfer = "") {
    plan <<- historical_override(plan, opening, closing, split_offer(low, source, off_transfer))
    if (weekday) {
      offer <- split_offer(high, source, transfer, extra, extra_h)
      plan <<- historical_override(plan, morning, peak[2], offer)
      plan <<- historical_override(plan, peak[3], peak[4], offer)
    }
  }
  if (in_range("2024-08-10", "2024-08-15")) {
    phase(if (weekday) 1080 else 1200, 780, "S01", "CTL")
  }
  if (date == as.Date("2024-08-16")) phase(900, 600, "S02")
  if (date == as.Date("2024-08-17")) plan <- all_day(900, "S02")
  if (date == as.Date("2024-08-18")) {
    plan <- all_day(900, "S02")
    plan <- historical_override(plan, 6.5 * 3600, 8.5 * 3600, historical_offer(0, 0, 600, source = "S02"))
  }
  if (date %in% as.Date(c("2024-09-21", "2024-09-28"))) plan <- all_day(900, "S03")
  if (date == as.Date("2024-10-11")) {
    plan <- historical_override(plan, 20 * 3600, closing, historical_offer(0, 0, 900, source = "S04"))
  }
  if (in_range("2024-10-12", "2024-10-20") && weekday) phase(900, 720, "S04", morning = opening)
  if (in_range("2024-11-15", "2024-11-24")) phase(1200, 780, "S05;S06", "STZ")
  if (date %in% as.Date(c("2024-12-07", "2024-12-14"))) plan <- all_day(900, "S07")
  if (in_range("2025-01-04", "2025-01-12")) plan <- all_day(960, "S08")
  if (in_range("2025-01-25", "2025-02-02")) {
    if (weekday) phase(960, 960, "S09", "CPR", "CTL:VRO", 960, off_transfer = "CPR")
    else plan <- all_day(1440, "S09")
  }
  if (date == as.Date("2025-03-22")) plan <- all_day(1200, "S10")
  if (date == as.Date("2025-03-23")) plan <- all_day(1320, "S10")
  if (in_range("2025-03-24", "2025-03-28")) {
    plan <- historical_override(plan, 21 * 3600, closing, historical_offer(0, 0, 1380, source = "S10"))
  }
  if (in_range("2025-04-07", "2025-04-11")) {
    plan <- historical_override(plan, 20 * 3600, closing, historical_offer(0, 0, 1380, source = "S11"))
  }
  if (in_range("2025-05-31", "2025-06-08")) phase(1500, 660, "S12")
  if (in_range("2025-06-28", "2025-07-06")) phase(1440, 900, "S13", "HFL", "ELD:SEF", 900)
  if (in_range("2025-07-19", "2025-07-27")) {
    # 1/720 + 1/1200 = 1/450. Mean aggregate interval, not equal spacing.
    phase(1440, 720, "S14;S15", extra = "ELD:CTL", extra_h = 1200)
  }
  if (in_range("2025-08-25", "2025-08-29") || in_range("2025-09-08", "2025-09-14")) {
    source <- if (format(date, "%m") == "08") "S16" else "S17"
    plan <- historical_override(plan, 20 * 3600, closing, historical_offer(0, 0, 1080, source = source))
  }
  if (in_range("2025-10-04", "2025-10-21")) phase(1080, 900, "S18", "CAL", "CTL:VRO", 900)
  if (in_range("2025-10-13", "2025-10-19")) phase(if (weekday) 1260 else 1080, 900,
                                                               "S19", "CAL", "CTL:VRO", 900, morning = opening)
  if (date %in% as.Date(c("2025-11-17", "2025-11-18"))) {
    h <- if (format(date, "%d") == "17") 1380 else 1320
    plan <- historical_override(plan, 20 * 3600, closing, historical_offer(0, 0, h, source = "S20"))
  }
  if (in_range("2025-11-19", "2025-11-23")) phase(1320, 1320, "S20", extra = "ELD:CTL", extra_h = 1320, morning = opening)
  plan <- plan[order(plan$start, plan$from, plan$to), ]
  rownames(plan) <- NULL
  plan
}

historical_schedule <- function(year, evidence_files) {
  stopifnot(year %in% c(2024L, 2025L), all(file.exists(evidence_files)))
  sources <- utils::read.csv(evidence_files[grepl("sources_2024_2025.csv$", evidence_files)], stringsAsFactors = FALSE)
  dates <- seq(as.Date(paste0(year, "-01-01")), as.Date(paste0(year, "-12-31")), by = "day")
  days <- lapply(seq_along(dates), function(i) historical_day(dates[i], historical_holidays(year)))
  signatures <- vapply(days, digest::digest, "", algo = "sha256")
  unique_signatures <- unique(signatures)
  plans <- days[match(unique_signatures, signatures)]
  ids <- paste0("h", year, "_", sprintf("%02d", seq_along(plans)))
  names(plans) <- ids
  used_sources <- unique(unlist(strsplit(unlist(lapply(plans, `[[`, "source")), ";", fixed = TRUE)))
  stopifnot(all(setdiff(used_sources, "habitual") %in% sources$source_id))
  list(year = year, plans = plans,
       dates = data.frame(date = format(dates, "%Y%m%d"), service_id = ids[match(signatures, unique_signatures)]))
}
