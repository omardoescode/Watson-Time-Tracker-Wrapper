#!/usr/bin/env bash

action="$1"

# Function to show main menu
show_menu() {
  printf "Start\nCreate\nStop\nStatus\nLog\nReport\nEdit" | rofi -dmenu -i -p "Watson:"
}

# Function for each action
do_start() {
  project=$(watson projects | rofi -dmenu -p "Select project:")
  watson stop # stop if any
  [ -n "$project" ] && watson start "$project" && notify-send "Watson" "Started $project"
}

do_stop() {
  output=$(watson stop 2>&1)

  if echo "$output" | grep -q "No project"; then
    notify-send "Watson" "No project is currently running"
  else
    notify-send "Watson" "Stopped: $output"
  fi
}

do_status() {
  output=$(watson status)
  notify-send "Watson Status" "$output"
}

do_log() {
  output=$(watson log --day)
  rofi -e "$output"
}

do_report() {
  project=$(watson projects | rofi -dmenu -p "Select project:")
  output=$(watson report --project "$project")
  rofi -e "$output"
  notify-send "Watson Report" "Today's report shown in rofi"
}

do_edit() {
  frames=$(watson log --json --day | jq -r '.[] | "\(.id[0:6]) | \(.project) [\(.start) - \(.stop)]"')
  selected=$(printf "%s\n" "$frames" | rofi -dmenu -i -p "Select frame to edit:" | cut -d' ' -f1)

  if [ -n "$selected" ]; then
    kitty -e bash -c "watson edit $selected"
    notify-send "Watson" "Edited frame: $selected"
  else
    notify-send "Watson" "No frame selected"
  fi
}

do_restart() {
  output=$(watson restart 2>&1)
  notify-send "Watson Restart" "$output"
}

# If no argument → interactive menu
if [ -z "$action" ]; then
  choice=$(show_menu)
  action="$choice"
fi

# Normalize to lowercase for case-insensitive matching
action=$(echo "$action" | tr '[:upper:]' '[:lower:]')

# Dispatch action
case "$action" in
  start) do_start ;;
  create) do_create ;;
  stop) do_stop ;;      # ← unchanged
  status) do_status ;;
  log) do_log ;;
  report) do_report ;;
  edit) do_edit ;;
  restart) do_restart ;;
  *) exit 0 ;;
esac
