"""Scratch wrapper (agent, outside both repositories): run the toolkit's remotion_scenes.py unchanged, but with
subprocess calls to "npx" sent to npx.cmd, the only npx Windows can start from Python."""
import runpy, shutil, subprocess, sys
NPX = shutil.which("npx.cmd") or "npx.cmd"
_run = subprocess.run
def run(cmd, *a, **k):
    if isinstance(cmd, list) and cmd and cmd[0] == "npx":
        cmd = [NPX] + cmd[1:]
    return _run(cmd, *a, **k)
subprocess.run = run
script = "E:/7270/brutalist.art/runtime/scripts/remotion_scenes.py"
sys.path.insert(0, "E:/7270/brutalist.art/runtime/scripts")
sys.argv = [script] + sys.argv[1:]
runpy.run_path(script, run_name="__main__")
