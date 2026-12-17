# Feed verification / Verificação dos feeds

1. Rebuild affected feeds with `Rscript R/build_gtfs.R`.
2. Run `python3 tests/check_feed.py` and the R audit invoked by the build.
3. Inspect segment diagnostics, calendars and transfer references.
4. Run the MobilityData validator when available, using a date inside each scenario.
5. Report the scope actually checked. If a targets DAG is introduced, inspect outdated targets and run the affected downstream scope.
