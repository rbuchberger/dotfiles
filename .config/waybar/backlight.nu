#!/usr/bin/env nu
# Waybar backlight module. Uses the built-in panel (sysfs + brightnessctl) when there is one,
# otherwise an external monitor over DDC/CI (ddcutil).

const signal = 10

def panel [] {
    glob /sys/class/backlight/* | get 0?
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

def write_percent [percent: int] {
    if (panel) != null {
        brightnessctl --class=backlight --quiet set $"($percent)%"
    } else {
        ddcutil setvcp 10 $percent
    }
    try { pkill $"-RTMIN+($signal)" --exact waybar }
}

def main [] {
    { text: "", percentage: (read_percent) } | to json --raw
}

def "main get" [] {
    read_percent
}

def "main set" [percent: int] {
    write_percent $percent
}
