# Whiteout prompt for bash. The installer adds one line to ~/.bashrc that loads this file in kitty only.
#
#   ╭─  ~/projects/whiteout   main +2 !1 ?3 ⇡1  ✘ 130  ⏱ 12s
#   ╰─❯
#
# One line of context, then the arrow:
#   user@host   only over ssh, or as root (you know who you are on your own machine)
#   folder      the last three folders of the path
#   git         branch, + staged, ! changed, ? new files, = conflicts, ⇡ to push, ⇣ to pull
#   ✘ 130       the exit code of the last command, only when it failed
#   ⏱ 12s       how long the last command took, only when it was 3 seconds or more
#   (venv)      the python virtual environment, when one is active
# The colors are the terminal's own palette numbers, so they follow white/black mode by themselves.
# The arrow turns red after a failed command. A few settings (put them before this file loads):
#   WHITEOUT_PROMPT_SLOW=1.5   seconds a command may take before its time is shown (default 3)
#   WHITEOUT_PROMPT_PLAIN=1    no icon glyphs (a terminal without a Nerd Font symbols fallback)
# To go back to your old prompt in one terminal:  unset PROMPT_COMMAND; PS1='\u@\h:\w\$ '

[[ $- == *i* ]] || return 0               # interactive shells only
[[ -n ${__WHITEOUT_PROMPT:-} ]] && return 0   # already loaded in this shell
__WHITEOUT_PROMPT=1

# --- the pieces -------------------------------------------------------------------------------------------------
__wo_c() { # palette-number [bold]  ->  __wo_out: a color the line editor knows takes no room
    printf -v __wo_out '\001\e[%s38;5;%sm\002' "${2:+1;}" "$1"
}
__wo_reset=$'\001\e[0m\002'

__wo_git() { # sets __wo_git_text (empty when this is not a git folder)
    __wo_git_text=
    local line head='' oid='' ahead=0 behind=0 staged=0 changed=0 new=0 conflict=0 out
    out=$(GIT_OPTIONAL_LOCKS=0 timeout 1 git status --porcelain=v2 --branch 2>/dev/null) || return 0
    while IFS= read -r line; do
        case $line in
            "# branch.head "*) head=${line#\# branch.head } ;;
            "# branch.oid "*) oid=${line#\# branch.oid } ;;
            "# branch.ab "*) read -r _ _ ahead behind <<< "$line"; ahead=${ahead#+}; behind=${behind#-} ;;
            "1 "* | "2 "*) [[ ${line:2:1} != . ]] && ((staged++)); [[ ${line:3:1} != . ]] && ((changed++)) ;;
            "u "*) ((conflict++)) ;;
            "? "*) ((new++)) ;;
        esac
    done <<< "$out"
    [[ $head == "(detached)" ]] && head="@${oid:0:7}"
    local icon=" "; [[ -n ${WHITEOUT_PROMPT_PLAIN:-} ]] && icon=''
    local t="$icon$head" dirty=$((staged + changed + new + conflict))
    ((staged))   && t+=" +$staged"
    ((changed))  && t+=" !$changed"
    ((new))      && t+=" ?$new"
    ((conflict)) && t+=" =$conflict"
    [[ $ahead  != 0 ]] && t+=" ⇡$ahead"
    [[ $behind != 0 ]] && t+=" ⇣$behind"
    if ((dirty)); then __wo_c "$__wo_warn"; else __wo_c "$__wo_gitc"; fi
    __wo_git_text="  $__wo_out$t$__wo_reset"
}

__wo_time() { # seconds -> 4s, 2m 05s, 1h 03m
    local s=$1
    if ((s >= 3600)); then printf -v __wo_out '%dh %02dm' $((s / 3600)) $((s % 3600 / 60))
    elif ((s >= 60)); then printf -v __wo_out '%dm %02ds' $((s / 60)) $((s % 60))
    else printf -v __wo_out '%ds' "$s"; fi
}

__wo_debug() { # runs before every command: remember when the last one started
    [[ $BASH_COMMAND == __wo_* ]] || __wo_t0=$EPOCHREALTIME
}

