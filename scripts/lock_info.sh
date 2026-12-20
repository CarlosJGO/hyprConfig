#!/usr/bin/env bash
# Text for the hyprlock labels (Pango markup). Prints nothing when there is
# nothing to show; the password field never depends on this script.
accent="${2:-8B5CF6}"

case "$1" in
clock)
    # One label for both lines, so hour and minutes always change together.
    printf '<span line_height="0.6">%(%I)T\n<span foreground="#%s">%(%M)T</span></span>\n' -1 "$accent" -1
    ;;
date)
    LC_ALL=es_CO.UTF-8 printf -v day '%(%A)T' -1
    LC_ALL=es_CO.UTF-8 printf -v rest '%(%-d de %B  ·  %p)T' -1
    printf '<b>%s</b>  %s\n' "${day^}" "$rest"
    ;;
battery)
    for battery in /sys/class/power_supply/BAT*; do
        [[ -r $battery/capacity ]] || continue
        read -r level <"$battery/capacity"
        read -r state <"$battery/status"
        case "$state" in
        Charging) echo "Cargando  <b>$level%</b>" ;;
        *) if ((level <= 20)); then
               echo "<span foreground=\"#FF6B8A\">Batería baja  <b>$level%</b></span>"
           else
               echo "Batería  <b>$level%</b>"
           fi ;;
        esac
        break
    done
    ;;
music)
    [[ $(timeout 1 playerctl status 2>/dev/null) == Playing ]] || exit 0
    title=$(timeout 1 playerctl metadata title 2>/dev/null)
    artist=$(timeout 1 playerctl metadata artist 2>/dev/null)
    [[ -n $title ]] || exit 0
    escape() {
        local text=$1
        ((${#text} > 42)) && text="${text:0:41}…"
        text=${text//&/\&amp;}
        text=${text//</\&lt;}
        printf '%s' "${text//>/\&gt;}"
    }
    printf '<span foreground="#%s">♪</span>  <b>%s</b>' "$accent" "$(escape "$title")"
    [[ -n $artist ]] && printf '  %s' "$(escape "$artist")"
    echo
    ;;
esac
