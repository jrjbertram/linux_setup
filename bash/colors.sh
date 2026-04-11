# --------- ANSI helpers (yours, plus 256-color name/number support) ----------
set +x

# Cache location for xterm256 metadata (Jonas Jacek list)
: "${XTERM256_CACHE:=${XDG_CACHE_HOME:-$HOME/.cache}/xterm256}"
: "${XTERM256_DATA_URL:=https://jonasjacek.github.io/colors/data.json}"

# name -> idx (snake_case + dup suffix a/b/c...), and idx -> name
declare -A XTERM256_NAME_TO_IDX=()
declare -a XTERM256_IDX_TO_NAME=()

_xterm256_snake() {
  # CamelCase/TitleCase -> snake_case, keep digits, turn spaces/dashes into underscores
  # Example: "DarkOrange3" -> "dark_orange_3"
  local s="$1"
  s="${s// /_}"
  s="${s//-/_}"
  s="$(printf '%s' "$s" | sed -E 's/([a-z0-9])([A-Z])/\1_\2/g; s/__+/_/g')"
  s="$(printf '%s' "$s" | tr '[:upper:]' '[:lower:]')"
  printf '%s' "$s"
}

_xterm256_load_maps() {
  mkdir -p "$XTERM256_CACHE" || return 1
  local json="$XTERM256_CACHE/data.json"

  # download once (or refresh if empty)
  if [[ ! -s "$json" ]]; then
    command -v curl >/dev/null 2>&1 || { echo "need curl to fetch $XTERM256_DATA_URL" >&2; return 1; }
    curl -fsSL "$XTERM256_DATA_URL" -o "$json" || { echo "failed to fetch $XTERM256_DATA_URL" >&2; return 1; }
  fi

  # Build maps using python (avoids jq dependency)
  local py_out
py_out="$(
  python3 - "$json" <<'PY'
import json, sys, re

path = sys.argv[1]
data = json.load(open(path, "r", encoding="utf-8"))

def snake(s: str) -> str:
    s = s.replace(" ", "_").replace("-", "_")
    s = re.sub(r"([a-z0-9])([A-Z])", r"\1_\2", s)
    s = re.sub(r"__+", "_", s)
    return s.lower()

def add_alias(map_entries, key, idx):
    if not key:
        return
    map_entries.append((key, idx))

# Handle duplicates: base -> a/b/c...
counts = {}
idx_to_name = [None]*256

# Build canonical display names in *snake form*, with suffix letters for duplicates.
for item in data:
    idx = int(item["colorId"])
    base = snake(item["name"])

    n = counts.get(base, 0) + 1
    counts[base] = n
    if n == 1:
        idx_to_name[idx] = base
    else:
        # rename first occurrence to 'a' if needed
        first = base + "a"
        if first not in idx_to_name:
            for j, nm in enumerate(idx_to_name):
                if nm == base:
                    idx_to_name[j] = first
                    break
        suffix = chr(ord("a") + (n-1))
        idx_to_name[idx] = base + suffix

# Emit bash: idx->name
print("XTERM256_IDX_TO_NAME=()")
for i, nm in enumerate(idx_to_name):
    if nm is None:
        nm = f"c{i}"
    print(f'XTERM256_IDX_TO_NAME[{i}]="{nm}"')

# Emit bash: name->idx with lots of aliases
# print("declare -A XTERM256_NAME_TO_IDX=()")
print(":")  # no-op; array already declared in bash

for i, nm in enumerate(idx_to_name):
    if nm is None:
        nm = f"c{i}"

    aliases = set()

    # canonical snake
    aliases.add(nm)

    # remove underscore before digits (dark_orange_3b -> dark_orange3b)
    aliases.add(re.sub(r"_([0-9])", r"\1", nm))

    # insert underscore before digits (dark_orange3b -> dark_orange_3b)
    aliases.add(re.sub(r"([a-z])([0-9])", r"\1_\2", nm))

    # also accept camel-ish inputs by stripping underscores and re-adding later in _xterm256_index
    aliases.add(nm.replace("_", ""))

    # gray/grey swaps for any aliases starting with those
    more = set()
    for a in list(aliases):
        if a.startswith("gray"):
            more.add("grey" + a[4:])
        if a.startswith("grey"):
            more.add("gray" + a[4:])
    aliases |= more

    for a in aliases:
        print(f'XTERM256_NAME_TO_IDX["{a}"]={i}')

# Always-available numeric aliases
for i in range(256):
    print(f'XTERM256_NAME_TO_IDX["c{i}"]={i}')
PY
)" || return 1

