#!/usr/bin/env python3
"""Measure exact boot-resident authoring groups and flag mainland placement blockers.

Read-only: never changes a PCK, its UID table, or authored art. The returned
candidate groups are *not* approved for deferral: even far-away landmarks
may be built eagerly and affect deterministic scatter or collision.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re

from split_web_pack import read_pack, sources


def inspect(project: Path, boot: Path):
    data = boot.read_bytes()
    entries = read_pack(data)
    mapped = sources(data, entries)
    groups = Counter()
    buckets = Counter()
    for entry, source in zip(entries, mapped):
        pieces = source.split('/')
        groups['/'.join(pieces[:2])] += entry[2]
        if source.startswith('art/models/'):
            buckets['/'.join(pieces[:3])] += entry[2]
    scripts = {p.relative_to(project).as_posix(): p.read_text(encoding='utf-8')
               for p in (project / 'scripts').rglob('*.gd')}
    scene = scripts['scripts/scenery.gd']
    startup = scene.split('func build(', 1)[1].split('\nfunc ', 1)[0]
    main = scripts['scripts/main.gd']
    chimecross = scene.split('func _chimecross(', 1)[1].split('\nfunc ', 1)[0]
    evidence = []
    for kit in ['willowmere_batch2', 'willowmere_batch3', 'willowmere_batch4',
                'willowmere_batch5', 'willowmere_batch6', 'willowmere_story',
                'witness_regions', 'four_bells_homecoming', 'wren_epilogue']:
        stem = 'art/models/' + kit
        matched = [path for path in set(mapped) if path.startswith(stem + '/')]
        consumers = sorted(path for path, body in scripts.items() if kit + '/' in body)
        fn = '_chimecross_wren_epilogue' if kit == 'wren_epilogue' else '_' + kit
        section = scene.split(f'func {fn}(', 1)[-1].split('\nfunc ', 1)[0]
        # Wren epilogue/Homecoming are nested under the eager Chimecross builder.
        direct = f'\n\t{fn}()' in startup
        nested = f'\n\t{fn}()' in chimecross and kit in {'four_bells_homecoming', 'wren_epilogue'}
        chimecross_eager = '\n\t_chimecross()' in startup
        evidence.append({'kit': kit, 'entry_payload_bytes': buckets[stem],
                         'mapped_assets': len(matched), 'script_consumers': consumers,
                         'startup_direct': direct, 'startup_nested_chimecross': nested and chimecross_eager,
                         'landmark_calls': section.count('landmark('),
                         'explicit_keep': '_remember(' in section,
                         'explicit_collider': 'world._collider(' in section,
                         'runtime_deferral_authorized': False})
    # Fail loudly if the known source shape changes; human review needed.
    predicates = {
        'mainland_scenery_built': 'scenery_builder.build(self, important)' in main,
        'eager_landmark_load': 'mi.mesh = mesh_of(id)' in scene,
        'runtime_glb_load': '(load(path) as PackedScene).instantiate()' in scene,
        'landmark_creates_collision': 'world._collider(at + Vector3(0, 0.5, 0)' in scene,
        'scatter_consults_keep': 'not _open(at, 2.2 + block)' in scene,
        'all_audited_groups_resident': all(x['mapped_assets'] and x['entry_payload_bytes'] for x in evidence),
        'all_audited_groups_eager': all(x['startup_direct'] or x['startup_nested_chimecross'] for x in evidence),
        'all_audited_groups_scenery_consumed': all('scripts/scenery.gd' in x['script_consumers'] for x in evidence),
        'registry_makes_mainland_resident': '"mainland_residency":"resident"' in scripts['scripts/region_registry.gd'],
    }
    if not all(predicates.values()):
        raise RuntimeError(f'Mainland assumptions changed, audit before moving assets: {predicates}')
    return {'boot_sha256': hashlib.sha256(data).hexdigest(), 'boot_bytes': len(data),
            'entry_count': len(entries), 'asset_group_payload_bytes': dict(groups.most_common()),
            'model_bucket_payload_bytes': dict(buckets.most_common()), 'eager_group_evidence': evidence,
            'audited_eager_group_bytes': sum(item['entry_payload_bytes'] for item in evidence),
            'source_predicates': predicates,
            'note': 'Entry payload bytes only, not compressed transfer, PCK overhead, FPS or mount authorization.'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('boot', type=Path)
    parser.add_argument('--project', type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument('--out', type=Path)
    args = parser.parse_args()
    report = json.dumps(inspect(args.project, args.boot), indent=2) + '\n'
    if args.out:
        args.out.write_text(report, encoding='utf-8')
    print(report, end='')


if __name__ == '__main__':
    main()
