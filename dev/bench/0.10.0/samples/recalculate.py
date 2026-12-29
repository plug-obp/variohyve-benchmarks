#!/usr/bin/env python3
"""Recalculate the 0.10.0 preview comparisons from the four public sample files."""
import csv
import hashlib
import json
from pathlib import Path
from statistics import geometric_mean, mean, median
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parent
SENDS = ('javaThenLean', 'leanThenJava', 'javaToLean', 'leanToJava', 'javaCallsLean', 'leanCallsJava')


def compare(pairs):
    ratios = [a / b for a, b in pairs]
    return dict(count=len(ratios), geometric_mean=geometric_mean(ratios),
                minimum=min(ratios), maximum=max(ratios), below_one=sum(r < 1 for r in ratios))


def native(cases):
    def paired(first, second):
        def score(row, engine):
            return mean(t for f in row[engine]['forks'] for t in f['samples_us'])
        return compare((score(row, first), score(row, second))
                       for row in (case['runtimes'] for case in cases) if second in row)
    return dict(lean_java=paired('Lean', 'VarioHyve'), java_graalpy=paired('VarioHyve', 'GraalPy'))


def prepared(campaign):
    gp = campaign['graalpy']
    assert gp['runtime']['guest_jit'] is False
    assert gp['variohyve']['jmh_sha256'] == campaign['jmh_provenance']['jmh_sha256']
    pairs = []
    for row in gp['results']:
        params = {name: str(v) for name, v in row['params'].items()}
        record, = (r for r in campaign['jmh'] if r['benchmark'].split('.')[-1] == row['name'] and
                   r['params']['payloadBatchSize'] == str(row['payload_batch_size']) and
                   all(r['params'][name] == v for name, v in params.items()))
        score = record['primaryMetric']
        assert score['scoreUnit'] == 'us/op' and score['score'] == row['variohyve_gc_us']
        pairs.append((score['score'], mean(row['samples_us'])))
    return compare(pairs)


def workers(crossings):
    results = {}
    pairs = []
    for policy in ('ordinary', 'compact'):
        results[policy] = {}
        for send in SENDS:
            times = {}
            for vm in ('java', 'lean'):
                key = f'{policy}/{vm}/mixed/alien-1'
                forks = [median(f[send]) / 1000 for f in crossings['samples_ns'][key]]
                assert len(forks) == 3 and median(forks) == crossings['medians_ns'][key + '/' + send] / 1000
                times[vm] = dict(median_us=median(forks), minimum_us=min(forks), maximum_us=max(forks))
            pairs.append((times['lean']['median_us'], times['java']['median_us']))
            results[policy][send] = times
    return dict(lean_java=compare(pairs), per_send=results)


def providers():
    with ZipFile(ROOT / 'provider-evidence.zip') as archive:
        data = json.loads(archive.read('provider-collection.json'))
        packed = {v: list(csv.DictReader(archive.read(f'packed-{v}.csv').decode().splitlines()))
                  for v in ('old', 'new')}
    collection = {}
    for trial in data['trials']:
        key = str(trial['children'])
        rows = trial['rows']
        auto, = (r for r in rows if r['phase'] == 'automatic')
        recovery = next((r for r in rows if r['phase'] == 'recovered'), None)
        if recovery is None:
            recovery = next(r for r in rows if r['phase'] == 'drop' and r['step'] == trial['children'])
        observation = dict(peak_mib=max(r['peak_bytes'] for r in rows) / 2**20,
                           full_ms=median(r['elapsed_ns'] for r in rows if r['phase'] == 'full') / 1e6,
                           automatic_ms=auto['elapsed_ns'] / 1e6,
                           recovery_ms=recovery['elapsed_ns'] / 1e6,
                           wait=0 if recovery['phase'] == 'drop' else recovery['step'],
                           longest_ms=max(r['elapsed_ns'] for r in rows) / 1e6)
        collection.setdefault(key, {}).setdefault(trial['runtime'], []).append(observation)
    for build in collection.values():
        for name, group in build.items():
            assert len(group) == 6
            build[name] = {k: (max if k == 'longest_ms' else median)(r[k] for r in group) for k in group[0]}
    grants = {}
    for n in ('32', '512', '1024', '4096', '10000'):
        record = {}
        charge, = {int(r['image_bytes']) for side in packed.values() for r in side if r['aliases'] == n}
        record['image_bytes'] = charge
        for path in ('aliases', 'image'):
            for timing in ('first', 'repeat'):
                for name, side in packed.items():
                    values = [int(r[timing + '_ns']) / int(r['pairs']) / 1000 for r in side
                              if r['aliases'] == n and r['path'] == path]
                    assert len(values) == 7
                    record.setdefault(path + '_' + timing + '_us', {})[name] = median(values)
        grants[n] = record
    return dict(collection=collection, grants=grants)


def summary():
    for line in (ROOT / 'SHA256SUMS.txt').read_text().splitlines():
        sha, name = line.split('  ')
        if hashlib.sha256((ROOT / name).read_bytes()).hexdigest() != sha:
            raise ValueError(f'Checksum failed for {name}')
    cases = json.loads((ROOT / 'native.json').read_text())['cases']
    payloads = json.loads((ROOT / 'prepared.json').read_text())
    return dict(sessions=native(cases), symbolic=native([c for c in cases if c['params']['repetitions'] == 1]),
                prepared={k: prepared(payloads[k]) for k in ('first', 'repeat')},
                workers=workers(json.loads((ROOT / 'crossings.json').read_text())), **providers())


if __name__ == '__main__':
    print(json.dumps(summary(), indent=2))
