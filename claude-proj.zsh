# claude-proj zsh integration
# Reapplies project visuals (title/badge/color) for the current tab.

_claude_proj_apply_visuals() {
  local result
  result=$(claude-proj _lookup 2>/dev/null) || return
  if [[ -z $result ]]; then
    unset _CLAUDE_PROJ_TITLE
    # Clear iTerm2 user variable so tab falls back to default
    printf '\e]1337;SetUserVar=projectName=\a'
    return
  fi

  local icon name color badge
  IFS='|' read -r icon name color badge <<< "$result"

  export _CLAUDE_PROJ_TITLE="${icon} ${name}"

  # iTerm2 user variable (survives any command, used by tab title format)
  local title_text="${icon} ${name}"
  local title_b64
  title_b64=$(printf '%s' "$title_text" | base64)
  printf '\e]1337;SetUserVar=projectName=%s\a' "$title_b64"

  local badge_text="${badge:-${icon} ${name}}"
  local b64
  b64=$(printf '%s' "$badge_text" | base64)
  printf '\e]1337;SetBadgeFormat=%s\a' "$b64"

  local hex=${color#\#}
  if [[ ${#hex} -eq 6 ]]; then
    local r=$((16#${hex:0:2}))
    local g=$((16#${hex:2:2}))
    local b=$((16#${hex:4:2}))
    printf '\e]6;1;bg;red;brightness;%d\a' "$r"
    printf '\e]6;1;bg;green;brightness;%d\a' "$g"
    printf '\e]6;1;bg;blue;brightness;%d\a' "$b"
  fi
}

_claude_proj_precmd() {
  if [[ -n $_CLAUDE_PROJ_TITLE ]]; then
    printf '\e]0;%s\a' "$_CLAUDE_PROJ_TITLE"
  fi
}

autoload -Uz add-zsh-hook
add-zsh-hook chpwd _claude_proj_apply_visuals
add-zsh-hook precmd _claude_proj_precmd

_claude_proj_apply_visuals
