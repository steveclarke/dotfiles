#!/bin/bash
# Claude Code status line, compact for narrow panes: context used, weekly limit used,
# model initial and version, effort, git branch and state, folder.
input=$(cat)
dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

reset=$'\e[0m'; dim=$'\e[2m'; bold=$'\e[1m'
blue=$'\e[34m'; magenta=$'\e[35m'; green=$'\e[32m'; yellow=$'\e[33m'; red=$'\e[31m'; cyan=$'\e[36m'
sep="${dim} │ ${reset}"

# Ordered by importance, because a narrow pane cuts the line from the right:
# context and weekly limit first, then model, git, and the folder last.
parts=()

if [ -n "$used" ]; then
  pct=$(printf '%.0f' "$used")
  if [ "$pct" -ge 80 ]; then colour=$red; elif [ "$pct" -ge 50 ]; then colour=$yellow; else colour=$green; fi
  parts+=("${colour}ctx ${pct}%${reset}")
fi

if [ -n "$week" ]; then
  wpct=$(printf '%.0f' "$week")
  if [ "$wpct" -ge 80 ]; then colour=$red; elif [ "$wpct" -ge 50 ]; then colour=$yellow; else colour=$green; fi
  parts+=("${colour}wk ${wpct}%${reset}")
fi

if [ -n "$model" ]; then
  # "Opus 5.5" -> "O5.5", "Fable 5.1" -> "F5.1"
  name=${model%% *}; ver=${model#"$name"}; ver=${ver// /}
  m="${cyan}${name:0:1}${ver}${reset}"
  if [ -n "$effort" ]; then
    case "$effort" in
      medium) e=MED ;; xhigh) e=XHI ;; *) e=$(printf '%s' "$effort" | tr '[:lower:]' '[:upper:]') ;;
    esac
    m="${m} ${cyan}${e}${reset}"
  fi
  parts+=("$m")
fi

if [ -n "$dir" ]; then
  branch=$(git -C "$dir" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null \
    || git -C "$dir" --no-optional-locks rev-parse --short HEAD 2>/dev/null)
  if [ -n "$branch" ]; then
    state=""
    if [ -n "$(git -C "$dir" --no-optional-locks status --porcelain 2>/dev/null | head -1)" ]; then
      state=" ${yellow}●${reset}"
    fi
    counts=$(git -C "$dir" --no-optional-locks rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null)
    if [ -n "$counts" ]; then
      behind=${counts%%[[:space:]]*}; ahead=${counts##*[[:space:]]}
      [ "$ahead" -gt 0 ] 2>/dev/null && state="$state ${green}↑${ahead}${reset}"
      [ "$behind" -gt 0 ] 2>/dev/null && state="$state ${red}↓${behind}${reset}"
    fi
    parts+=("${magenta}${branch}${reset}${state}")
  fi
  parts+=("${bold}${blue}${dir/#$HOME/\~}${reset}")
fi

out=""
for p in "${parts[@]}"; do
  [ -n "$out" ] && out="${out}${sep}"
  out="${out}${p}"
done

printf '%s' "$out"
