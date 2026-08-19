# Alias to avoid making mistakes:
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# QOL
export HISTCONTROL=ignoreboth:erasedups # No duplicate lines in history
export HISTSIZE=10000                   # Large memory history
export HISTFILESIZE=20000               # Large file history
shopt -s histappend                     # Append history, don't overwrite
shopt -s cdspell                        # Auto-correct minor cd typos
shopt -s autocd                         # Typing a directory name enters it
shopt -s checkwinsize                   # Update lines/columns after every command

alias path='echo -e ${PATH//:/\\n}'
alias grep='grep --color=auto'
alias bat=batcat
alias dir='dir --color=auto'

alias ls=lsd
alias l='ls -lA'
alias la='ls -A'
alias lt='ls -A --tree'

#alias -='cd -'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias .....='cd ../../../..'
alias ......='cd ../../../../..'
alias 1='cd -1'
alias 2='cd -2'
alias 3='cd -3'
alias 4='cd -4'
alias 5='cd -5'
alias 6='cd -6'
alias 7='cd -7'
alias 8='cd -8'
alias 9='cd -9'
alias _='sudo '
alias c=clear
alias egrep='grep -E'
alias fgrep='grep -F'
alias psfind='ps aux | grep -v grep | grep'

alias jctl='journalctl -p 3 -xb'
alias md='mkdir -p'
alias rd=rmdir
alias rip='expac --timefmt='\''%Y-%m-%d %T'\'' '\''%l\t%n %v'\'' | sort | tail -200 | nl'
alias update='apt update && apt upgrade'

alias editconf='vim /usr/local/etc/xray/config.json'
alias xraylog='tail -f /var/log/xray/access.log'

# ==========================================
# ФУНКЦИЯ ДЛЯ ОТОБРАЖЕНИЯ GIT В PROMPT
# ==========================================
parse_git_branch() {
    git branch 2> /dev/null | sed -e '/^[^*]/d' -e 's/* \(.*\)/ (\1)/'
}

# ==========================================
# НАСТРОЙКА СТРОКИ ПРИГЛАШЕНИЯ (PS1)
# ==========================================

# Цветовые коды (нежирные)
COLOR_USER="\[\033[01;32m\]"      # Зеленый для пользователя
COLOR_HOST="\[\033[01;36m\]"      # Циановый для хоста
COLOR_DIR="\[\033[01;34m\]"       # Синий для директории
COLOR_GIT="\[\033[01;33m\]"       # Желтый для Git ветки
COLOR_RESET="\[\033[00m\]"        # Сброс цвета

# Проверка на root (если root, то имя пользователя будет красным)
if [ "$EUID" -ne 0 ]; then
    USER_STYLE="${COLOR_USER}\u"
else
    USER_STYLE="\[\033[01;31m\]\u"
fi

# Сборка финальной строки приглашения: [время] пользователь@хост:директория (ветка_git) $
PS1="[\[\033[00;37m\]\t] ${USER_STYLE}${COLOR_RESET}@${COLOR_HOST}\h${COLOR_RESET}:${COLOR_DIR}\w${COLOR_GIT}\$(parse_git_branch)${COLOR_RESET}\$ "

# Create a directory and move into it immediately
mdcd() {
    mkdir -p "$1" && cd "$1"
}

SNItest() {
    [ -f "$1" ] || { echo "Укажи путь к файлу со списком доменов" >&2; return 1; }

    while IFS= read -r url || [ -n "$url" ]; do
        case "$url" in ''|\#*) continue ;; esac

        printf '%-28s ' "$url"
        curl -sI --tlsv1.3 --tls-max 1.3 --http2 -o /dev/null \
             -w 'HTTP/%{http_version}  %{response_code}  %{time_connect}s\n' \
             "$url" 2>/dev/null || echo "FAIL"
    done < "$1"
}
