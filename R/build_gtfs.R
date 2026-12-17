# Run from the project root with Rscript R/build_gtfs.R
suppressPackageStartupMessages({
  library(sf)
  library(dplyr)
})
source("R/geometry.R")
source("R/feed.R")
source("R/service_spec.R")
source("R/audit.R")
spec <- service_spec()
check_service_spec(spec)

input <- "data-raw"
output <- "output"
dir.create(output, showWarnings = FALSE)
l1 <- read_map(file.path(input, "Linha_1.geojson"))
l2 <- read_map(file.path(input, "Linha_2_fase_1.geojson"))
osm_file <- file.path(input, "nova_suica.osm")
osm_station <- st_read(osm_file, layer = "points", quiet = TRUE) |>
  filter(osm_id == "12214028261") |> st_transform(31983) |> st_geometry()
osm_track <- st_read(osm_file, layer = "lines", quiet = TRUE) |>
  filter(osm_id == "403955211") |> st_transform(31983) |> st_geometry()
stopifnot(length(osm_station) == 1, length(osm_track) == 1)

points_in <- function(x) x[st_geometry_type(x) == "POINT", ]
lines_in <- function(x) x[st_geometry_type(x) == "LINESTRING", ] |> st_geometry()
p1 <- points_in(l1)
p2 <- points_in(l2)
# MapHub exports L1 segments in reverse order and L2 in forward order.
g1 <- join_map_segments(rev(lines_in(l1)), st_geometry(p1)[1])
g2 <- join_map_segments(lines_in(l2), st_geometry(p2)[1])
g1 <- splice_track(g1, osm_track, osm_station)
# The planned L2 terminus is aligned to the OSM station area.
g2 <- align_end(g2, sf::st_line_sample(osm_track, sample = project_points(osm_track, osm_station) / line_length(osm_track)))
g1 <- clean_line(g1)
g2 <- clean_line(g2)

ids1 <- c("NEL", "ELD", "CIL", "VOE", "GAM", "NVS", "CAL", "CPR", "LGA", "CTL",
          "SEF", "STZ", "HFL", "SIN", "JCS", "MSH", "SGB", "PMA", "WLB", "FLR", "VRO")
ids2 <- c("BRO", "FRG", "VTA", "NCT", "NGA", "AMZ", "NVS")
stopifnot(nrow(p1) == length(ids1), nrow(p2) == length(ids2))
map_ids <- function(points) {
  purrr::map_chr(points$description, function(description) {
    match <- regmatches(description, regexec("code_st: ([A-Z]+)", description))[[1]]
    if (length(match) != 2) stop("Station without code_st in source map")
    match[2]
  })
}
stopifnot(identical(map_ids(p1), ids1), identical(map_ids(p2), ids2))
names1 <- as.character(p1$title)
names1[ids1 == "VOE"] <- "Vila Oeste"
names1[ids1 == "NVS"] <- "Nova Suíça"
names1[ids1 == "JCS"] <- "José Cândido da Silveira"
names2 <- as.character(p2$title)
names2[ids2 == "NVS"] <- "Nova Suíça"

# Four conceptual platforms, located around the OSM track at Nova Suíça.
# OSM identifies the station and one track, but does not identify four platforms.
# Offsets and direction assignments are modelling assumptions in metres.
nvs_platforms <- platform_points(osm_track, osm_station, spec$platforms$offset_m)
names(nvs_platforms) <- spec$platforms$stop_id
p1_geom <- st_geometry(p1)
p2_geom <- st_geometry(p2)
p1_geom[ids1 == "NVS"] <- nvs_platforms["NVS_L1_1"]
p2_geom[ids2 == "NVS"] <- nvs_platforms["NVS_L2_1"]

