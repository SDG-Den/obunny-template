# Auto update

The Auto update page is enabled by default. It uses the upstream NixOS
`system.autoUpgrade` service with `operation = "switch"`, `upgrade = false`,
the installed flake path, and the generated `ojuny.systemHost` attribute. The
daily timer is removed so updates run on boot only.

A small fetch condition helper runs before the upstream rebuild. It runs git as
the primary parent account, fetches the configured remote and branch, updates
the checkout as a mirror of that branch, and exits 1 to skip the rebuild when
the commit is unchanged or the fetch fails. The fetch is attempted up to eight
times with five second delays so a boot where the Wi-Fi connection comes up
after NetworkManager still updates. The installed flake directory is added to
the system `safe.directory` list so the root `nix build` can read the
parent-owned git repository. During an update the helper sends staged progress
messages to Plymouth: checking, downloaded, building and finishing. Exit 0
continues to the upstream `nixos-rebuild switch` command.
Fetch failures and failed rebuilds do not stop the boot from reaching the
display manager; a failed rebuild leaves the previous generation running.

The parent account owns the checkout and its git configuration. Uncommitted
edits on the device are discarded by the mirror update. The lockfile is
authoritative because `upgrade = false`. Kernel and initrd changes become the
boot default and take effect on the next reboot.
