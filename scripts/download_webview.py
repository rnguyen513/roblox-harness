#!/usr/bin/env python3
"""Resolve a pinned WebView2 runtime through Microsoft's authenticated API."""
import argparse
import base64
import hashlib
import json
from pathlib import Path
import subprocess


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--version', required=True)
    parser.add_argument('--sha256', required=True)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--ca', required=True, type=Path)
    args = parser.parse_args()
    url = ('https://msedge.api.cdp.microsoft.com/api/v1.1/contents/Browser/namespaces/Default/'
           f'names/msedge-stable-win-x64/versions/{args.version}/files?action=GenerateDownloadInfo')
    data = json.loads(subprocess.check_output([
        'curl', '-fsSL', '--retry', '3', '--max-time', '120', '--cacert', str(args.ca),
        '-X', 'POST', '-H', 'Content-Type: application/json', url,
    ]))
    item = next(x for x in data if x['FileId'] == f'MicrosoftEdge_X64_{args.version}.exe')
    if base64.b64decode(item['Hashes']['Sha256']).hex() != args.sha256:
        raise ValueError('Microsoft runtime metadata does not match the pinned SHA-256')
    args.output.parent.mkdir(parents=True, exist_ok=True)
    temporary = args.output.with_suffix('.download')
    try:
        # Microsoft supplies an expiring HTTP CDN URL. Integrity is established by
        # the pinned SHA-256 and TLS-authenticated API metadata, before execution.
        subprocess.run(['curl', '-fsSL', '--retry', '3', '--max-time', '300', item['Url'],
                        '-o', str(temporary)], check=True)
        if hashlib.sha256(temporary.read_bytes()).hexdigest() != args.sha256:
            raise ValueError('WebView2 installer checksum mismatch')
        temporary.replace(args.output)
    finally:
        temporary.unlink(missing_ok=True)


if __name__ == '__main__':
    main()