make_line <- function(route, ids, names, points, shape, speed) {
  loc <- project_points(shape, points)
  stopifnot(all(diff(loc) > 0))
  distance <- as.numeric(st_distance(points, shape))
  message(route, " maximum stop distance: ", round(max(distance), 1), " m")
  if (max(distance) > 100) warning(route, ": review stop-to-shape distances")
  segments <- segment_track(shape, points, ids)
  list(route = route, ids = ids, names = names, points = points, shape = shape,
       loc = loc, speed = speed, segments = segments)
}
line1 <- make_line("L1", ids1, names1, p1_geom, g1, spec$routes$speed_kmh[match("L1", spec$routes$route_id)])
line2 <- make_line("L2", ids2, names2, p2_geom, g2, spec$routes$speed_kmh[match("L2", spec$routes$route_id)])
# Slice L2 by the two endpoints of each operating scenario.
slice_service <- function(line, from, to) {
  endpoints <- match(c(from, to), line$ids)
  stopifnot(!anyNA(endpoints), endpoints[1] != endpoints[2])
  idx <- seq(min(endpoints), max(endpoints))
  if (length(idx) == length(line$ids)) return(line)
  shape <- slice_line(line$shape, line$loc[idx[1]], line$loc[tail(idx, 1)])
  make_line(line$route, line$ids[idx], line$names[idx], line$points[idx], shape, line$speed)
}

# Export station-to-station segments for inspection.
segments <- bind_rows(mutate(line1$segments, route_id = "L1"),
                      mutate(line2$segments, route_id = "L2"))
sf::st_write(segments, file.path(output, "segments.gpkg"), layer = "segments",
             delete_dsn = TRUE, quiet = TRUE)
periods <- purrr::pmap(spec$periods, function(label, start_date, end_date, l2_from, l2_to) {
  l2 <- slice_service(line2, l2_from, l2_to)
  build_feed(list(line1, l2), start_date, end_date, label, osm_station, nvs_platforms, spec)
}) |> purrr::set_names(spec$periods$label)
agency <- data.frame(agency_id = "metro_bh", agency_name = "Metrô BH (projeção)",
                     agency_url = "https://www.metrobh.com.br/",
                     agency_timezone = "America/Sao_Paulo", agency_lang = "pt")
routes <- data.frame(route_id = spec$routes$route_id, agency_id = "metro_bh",
                     route_short_name = spec$routes$route_short_name,
                     route_long_name = spec$routes$route_long_name,
                     route_type = 1L, route_color = spec$routes$route_color)
feed_info <- data.frame(feed_publisher_name = "Arthur Bazolli",
                        feed_publisher_url = "https://baarthur.github.io/",
                        feed_contact_url = "https://baarthur.github.io/", feed_lang = "pt",
                        feed_start_date = min(spec$periods$start_date),
                        feed_end_date = max(spec$periods$end_date),
                        feed_version = "1.0")

write_feed <- function(tables, folder, zip_name, info = feed_info) {
  dir.create(folder, showWarnings = FALSE, recursive = TRUE)
  feed_routes <- routes
  if (zip_name == "metro_bh_current.zip") {
    feed_routes$route_long_name[feed_routes$route_id == "L2"] <- "Amazonas - Nova Suíça"
  }
  tables <- c(list(agency = agency, routes = feed_routes, feed_info = info), tables)
  assert_gtfs(tables, file.path(output, "audit", sub("[.]zip$", ".csv", zip_name)))
  purrr::iwalk(tables, function(table, name) {
    write.csv(table, file.path(folder, paste0(name, ".txt")),
              row.names = FALSE, na = "", fileEncoding = "UTF-8")
  })
  target <- normalizePath(dirname(folder))
  zip_path <- file.path(target, zip_name)
  if (file.exists(zip_path)) unlink(zip_path)
  old <- setwd(folder)
  tryCatch(utils::zip(zip_path, paste0(names(tables), ".txt")), finally = setwd(old))
}
purrr::iwalk(periods, function(tables, name) {
  info <- feed_info
  period <- spec$periods[match(name, spec$periods$label), ]
  info$feed_start_date <- period$start_date
  info$feed_end_date <- period$end_date
  write_feed(tables, file.path(output, name), paste0("metro_bh_", name, ".zip"), info)
})
# Combined feed keeps each period's service and shape IDs distinct.
combined <- purrr::map(names(periods[[1]]), function(name) {
  if (name %in% c("stops", "transfers")) {
    keys <- if (name == "stops") "stop_id" else c("from_stop_id", "to_stop_id")
    distinct_consistent(bind_rows(purrr::map(periods, `[[`, name)), keys)
  } else bind_rows(purrr::map(periods, `[[`, name))
})
names(combined) <- names(periods[[1]])
write_feed(combined, file.path(output, "feed"), "metro_bh.zip")
