#!/bin/sh
# Sourced by runit stage 3 before the standard shutdown scripts.
case " $(cat /proc/cmdline) " in
    *" quiet "*) ;;
    *) return 0 ;;
esac

if [ -t 1 ]; then
    printf '\033[2J\033[H\033[?25l'
fi

# Keep routine shutdown messages in the kernel log while keeping warnings
# and errors visible on the console.
msg() {
    if [ -w /dev/kmsg ]; then
        printf '<6>conchy-shutdown: %s\n' "$*" >/dev/kmsg 2>/dev/null || :
    fi
}

msg_ok() { :; }

msg_warn() {
    if [ -t 1 ]; then
        printf '\033[?25h'
    fi
    printf '\033[1m\033[33mWARNING: %s\033[m\n' "$*"
}

msg_error() {
    if [ -t 1 ]; then
        printf '\033[?25h'
    fi
    printf '\033[1m\033[31mERROR: %s\033[m\n' "$*"
}

sv() {
    out=$(command sv "$@" 2>&1)
    rc=$?
    if [ "$rc" -ne 0 ]; then
        if [ -t 2 ]; then
            printf '\033[?25h' >&2
        fi
        printf '%s\n' "$out" | grep -v '^ok: ' >&2
    fi
    return "$rc"
}

seedrng() {
    out=$(command seedrng "$@" 2>&1)
    rc=$?
    if [ "$rc" -ne 0 ]; then
        if [ -t 2 ]; then
            printf '\033[?25h' >&2
        fi
        printf '%s\n' "$out" >&2
    fi
    return "$rc"
}
