# Packaging and local verification. No function publishes or changes Git history.
read_service_exceptions <- function(path) {
  dates <- utils::read.csv(path, colClasses = c(route_id = "character", date = "character"))
  stopifnot(all(dates$route_id %in% c("L1", "L2")),
            !anyNA(as.Date(dates$date, "%Y%m%d")),
            all(dates$exception_type %in% c(1L, 2L)),
            !anyDuplicated(dates[c("route_id", "date")]))
  dates
}

resolved_periods <- function(spec, exceptions) {
  lapply(seq_len(nrow(spec$periods)), function(i) {
    period <- as.list(spec$periods[i, ])
    config <- spec
    config$periods <- NULL
    route_ids <- if (period$l2_mode == "none") "L1" else c("L1", "L2")
    dates <- seq(as.Date(period$start_date, "%Y%m%d"), as.Date(period$end_date, "%Y%m%d"), by = "day")
    days <- unique(ifelse(as.integer(format(dates, "%u")) <= 5L, "weekday", "weekend"))
    config$windows_by_route <- stats::setNames(lapply(route_ids, function(id) {
      windows <- route_windows(spec, id, period)
      windows[windows$day %in% days, , drop = FALSE]
    }), route_ids)
    list(period = period, spec = config,
         exceptions = exceptions[exceptions$date >= period$start_date &
                                   exceptions$date <= period$end_date, , drop = FALSE])
  })
}

select_period_tables <- function(periods, labels) {
  index <- match(labels, vapply(periods, `[[`, "", "label"))
  stopifnot(!anyNA(index))
  combine_feed_tables(lapply(periods[index], `[[`, "tables"))
}

feed_metadata <- function(tables, spec, release, product) {
  route_spec <- spec$routes[spec$routes$route_id %in% tables$trips$route_id, ]
  agency <- data.frame(agency_id = "metro_bh", agency_name = "Metrô BH (estudo não oficial)",
                       agency_url = "https://www.metrobh.com.br/",
                       agency_timezone = "America/Sao_Paulo", agency_lang = "pt")
  routes <- data.frame(route_id = route_spec$route_id, agency_id = "metro_bh",
                       route_short_name = route_spec$route_short_name,
                       route_long_name = route_spec$route_long_name,
                       route_type = 1L, route_color = route_spec$route_color)
  info <- data.frame(feed_publisher_name = "Arthur Bazolli",
                     feed_publisher_url = "https://baarthur.github.io/",
                     feed_contact_url = "https://baarthur.github.io/", feed_lang = "pt",
                     feed_start_date = min(tables$calendar$start_date),
                     feed_end_date = max(tables$calendar$end_date),
                     feed_version = paste(release$release_id, product, sep = "_"))
  c(list(agency = agency, routes = routes, feed_info = info), tables)
}

write_feed_product <- function(tables, zip_name, product) {
  folder <- file.path("output", "build", product)
  dir.create(folder, showWarnings = FALSE, recursive = TRUE)
  # Remove only generated TXT files in this product's staging folder.
  unlink(list.files(folder, pattern = "[.]txt$", full.names = TRUE))
  audit_path <- file.path(folder, "audit.csv")
  assert_gtfs(tables, audit_path)
  paths <- vapply(names(tables), function(name) {
    path <- file.path(folder, paste0(name, ".txt"))
    utils::write.csv(tables[[name]], path, row.names = FALSE, na = "", fileEncoding = "UTF-8")
    path
  }, "")
  # Fixed entry timestamps make repeated ZIP builds byte-identical.
  Sys.setFileTime(paths, as.POSIXct("2000-01-01 00:00:00", tz = "UTC"))
  zip_path <- file.path("output", zip_name)
  absolute_zip <- file.path(normalizePath("output"), zip_name)
  if (file.exists(zip_path)) unlink(zip_path)
  old <- setwd(folder)
  on.exit(setwd(old), add = TRUE)
  status <- utils::zip(absolute_zip, basename(paths), flags = "-q -X")
  if (status != 0 || !file.exists(absolute_zip)) stop("GTFS ZIP creation failed")
  c(zip_path, unname(paths), audit_path)
}

