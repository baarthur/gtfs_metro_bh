library(ggplot2)
library(dplyr)
library(gtfstools)

feed <- read_gtfs("output/metro_bh.zip")

stops <- gtfstools::get_stops_geometry(feed)
served_stops <- feed$trips |>
  select(trip_id, shape_id) |>
  mutate(period = sub("_L[0-9]+_[01]$", "", shape_id)) |>
  inner_join(feed$stop_times |> select(trip_id, stop_id), by = "trip_id") |>
  distinct(period, stop_id)
stops <- stops |> inner_join(served_stops, by = "stop_id")
shapes <- gtfstools::get_shapes_geometry(feed)
shapes <- shapes |>
  tidyr::extract(
    shape_id,
    into = c("period", "line", "direction"),
    regex = "^(.*)_(L[0-9]+)_([01])$"
  ) |>
  sf::st_as_sf(crs = 4326)

source("R/service_spec.R")
period_labels <- service_spec()$periods |>
  transmute(period = label, periodo = paste(start_date, end_date, sep = " – "))
shapes <- shapes |> left_join(period_labels, by = "period")

stops <- left_join(stops, distinct(sf::st_drop_geometry(shapes), periodo, period)) |>
  sf::st_as_sf()

pal <- feed$routes |>
  select(route_id, route_color) |>
  mutate(route_color = paste0("#", route_color)) |>
  tibble::deframe()

plot <- ggplot() +
  geom_sf(data = shapes, aes(color = line)) +
  geom_sf(data = stops) +
  scale_color_manual(values = pal) +
  facet_wrap(vars(periodo)) +
  labs(title = "GTFS do Metrô BH", color = "") +
  theme_void() +
  theme(legend.position = "bottom")

dir.create("output/local", recursive = TRUE, showWarnings = FALSE)
ggsave("output/local/metro_bh_preview.png", plot = plot, dpi = 300, bg = "white")
