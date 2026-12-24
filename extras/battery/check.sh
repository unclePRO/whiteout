#!/usr/bin/env bash
# Whiteout extra, optional: finds out where the battery power goes. It changes no settings for good:
# for two of the tests it pauses the bar and stops intel_lpmd, and it puts both back at the end (also on Ctrl+C).
# Run it as your normal user, on battery:   bash extras/battery/check.sh
set -u
export LC_ALL=C
SECS="${SECS:-45}"; SYS="${SYS:-/sys}"; OUT="${OUT:-$HOME/battery-report.txt}"
[[ $EUID -ne 0 ]] || { echo "Run it as your normal user, not with sudo. It asks for the password itself."; exit 1; }

BAT=""
for b in "$SYS"/class/power_supply/*; do
  [[ "$(cat "$b/type" 2>/dev/null)" == Battery && "$(cat "$b/scope" 2>/dev/null)" != Device ]] && { BAT="$b"; break; }
done
[[ -n $BAT ]] || { echo "No battery found."; exit 1; }
rd() { cat "$1" 2>/dev/null || echo "-"; }
if [[ "$(rd "$BAT/status")" != Discharging ]]; then 
  echo "NOT MEASURED: the charger is plugged in (battery status: $(rd "$BAT/status"))."
  echo "Unplug it, wait a minute, then run this again."
  [[ -e $OUT ]] && mv -f "$OUT" "$OUT.old" && echo "Your earlier report is now $OUT.old"
  exit 1
fi

# Keep the screen from dimming while you do not touch anything
if [[ -z ${BC_INHIBIT:-} ]] && command -v systemd-inhibit >/dev/null; then
  BC_INHIBIT=1 exec systemd-inhibit --what=idle --who=battery-check --why="measuring" bash "$0"
fi
sudo -v || exit 1

# a full battery today, in Wh, and the charge limit
if [[ -e $BAT/energy_full ]]; then FULL=$(awk -v e="$(rd "$BAT/energy_full")" 'BEGIN { print e / 1e6 }')
else FULL=$(awk -v c="$(rd "$BAT/charge_full")" -v v="$(rd "$BAT/voltage_min_design")" 'BEGIN { print c * v / 1e12 }'); fi
LIMIT=$(rd "$BAT/charge_control_end_threshold"); [[ $LIMIT =~ ^[0-9]+$ ]] || LIMIT=100

LPMD=0; PAUSED=0
restore() {
  if (( PAUSED )); then pkill -CONT -x quickshell; PAUSED=0; fi
  if (( LPMD )); then sudo systemctl start intel_lpmd; LPMD=0; fi
}
trap restore EXIT
trap 'exit 130' INT TERM

watts() { # now, from the battery, in microwatts
  local p i u
  p=$(rd "$BAT/power_now")
  if [[ $p != - ]]; then echo "${p#-}"; return; fi
  i=$(rd "$BAT/current_now"); u=$(rd "$BAT/voltage_now")
  if [[ $i != - && $u != - ]]; then echo $(( ${i#-} * (u / 1000) / 1000 )); else echo 0; fi
}
ticks() { # cpu ticks per process: pid ticks name
  local f line name rest
  for f in /proc/[0-9]*/stat; do
    { read -r line < "$f"; } 2>/dev/null || continue
    name=${line#*(}; name=${name%)*}; rest=${line##*) }
    # shellcheck disable=SC2086
    set -- $rest
    echo "${f//[^0-9]/} $(( ${12} + ${13} )) ${name// /_}"
  done
}
measure() { # title
  local s i sum=0 n=0 rap="$SYS/class/powercap/intel-rapl:0/energy_uj" e0 e1 t0 t1 a l0 l1 idle="$SYS/devices/system/cpu/cpuidle"
  echo "  $1: do not touch anything for $((SECS + 12)) seconds..." >&2
  sleep 12
  a=$(mktemp); ticks > "$a"
  l0="$(rd "$idle/low_power_idle_cpu_residency_us") $(rd "$idle/low_power_idle_system_residency_us")"
  e0=$(sudo cat "$rap" 2>/dev/null); t0=$(date +%s%N)
  # shellcheck disable=SC2024
  sudo timeout $((SECS + 10)) turbostat --quiet --Summary \
    --show Busy%,Bzy_MHz,GFX%rc6,PkgWatt,CorWatt,GFXWatt \
    sleep "$SECS" > "$a.t" 2>&1 &
  for (( i = 0; i < SECS; i++ )); do s=$(watts); sum=$((sum + s)); n=$((n + 1)); sleep 1; done
  e1=$(sudo cat "$rap" 2>/dev/null); t1=$(date +%s%N)
  l1="$(rd "$idle/low_power_idle_cpu_residency_us") $(rd "$idle/low_power_idle_system_residency_us")"; wait
  echo; echo "### $1"
  awk -v s="$sum" -v n="$n" -v wh="$FULL" -v cap="$LIMIT" 'BEGIN {
    w = s / n / 1e6; printf "whole laptop:   %.2f W", w
    if (wh > 0 && w > 0) { printf "  = %.1f hours from 100%%", wh / w; if (cap < 100) printf ", %.1f from your %d%% limit", wh * cap / 100 / w, cap }
    print "" }'
  if [[ -n $e0 && -n $e1 && $e1 -gt $e0 ]]; then
    awk -v e=$((e1 - e0)) -v t=$((t1 - t0)) 'BEGIN { printf "processor chip: %.2f W\n", e * 1000 / t }'
  fi
  if [[ $l0 != *-* && $l1 != *-* ]]; then
    awk -v a="$l0" -v b="$l1" -v t=$((t1 - t0)) 'BEGIN { split(a, x, " "); split(b, y, " ")
      printf "deepest sleep:  chip %.0f%% of the time, whole system %.0f%%\n", (y[1] - x[1]) * 1e5 / t, (y[2] - x[2]) * 1e5 / t }'
  fi
  if command -v turbostat >/dev/null; then
    head -n 15 "$a.t"
  else
    echo "(no turbostat; to add it: sudo dnf install /usr/bin/turbostat)"
  fi
  echo "busiest programs (% of one core):"
  ticks | awk -v secs="$SECS" -v hz="$(getconf CLK_TCK)" 'NR == FNR { old[$1] = $2; next }
    ($1 in old) && $2 > old[$1] { printf "%6.2f %s\n", ($2 - old[$1]) * 100 / hz / secs, $3 }' "$a" - | sort -rn | head -8
  rm -f "$a" "$a.t"
}
info() {
  echo "### laptop"
  echo "model: $(rd "$SYS/class/dmi/id/product_name"), BIOS $(rd "$SYS/class/dmi/id/bios_version"), kernel $(uname -r)"
  echo "cpu: $(grep -m1 'model name' /proc/cpuinfo | cut -d: -f2)"
  echo "kernel options: $(tr ' ' '\n' < /proc/cmdline | grep -vE '^(root|BOOT_IMAGE|resume|rd\.luks|rootflags)' | tr '\n' ' ')"
  local k
  for k in energy_full_design energy_full energy_now charge_full_design charge_full charge_now voltage_min_design capacity cycle_count charge_control_end_threshold; do
    [[ -e $BAT/$k ]] && echo "battery $k: $(rd "$BAT/$k")"
  done
  echo; echo "### screen"
  hyprctl monitors 2>/dev/null | grep -E '^Monitor|@|vrr|scale|availableModes'
  brightnessctl -m 2>/dev/null
  sudo sh -c 'for f in /sys/kernel/debug/dri/*/eDP-1/i915_psr_status /sys/kernel/debug/dri/*/i915_edp_psr_status; do [ -r "$f" ] && { head -n 8 "$f"; break; }; done'
  echo; echo "### processor"
  local c="$SYS/devices/system/cpu"
  echo "driver: $(rd "$c/cpufreq/policy0/scaling_driver"), governor: $(rd "$c/cpufreq/policy0/scaling_governor"), preference: $(rd "$c/cpufreq/policy0/energy_performance_preference")"
  echo "preferences: $(rd "$c/cpufreq/policy0/energy_performance_available_preferences")"
  echo "turbo off: $(rd "$c/intel_pstate/no_turbo"), max %: $(rd "$c/intel_pstate/max_perf_pct"), cores in use: $(rd "$c/online")"
  echo "platform profile: $(rd "$SYS/firmware/acpi/platform_profile") of [$(rd "$SYS/firmware/acpi/platform_profile_choices")]"
  echo "power limits (uW): $(rd "$SYS/class/powercap/intel-rapl:0/constraint_0_power_limit_uw") long, $(rd "$SYS/class/powercap/intel-rapl:0/constraint_1_power_limit_uw") short"
  echo "cores allowed for programs: $(systemctl show user.slice -p AllowedCPUs --value 2>/dev/null)"
  echo; echo "### power services"
  busctl --system get-property org.freedesktop.UPower.PowerProfiles /org/freedesktop/UPower/PowerProfiles org.freedesktop.UPower.PowerProfiles ActiveProfile 2>/dev/null
  tuned-adm active 2>/dev/null
  for k in tuned tuned-ppd power-profiles-daemon tlp intel_lpmd thermald; do echo "$k: $(systemctl is-active "$k" 2>/dev/null)"; done
  rpm -q tuned tuned-ppd intel-lpmd thermald power-profiles-daemon mesa-dri-drivers linux-firmware 2>/dev/null
  echo; echo "### devices"
  echo "pcie saving: $(rd "$SYS/module/pcie_aspm/parameters/policy")"
  lspci 2>/dev/null | grep -iE 'vga|3d|display|network|non-volatile'
  echo "awake pci devices that may not sleep: $(grep -lx on "$SYS"/bus/pci/devices/*/power/control 2>/dev/null | wc -l)"
  for k in "$SYS"/class/net/w*; do [[ -e $k ]] && command -v iw >/dev/null && sudo iw dev "${k##*/}" get power_save; done
  echo; echo "### fans (what can be read, and what can be set)"
  for k in "$SYS"/class/hwmon/hwmon*; do
    compgen -G "$k/fan*" >/dev/null || compgen -G "$k/pwm*" >/dev/null || continue
    echo "$(rd "$k/name"): $(find "$k/" -maxdepth 1 \( -name 'fan*' -o -name 'pwm*' \) -printf '%f(%m) ' 2>/dev/null)"
  done
  for k in "$SYS"/devices/platform/{asus-nb-wmi,thinkpad_acpi,ideapad_acpi}/*; do [[ -f $k ]] && printf '%s ' "${k##*/}"; done; echo
}

echo "About $(( (SECS + 12) * 3 / 60 + 1 )) minutes. Close videos and music, leave your usual windows open."
{
  info
  measure "1 normal"
  if pgrep -x quickshell >/dev/null; then PAUSED=1; pkill -STOP -x quickshell; measure "2 bar paused"; pkill -CONT -x quickshell; PAUSED=0; fi
  if systemctl is-active --quiet intel_lpmd; then LPMD=1; sudo systemctl stop intel_lpmd; measure "3 intel_lpmd stopped"; sudo systemctl start intel_lpmd; LPMD=0; fi
} > "$OUT"
echo "Done. The report is in $OUT"
