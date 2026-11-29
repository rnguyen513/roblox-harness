#!/usr/bin/env python3
"""Start a project-local desktop. All network listeners bind to localhost."""
import os
from pathlib import Path
import signal
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]

def start(name, command):
    pidfile = ROOT / ".runtime" / (name + ".pid")
    if pidfile.exists():
        try:
            os.kill(int(pidfile.read_text()), 0)
            print(name, "already running")
            return
        except ProcessLookupError:
            pass
    log = (ROOT / "artifacts" / (name + ".log")).open("ab")
    process = subprocess.Popen(command, stdout=log, stderr=log, start_new_session=True)
    pidfile.write_text(str(process.pid))
    time.sleep(0.5)
    if process.poll() is not None:
        raise RuntimeError(name + " failed; see artifacts/" + name + ".log")
    print(name, "PID", process.pid)

def main():
    if len(sys.argv) > 1 and sys.argv[1] == "stop":
        for name in ["novnc", "x11vnc", "openbox", "xvfb"]:
            pidfile = ROOT / ".runtime" / (name + ".pid")
            if pidfile.exists():
                try:
                    os.kill(int(pidfile.read_text()), signal.SIGTERM)
                except ProcessLookupError:
                    pass
                pidfile.unlink()
        return

    start("xvfb", ["Xvfb", os.environ["DISPLAY"], "-screen", "0", "1600x900x24", "-nolisten", "tcp"])
    start("openbox", ["openbox", "--sm-disable"])
    start("x11vnc", ["x11vnc", "-display", os.environ["DISPLAY"], "-localhost", "-nopw", "-forever", "-shared", "-rfbport", "5901"])
    start("novnc", [str(ROOT / ".tools/venv/bin/websockify"), "--web", str(ROOT / ".tools/noVNC-1.7.0"), "127.0.0.1:6080", "127.0.0.1:5901"])
    print("Desktop: http://127.0.0.1:6080/vnc.html?autoconnect=true&resize=scale")

if __name__ == "__main__":
    main()
