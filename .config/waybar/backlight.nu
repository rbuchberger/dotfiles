#!/usr/bin/env nu
# Waybar backlight module. Uses the built-in panel (sysfs + brightnessctl) when there is one,
# otherwise an external monitor over DDC/CI (ddcutil).

const signal = 10

def panel [] {
    glob /sys/class/backlight/* | get 0?
}

def saved_path [] {
    $"($env.XDG_RUNTIME_DIR)/backlight-before-dim"
}

def read_percent [] {
    let panel = panel
    if $panel != null {
        let current = open --raw $"($panel)/brightness" | into int
        let max = open --raw $"($panel)/max_brightness" | into int
        $current * 100 / $max | math round
    } else {
        let values = ddcutil getvcp 10 --terse | split row " "
        ($values.3 | into int) * 100 / ($values.4 | into int) | math round
    }
}

def target_path [] {
    $"($env.XDG_RUNTIME_DIR)/backlight-target"
}

# Slider drags start many writes at once. Overlapping DDC writes collide and land out of
# order, so each one records its target and waits its turn; only the newest gets applied.
def write_percent [percent: int] {
    if (panel) != null {
        brightnessctl --class=backlight --quiet set $"($percent)%"
    } else {
        $percent | save --force (target_path)
        flock $"(target_path).lock" nu $env.CURRENT_FILE apply $percent
        # A skipped write would show its stale value.
        if (open (target_path) | into int) != $percent { return }
    }
    try { pkill $"-RTMIN+($signal)" --exact waybar }
    try { ironbar var set brightness $percent | ignore }
}

def main [] {
    { text: "", percentage: (read_percent) } | to json --raw
}

def "main get" [] {
    read_percent
}

def "main apply" [percent: int] {
    if (open (target_path) | into int) != $percent { return }
    ddcutil setvcp 10 $percent --noverify
}

# For ironbar, whose label shows the brightness variable.
def "main sync" [] {
    try { ironbar var set brightness (read_percent) | ignore }
}

def "main set" [percent: int] {
    write_percent $percent
}

# For swayidle: dim before the screens go off, put it back on input.
def "main dim" [] {
    if not (saved_path | path exists) {
        read_percent | save (saved_path)
    }
    write_percent 1
}

# The monitor may still be waking from power-off, so DDC can fail for a few seconds.
def "main restore" [] {
    if not (saved_path | path exists) { return }
    let percent = open (saved_path) | into int
    for attempt in 1..10 {
        let written = try { write_percent $percent; true } catch { false }
        if $written {
            rm (saved_path)
            return
        }
        sleep 1sec
    }
}
