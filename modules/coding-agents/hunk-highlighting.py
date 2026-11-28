import errno
import fcntl
import os
from pathlib import Path
import pty
import re
import select
import shutil
import struct
import subprocess
import sys
import tempfile
import termios
import time


def check_highlighting(binary, config, command):
    with tempfile.TemporaryDirectory() as directory:
        root = Path(directory)
        config_home = root / ".config"
        (config_home / "hunk").mkdir(parents=True)
        shutil.copyfile(config, config_home / "hunk/config.toml")
        source = 'const message: string = "hello"; // syntax probe\n'
        (root / "example.ts").write_text(source)
        (root / "example.patch").write_text(
            "--- /dev/null\n+++ b/example.ts\n@@ -0,0 +1 @@\n+" + source
        )
        env = {
            **os.environ,
            "HOME": directory,
            "XDG_CONFIG_HOME": str(config_home),
            "XDG_STATE_HOME": str(root / ".local/state"),
            "XDG_CACHE_HOME": str(root / ".cache"),
            "TERM": "xterm-256color",
            "COLORTERM": "truecolor",
            "HUNK_MCP_DISABLE": "1",
        }
        master, slave = pty.openpty()
        fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack("HHHH", 30, 120, 0, 0))
        filename = "example.ts" if command == "open" else "example.patch"
        process = subprocess.Popen(
            [binary, command, filename],
            stdin=slave, stdout=slave, stderr=slave, cwd=root, env=env,
            start_new_session=True,
        )
        os.close(slave)
        output = bytearray()
        highlighted = False
        deadline = time.monotonic() + 10
        try:
            while time.monotonic() < deadline:
                if not select.select([master], [], [], 0.1)[0]:
                    continue
                try:
                    chunk = os.read(master, 65536)
                except OSError as error:
                    if error.errno == errno.EIO:
                        break
                    raise
                if not chunk:
                    break
                output.extend(chunk)
                if b"\x1b[6n" in chunk:
                    os.write(master, b"\x1b[1;1R")
                if re.search(
                    rb"\x1b\[38;2;166;227;161m(?:\x1b\[48;[0-9;]+m|\x1b\[49m)*[^\x1b]*hello",
                    output,
                ):
                    highlighted = True
                    break
        finally:
            os.write(master, b"q")
            try:
                process.wait(timeout=2)
            except subprocess.TimeoutExpired:
                os.killpg(process.pid, 15)
                process.wait(timeout=2)
            os.close(master)
        assert highlighted, f"hunk {command}: the string token has no Catppuccin syntax color"
        print(f"hunk {command}: syntax highlighting passed")


for command in ("open", "patch"):
    check_highlighting(sys.argv[1], sys.argv[2], command)
