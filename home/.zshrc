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
# Suggestions must read as "not typed yet": clearly visible, but a full step
# below real input so ghost text and accepted text never look alike.
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#6B7688'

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

# --- zsh-syntax-highlighting colors ---------------------------------------
# Reads the live PYWAL_* exports that generate-colors rewrites, so a wallpaper
# change restyles the command line too (re-applied from _pywal_zsh_reload).
# Without these, external commands, aliases and builtins get no style at all
# and the whole line renders in one flat color.
_azr_hl_styles() {
  (( ${+ZSH_HIGHLIGHT_STYLES} )) || return 0

  local red="${PYWAL_COLOR1:-#FF4747}"     green="${PYWAL_COLOR2:-#47FF94}"
  local yellow="${PYWAL_COLOR3:-#FFE047}"  blue="${PYWAL_COLOR4:-#4794FF}"
  local magenta="${PYWAL_COLOR5:-#FF47FF}" cyan="${PYWAL_COLOR6:-#47F0FF}"
  local fg="${PYWAL_FG:-#b4b8c1}"          muted="${PYWAL_MUTED:-#8B949E}"

  # What is about to run.
  ZSH_HIGHLIGHT_STYLES[default]="fg=$fg"
  ZSH_HIGHLIGHT_STYLES[arg0]="fg=$green,bold"
  ZSH_HIGHLIGHT_STYLES[command]="fg=$green,bold"
  ZSH_HIGHLIGHT_STYLES[hashed-command]="fg=$green"
  ZSH_HIGHLIGHT_STYLES[builtin]="fg=$green"
  ZSH_HIGHLIGHT_STYLES[function]="fg=$green,underline"
  ZSH_HIGHLIGHT_STYLES[alias]="fg=$cyan,bold"
  ZSH_HIGHLIGHT_STYLES[global-alias]="fg=$cyan"
  ZSH_HIGHLIGHT_STYLES[suffix-alias]="fg=$cyan,underline"
  ZSH_HIGHLIGHT_STYLES[precommand]="fg=$green,underline"
  ZSH_HIGHLIGHT_STYLES[autodirectory]="fg=$green,underline"
  ZSH_HIGHLIGHT_STYLES[reserved-word]="fg=$magenta,bold"
  ZSH_HIGHLIGHT_STYLES[unknown-token]="fg=$red,bold"

  # Structure of the line.
  ZSH_HIGHLIGHT_STYLES[commandseparator]="fg=$magenta,bold"
  ZSH_HIGHLIGHT_STYLES[redirection]="fg=$yellow,bold"
  ZSH_HIGHLIGHT_STYLES[globbing]="fg=$magenta"
  ZSH_HIGHLIGHT_STYLES[history-expansion]="fg=$magenta,bold"
  ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]="fg=$magenta,bold"
  ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]="fg=$magenta,bold"
  ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]="fg=$magenta,bold"
  ZSH_HIGHLIGHT_STYLES[single-hyphen-option]="fg=$blue"
  ZSH_HIGHLIGHT_STYLES[double-hyphen-option]="fg=$blue"

  # Arguments.
  ZSH_HIGHLIGHT_STYLES[path]="fg=$blue,underline"
  ZSH_HIGHLIGHT_STYLES[path_pathseparator]="fg=$blue"
  ZSH_HIGHLIGHT_STYLES[path_prefix_pathseparator]="fg=$blue"
  ZSH_HIGHLIGHT_STYLES[single-quoted-argument]="fg=$yellow"
  ZSH_HIGHLIGHT_STYLES[double-quoted-argument]="fg=$yellow"
  ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]="fg=$yellow"
  ZSH_HIGHLIGHT_STYLES[dollar-double-quoted-argument]="fg=$cyan"
  ZSH_HIGHLIGHT_STYLES[back-double-quoted-argument]="fg=$cyan"
  ZSH_HIGHLIGHT_STYLES[back-dollar-quoted-argument]="fg=$cyan"
  ZSH_HIGHLIGHT_STYLES[rc-quote]="fg=$cyan"
  ZSH_HIGHLIGHT_STYLES[assign]="fg=$fg"
  ZSH_HIGHLIGHT_STYLES[comment]="fg=$muted,italic"
  ZSH_HIGHLIGHT_STYLES[command-substitution]="fg=$fg"
  ZSH_HIGHLIGHT_STYLES[process-substitution]="fg=$fg"
  ZSH_HIGHLIGHT_STYLES[back-quoted-argument]="fg=$fg"
  ZSH_HIGHLIGHT_STYLES[named-fd]="fg=$fg"
  ZSH_HIGHLIGHT_STYLES[numeric-fd]="fg=$fg"
}
_azr_hl_styles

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
  # Re-apply the custom prompt after pywal's own PROMPT assignment, and
  # restyle syntax highlighting against the new palette.
  _azr_prompt
  _azr_hl_styles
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

# ls -> eza ------------------------------------------------------------
# eza keeps ls's semantics (no hidden files unless -a) and picks up the
# pywal palette like every other TUI. --icons=always is what stops it
# reading as plain ls (v0.23.5 made --icons take an explicit value, so a
# bare --icons swallows the path argument). Maple Mono NF is a Nerd Font,
# so the glyphs render. `command ls` still reaches /usr/bin/ls.
alias ls='eza --icons=always'

# cat -> bat -----------------------------------------------------------
# --paging=never is the point: bat's syntax highlighting without it taking
# over the screen. Piped output stays raw (bat drops line numbers, grid and
# colour when stdout is not a tty), and `cat > file` still works because
# stdout is redirected there, so bat reads stdin instead of querying the
# terminal. `command cat` reaches /usr/bin/cat.
alias cat='bat --paging=never'

# Sway pywal helpers -------------------------------------------------
# Force the new palette into running terminals/TUIs right now.
alias pyfetch='fastfetch --config ~/.config/fastfetch/config.jsonc'

# Force the new palette into running terminals/TUIs right now.
pywal-reload() {
  "$HOME/.config/sway/scripts/pywal-reload" "$@"
  _pywal_zsh_reload
}
