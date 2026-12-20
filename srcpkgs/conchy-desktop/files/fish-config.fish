# Conchy OS default Fish shell configuration
# Installed to /usr/share/conchy/defaults/fish/config.fish and sourced system-wide
# via /etc/fish/conf.d/10-conchy.fish before ~/.config/fish/config.fish so user
# overrides always take precedence. Guarded so it only executes once per shell.

if set -q __conchy_fish_initialized
    return
end
set -g __conchy_fish_initialized 1

# Keep startup clean for conchy-fetch.
set -g fish_greeting

# Ensure user local and agent tool binaries are on PATH (even if created later in the session).
for p in "$HOME/.antigravity/bin" "$HOME/.opencode/bin" "$HOME/.local/bin"
    if not contains -- "$p" $PATH
        set -gx PATH "$p" $PATH
    end
end

# Default CLI editor (only when unset or empty).
if not set -q EDITOR; or test -z "$EDITOR"
    set -gx EDITOR nano
end
if not set -q VISUAL; or test -z "$VISUAL"
    set -gx VISUAL nano
end

if status is-interactive
    alias cls='clear'
    alias lg='lazygit'
    alias lzd='lazydocker'

    if command -q starship
        starship init fish | source
    end

    if command -q zoxide
        zoxide init fish | source
    end

    # Read a boolean property across all terminal.kdl layers in ascending precedence:
    #   1. /usr/share/conchy/defaults/terminal.kdl
    #   2. /etc/conchy/terminal.kdl
    #   3. $XDG_CONFIG_HOME/conchy/terminal.kdl (default ~/.config/conchy/terminal.kdl)
    function __conchy_terminal_kdl_bool --argument-names key default_val
        set -l cfg_dir "$HOME/.config"
        if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
            set cfg_dir "$XDG_CONFIG_HOME"
        end
        set -l layers \
            "/usr/share/conchy/defaults/terminal.kdl" \
            "/etc/conchy/terminal.kdl" \
            "$cfg_dir/conchy/terminal.kdl"

        set -l val $default_val
        for cfg_file in $layers
            if not test -r "$cfg_file"
                continue
            end
            while read -l raw_line
                set -l line (string replace -r '//.*$' '' -- "$raw_line" | string trim)
                if string match -rq "^$key\\s+(true|false)\\s*;?(\\s|\$)" -- "$line"
                    set -l m (string match -r "^$key\\s+(true|false)" -- "$line")
                    set val $m[2]
                end
            end < "$cfg_file"
        end
        echo $val
    end

    # Only auto-play the greeting in a large terminal covering the workspace.
    # Leave an explicit invocation of conchy-fetch available at any size.
    function __conchy_room_for_fetch
        test "$COLUMNS" -ge 110; and test "$LINES" -ge 28; or return 1
        if set -q CONCHY_SOCKET; and command -q conchy-wm; and command -q jq
            begin
                conchy-wm msg -j focused-output 2>/dev/null
                conchy-wm msg -j focused-window 2>/dev/null
            end | jq -es '
                .[0].logical as $screen | .[1] as $win |
                ($screen.width > 0 and $screen.height > 0 and
                 $win.is_floating == false and
                 $win.layout.window_size[0] >= 0.9 * $screen.width and
                 $win.layout.window_size[1] >= 0.85 * $screen.height)
            ' >/dev/null 2>&1
            return $status
        end
        return 0
    end

    # Defer auto-herdr and conchy-fetch to the first fish_prompt event so that
    # ~/.config/fish/config.fish (e.g. CONCHY_NO_HERDR, PATH, EDITOR) executes first.
    function __conchy_startup --on-event fish_prompt
        functions -e __conchy_startup

        # Auto-launch herdr on top-level graphical interactive terminals when enabled.
        # Never hijack raw Linux TTYs, serial consoles, SSH sessions, or IDE terminals.
        set -l auto_herdr (__conchy_terminal_kdl_bool auto-herdr true)
        set -l has_gui 0
        if set -q WAYLAND_DISPLAY; and test -n "$WAYLAND_DISPLAY"
            set has_gui 1
        else if set -q DISPLAY; and test -n "$DISPLAY"
            set has_gui 1
        end
        if test "$auto_herdr" = "true"
            and test "$has_gui" = "1"
            and test "$TERM" != "linux"
            and test "$TERM" != "dumb"
            and not set -q HERDR_ENV
            and not set -q SSH_CONNECTION
            and not set -q TMUX
            and not set -q ZELLIJ
            and not set -q ZED_TERM
            and not set -q VSCODE_INJECTION
            and not set -q CONCHY_NO_HERDR
            and isatty stdin
            and isatty stdout
            and command -q herdr
            exec herdr
        end

        # Inside herdr panes (or when auto-herdr is disabled / over SSH), show conchy-fetch once.
        if not set -q __conchy_fetch_shown
            and isatty stdout
            and command -q conchy-fetch
            set -g __conchy_fetch_shown 1
            if __conchy_room_for_fetch
                conchy-fetch
            else
                conchy-fetch --no-logo
            end
        end
    end
end
