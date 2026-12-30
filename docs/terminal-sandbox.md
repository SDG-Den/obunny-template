# Terminal sandbox

The Terminal sandbox page does not expose a host terminal. When enabled it adds
`obunny-terminal`, a desktop entry that runs a distrobox container with the
selected distribution. The parent selects Debian, Ubuntu, Fedora or Arch.

The wrapper creates the named rootless container on first use and enters it
with `distrobox enter`. The generated desktop entry is added to the Obunny app
drawer allowlist and the host shell is never placed in the child session. The
session wrapper itself contains no terminal application.
