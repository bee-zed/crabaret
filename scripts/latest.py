#!/usr/bin/env python3
"""Checks the finished files of a release and writes SHA256SUMS and latest.json, which the apps read to see whether there is a newer version.
usage: scripts/latest.py <version> <versionCode> <folder with the files>"""
import hashlib, json, pathlib, re, sys
version, number, folder = sys.argv[1], int(sys.argv[2]), pathlib.Path(sys.argv[3])
base = 'https://github.com/bee-zed/crabaret/releases'
kinds = [  # the name in latest.json, how the file is recognised
    ('client-android', r'crabaret-V\.apk'), ('server-android-arm64', r'crabaret-server-V-arm64\.apk'), ('server-android-arm32', r'crabaret-server-V-arm32\.apk'),
    ('server-windows-setup', r'crabaret-server-V-windows-x64-setup\.exe'), ('server-windows-portable', r'crabaret-server-V-windows-x64\.zip'),
    ('server-linux-appimage-x86_64', r'.*V.*x86_64\.AppImage'), ('server-linux-appimage-aarch64', r'.*V.*aarch64\.AppImage'),
    ('server-linux-deb-x86_64', r'.*V.*amd64\.deb'), ('server-linux-deb-aarch64', r'.*V.*arm64\.deb'),
    ('server-linux-rpm-x86_64', r'.*V.*x86_64\.rpm'), ('server-linux-rpm-aarch64', r'.*V.*aarch64\.rpm'),
    ('server-linux-tar-x86_64', r'.*V.*x86_64\.tar\.gz'), ('server-linux-tar-aarch64', r'.*V.*aarch64\.tar\.gz')]
present = sorted(p for p in folder.iterdir() if p.is_file() and p.name not in ('SHA256SUMS', 'latest.json'))
files, used, bad = {}, set(), []
for kind, pattern in kinds:
    found = [p for p in present if re.fullmatch(pattern.replace('V', re.escape(version)), p.name, re.I)]
    if len(found) != 1: bad.append(f'{kind}: {len(found)} files'); continue
    p = found[0]; used.add(p)
    files[kind] = {'name': p.name, 'url': f'{base}/download/v{version}/{p.name}', 'size': p.stat().st_size, 'sha256': hashlib.sha256(p.read_bytes()).hexdigest()}
    if kind.endswith(('android', 'arm64', 'arm32')): files[kind]['versionCode'] = number
bad += [f'not expected: {p.name}' for p in present if p not in used]
if bad: sys.exit('\n'.join(bad))
(folder / 'latest.json').write_text(json.dumps({'version': version, 'notes': f'{base}/tag/v{version}', 'files': files}, indent=1) + '\n')
(folder / 'SHA256SUMS').write_text(''.join(f"{files[k]['sha256']}  {files[k]['name']}\n" for k, _ in kinds))
print(len(files), 'files, latest.json and SHA256SUMS written')
