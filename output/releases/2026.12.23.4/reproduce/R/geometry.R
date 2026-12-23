# Geometry operations use SIRGAS 2000 / UTM 23S, in metres.
read_map <- function(path) {
  x <- sf::st_read(path, quiet = TRUE, stringsAsFactors = FALSE)
  sf::st_transform(x, 31983)
}

# Join ordered station-to-station lines, reversing segments when necessary.
# Small gaps between hand-drawn segments are connected with straight lines.
join_map_segments <- function(lines, start, max_gap = 150) {
  xy <- sf::st_coordinates(start)[1, 1:2]
  result <- matrix(xy, nrow = 1)
  state <- purrr::reduce(seq_along(lines), function(state, j) {
    coords <- sf::st_coordinates(lines[j])[, 1:2, drop = FALSE]
    xy <- state$xy
    if (sum((coords[nrow(coords), ] - xy)^2) < sum((coords[1, ] - xy)^2)) {
      coords <- coords[nrow(coords):1, , drop = FALSE]
    }
    gap <- sqrt(sum((coords[1, ] - xy)^2))
    if (gap > max_gap) stop("Unexpected map gap: ", round(gap), " m")
    list(coords = rbind(state$coords, coords), xy = coords[nrow(coords), ])
  }, .init = list(coords = result, xy = xy))
  sf::st_sfc(sf::st_linestring(state$coords), crs = 31983)
}

line_length <- function(line) as.numeric(sf::st_length(line))
project_points <- function(line, points) {
  as.numeric(sf::st_line_project(line, points))
}

slice_line <- function(line, from, to) {
  length <- line_length(line)
  stopifnot(from >= 0, to <= length + 0.01, to > from)
  lwgeom::st_linesubstring(line, from = from / length, to = min(to / length, 1))
}

# Replace a short section with OSM track geometry, connecting it to the map.
splice_track <- function(line, track, station, half_width = 150) {
  middle <- project_points(track, station)
  a <- max(0, middle - half_width)
  b <- min(line_length(track), middle + half_width)
  section <- slice_line(track, a, b)
  ends <- sf::st_sfc(sf::st_point(sf::st_coordinates(section)[1, 1:2]),
                     sf::st_point(tail(sf::st_coordinates(section), 1)[1, 1:2]), crs = 31983)
  loc <- project_points(line, ends)
  if (loc[1] > loc[2]) {
    section <- sf::st_reverse(section)
    loc <- rev(loc)
  }
  before <- slice_line(line, 0, loc[1])
  after <- slice_line(line, loc[2], line_length(line))
  coords <- rbind(sf::st_coordinates(before)[, 1:2],
                  sf::st_coordinates(section)[, 1:2],
                  sf::st_coordinates(after)[, 1:2])
  sf::st_sfc(sf::st_linestring(coords), crs = 31983)
}

# Offset along the normal to a track at the point nearest the station.
platform_points <- function(track, station, offsets) {
  d <- project_points(track, station)
  a <- max(0, d - 5)
  b <- min(line_length(track), d + 5)
  xy <- sf::st_coordinates(slice_line(track, a, b))[, 1:2, drop = FALSE]
  tangent <- xy[nrow(xy), ] - xy[1, ]
  normal <- c(-tangent[2], tangent[1]) / sqrt(sum(tangent^2))
  center <- sf::st_coordinates(sf::st_line_sample(track, sample = d / line_length(track)))[1, 1:2]
  sf::st_sfc(purrr::map(offsets, function(offset) sf::st_point(center + offset * normal)), crs = 31983)
}

# Align a planned terminus to the station area using a short straight connector.
align_end <- function(line, target, approach = 100) {
  n <- line_length(line)
  xy <- sf::st_coordinates(slice_line(line, 0, n - approach))[, 1:2, drop = FALSE]
  end <- sf::st_coordinates(target)[1, 1:2]
  sf::st_sfc(sf::st_linestring(rbind(xy, end)), crs = 31983)
}

# Remove repeated consecutive vertices before computing GTFS shape distances.
clean_line <- function(line) {
  xy <- sf::st_coordinates(line)[, 1:2, drop = FALSE]
  keep <- c(TRUE, rowSums(diff(xy)^2) > 1e-8)
  sf::st_sfc(sf::st_linestring(xy[keep, , drop = FALSE]), crs = sf::st_crs(line))
}

# Split at projected station positions, retaining the original track geometry.
segment_track <- function(line, points, ids, max_station_distance = 100) {
  loc <- project_points(line, points)
  distance <- as.numeric(sf::st_distance(points, line))
  stopifnot(length(ids) == length(loc), length(ids) >= 2, !anyDuplicated(ids),
            all(diff(loc) > 0), all(distance <= max_station_distance))
  geometry <- purrr::map(seq_len(length(ids) - 1), function(i) {
    slice_line(line, loc[i], loc[i + 1])[[1]]
  })
  sf::st_sf(
    from = head(ids, -1), to = tail(ids, -1), sequence = seq_along(geometry),
    start_m = head(loc, -1), end_m = tail(loc, -1),
    distance_m = diff(loc), from_offset_m = head(distance, -1),
    to_offset_m = tail(distance, -1),
    geometry = sf::st_sfc(geometry, crs = sf::st_crs(line))
  )
}
