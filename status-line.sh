#!/bin/bash
# Claude Code status line — synthwave purple theme
# Colors matched to Ghostty palette

input=$(cat)

# ── Extract data ──
full_dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd')
dir=$(echo "$full_dir" | rev | cut -d'/' -f1-3 | rev)
used=$(echo "$input" | jq -r '.context_window.used_percentage // 0')
added=$(echo "$input" | jq -r '.cost.total_lines_added // 0')
removed=$(echo "$input" | jq -r '.cost.total_lines_removed // 0')
model_id=$(echo "$input" | jq -r '.model.id // ""')

# Rate limits (Pro/Max only; absent for API keys or before first response)
five_hr=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
five_hr_reset=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
seven_day_reset=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')

# ── Model emoji (opus/sonnet/haiku → musical score / writing / leaf) ──
case "$model_id" in
  *opus*)   model_emoji="🎼" ;;
  *sonnet*) model_emoji="📝" ;;
  *haiku*)  model_emoji="🍃" ;;
  *)        model_emoji="🤖" ;;
esac

# ── Git info ──
branch=$(git symbolic-ref --short HEAD 2>/dev/null || echo "detached")
staged=$(git diff --cached --numstat 2>/dev/null | wc -l | tr -d ' ')
unstaged=$(git diff --numstat 2>/dev/null | wc -l | tr -d ' ')
untracked=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')
stash_count=$(git stash list 2>/dev/null | wc -l | tr -d ' ')
ahead=$(git rev-list --count @{u}..HEAD 2>/dev/null || echo 0)
behind=$(git rev-list --count HEAD..@{u} 2>/dev/null || echo 0)


# ── Ghostty theme colors (ANSI true color) ──
cyan=$'\033[38;2;137;221;255m'
purple=$'\033[38;2;199;146;234m'
blue=$'\033[38;2;130;170;255m'
green=$'\033[38;2;166;226;46m'
yellow=$'\033[38;2;255;216;102m'
pink=$'\033[38;2;255;107;157m'
dim=$'\033[38;2;109;90;136m'
lavender=$'\033[38;2;212;191;255m'
reset=$'\033[0m'

# ── Helpers ──
render_bar() {
  local pct=$1
  local filled
  filled=$(printf "%.0f" "$(echo "scale=0; $pct / 10" | bc 2>/dev/null || echo 0)")
  local out=""
  local i
  for ((i=1; i<=10; i++)); do
    if [ "$i" -le "$filled" ]; then
      if [ "$i" -le 4 ]; then
        out="${out}${green}▰${reset}"
      elif [ "$i" -le 7 ]; then
        out="${out}${yellow}▰${reset}"
      else
        out="${out}${pink}▰${reset}"
      fi
    else
      out="${out}${dim}▱${reset}"
    fi
  done
  printf "%s" "$out"
}

pct_color_of() {
  local pct=$1
  if (( $(echo "$pct >= 75" | bc -l 2>/dev/null || echo 0) )); then
    printf "%s" "$pink"
  elif (( $(echo "$pct >= 50" | bc -l 2>/dev/null || echo 0) )); then
    printf "%s" "$yellow"
  else
    printf "%s" "$green"
  fi
}

# ── Context window bar ──
bar=$(render_bar "$used")
pct_color=$(pct_color_of "$used")

# ── Git status summary ──
git_status=""
[ "$staged" -gt 0 ] 2>/dev/null && git_status="${git_status}${green}●${staged}${reset} "
[ "$unstaged" -gt 0 ] 2>/dev/null && git_status="${git_status}${yellow}✎${unstaged}${reset} "
[ "$untracked" -gt 0 ] 2>/dev/null && git_status="${git_status}${pink}+${untracked}${reset} "
[ "$stash_count" -gt 0 ] 2>/dev/null && git_status="${git_status}${lavender}⚑${stash_count}${reset} "

# ── Ahead/behind remote ──
sync=""
[ "$ahead" -gt 0 ] 2>/dev/null && sync="${sync}${green}↑${ahead}${reset}"
[ "$behind" -gt 0 ] 2>/dev/null && sync="${sync}${pink}↓${behind}${reset}"

# ── Line 1: model, dir, context, lines, git ──
line1=$(printf "%s" \
  "${cyan}${model_emoji} ${dir}${reset}" \
  "  ${dim}║${reset}  " \
  "${bar}  ${pct_color}$(printf '%.0f' "$used")%${reset}" \
  "  ${dim}║${reset}  " \
  "${green}+${added}${reset} ${pink}-${removed}${reset}" \
  "  ${dim}║${reset}  " \
  "${purple} ${branch}${reset}" \
  "$([ -n "$sync" ] && printf " %s" "$sync" || true)" \
  "  ${git_status}")

# ── Line 2: session usage (5h + 7d) ──
line2=""
if [ -n "$five_hr" ]; then
  fh_bar=$(render_bar "$five_hr")
  fh_col=$(pct_color_of "$five_hr")
  fh_reset_str=""
  if [ -n "$five_hr_reset" ]; then
    fh_time=$(date -r "$five_hr_reset" +"%-l:%M%p" 2>/dev/null | tr '[:upper:]' '[:lower:]')
    [ -n "$fh_time" ] && fh_reset_str=" ${dim}rst${reset} ${lavender}${fh_time}${reset}"
  fi
  line2="${cyan}5h${reset} ${fh_bar} ${fh_col}$(printf '%.0f' "$five_hr")%${reset}${fh_reset_str}"
fi
if [ -n "$seven_day" ]; then
  [ -n "$line2" ] && line2="${line2}  ${dim}║${reset}  "
  sd_bar=$(render_bar "$seven_day")
  sd_col=$(pct_color_of "$seven_day")
  sd_reset_str=""
  if [ -n "$seven_day_reset" ]; then
    sd_time=$(date -r "$seven_day_reset" +"%a %-l%p" 2>/dev/null | tr '[:upper:]' '[:lower:]')
    [ -n "$sd_time" ] && sd_reset_str=" ${dim}rst${reset} ${lavender}${sd_time}${reset}"
  fi
  line2="${line2}${cyan}7d${reset} ${sd_bar} ${sd_col}$(printf '%.0f' "$seven_day")%${reset}${sd_reset_str}"
fi

# ── Output ──
if [ -n "$line2" ]; then
  printf "%s\n%s" "$line1" "$line2"
else
  printf "%s" "$line1"
fi