__wo_prompt() {
    local status=$?
    # colors: palette numbers. white mode: blue folder; black mode: neon green folder.
    local mode=black f="${XDG_STATE_HOME:-$HOME/.local/state}/whiteout/current"
    [[ -r $f ]] && read -r mode < "$f"
    if [[ $mode == white ]]; then __wo_dirc=4 __wo_gitc=5 __wo_arrow=4; else __wo_dirc=2 __wo_gitc=6 __wo_arrow=2; fi
    __wo_ok=2 __wo_warn=3 __wo_err=1 __wo_mute=8

    # how long the last command took (only if a command was run since the last prompt)
    local took='' slow=${WHITEOUT_PROMPT_SLOW:-3} slow_ms frac
    frac=0; [[ $slow == *.* ]] && frac=${slow#*.}
    frac=${frac}000; slow_ms=$((10#${slow%%.*} * 1000 + 10#${frac:0:3}))
    if [[ -n ${__wo_t0:-} && $HISTCMD != "${__wo_hist:-}" ]]; then
        local ms=$(( (${EPOCHREALTIME/./} - ${__wo_t0/./}) / 1000 ))
        if ((ms >= slow_ms)); then __wo_time $((ms / 1000)); took=$__wo_out; fi
    fi
    __wo_hist=$HISTCMD
    __wo_t0=

    # the folder: ~ for home, the last three folders when it is deep
    local d=$PWD
    [[ $d == "$HOME" || $d == "$HOME"/* ]] && d="~${d#"$HOME"}"
    local -a parts; IFS=/ read -ra parts <<< "$d"
    if ((${#parts[@]} > 4)); then d="…/${parts[-3]}/${parts[-2]}/${parts[-1]}"; fi
    local folder=" "; [[ -n ${WHITEOUT_PROMPT_PLAIN:-} ]] && folder=''

    __wo_c "$__wo_mute"; local frame="$__wo_out"
    local l1="$frame╭─$__wo_reset"

    # who and where, only when it matters
    if [[ -n ${SSH_CONNECTION:-} || $EUID == 0 ]]; then
        if ((EUID == 0)); then __wo_c "$__wo_err" bold; else __wo_c "$__wo_warn" bold; fi
        l1+=" $__wo_out${USER:-$(id -un)}@${HOSTNAME%%.*}$__wo_reset"
    fi
    __wo_c "$__wo_dirc" bold; l1+=" $__wo_out$folder$d$__wo_reset"
    __wo_git; l1+=$__wo_git_text
    if [[ -n ${VIRTUAL_ENV:-} ]]; then __wo_c "$__wo_gitc"; l1+="  $__wo_out(${VIRTUAL_ENV##*/})$__wo_reset"; fi
    if ((status != 0)); then __wo_c "$__wo_err" bold; l1+="  $__wo_out✘ $status$__wo_reset"; fi
    if [[ -n $took ]]; then __wo_c "$__wo_mute"; l1+="  $__wo_out⏱ $took$__wo_reset"; fi

    if ((status != 0)); then __wo_c "$__wo_err" bold; else __wo_c "$__wo_arrow" bold; fi
    __wo_l1=$l1
    __wo_l2="$frame╰─$__wo_reset$__wo_out❯$__wo_reset "
}

# PS1 only names two variables: whatever is in a folder or branch name is never run or interpreted as prompt codes.
PS1='${__wo_l1}\n${__wo_l2}'
PS2=$'\001\e[38;5;8m\002 ┆ \001\e[0m\002'
# shellcheck disable=SC2034
VIRTUAL_ENV_DISABLE_PROMPT=1            # the name of a Python environment is already in the line above, so not a second time
# Our update goes first, so kitty's own prompt hooks (marks, title) can wrap the finished prompt.
if [[ $(declare -p PROMPT_COMMAND 2>/dev/null) == "declare -a"* ]]; then
    PROMPT_COMMAND=(__wo_prompt "${PROMPT_COMMAND[@]}")
else
    # shellcheck disable=SC2178,SC2128
    PROMPT_COMMAND="__wo_prompt${PROMPT_COMMAND:+;$PROMPT_COMMAND}"
fi
# The start time of each command. Left alone when you already use a DEBUG trap of your own.
if [[ -z $(trap -p DEBUG) ]]; then trap '__wo_debug' DEBUG; fi
