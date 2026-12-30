# Auto update

The Auto update page is enabled by default. On boot a oneshot service runs
before the display manager. It fetches the configured remote and branch,
fast-forwards the installed flake checkout, and runs
`nixos-rebuild switch --flake <repo>#<host>`.

Every failure path exits successfully after writing a log line, so a network
failure, a non-fast-forward checkout or a rebuild failure never blocks boot.
The service timeout bounds a slow update attempt. The parent can edit the
configuration on their own machine, push it to the git host, and have the child
device apply it on the next boot.
