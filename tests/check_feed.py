"""Check the generated GTFS archives using only the Python standard library."""
import csv
import io
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
EXPECTED = {
    "metro_bh_current": ("20260703", "20271231", {"L2_AMZ", "NVS_L2_0", "NVS_L2_1"}, 4),
    "metro_bh_future": ("20280101", "20311231", {"NVS_L2_0", "NVS_L2_1"}, 4),
}


def check_archive(path):
    with ZipFile(path) as archive:
        assert archive.testzip() is None
        tables = {
            name[:-4]: list(csv.DictReader(io.StringIO(archive.read(name).decode("utf-8-sig"))))
            for name in archive.namelist() if name.endswith(".txt")
        }
    stops = {row["stop_id"]: row for row in tables["stops"]}
    trips = {row["trip_id"]: row for row in tables["trips"]}
    routes = {row["route_id"] for row in tables["routes"]}
    services = {row["service_id"] for row in tables["calendar"]}
    shapes = {row["shape_id"] for row in tables["shapes"]}
    assert len(stops) == len(tables["stops"])
    assert len(trips) == len(tables["trips"])
    assert routes == {"L1", "L2"}
    for row in trips.values():
        assert row["route_id"] in routes and row["service_id"] in services
        assert row["shape_id"] in shapes
    for row in tables["stop_times"]:
        assert row["trip_id"] in trips and row["stop_id"] in stops
        assert stops[row["stop_id"]]["location_type"] != "1"
    for row in tables["frequencies"]:
        assert row["trip_id"] in trips
    for row in tables["transfers"]:
        assert row["from_stop_id"] in stops and row["to_stop_id"] in stops
    for row in stops.values():
        if row["parent_station"]:
            assert stops[row["parent_station"]]["location_type"] == "1"
    return tables


for name, (start, end, terminal, platform_count) in EXPECTED.items():
    tables = check_archive(ROOT / "output" / f"{name}.zip")
    assert {(r["start_date"], r["end_date"]) for r in tables["calendar"]} == {(start, end)}
    stops = {r["stop_id"]: r for r in tables["stops"]}
    assert terminal <= stops.keys()
    trips = {r["trip_id"]: r for r in tables["trips"]}
    l2_stops = {r["stop_id"] for r in tables["stop_times"]
                if trips[r["trip_id"]]["route_id"] == "L2"}
    if name == "metro_bh_current":
        assert l2_stops == {"L2_AMZ", "NVS_L2_0", "NVS_L2_1"}
    else:
        assert {"L2_BRO", "L2_AMZ", "NVS_L2_0", "NVS_L2_1"} <= l2_stops
    platforms = [r for r in stops.values() if r["parent_station"] == "NVS"]
    assert len(platforms) == platform_count
    print(name, "OK")

check_archive(ROOT / "output" / "metro_bh.zip")
print("metro_bh OK")