XTERM256_NAME_TO_IDX=()
XTERM256_IDX_TO_NAME=()
eval "$py_out"
}

# Load on first use (lazy)
_xterm256_ensure_loaded() {
  ((${#XTERM256_IDX_TO_NAME[@]} == 256)) || _xterm256_load_maps
}

_xterm256_index() {
  _xterm256_ensure_loaded || return 1
  local t="$1" k

  # numeric index
  if [[ "$t" =~ ^[0-9]{1,3}$ ]] && (( t >= 0 && t <= 255 )); then
    echo "$t"; return 0
  fi

  # try direct
  if [[ -n "${XTERM256_NAME_TO_IDX[$t]+_}" ]]; then
    echo "${XTERM256_NAME_TO_IDX[$t]}"; return 0
  fi

  # normalize: lowercase + camel->snake + separators->underscore + collapse underscores
  k="$(printf '%s' "$t" \
      | sed -E 's/([a-z0-9])([A-Z])/\1_\2/g; s/[ -]+/_/g; s/__+/_/g' \
      | tr '[:upper:]' '[:lower:]')"

  # try normalized
  if [[ -n "${XTERM256_NAME_TO_IDX[$k]+_}" ]]; then
    echo "${XTERM256_NAME_TO_IDX[$k]}"; return 0
  fi

  # try digit underscore variants
  k="$(printf '%s' "$k" | sed -E 's/_([0-9])/\1/g')"   # remove underscore before digits
  if [[ -n "${XTERM256_NAME_TO_IDX[$k]+_}" ]]; then
    echo "${XTERM256_NAME_TO_IDX[$k]}"; return 0
  fi
  k="$(printf '%s' "$k" | sed -E 's/([a-z])([0-9])/\1_\2/g')"  # insert underscore before digits
  if [[ -n "${XTERM256_NAME_TO_IDX[$k]+_}" ]]; then
    echo "${XTERM256_NAME_TO_IDX[$k]}"; return 0
  fi

  # tolerate grey<->gray
  if [[ "$k" == grey* ]]; then
    k="gray${k#grey}"
  elif [[ "$k" == gray* ]]; then
    k="grey${k#gray}"
  fi
  if [[ -n "${XTERM256_NAME_TO_IDX[$k]+_}" ]]; then
    echo "${XTERM256_NAME_TO_IDX[$k]}"; return 0
  fi

  return 1
}

ansi_codes() {
  local codes=()
  local t idx

  for t in "$@"; do
    case "$t" in
      reset) codes+=(0) ;;
      bold)  codes+=(1) ;;
      dim)   codes+=(2) ;;
      ul|underline) codes+=(4) ;;
      blink) codes+=(5) ;;
      rev|reverse)  codes+=(7) ;;

      black) codes+=(30) ;; red) codes+=(31) ;; green) codes+=(32) ;; yellow) codes+=(33) ;;
      blue) codes+=(34) ;; magenta) codes+=(35) ;; cyan) codes+=(36) ;; white) codes+=(37) ;;

      bg_black) codes+=(40) ;; bg_red) codes+=(41) ;; bg_green) codes+=(42) ;; bg_yellow) codes+=(43) ;;
      bg_blue) codes+=(44) ;; bg_magenta) codes+=(45) ;; bg_cyan) codes+=(46) ;; bg_white) codes+=(47) ;;

      # xterm256 background: bg_<name|number>
      bg_*)
        idx="$(_xterm256_index "${t#bg_}")" || { echo "ansi: unknown bg token '${t#bg_}'" >&2; return 2; }
        codes+=(48 "5" "$idx")
        ;;

      # xterm256 foreground: <name|number>
      *)
        idx="$(_xterm256_index "$t")" && { codes+=(38 "5" "$idx"); continue; }
        echo "ansi: unknown token '$t'" >&2
        return 2
        ;;
    esac
  done

  local IFS=';'
  printf "${codes[*]}"

}

# shorter alias
color() {
  local codes="$(ansi_codes $@ )"
  printf '%s' "${codes[*]}"
}

