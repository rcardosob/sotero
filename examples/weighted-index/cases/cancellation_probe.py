"""Exercise Windows process-tree cancellation with task-owned processes."""

import subprocess
import sys
import time


parent_code = (
    "import subprocess, sys, time; "
    "child = subprocess.Popen([sys.executable, '-c', 'import time; time.sleep(120)']); "
    "print(child.pid, flush=True); time.sleep(120)"
)
parent = subprocess.Popen(
    [sys.executable, "-c", parent_code],
    stdout=subprocess.PIPE,
    text=True,
)
child_pid = int(parent.stdout.readline().strip())
print(f"parent={parent.pid} child={child_pid}", flush=True)

try:
    parent.wait(timeout=2)
    raise SystemExit("The parent ended before the timeout.")
except subprocess.TimeoutExpired:
    result = subprocess.run(
        ["taskkill", "/PID", str(parent.pid), "/T", "/F"],
        capture_output=True,
        text=True,
    )
    print(result.stdout.strip())
    if result.returncode:
        print(result.stderr.strip(), file=sys.stderr)
        raise SystemExit(result.returncode)
    parent.wait(timeout=10)

for pid in (parent.pid, child_pid):
    result = subprocess.run(
        ["tasklist", "/FI", f"PID eq {pid}", "/NH"],
        capture_output=True,
        text=True,
        check=True,
    )
    if any(str(pid) in line.split() for line in result.stdout.splitlines()):
        raise SystemExit(f"Process {pid} remains alive.")
    print(f"process {pid}: terminated")

print("The task-owned process tree ended after the timeout.")
