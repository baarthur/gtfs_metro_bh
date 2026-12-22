# reatroactive 2025 feed

feed_25 <- gtfstools::read_gtfs("output/metro_bh_current.zip") |>
  gtfstools::filter_by_route_id("L1")

feed_25$calendar <- feed_25$calendar |>
  mutate(start_date = as.Date("2025-01-01"), end_date = as.Date("2025-12-31"))

feed_25 |>
  gtfstools::write_gtfs(path = "output/metro_bh_202512.zip")