run_feed_checks <- function(feed_files, test_files) {
  stopifnot(all(file.exists(c(feed_files, test_files))))
  checks <- list(
    python = c("python3", "tests/check_feed.py"),
    audit = c("Rscript", "tests/test_audit.R"),
    dwell = c("Rscript", "tests/test_dwell.R"),
    scenarios = c("Rscript", "tests/test_scenarios.R"),
    historical = c("python3", "tests/check_historical.py")
  )
  results <- lapply(checks, function(command) {
    log <- system2(command[1], command[-1], stdout = TRUE, stderr = TRUE)
    status <- attr(log, "status")
    if (is.null(status)) status <- 0L
    if (status != 0L) stop(paste(log, collapse = "\n"))
    list(status = status, output = unname(log))
  })
  path <- "output/build/checks.json"
  jsonlite::write_json(list(local_checks = results),
                       path, pretty = TRUE, auto_unbox = TRUE)
  path
}

sha256_file <- function(path) digest::digest(file = path, algo = "sha256", serialize = FALSE)

# Returns the same paths on repeat builds; differing contents require a new release ID.
finalize_release <- function(release, spec, exceptions, product_files, segment_files,
                             validation_files, source_files, code_files, lockfile) {
  inputs <- unique(c(source_files, code_files, lockfile))
  artifacts <- unique(c(product_files, segment_files, validation_files))
  stopifnot(all(file.exists(c(inputs, artifacts))))
  stage <- tempfile("release-stage-")
  dir.create(stage)
  on.exit(unlink(stage, recursive = TRUE), add = TRUE)
  copy_into <- function(paths, prefix) {
    vapply(paths, function(path) {
      relative <- file.path(prefix, path)
      target <- file.path(stage, relative)
      dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
      if (!file.copy(path, target, overwrite = FALSE)) stop("Cannot snapshot ", path)
      relative
    }, "")
  }
  copied <- c(copy_into(inputs, "reproduce"), copy_into(artifacts, "artifacts"))
  jsonlite::write_json(list(release = release, service = spec, exceptions = exceptions),
                       file.path(stage, "configuration.json"), pretty = TRUE,
                       auto_unbox = TRUE, dataframe = "rows", digits = NA)
  environment <- list(R = R.version.string, platform = R.version$platform,
                      external = as.list(sf::sf_extSoftVersion()),
                      packages = as.list(vapply(c("targets", "sf", "dplyr", "purrr", "lwgeom", "digest", "jsonlite"),
                                               function(p) as.character(utils::packageVersion(p)), "")))
  jsonlite::write_json(environment, file.path(stage, "environment.json"), pretty = TRUE, auto_unbox = TRUE)
  copied <- c(copied, "configuration.json", "environment.json")
  hashes <- stats::setNames(vapply(file.path(stage, copied), sha256_file, ""), copied)
  git_commit <- suppressWarnings(system2("git", c("rev-parse", "HEAD"), stdout = TRUE, stderr = FALSE))
  git_status <- suppressWarnings(system2("git", c("status", "--porcelain"), stdout = TRUE, stderr = FALSE))
  manifest <- list(release_id = release$release_id, git_commit = git_commit,
                   worktree_dirty = length(git_status) > 0L,
                   provenance = "Effective source files are snapshotted; commit alone may not describe local changes",
                   feeds = release$feeds, limitations = release$limitations,
                   sha256 = as.list(hashes))
  jsonlite::write_json(manifest, file.path(stage, "manifest.json"), pretty = TRUE, auto_unbox = TRUE)
  checksum_hashes <- c(hashes, manifest.json = sha256_file(file.path(stage, "manifest.json")))
  writeLines(paste(checksum_hashes, names(checksum_hashes), sep = "  "), file.path(stage, "SHA256SUMS"))
  files <- c(copied, "manifest.json", "SHA256SUMS")
  destination <- file.path("output", "releases", release$release_id)
  if (dir.exists(destination)) {
    existing <- list.files(destination, recursive = TRUE, all.files = TRUE, no.. = TRUE)
    same <- all(existing %in% files) && all(vapply(existing, function(path) {
      identical(sha256_file(file.path(stage, path)), sha256_file(file.path(destination, path)))
    }, logical(1)))
    if (!same) stop("Release already exists with different contents; choose a new release_id: ", release$release_id)
  }
  dir.create(destination, recursive = TRUE, showWarnings = FALSE)
  for (path in files) {
    if (!file.exists(file.path(destination, path))) {
      target <- file.path(destination, path)
      dir.create(dirname(target), recursive = TRUE, showWarnings = FALSE)
      if (!file.copy(file.path(stage, path), target)) stop("Cannot finalize ", path)
    }
  }
  file.path(destination, files)
}

