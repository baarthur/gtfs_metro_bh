"""Validate both supported GTFS products and date-specific service (standard library only)."""
import csv
import datetime as dt
import io
from pathlib import Path
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
DAYS = ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday')


def check_archive(path):
    with ZipFile(path) as archive:
        assert archive.testzip() is None
        assert all('/' not in name for name in archive.namelist())
        tables = {name[:-4]: list(csv.DictReader(io.StringIO(archive.read(name).decode('utf-8-sig'))))
                  for name in archive.namelist() if name.endswith('.txt')}
    stops = {r['stop_id']: r for r in tables['stops']}
    trips = {r['trip_id']: r for r in tables['trips']}
    routes = {r['route_id'] for r in tables['routes']}
    calendar = {r['service_id']: r for r in tables['calendar']}
    shapes = {r['shape_id'] for r in tables['shapes']}
    assert len(stops) == len(tables['stops']) and len(trips) == len(tables['trips'])
    assert len(routes) == len(tables['routes'])
    assert len(calendar) == len(tables['calendar'])
    for trip in trips.values():
        assert trip['route_id'] in routes and trip['service_id'] in calendar
        assert trip['shape_id'] in shapes
    for row in tables['stop_times']:
        assert row['trip_id'] in trips and row['stop_id'] in stops
        assert stops[row['stop_id']]['location_type'] == '0'
    for row in tables['frequencies']:
        assert row['trip_id'] in trips and int(row['headway_secs']) > 0
        assert row['start_time'] < row['end_time']
    for row in tables['transfers']:
        assert row['from_stop_id'] in stops and row['to_stop_id'] in stops
    platforms = {r['stop_id'] for r in stops.values() if r['parent_station'] == 'NVS'}
    expected_transfers = {(a, b) for a in platforms for b in platforms if a != b}
    assert {(r['from_stop_id'], r['to_stop_id']) for r in tables['transfers']} == expected_transfers
    for stop in stops.values():
        if stop['parent_station']:
            assert stops[stop['parent_station']]['location_type'] == '1'
    for row in tables['calendar_dates']:
        assert row['service_id'] in calendar and row['exception_type'] in ('1', '2')
    info, = tables['feed_info']
    assert info['feed_start_date'] == min(r['start_date'] for r in calendar.values())
    assert info['feed_end_date'] == max(r['end_date'] for r in calendar.values())
    assert info['feed_version']
    return tables


def active_trips(tables, date, route):
    day = DAYS[dt.datetime.strptime(date, '%Y%m%d').weekday()]
    services = {r['service_id'] for r in tables['calendar']
                if r['start_date'] <= date <= r['end_date'] and r[day] == '1'}
    for exception in tables['calendar_dates']:
        if exception['date'] == date:
            if exception['exception_type'] == '1':
                services.add(exception['service_id'])
            else:
                services.discard(exception['service_id'])
    return {r['trip_id'] for r in tables['trips'] if r['route_id'] == route and r['service_id'] in services}


def check_date(tables, date, route, expected_stops, window=None):
    trips = active_trips(tables, date, route)
    used_stops = {r['stop_id'] for r in tables['stop_times'] if r['trip_id'] in trips}
    assert used_stops == expected_stops, (date, route, used_stops, expected_stops)
    frequencies = [r for r in tables['frequencies'] if r['trip_id'] in trips]
    if window:
        assert frequencies
        assert {(r['start_time'], r['end_time'], r['headway_secs']) for r in frequencies} == {window}
    for direction in ('0', '1'):
        assert sum(r['trip_id'] in trips and r['direction_id'] == direction for r in tables['trips']) == bool(expected_stops)


def main():
    tables = check_archive(ROOT / 'output/metro_bh.zip')
    l1 = {r['stop_id'] for r in tables['stops'] if r['stop_id'].startswith('L1_')}
    nvs_l1 = {'NVS_L1_0', 'NVS_L1_1'}
    l2 = {'L2_AMZ', 'NVS_L2_0', 'NVS_L2_1'}
    assert len(l1) == 20
    assert {r['route_id'] for r in tables['routes']} == {'L1', 'L2'}
    assert not any(r['stop_id'] == 'L2_BRO' for r in tables['stops'])
    for date in ('20260210', '20260702'):
        check_date(tables, date, 'L1', l1)
        check_date(tables, date, 'L2', set())
    check_date(tables, '20260703', 'L1', l1 | nvs_l1)
    for date in ('20260703', '20260704', '20260705', '20260907', '20261003', '20261012', '20261031'):
        check_date(tables, date, 'L2', set())
    for date in ('20260706', '20260930'):
        check_date(tables, date, 'L2', l2, ('09:00:00', '16:00:00', '900'))
    for date in ('20261001', '20261030', '20261101', '20261102', '20261103', '20271107', '20271231'):
        check_date(tables, date, 'L2', l2, ('05:15:00', '23:00:00', '900'))
    # L1 remains available when L2 is closed, including holidays and weekends.
    for date in ('20260907', '20261003', '20261012', '20261101'):
        check_date(tables, date, 'L1', l1 | nvs_l1)
    check_date(tables, '20280101', 'L2', set())
    future = check_archive(ROOT / 'output/metro_bh_future.zip')
    future_l2 = {r['stop_id'] for r in future['stops'] if r['stop_id'].startswith('L2_')} | {'NVS_L2_0', 'NVS_L2_1'}
    assert 'L2_BRO' in future_l2
    for date in ('20280101', '20311231'):
        check_date(future, date, 'L2', future_l2, ('05:15:00', '23:00:00', '900'))
    check_date(future, '20271231', 'L2', set())
    assert tables['feed_info'][0]['feed_end_date'] == '20271231'
    assert future['feed_info'][0]['feed_start_date'] == '20280101'
    print('GTFS products, references, date boundaries, holidays and route windows OK')


if __name__ == '__main__':
    main()
