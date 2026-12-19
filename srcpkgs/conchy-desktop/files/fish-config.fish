# Conchy OS default Fish shell configuration
# Installed to /usr/share/conchy/defaults/fish/config.fish and /etc/skel/.config/fish/config.fish,
# and sourced system-wide via /etc/fish/conf.d/10-conchy.fish so existing and live users
# receive the same defaults. Guarded so it only executes once per shell instance.

if set -q __conchy_fish_initialized
    return
end
set -g __conchy_fish_initialized 1

# Keep startup clean for conchy-fetch.
set -g fish_greeting

# Ensure user local and agent tool binaries are on PATH.
fish_add_path -m "$HOME/.local/bin" "$HOME/.opencode/bin"

# Default CLI editor.
set -gx EDITOR nano
set -gx VISUAL nano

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

    # Read a boolean property from ~/.config/conchy/terminal.kdl (or system default).
    function __conchy_terminal_kdl_bool --argument-names key default_val
        set -l cfg_dir "$HOME/.config"
        if set -q XDG_CONFIG_HOME; and test -n "$XDG_CONFIG_HOME"
            set cfg_dir "$XDG_CONFIG_HOME"
        end
        set -l cfg_file "$cfg_dir/conchy/terminal.kdl"
        if not test -f "$cfg_file"
            set cfg_file "/usr/share/conchy/defaults/terminal.kdl"
        end
        if not test -f "$cfg_file"
            echo $default_val
            return
        end

        set -l val $default_val
        while read -l raw_line
            set -l line (string replace -r '//.*$' '' -- "$raw_line" | string trim)
            if string match -rq "^$key\\s+(true|false)(\\s|\$)" -- "$line"
                set -l m (string match -r "^$key\\s+(true|false)" -- "$line")
                set val $m[2]
            end
        end < "$cfg_file"
        echo $val
    end

    # Auto-launch herdr on top-level local interactive terminals when enabled.
    set -l auto_herdr (__conchy_terminal_kdl_bool auto-herdr true)
    if test "$auto_herdr" = "true"
        and not set -q HERDR_ENV
        and not set -q SSH_CONNECTION
        and not set -q TMUX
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
        conchy-fetch
    end
end
