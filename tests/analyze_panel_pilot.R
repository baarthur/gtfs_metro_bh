# Run from the project root. Observations were transcribed manually.
library(dplyr)

pilot <- read.csv("tests/fixtures/painel_piloto_20261217.csv", colClasses = "character") |>
  mutate(
    observed_at = as.POSIXct(observed_at, tz = "America/Sao_Paulo"),
    eta = as.POSIXct(paste("2026-12-17", eta_displayed),
                     format = "%Y-%m-%d %H:%M", tz = "America/Sao_Paulo")
  )

stopifnot(!anyNA(pilot$observed_at), !anyNA(pilot$eta))

pilot |>
  group_by(direction, train_number) |>
  summarise(
    observations = n(),
    eta_range_minutes = as.numeric(difftime(max(eta), min(eta), units = "mins")),
    .groups = "drop"
  ) |>
  print()
