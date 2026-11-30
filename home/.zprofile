# Homebrew on PATH. The script installer asks to add this line; keeping it
# here means it survives install.sh replacing ~/.zprofile with this file.
[ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"

[ -d "$HOME/develop/flutter/bin" ] && export PATH="$HOME/develop/flutter/bin:$PATH"

# Added by `rbenv init` on Thu 25 Dec 2025 22:06:25 AEST
command -v rbenv >/dev/null && eval "$(rbenv init - --no-rehash zsh)"

# Machine-local login settings (work PATH, tool setup). Not in git.
[ -f "$HOME/.zprofile.local" ] && source "$HOME/.zprofile.local"
