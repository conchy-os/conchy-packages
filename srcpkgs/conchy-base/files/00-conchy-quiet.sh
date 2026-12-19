#!/bin/sh
# Sourced by runit stage 1 before the standard core services.
case " $(cat /proc/cmdline) " in
    *" quiet "*) ;;
    *) return 0 ;;
esac

if [ -t 1 ]; then
    (
        set -- $(stty size </dev/console 2>/dev/null)
        rows=${1:-24}
        cols=${2:-80}
        case "$rows:$cols" in
            *[!0-9:]*) rows=24; cols=80 ;;
        esac
        [ "$rows" -gt 0 ] || rows=24
        [ "$cols" -ge 28 ] || cols=80
        printf '\033[2J\033[H\033[%d;%dH\033[1;36mConchy OS\033[0m\n' \
            "$((rows / 2))" "$(((cols - 9) / 2 + 1))"
        printf '\033[%d;%dHStarting system...\n' \
            "$((rows / 2 + 2))" "$(((cols - 18) / 2 + 1))"
    )
fi

# Keep routine stage 1 messages in the kernel log. Runit's error, warning
# and emergency-shell helpers remain available on the console.
msg() {
    if [ -w /dev/kmsg ]; then
        printf '<6>conchy-boot: %s\n' "$*" >/dev/kmsg 2>/dev/null || :
    fi
}

msg_ok() { :; }