# Optional external validator: missing tools are reported, never treated as a pass.
run_mobilitydata <- function(jar_files, product_files, spec, release) {
  stopifnot(all(file.exists(product_files)))
  root <- "output/build/mobilitydata"
  dir.create(root, recursive = TRUE, showWarnings = FALSE)
  summary_path <- file.path(root, "summary.json")
  if (!length(jar_files)) {
    jsonlite::write_json(list(status = "not_run", reason = "MobilityData JAR not available locally"),
                         summary_path, pretty = TRUE, auto_unbox = TRUE)
    return(summary_path)
  }
  cases <- dplyr::bind_rows(lapply(release$feeds, function(product) {
    if (!length(product$periods)) {
      calendar_path <- file.path("output/build", sub("metro_bh_", "historical_", sub("[.]zip$", "", product$zip_name)), "calendar_dates.txt")
      stopifnot(calendar_path %in% product_files)
      dates <- utils::read.csv(calendar_path, colClasses = "character")
      first <- vapply(split(dates$date, dates$service_id), min, "")
      return(data.frame(product = product$zip_name, date = format(as.Date(first, "%Y%m%d"), "%Y-%m-%d")))
    }
    periods <- spec$periods[match(product$periods, spec$periods$label), ]
    dates <- as.Date(periods$start_date, "%Y%m%d")
    for (i in seq_len(nrow(periods))) {
      if (periods$l2_mode[i] %in% c("assisted", "weekday")) {
        while (as.integer(format(dates[i], "%u")) > 5L) dates[i] <- dates[i] + 1L
      }
    }
    data.frame(product = product$zip_name, date = format(dates, "%Y-%m-%d"))
  }))
  validation_paths <- character()
  results <- lapply(seq_len(nrow(cases)), function(i) {
    case <- cases[i, ]
    output <- file.path(root, paste(sub("[.]zip$", "", case$product), case$date, sep = "_"))
    dir.create(output, recursive = TRUE, showWarnings = FALSE)
    log <- file.path(output, "validator.log")
    status <- system2("java", c("-jar", shQuote(jar_files[1]), "-i", file.path("output", case$product),
                                "-o", output, "-svu", "-c", "BR", "-d", case$date), stdout = log, stderr = log)
    report_path <- file.path(output, "report.json")
    if (status != 0L || !file.exists(report_path)) stop("MobilityData failed: ", log)
    # Canonical reports expose the local input URI; retain it as a portable
    # project-relative URI without changing validation findings.
    source_uri <- paste0("file://", normalizePath("."), "/")
    for (path in c(report_path, log)) {
      content <- readLines(path, warn = FALSE)
      writeLines(gsub(source_uri, "file:./", content, fixed = TRUE), path, useBytes = TRUE)
    }
    report <- jsonlite::read_json(report_path, simplifyVector = FALSE)
    if (is.null(report$summary) || is.null(report$notices)) stop("Unexpected MobilityData report: ", report_path)
    system_errors <- jsonlite::read_json(file.path(output, "system_errors.json"))
    if (length(system_errors$notices)) stop("MobilityData system errors: ", log)
    notices <- report$notices
    if (any(vapply(notices, function(n) identical(n$severity, "ERROR"), logical(1)))) {
      stop("MobilityData reported errors: ", report_path)
    }
    files <- list.files(output, recursive = TRUE, full.names = TRUE)
    # HTML previews remain local; portable JSON/logs carry the validation record.
    files <- files[!grepl("[.]html?$", files, ignore.case = TRUE)]
    validation_paths <<- c(validation_paths, files)
    list(product = case$product, date = case$date, notices = notices)
  })
  jsonlite::write_json(list(status = "completed", validator_version = "6.0.0",
                            validator_sha256 = sha256_file(jar_files[1]),
                            results = results), summary_path, pretty = TRUE, auto_unbox = TRUE)
  notices <- dplyr::bind_rows(lapply(results, function(result) {
    if (!length(result$notices)) {
      return(data.frame(product = result$product, date = result$date, code = NA_character_,
                        severity = NA_character_, total_notices = 0L))
    }
    dplyr::bind_rows(lapply(result$notices, function(notice) {
      data.frame(product = result$product, date = result$date, code = notice$code,
                 severity = notice$severity, total_notices = notice$totalNotices)
    }))
  }))
  utils::write.csv(notices, file.path(root, "notices.csv"), row.names = FALSE, na = "")
  c(summary_path, file.path(root, "notices.csv"), validation_paths)
}
