#!/usr/bin/env python3
"""Validate a measured cold-transfer receipt for exact public boot artifacts.

For each role index.pck/index.wasm save curl --compressed -H 'Accept-Encoding: br'
-D ROLE.headers -o ROLE.wire-decoded -w '%{json}\\n' URL > ROLE.curl.json.
The curl measurement is transferred response-body bytes, not HTTP headers,
TLS, total first-playable transfer, shader compilation, or frame rate.
Keep the separately trusted artifact hashes and release commit from the verified
build manifest. No automatic network access, credential use, or deploy action.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path
from urllib.parse import urlsplit

ROLES = ('index.pck', 'index.wasm')
DEFAULT_BUDGET = 35_000_000  # decimal MB as requested by owner


def require(condition, message):
    if not condition:
        raise ValueError(message)


def positive_integer(value, label):
    require(type(value) in (int, float) and value > 0 and value == int(value), f'invalid {label}')
    return int(value)


def sha_file(path):
    digest = hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda: f.read(1024 * 1024), b''):
            digest.update(chunk)
    return digest.hexdigest()


def final_headers(raw):
    # curl -D can include an HTTP proxy CONNECT/status block. Only the final
    # response's headers certify its body; reject ambiguous duplicates.
    blocks = re.split(r'\r?\n\r?\n', raw.strip())
    responses = [b.splitlines() for b in blocks if re.match(r'^HTTP/\S+ \d{3}(?:\s|$)', b)]
    require(bool(responses), 'no HTTP response headers')
    rows = responses[-1]
    require(rows[0].split()[1] == '200', 'final HTTP status is not 200')
    result = {}
    for row in rows[1:]:
        key, sep, value = row.partition(':')
        require(bool(sep) and bool(key.strip()), 'malformed final header')
        key = key.strip().lower()
        if key in ('content-encoding', 'content-length', 'content-range'):
            require(key not in result, f'ambiguous {key}')
        result[key] = value.strip()
    require('content-range' not in result, 'partial response is not a complete transfer')
    require(result.get('content-encoding', '').lower() == 'br', 'not a Brotli response')
    return result


def verify_role(directory, role, base_url, expected_hash):
    require(role in ROLES, 'invalid role')
    parsed = urlsplit(base_url)
    require(parsed.scheme == 'https' and parsed.netloc and not parsed.username and not parsed.password
            and parsed.path in ('', '/') and not parsed.query and not parsed.fragment, 'expected HTTPS origin only')
    url = base_url.rstrip('/') + '/' + role
    require(re.fullmatch(r'[0-9a-f]{64}', expected_hash) is not None, 'invalid pinned SHA256')
    meta = json.loads((directory / f'{role}.curl.json').read_text(encoding='utf-8'))
    require(meta.get('http_code') == 200 and type(meta.get('http_code')) is int, 'curl request did not succeed')
    require(meta.get('num_redirects') == 0 and type(meta.get('num_redirects')) is int
            and meta.get('url_effective') == url, 'unexpected redirect or artifact URL')
    if 'exitcode' in meta:
        require(meta['exitcode'] == 0 and type(meta['exitcode']) is int, 'curl transfer failed')
    headers = final_headers((directory / f'{role}.headers').read_text(encoding='utf-8'))
    wire = positive_integer(meta.get('size_download'), 'response-body byte count')
    if 'content-length' in headers:
        require(re.fullmatch(r'[0-9]+', headers['content-length']) is not None
                and int(headers['content-length']) == wire, 'wire length does not match HTTP Content-Length')
    decoded = directory / f'{role}.wire-decoded'
    require(sha_file(decoded) == expected_hash, 'decoded artifact differs from trusted SHA256')
    n = decoded.stat().st_size
    require(n > 0, 'empty decoded artifact')
    return {'url': url, 'encoding': 'br', 'wire_bytes': wire, 'decoded_bytes': n, 'sha256': expected_hash}


def verify(directory, base_url, commit, pins, limit=DEFAULT_BUDGET):
    require(re.fullmatch(r'[0-9a-f]{40}', commit) is not None, 'invalid pinned release commit')
    require(type(limit) is int and limit > 0, 'invalid positive byte budget')
    release = json.loads((directory / 'release.json').read_text(encoding='utf-8'))
    require(release.get('commit') == commit, 'release commit differs from trusted artifact source')
    require(set(pins) == set(ROLES), 'both exact boot role pins required')
    roles = {r: verify_role(directory, r, base_url, pins[r]) for r in ROLES}
    total = sum(r['wire_bytes'] for r in roles.values())
    return {'commit': commit, 'roles': roles, 'wire_body_bytes': total,
            'decoded_bytes': sum(r['decoded_bytes'] for r in roles.values()),
            'budget_bytes': limit, 'within_budget': total <= limit,
            'bytes_over_budget': max(0, total - limit),
            'scope': 'two required boot response bodies only; a lower bound, not first-playable transfer or FPS'}


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('receipt_directory', type=Path)
    p.add_argument('--origin', required=True)
    p.add_argument('--commit', required=True)
    p.add_argument('--pck-sha256', required=True)
    p.add_argument('--wasm-sha256', required=True)
    p.add_argument('--limit-bytes', type=int, default=DEFAULT_BUDGET)
    p.add_argument('--enforce', action='store_true', help='exit 1 when measured lower bound exceeds budget')
    p.add_argument('--out', type=Path)
    a = p.parse_args()
    try:
        result = verify(a.receipt_directory, a.origin, a.commit,
                        dict(zip(ROLES, (a.pck_sha256, a.wasm_sha256))), a.limit_bytes)
    except (ValueError, OSError, TypeError, OverflowError) as exc:
        p.exit(2, f'INVALID RECEIPT: {exc}\n')
    report = json.dumps(result, indent=2) + '\n'
    if a.out:
        a.out.write_text(report, encoding='utf-8')
    print(report, end='')
    return int(a.enforce and not result['within_budget'])


if __name__ == '__main__':
    raise SystemExit(main())
