library(targets)
tar_option_set(packages = c("sf", "dplyr", "purrr", "lwgeom"))
for (file in c("geometry", "network", "audit", "feed", "service_spec", "historical_feed", "release_spec", "release")) {
  source(paste0("R/", file, ".R"))
}

# Re-evaluated when the pipeline is inspected: adding the optional JAR changes the graph input.
validator_paths <- "tools/gtfs-validator-v6.0.0.jar"
validator_paths <- validator_paths[file.exists(validator_paths)]

list(
  tar_target(source_files, c("data-raw/Linha_1.geojson", "data-raw/Linha_2_fase_1.geojson",
                            "data-raw/nova_suica.osm"), format = "file"),
  tar_target(source_register, "data-raw/source_register.csv", format = "file"),
  tar_target(exception_file, "data-raw/calendars/service_exceptions.csv", format = "file"),
  tar_target(service_exceptions, read_service_exceptions(exception_file)),
  tar_target(spec, { x <- service_spec(); check_service_spec(x); x }),
  tar_target(release, { x <- release_spec(); check_release_spec(x, spec); x }),
  tar_target(historical_sources, list.files("data-raw/historical_service", pattern = "[.]csv$", full.names = TRUE), format = "file"),
  tar_target(historical_years, spec$historical$years),
  tar_target(historical_configs, historical_schedule(historical_years, historical_sources),
             pattern = map(historical_years), iteration = "list"),
  tar_target(platforms, spec$platforms),
  tar_target(network, prepare_network(source_files, platforms)),
  tar_target(historical_lines, historical_geometry(network)),
  tar_target(historical_segments, write_segments(historical_lines, "historical", "output/build/historical_segments"), format = "file"),
  tar_target(historical_tables, historical_metadata(
    historical_feed(historical_lines, historical_configs, network, spec), spec, release, historical_configs$year),
    pattern = map(historical_configs), iteration = "list"),
  tar_target(historical_files, write_feed_product(historical_tables,
    paste0("metro_bh_", historical_configs$year, ".zip"), paste0("historical_", historical_configs$year)),
    pattern = map(historical_configs, historical_tables), format = "file"),
  tar_target(historical_diagnostics, write_historical_diagnostics(historical_configs, historical_tables),
    pattern = map(historical_configs, historical_tables), format = "file"),
  tar_target(geometry_specs, lapply(seq_len(nrow(spec$periods)), function(i) {
    as.list(spec$periods[i, c("label", "l1_nvs", "l2_mode")])
  }), iteration = "list"),
  tar_target(period_configs, resolved_periods(spec, service_exceptions), iteration = "list"),
  tar_target(period_lines, period_geometry(network, geometry_specs),
             pattern = map(geometry_specs), iteration = "list"),
  tar_target(segment_files, write_segments(period_lines, geometry_specs$label),
             pattern = map(period_lines, geometry_specs), format = "file"),
  tar_target(period_tables, list(label = period_configs$period$label,
                               tables = period_feed(period_lines, period_configs$period, network,
                                                    period_configs$spec, period_configs$exceptions)),
             pattern = map(period_lines, period_configs), iteration = "list"),
  tar_target(main_tables, feed_metadata(select_period_tables(period_tables, release$feeds$main$periods),
                                       spec, release, "main")),
  tar_target(future_tables, feed_metadata(select_period_tables(period_tables, release$feeds$future$periods),
                                         spec, release, "future")),
  tar_target(main_files, write_feed_product(main_tables, release$feeds$main$zip_name, "main"), format = "file"),
  tar_target(future_files, write_feed_product(future_tables, release$feeds$future$zip_name, "future"), format = "file"),
  tar_target(test_files, c("tests/check_feed.py", "tests/test_audit.R", "tests/test_dwell.R",
                           "tests/test_scenarios.R", "tests/check_historical.py"), format = "file"),
  tar_target(local_validation, run_feed_checks(c(main_files, future_files, historical_files, historical_diagnostics, segment_files, historical_segments), test_files), format = "file"),
  tar_target(validator_source, validator_paths, format = if (length(validator_paths)) "file" else "rds"),
  tar_target(mobilitydata_validation, run_mobilitydata(validator_source, c(main_files, future_files, historical_files), spec, release), format = "file"),
  tar_target(code_files, c("_targets.R", "README.md", setdiff(list.files("R", "[.]R$", full.names = TRUE), "R/write_feed_2025.R"), test_files), format = "file"),
  tar_target(lockfile, "renv.lock", format = "file"),
  tar_target(release_files, finalize_release(release, spec, service_exceptions,
                                            c(main_files, future_files, historical_files), c(segment_files, historical_segments, historical_diagnostics), c(local_validation, mobilitydata_validation),
                                            c(source_files, source_register, exception_file, historical_sources), code_files, lockfile),
             format = "file")
)
