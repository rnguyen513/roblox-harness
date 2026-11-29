"""Return a browser login callback to the Studio instance in this Wine prefix."""
import os
import sys
from urllib.parse import urlsplit

STUDIO = '/opt/roblox/.tools/studio/current/RobloxStudioBeta.exe'


def command(uri):
    # Never execute a URL as a shell command or print its authentication code.
    if not isinstance(uri, str) or any(c in uri for c in '\r\n\x00'):
        raise ValueError('Invalid Studio authentication callback')
    if urlsplit(uri).scheme != 'roblox-studio-auth':
        raise ValueError('Expected a roblox-studio-auth callback')
    return ['wine', STUDIO, uri]


def main():
    if len(sys.argv) != 2:
        raise SystemExit('Expected one Studio authentication callback')
    try:
        arguments = command(sys.argv[1])
    except ValueError as error:
        raise SystemExit(str(error)) from None
    os.environ.update(WINEPREFIX='/state/wine', DISPLAY=':99', XDG_SESSION_TYPE='x11', WINEDEBUG='-all')
    os.chdir('/opt/roblox/.tools/studio/current')
    # Studio itself may log the URL; discard this helper's process output.
    with open(os.devnull, 'w') as output:
        os.dup2(output.fileno(), 1)
        os.dup2(output.fileno(), 2)
    os.execvp(arguments[0], arguments)


if __name__ == '__main__':
    main()
