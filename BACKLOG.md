# Backlog

- Confirm platform positions, transfer times and operational assumptions with authoritative data.
- Preserve attribution for OSM-derived geometry. The MapHub geometries are author-created.

## Package evaluation / Avaliação de pacotes

- [ ] **croquis** — Test SSFS conversion and operational modeling with the existing BH feed.
  The user observed that shapes cannot be uploaded in the app, road following does not cover
  railways, and stops are imported or selected from OSM via a polygon. Check whether the R
  interface can accept our existing shapes and stops, and whether round-trip conversion preserves
  parent stations, platforms, transfers, directional shapes and calendars.
- [ ] **GTFShift** — Test OSM geometry matching and `create_shapes_from_sf()` on
  Gameleira–Nova Suíça–Calafate. Compare with the author geometry and inspect parallel tracks,
  tunnels and station distances. Verify railway support before considering automated replacement.
