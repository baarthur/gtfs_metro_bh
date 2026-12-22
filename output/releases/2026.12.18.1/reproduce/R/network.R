# Network preparation uses SIRGAS 2000 / UTM 23S (metres).
make_line <- function(route, ids, names, points, shape, speed = NA_real_) {
  loc <- project_points(shape, points)
  stopifnot(all(diff(loc) > 0))
  distance <- as.numeric(st_distance(points, shape))
  message(route, " maximum stop distance: ", round(max(distance), 1), " m")
  if (max(distance) > 100) warning(route, ": review stop-to-shape distances")
  segments <- segment_track(shape, points, ids)
  list(route = route, ids = ids, names = names, points = points, shape = shape,
       loc = loc, speed = speed, segments = segments)
}

prepare_network <- function(source_files, platforms) {
  l1 <- read_map(source_files[1])
  l2 <- read_map(source_files[2])
  osm_file <- source_files[3]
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
  nvs_platforms <- platform_points(osm_track, osm_station, platforms$offset_m)
  names(nvs_platforms) <- platforms$stop_id
  p1_geom <- st_geometry(p1)
  p2_geom <- st_geometry(p2)
  p1_geom[ids1 == "NVS"] <- nvs_platforms["NVS_L1_1"]
  p2_geom[ids2 == "NVS"] <- nvs_platforms["NVS_L2_1"]
  
  list(
    L1 = make_line("L1", ids1, names1, p1_geom, g1),
    L2 = make_line("L2", ids2, names2, p2_geom, g2),
    osm_station = osm_station, nvs_platforms = nvs_platforms
  )
}

select_line <- function(line, active_ids) {
  idx <- match(active_ids, line$ids)
  stopifnot(length(idx) >= 2L, !anyNA(idx), all(diff(idx) > 0))
  shape <- line$shape
  if (idx[1] != 1L || tail(idx, 1) != length(line$ids)) {
    shape <- slice_line(shape, line$loc[idx[1]], line$loc[tail(idx, 1)])
  }
  make_line(line$route, line$ids[idx], line$names[idx], line$points[idx], shape)
}

period_geometry <- function(network, period) {
  l1_ids <- network$L1$ids
  if (!period$l1_nvs) l1_ids <- setdiff(l1_ids, "NVS")
  lines <- list(select_line(network$L1, l1_ids))
  if (period$l2_mode != "none") {
    ids <- if (period$l2_mode == "full") network$L2$ids else c("AMZ", "NVS")
    lines <- c(lines, list(select_line(network$L2, ids)))
  }
  lines
}

write_segments <- function(lines, label, output = "output/build/segments") {
  # GDAL's documented override makes GeoPackage last_change deterministic.
  previous_date <- Sys.getenv("OGR_CURRENT_DATE", unset = NA_character_)
  on.exit(if (is.na(previous_date)) Sys.unsetenv("OGR_CURRENT_DATE") else
    Sys.setenv(OGR_CURRENT_DATE = previous_date), add = TRUE)
  Sys.setenv(OGR_CURRENT_DATE = "2000-01-01T00:00:00.000Z")
  dir.create(output, recursive = TRUE, showWarnings = FALSE)
  segments <- dplyr::bind_rows(purrr::map(lines, function(line) {
    dplyr::mutate(line$segments, route_id = line$route, period = label)
  }))
  path <- file.path(output, paste0(label, ".gpkg"))
  sf::st_write(segments, path, layer = "segments", delete_dsn = TRUE, quiet = TRUE)
  path
}
