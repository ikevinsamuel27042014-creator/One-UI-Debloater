SKIPUNZIP=0

DEBLOAT_FILE="$MODPATH/debloat_list.txt"

ui_print "****************************************"
ui_print "     One UI 5-9 System Debloater        "
ui_print "****************************************"

# Check if device is running One UI 5 through 9
ONEUI_RAW=$(getprop ro.build.version.oneui)

if [ -z "$ONEUI_RAW" ]; then
  abort "! Could not detect One UI. This module only works on Samsung One UI 5 to 9."
fi

# Convert raw number (e.g., 50100 -> 5, 90000 -> 9)
ONEUI_MAJOR=$((ONEUI_RAW / 10000))

if [ "$ONEUI_MAJOR" -lt 5 ] || [ "$ONEUI_MAJOR" -gt 9 ]; then
  abort "! Unsupported One UI version ($ONEUI_MAJOR.x). Supported: One UI 5 to 9."
fi

ui_print "- Detected One UI version: $ONEUI_MAJOR.x (OK)"

REMOVED_COUNT=0
SKIPPED_COUNT=0

while IFS= read -r line || [ -n "$line" ]; do
  line=$(echo "$line" | tr -d '\r' | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')

  case "$line" in
    ""|\#*) continue ;;
  esac

  TARGET="$line"
  case "$line" in
    /product/*|/system_ext/*|/vendor/*|/odm/*)
      TARGET="/system$line"
      ;;
  esac

  if [ -d "$line" ] || [ -d "$TARGET" ]; then
    mkdir -p "$MODPATH$TARGET"
    touch "$MODPATH$TARGET/.replace"
    ui_print "- Debloated: $line"
    REMOVED_COUNT=$((REMOVED_COUNT + 1))
  else
    ui_print "  [skip] Not found: $line"
    SKIPPED_COUNT=$((SKIPPED_COUNT + 1))
  fi
done < "$DEBLOAT_FILE"

ui_print "----------------------------------------"
ui_print " Done! Debloated: $REMOVED_COUNT | Skipped: $SKIPPED_COUNT"
ui_print " Reboot to apply changes."
ui_print "****************************************"

set_perm_recursive "$MODPATH" 0 0 0755 0644
