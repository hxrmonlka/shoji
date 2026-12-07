#!/bin/sh
export LC_ALL=C

ct=""
for h in /sys/class/hwmon/hwmon*; do
    n=$(cat "$h/name" 2>/dev/null)
    case "$n" in
        k10temp|coretemp|zenpower|cpu_thermal)
            ct=$(cat "$h/temp1_input" 2>/dev/null)
            [ -n "$ct" ] && break
            ;;
    esac
done
[ -z "$ct" ] && ct=$(cat /sys/class/thermal/thermal_zone0/temp 2>/dev/null)
echo "cpu ${ct:-none}"

gt=""
if command -v nvidia-smi >/dev/null 2>&1; then
    gt=$(nvidia-smi --query-gpu=temperature.gpu --format=csv,noheader,nounits 2>/dev/null | head -n1 | tr -d ' ')
    case "$gt" in
        ''|*[!0-9]*) gt="" ;;
        *) gt=$((gt * 1000)) ;;
    esac
fi
if [ -z "$gt" ]; then
    for c in /sys/class/drm/card[0-9]; do
        [ -r "$c/device/gpu_busy_percent" ] || continue
        gt=$(cat "$c"/device/hwmon/hwmon*/temp1_input 2>/dev/null | head -n1)
        break
    done
fi
echo "gpu ${gt:-none}"
