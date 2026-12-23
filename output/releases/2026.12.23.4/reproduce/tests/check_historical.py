"""Historical service semantics, independent of the executable R rule table."""
from collections import defaultdict
import datetime as dt
import math
from pathlib import Path
from check_feed import check_archive, active_trips

ROOT = Path(__file__).resolve().parents[1]
STATIONS = 'ELD CIL VOE GAM CAL CPR LGA CTL SEF STZ HFL SIN JCS MSH SGB PMA WLB FLR VRO'.split()


def seconds(value):
    h, m, s = map(int, value.split(':'))
    return h * 3600 + m * 60 + s


def patterns(tables, date, time='07:30:00', direction='0'):
    active = active_trips(tables, date, 'L1')
    times = defaultdict(list)
    for row in tables['stop_times']:
        times[row['trip_id']].append(row)
    selected = {r['trip_id'] for r in tables['trips']
                if r['trip_id'] in active and r['direction_id'] == direction}
    result = []
    for f in tables['frequencies']:
        if f['trip_id'] in selected and seconds(f['start_time']) <= seconds(time) < seconds(f['end_time']):
            rows = sorted(times[f['trip_id']], key=lambda x: int(x['stop_sequence']))
            result.append((rows[0]['stop_id'][3:], rows[-1]['stop_id'][3:], int(f['headway_secs'])))
    return sorted(result)


def verify_year(year):
    t = check_archive(ROOT / f'output/metro_bh_{year}.zip')
    assert {r['stop_id'] for r in t['stops']} == {f'L1_{x}' for x in STATIONS}
    assert len(t['routes']) == 1 and t['routes'][0]['route_long_name'] == 'Eldorado - Vilarinho'
    assert not t['transfers']
    assert all(r['exact_times'] == '1' for r in t['frequencies'])
    assert not any(int(r[d]) for r in t['calendar']
                   for d in ('monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'))
    assert all(r['exception_type'] == '1' for r in t['calendar_dates'])
    by_date = defaultdict(list)
    for r in t['calendar_dates']:
        by_date[r['date']].append(r['service_id'])
    dates = [dt.date(year, 1, 1) + dt.timedelta(days=i)
             for i in range((dt.date(year + 1, 1, 1) - dt.date(year, 1, 1)).days)]
    assert set(by_date) == {x.strftime('%Y%m%d') for x in dates}
    assert all(len(services) == 1 for services in by_date.values()), 'Overlapping daily plans'
    # Check each distinct plan, every time slice and every segment in both directions.
    for date in {next(d for d, ss in by_date.items() if s in ss) for s in {x for ss in by_date.values() for x in ss}}:
        active = active_trips(t, date, 'L1')
        windows = [r for r in t['frequencies'] if r['trip_id'] in active]
        cuts = sorted({seconds(r[k]) for r in windows for k in ('start_time', 'end_time')})
        assert cuts[0] == seconds('05:15:00') and cuts[-1] == seconds('23:00:00')
        for a, b in zip(cuts, cuts[1:]):
            stamp = f'{int((a+b)//2)//3600:02}:{int((a+b)//2)%3600//60:02}:{int((a+b)//2)%60:02}'
            for direction in ('0', '1'):
                p = patterns(t, date, stamp, direction)
                for i in range(len(STATIONS)-1):
                    assert any(min(STATIONS.index(x), STATIONS.index(y)) <= i <
                               max(STATIONS.index(x), STATIONS.index(y)) for x, y, _ in p), (date, stamp, i)
    # Retained commercial speed includes intermediate dwell; compare template durations.
    times = defaultdict(list)
    for row in t['stop_times']:
        times[row['trip_id']].append(row)
    for rows in times.values():
        rows.sort(key=lambda x: int(x['stop_sequence']))
        elapsed = seconds(rows[-1]['arrival_time']) - seconds(rows[0]['departure_time'])
        distance = float(rows[-1]['shape_dist_traveled']) - float(rows[0]['shape_dist_traveled'])
        assert abs(elapsed - distance / (39.5 / 3.6)) <= 1.1
        assert all(seconds(r['departure_time']) - seconds(r['arrival_time']) == 30 for r in rows[1:-1])
    assert not active_trips(t, f'{year-1}1231', 'L1')
    assert not active_trips(t, f'{year+1}0101', 'L1')
    return t


