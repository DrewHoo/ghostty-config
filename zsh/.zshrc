# Find Homebrew even if this Mac's login shell hasn't added it to PATH.
if (( ! $+commands[brew] )); then
	if [[ -x /opt/homebrew/bin/brew ]]; then
		eval "$(/opt/homebrew/bin/brew shellenv)"
	elif [[ -x /usr/local/bin/brew ]]; then
		eval "$(/usr/local/bin/brew shellenv)"
	fi
fi

export PATH="$HOME/bin:/usr/local/bin:/usr/local/go/bin:$PATH"
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
ZSH_THEME="robbyrussell"
plugins=(git)
if (( $+commands[direnv] )); then
	plugins+=(direnv)
fi
source "$ZSH/oh-my-zsh.sh"

alias pip="pip3"
alias python="python3"
export PIPENV_VENV_IN_PROJECT=1

if (( $+commands[fnm] )); then
	eval "$(fnm env --use-on-cd)"
fi

export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
case ":$PATH:" in
	*":$PNPM_HOME:"*) ;;
	*) export PATH="$PNPM_HOME:$PATH" ;;
esac
export PATH="$HOME/.local/bin:$PATH"

# Move a branch from another worktree to this one.
grab() {
	if [[ -z "$1" ]]; then
		echo "usage: grab <branch>" >&2
		return 1
	fi
	local branch=$1
	local here wt
	here=$(git rev-parse --show-toplevel) || return 1
	local -a holders
	holders=(${(f)"$(git worktree list --porcelain |
		awk -v b="$branch" '/^worktree /{w=substr($0,10)} $0=="branch refs/heads/"b{print w}')"})
	for wt in $holders; do
		[[ "$wt" == "$here" ]] && continue
		echo "grab: releasing $branch from $wt" >&2
		git -C "$wt" switch --detach || return 1
	done
	git switch "$branch"
}
