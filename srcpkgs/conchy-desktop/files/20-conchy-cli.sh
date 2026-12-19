# Conchy OS CLI defaults for POSIX/bash login and interactive shells.

: "${EDITOR:=nano}"
: "${VISUAL:=nano}"
export EDITOR VISUAL

if [ -n "${HOME:-}" ]; then
	case ":${PATH}:" in
		*":${HOME}/.antigravity/bin:"*) ;;
		*) PATH="${HOME}/.antigravity/bin:${PATH}" ;;
	esac
	case ":${PATH}:" in
		*":${HOME}/.opencode/bin:"*) ;;
		*) PATH="${HOME}/.opencode/bin:${PATH}" ;;
	esac
	case ":${PATH}:" in
		*":${HOME}/.local/bin:"*) ;;
		*) PATH="${HOME}/.local/bin:${PATH}" ;;
	esac
	export PATH
fi

case "$-" in
	*i*)
		alias cls='clear'
		alias lg='lazygit'
		alias lzd='lazydocker'
		;;
esac