ansi() {
  local codes="$(ansi_codes $@ )"
  printf '\033[%sm' "${codes[*]}"
}
# Compact grid of all 256 colors:
#  - each cell: colored swatch (background = idx)
#  - next line: centered index under the swatch
# Usage:
#   ColorGrid              # auto columns based on terminal width
#   ColorGrid 16           # force 16 columns
#   ColorGrid 32 3         # cols=32, swatch width=3
ColorGrid() {
  _xterm256_ensure_loaded || return 1

  local cols="${1:-0}"
  local cell_w="${2:-4}"   # swatch width in characters
  local sep=" "            # separator between cells
  local term_cols="${COLUMNS:-0}"

  # auto-pick columns if not provided
  if (( cols <= 0 )); then
    if (( term_cols <= 0 )); then term_cols=120; fi
    # rough fit: cols * (cell_w + len(sep)) <= term_cols
    cols=$(( term_cols / (cell_w + ${#sep}) ))
    (( cols < 8 )) && cols=8
    (( cols > 64 )) && cols=64
  fi

  local swatch
  swatch="$(printf '%*s' "$cell_w" '')"   # spaces; background provides the color

  local i row_start row_end n
  for ((row_start=0; row_start<256; row_start+=cols)); do
    row_end=$((row_start + cols - 1))
    (( row_end > 255 )) && row_end=255

    # Swatch line
    for ((i=row_start; i<=row_end; i++)); do
      printf '%b%s%b%s' "$(ansi "bg_$i")" "$swatch" "$(ansi reset)" "$sep"
    done
    printf '\n'

    # Index line (centered under swatch)
    for ((i=row_start; i<=row_end; i++)); do
      n="$i"
      # center in cell_w
      local s left right
      s="$n"
      left=$(( (cell_w - ${#s}) / 2 ))
      right=$(( cell_w - ${#s} - left ))
      printf '%*s%s%*s%s' "$left" "" "$s" "$right" "" "$sep"
    done
    printf '\n\n'
  done
}

# --------- ColorPallette (bash) ----------
# Usage:
#   ColorPallette                  # all
#   ColorPallette dark_orange      # filter substring/regex (python re)
#   ColorPallette --width 24       # block width
ColorPallette() {
  _xterm256_ensure_loaded || return 1

  local block_w=20
  local filter=""
  local sample="AaBbYyZz 0123"

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --width)  block_w="$2"; shift 2 ;;
      --sample) sample="$2"; shift 2 ;;
      *)        filter="$1"; shift ;;
    esac
  done

  # Make a fixed-width sample (pad or truncate)
  local pad
  pad="$(printf '%-*s' "$block_w" "$sample")"
  pad="${pad:0:block_w}"

  # Header
  printf '%-4s %-24s | %-*s | %-*s | %-*s | %-*s\n' \
    "idx" "name" \
    "$block_w" "FG on black" \
    "$block_w" "FG on white" \
    "$block_w" "BG + black" \
    "$block_w" "BG + white"

  local i name
  for i in {0..255}; do
    name="${XTERM256_IDX_TO_NAME[$i]}"

    # Optional filter (bash regex on name)
    if [[ -n "$filter" ]]; then
      [[ "$name" =~ $filter ]] || continue
    fi

    printf '%-4d ' "$i"
    printf '%b%-24s%b | ' "$(ansi "$i")" "$name" "$(ansi reset)"

    # FG readability: colored text on black/white backgrounds
    printf '%b%s%b | '  "$(ansi "$i" bg_0)"  "$pad" "$(ansi reset)"
    printf '%b%s%b | '  "$(ansi "$i" bg_15)" "$pad" "$(ansi reset)"

    # BG readability: black/white text on colored backgrounds
    printf '%b%s%b | '  "$(ansi black "bg_$i")" "$pad" "$(ansi reset)"
    printf '%b%s%b\n'   "$(ansi white "bg_$i")" "$pad" "$(ansi reset)"
  done

  ColorGrid
}

#!/bin/bash

dump () {
echo "Printing key-value pairs:"

# Iterate over the keys of the array
echo XTERM256_IDX_TO_NAME:
for key in "${!XTERM256_IDX_TO_NAME[@]}"; do
    value="${XTERM256_IDX_TO_NAME[$key]}"
    echo "Key: $key, Value: $value"
done
echo

# Iterate over the keys of the array
echo XTERM256_NAME_TO_IDX:
for key in "${!XTERM256_NAME_TO_IDX[@]}"; do
    value="${XTERM256_NAME_TO_IDX[$key]}"
    echo "Key: $key, Value: $value"
done
echo
}

