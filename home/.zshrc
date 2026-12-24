# Zsh configuration — fish-compatible workflow
# The account login shell is already /usr/bin/zsh.

# Oh My Zsh (used only as the completion/plugin framework here).
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""                      # custom prompt below replaces robbyrussell
ZSH_DISABLE_COMPFIX=true          # avoid compaudit warnings for this setup
zstyle ':omz:update' mode disabled

# Keep zsh-syntax-highlighting last, as required by the plugin.
plugins=(git zsh-completions zsh-autosuggestions zsh-syntax-highlighting)

# Fish-like autosuggestion/syntax-highlighting setup.
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
ZSH_HIGHLIGHT_HIGHLIGHTERS=(main)

source "$ZSH/oh-my-zsh.sh"

# Environment (same as fish config).
export SHELL=/usr/bin/zsh
export EDITOR=nvim
export VISUAL=nvim
export PAGER=less

# User-local binaries (same paths fish adds).
typeset -U path
path=("$HOME/.local/bin" "$HOME/.opencode/bin" $path)
export PATH

# Pywal colors
if [[ -r "$HOME/.cache/wal/colors-zsh.sh" ]]; then
  source "$HOME/.cache/wal/colors-zsh.sh"
fi
# Also load wal terminal sequences for CLI/TUI tools when available.
# Re-emitted automatically when pywal rewrites the sequences file.
_pywal_seq_file="$HOME/.cache/wal/sequences"
_pywal_seq_stamp=""
_pywal_seq_reload() {
  local stamp=""
  if [[ -r "$_pywal_seq_file" ]]; then
    stamp="$(stat -c %y "$_pywal_seq_file" 2>/dev/null || echo 0)"
  fi
  [[ "$stamp" == "$_pywal_seq_stamp" ]] && return 0
  _pywal_seq_stamp="$stamp"
  # Subshell so zsh doesn't report the background job (no "[1] 12345 ... done").
  ( command cat "$_pywal_seq_file" 2>/dev/null & )
}
_pywal_seq_reload

# Custom prompt (Undesirable Child).
# At $HOME the prompt is "Undesirable Child ~>"; in any other directory
# it becomes "<dir> Undesirable Child ~>". Colors come from the pywal palette.
_azr_prompt() {
  local dir="" line="Undesirable Child ~> "
  if [[ "$PWD" != "$HOME" ]]; then
    dir="${dir}${PWD} "
  fi
  PROMPT="%F{${PYWAL_ACCENT:-#7397C7}}${dir}${line}%f%b"
}
_azr_prompt

# Keep zsh prompt colors dynamic: re-source the pywal file whenever
# generate-colors rewrites it (e.g. after choosing a new wallpaper in Sway).
_pywal_zsh_file="$HOME/.cache/wal/colors-zsh.sh"
_pywal_zsh_stamp=""
_pywal_zsh_reload() {
  [[ -r "$_pywal_zsh_file" ]] || return 0
  local stamp
  stamp="$(stat -c %y "$_pywal_zsh_file" 2>/dev/null || echo 0)"
  [[ "$stamp" == "$_pywal_zsh_stamp" ]] && return 0
  _pywal_zsh_stamp="$stamp"
  source "$_pywal_zsh_file"
  # Re-apply the custom prompt after pywal's own PROMPT assignment.
  _azr_prompt
}
typeset -ga precmd_functions
precmd_functions+=(_pywal_zsh_reload)
precmd_functions+=(_azr_prompt)
precmd_functions+=(_pywal_seq_reload)
# Repaint the prompt immediately when pywal-reload signals a palette change
# (otherwise it only refreshes at the next prompt).
TRAPUSR1() {
  _pywal_zsh_reload
  zle && zle reset-prompt
}
_azr_prompt
_pywal_zsh_reload

# Ctrl+Backspace deletes the previous word (foot/kitty send ^H; Alt+Backspace
# sends ESC ^H or ESC DEL). Plain Backspace stays ^? = backward-delete-char.
bindkey '^H' backward-kill-word
bindkey '^[^H' backward-kill-word
bindkey '^[^?' backward-kill-word

# Shift+Enter drops to the line below instead of running the command.
# Foot maps Shift+Return to the CSI-u sequence \e[13;2u (see foot.ini);
# Enter alone still sends \r = accept-line as usual.
_insert-newline() { LBUFFER+=$'\n' }
zle -N _insert-newline
bindkey '\e[13;2u' _insert-newline

# Sway pywal helpers -------------------------------------------------
# Force the new palette into running terminals/TUIs right now.
alias pyfetch='fastfetch --config ~/.config/fastfetch/config.jsonc'

# Force the new palette into running terminals/TUIs right now.
pywal-reload() {
  "$HOME/.config/sway/scripts/pywal-reload" "$@"
  _pywal_zsh_reload
}

# spotdl with an optional target directory ---------------------------
#   spotdl <query> [target-dir] [spotdl options...]
# A positional that looks like a path (/x, ./x, ../x, ~/x, x/, ., .., ~) is
# taken as the download directory instead of as part of the query, e.g.
#   spotdl "https://open.spotify.com/playlist/37i9dQZF1DX..." ~/Music/jazz
# → spotdl "https://..." --output "/home/behzat/Music/jazz/{artists} - {title}.{output-ext}"
# spotdl itself has no directory argument - without this wrapper a bare
# `spotdl URL DIR` dies with "argument operation: invalid choice: 'URL'".
# URLs and option values are never mistaken for a directory.
_spotdl_path_like() {
  [[ -n $1 && $1 != *://* ]] || return 1
  [[ $1 == /* || $1 == (.|..)/* || $1 == '~/'* || $1 == '~' || $1 == '.' || $1 == '..' || $1 == */ ]]
}

spotdl() {
  local -a args=( "$@" ) rest
  local slot dir="" a

  # An explicit --output means the user knows what they want: stay out of it.
  for a in "${args[@]}"; do
    [[ $a == --output || $a == --output=* ]] && { command spotdl "$@"; return $? }
  done

  # First path-shaped token wins. A token sitting right after an option is
  # that option's value, so it is never taken as the directory.
  rest=( "${args[@]}" )
  for (( slot = 1; slot <= ${#args}; slot++ )); do
    (( slot > 1 )) && [[ ${args[slot-1]} == -* ]] && continue
    _spotdl_path_like "${args[slot]}" || continue
    dir=${args[slot]}
    rest=( "${args[@]:0:$(( slot - 1 ))}" "${args[@]:$slot}" )   # drop that token
    break
  done

  # No directory given: plain spotdl.
  [[ -z $dir ]] && { command spotdl "$@"; return $? }

  # spotdl never expands ~ itself; a trailing slash would give // in the
  # template (a bare "/" stays as the root).
  dir=${dir/#\~/$HOME}
  [[ $dir == / ]] && dir="" || dir=${dir%/}

  command spotdl "${rest[@]}" --output "$dir/{artists} - {title}.{output-ext}"
}