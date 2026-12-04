LOOK_FILE="$HOME/.local/state/sketchybar/look"
LOOK="$(cat "$LOOK_FILE" 2>/dev/null)"
[ -f "$CONFIG_DIR/looks/$LOOK.sh" ] || LOOK=default

source "$CONFIG_DIR/looks/$LOOK.sh"
