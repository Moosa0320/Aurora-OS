"""Compatibility launcher for the native Ubuntu desktop."""
import subprocess
import sys
from pathlib import Path
project = Path(__file__).resolve().parent
command = ["wsl.exe", "-d", "NovaOS-Dev", "-u", "nova", "--", "bash", "-lc"]
script = "cmake -S . -B ~/nova-build && cmake --build ~/nova-build -j2 && "
if "--check" in sys.argv:
    script += "QT_QPA_PLATFORM=offscreen QT_QUICK_BACKEND=software ~/nova-build/nova --check"
else:
    script += "exec ~/nova-build/nova"
sys.exit(subprocess.call(command + [script], cwd=project))
