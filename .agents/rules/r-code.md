# R and spatial code / Código R e espacial

- Use relative paths, `TRUE`/`FALSE`, explicit units, CRS and service dates.
- Keep reusable functions in `R/`; keep scenario orchestration in `R/build_gtfs.R`.
- Check join keys, cardinality, missing values, station hierarchy and ordered distances.
- Document assumptions and sources for geometry, speeds and transfer times.
- Use `targets` dependency tracking if a DAG is introduced. Format with the project's formatter when configured.
