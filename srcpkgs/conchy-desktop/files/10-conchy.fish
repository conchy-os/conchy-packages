# System-wide Fish integration for Conchy OS.
# Ensures both existing users and live sessions pick up Conchy terminal defaults.
if test -r /usr/share/conchy/defaults/fish/config.fish
    source /usr/share/conchy/defaults/fish/config.fish
end
