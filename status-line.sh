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

# ── Context window bar with color gradient ──
filled=$(printf "%.0f" "$(echo "scale=0; $used / 10" | bc 2>/dev/null || echo 0)")
bar=""
for ((i=1; i<=10; i++)); do
  if [ "$i" -le "$filled" ]; then
    if [ "$i" -le 4 ]; then
      bar="${bar}${green}▰${reset}"
    elif [ "$i" -le 7 ]; then
      bar="${bar}${yellow}▰${reset}"
    else
      bar="${bar}${pink}▰${reset}"
    fi
  else
    bar="${bar}${dim}▱${reset}"
  fi
done

# ── Percentage color by level ──
pct_color=$green
if (( $(echo "$used >= 75" | bc -l 2>/dev/null || echo 0) )); then
  pct_color=$pink
elif (( $(echo "$used >= 50" | bc -l 2>/dev/null || echo 0) )); then
  pct_color=$yellow
fi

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

# ── Assemble ──
printf "%s" \
  "${cyan}👻 ${dir}${reset}" \
  "  ${dim}║${reset}  " \
  "${bar}  ${pct_color}$(printf '%.0f' "$used")%%${reset}" \
  "  ${dim}║${reset}  " \
  "${green}+${added}${reset} ${pink}-${removed}${reset}" \
  "  ${dim}║${reset}  " \
  "${purple} ${branch}${reset}" \
  "$([ -n "$sync" ] && printf " ${sync}" || true)" \
  "  ${git_status}"
