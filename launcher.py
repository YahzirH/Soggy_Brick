#!/usr/bin/env python3
"""Detects the OS and runs the matching wallpaper script from the same folder as this launcher"""

import platform
import subprocess
import sys
from pathlib import Path

# Folder containing this file, so it works no matter where the USB mounts
BASE_DIR = Path(__file__).resolve().parent

# Dictionary mapping OS names to their respective script commands
SCRIPTS = {
    "Windows": ["powershell", "-ExecutionPolicy", "Bypass", "-File", str(BASE_DIR / "win_soggy_wallpaper.ps1")],
    "Linux": ["bash", str(BASE_DIR / "linux_soggy_wallpaper.sh")],
}


def main():
    os_name = platform.system()  # "Windows", "Linux", or "Darwin" (macOS)
    command = SCRIPTS.get(os_name)

    if command is None:
        print(f"Unsupported OS: {os_name}")
        return 1

    script_path = Path(command[-1])
    if not script_path.exists():
        print(f"Script not found: {script_path}")
        return 1

    print(f"Detected {os_name}, running {script_path.name}")
    result = subprocess.run(command)
    return result.returncode


if __name__ == "__main__":
    sys.exit(main())
