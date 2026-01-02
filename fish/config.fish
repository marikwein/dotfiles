if status is-interactive
    # Commands to run in interactive sessions can go here
end
if not set -q DISPLAY; and test "$XDG_VTNR" = 1
    exec Hyprland
end

