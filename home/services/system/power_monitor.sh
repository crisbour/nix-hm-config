# Find AC adapter (could be AC, ACAD, AC0, ADP1, etc.)
AC_ONLINE="/sys/class/power_supply/AC/online"

AC_PROFILE="performance"
BAT_PROFILE="power-saver"

# start the monitor loop
prev=0

while true; do
  # read the current state - check AC adapter directly instead of battery status
  if [[ $(cat $AC_ONLINE) == "1" ]]; then
    profile=$AC_PROFILE
  else
    profile=$BAT_PROFILE
  fi

  # set the new profile
  if [[ $prev != $profile ]]; then

    echo setting power profile to $profile
    notify-send "Changing power profile to $profile"

    powerprofilesctl set $profile

    # blur and animations only active on AC power
    if [[ $profile == "power-saver" ]]; then
      lua_config='hl.config({
        decoration = { blur = { enabled = false } },
        animations = { enabled = false },
      })'
    else
      lua_config='hl.config({
        decoration = { blur = { enabled = true } },
        animations = { enabled = true },
      })'
    fi
    for i in $(hyprctl instances -j | jaq ".[].instance" -r); do
      hyprctl -i "$i" eval "$lua_config"
    done

  fi

  prev=$(powerprofilesctl get)

  # wait for the next power change event, back-off for 5 sec to avoid hot loop for any unforseeable scenario
  sleep 5
  inotifywait -q $AC_ONLINE
done