def main():
    years = {year: verify_year(year) for year in (2024, 2025)}
    # Expected patterns/intervals from documentary evidence and approved boundaries.
    cases = [
        ('20240812', '07:30:00', [('ELD', 'CTL', 780), ('CTL', 'VRO', 780)]),
        ('20240815', '07:30:00', [('ELD', 'VRO', 1200)]),
        ('20240816', '07:30:00', [('ELD', 'VRO', 600)]),
        ('20240817', '07:30:00', [('ELD', 'VRO', 900)]),
        ('20240818', '07:30:00', [('ELD', 'VRO', 600)]),
        ('20240819', '07:30:00', [('ELD', 'VRO', 450)]),
        ('20240921', '07:30:00', [('ELD', 'VRO', 900)]),
        ('20241011', '07:30:00', [('ELD', 'VRO', 450)]),
        ('20241014', '05:30:00', [('ELD', 'VRO', 720)]),
        ('20241114', '07:30:00', [('ELD', 'VRO', 450)]),
        ('20241118', '07:30:00', [('ELD', 'STZ', 780), ('STZ', 'VRO', 780)]),
        ('20241120', '07:30:00', [('ELD', 'VRO', 1200)]),
        ('20241207', '07:30:00', [('ELD', 'VRO', 900)]),
        ('20250104', '07:30:00', [('ELD', 'VRO', 960)]),
        ('20250125', '07:30:00', [('ELD', 'VRO', 1440)]),
        ('20250127', '07:30:00', [('ELD', 'CPR', 960), ('CPR', 'VRO', 960), ('CTL', 'VRO', 960)]),
        ('20250127', '12:00:00', [('ELD', 'CPR', 960), ('CPR', 'VRO', 960)]),
        ('20250322', '12:00:00', [('ELD', 'VRO', 1200)]),
        ('20250323', '12:00:00', [('ELD', 'VRO', 1320)]),
        ('20250324', '21:30:00', [('ELD', 'VRO', 1380)]),
        ('20250408', '21:30:00', [('ELD', 'VRO', 1380)]),
        ('20250602', '07:30:00', [('ELD', 'VRO', 660)]),
        ('20250602', '12:00:00', [('ELD', 'VRO', 1500)]),
        ('20250630', '07:30:00', [('ELD', 'HFL', 900), ('HFL', 'VRO', 900), ('ELD', 'SEF', 900)]),
        ('20250706', '07:30:00', [('ELD', 'VRO', 1440)]),
        ('20250721', '07:30:00', [('ELD', 'VRO', 720), ('ELD', 'CTL', 1200)]),
        ('20250825', '21:30:00', [('ELD', 'VRO', 1080)]),
        ('20250914', '21:30:00', [('ELD', 'VRO', 1080)]),
        ('20251006', '12:00:00', [('ELD', 'VRO', 1080)]),
        ('20251014', '12:00:00', [('ELD', 'VRO', 1260)]),
        ('20251014', '05:45:00', [('ELD', 'CAL', 900), ('CAL', 'VRO', 900), ('CTL', 'VRO', 900)]),
        ('20251020', '12:00:00', [('ELD', 'VRO', 1080)]),
        ('20251022', '12:00:00', [('ELD', 'VRO', 900)]),
        ('20251117', '21:30:00', [('ELD', 'VRO', 1380)]),
        ('20251118', '21:30:00', [('ELD', 'VRO', 1320)]),
        ('20251119', '07:30:00', [('ELD', 'VRO', 1320), ('ELD', 'CTL', 1320)]),
        ('20251120', '07:30:00', [('ELD', 'VRO', 1320)]),
        ('20251225', '07:30:00', [('ELD', 'VRO', 900)]),
    ]
    for date, time, expected in cases:
        t = years[int(date[:4])]
        assert patterns(t, date, time) == sorted(expected), (date, time, patterns(t, date, time))
        assert patterns(t, date, time, '1') == sorted((b, a, h) for a, b, h in expected)
    assert math.isclose(1 / (1/720 + 1/1200), 450)
    print(f'Historical ZIPs: 731 days, 19 stations, both directions, full segment coverage; {len(cases)} service cases and commercial speed OK')


if __name__ == '__main__':
    main()
