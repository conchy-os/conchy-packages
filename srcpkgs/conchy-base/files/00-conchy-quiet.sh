#!/bin/sh
# Sourced by runit stage 1 before the standard core services.
case " $(cat /proc/cmdline) " in
    *" quiet "*) ;;
    *) return 0 ;;
esac

if [ -t 1 ]; then
    # Keep the console clean and hide the cursor so no boot banner flashes
    # during VT handoff between greetd and the user session.
    printf '\033[2J\033[H\033[?25l'
fi

# Keep routine stage 1 messages in the kernel log. Runit's error, warning
# and emergency-shell helpers remain available on the console.
msg() {
    if [ -w /dev/kmsg ]; then
        printf '<6>conchy-boot: %s\n' "$*" >/dev/kmsg 2>/dev/null || :
    fi
}

msg_ok() { :; }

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
