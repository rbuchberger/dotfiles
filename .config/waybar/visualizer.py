#!/usr/bin/env python3
# Waybar audio bars, drawn by cava. Usage: visualizer.py output|input [toggle|pango]
# pango: print Pango markup for ironbar instead of JSON for waybar.
# output: what the speakers play, flat when idle.
# input: the microphone, hidden unless an app is recording.

import json
import os
import selectors
import signal
import subprocess
import sys
from pathlib import Path

BAR_CHARACTERS = [chr(0x2581 + level) for level in range(8)]
BAR_COUNT = 12
IGNORED_APPS = ("cava", "pavucontrol")
MUSIC_ICON = "\U000f075a"
MICROPHONE_ICON = "\uf130"

direction = sys.argv[1]
off_file = Path(os.environ["XDG_RUNTIME_DIR"]) / f"waybar-visualizer-{direction}-off"

if sys.argv[2:] == ["toggle"]:
    if off_file.exists():
        off_file.unlink()
    else:
        off_file.touch()
    sys.exit()

pango = sys.argv[2:] == ["pango"]
PANGO_COLORS = {"on": "#8ec07c" if direction == "output" else "#fe8019", "off": "#928374"}
stream_kind = "sink-input" if direction == "output" else "source-output"
environment = os.environ | {"LC_ALL": "C"}
# Waybar exits without giving this script a chance to stop its children.
die_with_parent = ["setpriv", "--pdeathsig", "TERM"]


def pactl_list(kind):
    result = subprocess.run(
        ["pactl", "--format=json", "list", kind],
        env=environment, capture_output=True, check=True,
    )
    return json.loads(result.stdout)


def find_source():
    """Return the cava source to draw, or None when no app is using audio."""
    streams = [
        stream for stream in pactl_list(f"{stream_kind}s")
        if not stream["corked"]
        and not any(
            app in stream["properties"].get(key, "").lower()
            for app in IGNORED_APPS
            for key in ("node.name", "application.name", "application.id")
        )
    ]
    if direction == "output":
        return "auto" if streams else None
    names = {source["index"]: source["name"] for source in pactl_list("sources")}
    for stream in streams:
        name = names.get(stream["source"])
        if name and not name.endswith(".monitor"):
            return name
    return None


def start_cava(source):
    cava = subprocess.Popen(
        [*die_with_parent, "cava", "-p", "/dev/stdin"],
        stdin=subprocess.PIPE, stdout=subprocess.PIPE,
        # EasyEffects moves capture streams to the microphone, even ones drawing the speakers.
        env=os.environ | {"PIPEWIRE_PROPS": "{ node.dont-move = true }"},
    )
    cava.stdin.write(f"""
[general]
bars = {BAR_COUNT}
framerate = 30
sleep_timer = 2
[input]
method = pipewire
source = {source}
[output]
method = raw
channels = mono
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = {len(BAR_CHARACTERS) - 1}
""".encode())
    cava.stdin.close()
    return cava


def print_pango(state, last_printed):
    # Ironbar can't hide a module whose label is empty, so its show_if reads this variable.
    idle = state["class"] == "idle"
    was_idle = last_printed is not None and last_printed["class"] == "idle"
    if direction == "input" and (last_printed is None or idle != was_idle):
        subprocess.run(
            ["ironbar", "var", "set", "visualizer_input", str(not idle).lower()],
            stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
        )
    color = PANGO_COLORS.get(state["class"])
    print(f'<span color="{color}">{state["text"]}</span>' if color else state["text"], flush=True)


signal.signal(signal.SIGTERM, lambda *_: sys.exit())
selector = selectors.DefaultSelector()
events = subprocess.Popen(
    [*die_with_parent, "pactl", "subscribe"], env=environment, stdout=subprocess.PIPE
)
selector.register(events.stdout, selectors.EVENT_READ)
cava = None
drawn_source = None
last_printed = None
levels = [0] * BAR_COUNT
unfinished_line = b""

try:
    source = find_source()
    while True:
        enabled = not off_file.exists()
        wanted_source = source if enabled else None

        if wanted_source != drawn_source:
            if cava:
                selector.unregister(cava.stdout)
                cava.terminate()
                cava.wait()
                cava = None
            if wanted_source:
                cava = start_cava(wanted_source)
                selector.register(cava.stdout, selectors.EVENT_READ)
            drawn_source = wanted_source
            levels = [0] * BAR_COUNT
            unfinished_line = b""

        # The timeout is how quickly a click on the module is noticed while no audio flows.
        for key, _ in selector.select(timeout=0.25):
            data = os.read(key.fd, 65536)
            if not data:
                sys.exit(f"{'pactl' if key.fileobj is events.stdout else 'cava'} exited")
            if key.fileobj is events.stdout:
                if f"on {stream_kind} ".encode() in data:
                    source = find_source()
                continue
            # A read can end partway through a line; keep that piece for the next read.
            *lines, unfinished_line = (unfinished_line + data).split(b"\n")
            for line in lines:
                frame = line.decode().rstrip(";").split(";")
                if len(frame) == BAR_COUNT:
                    levels = [int(level) for level in frame]

        bars = "".join(BAR_CHARACTERS[level] for level in levels)
        if direction == "input" and not source:
            state = {"text": "", "class": "idle"}
        elif not enabled:
            icon = MUSIC_ICON if direction == "output" else MICROPHONE_ICON
            state = {"text": icon, "class": "off"}
        elif direction == "output":
            state = {"text": bars, "class": "on"}
        else:
            state = {"text": f"{bars} {MICROPHONE_ICON}", "class": "on"}

        if state != last_printed:
            if pango:
                print_pango(state, last_printed)
            else:
                print(json.dumps(state), flush=True)
            last_printed = state
finally:
    events.terminate()
    if cava:
        cava.terminate()
