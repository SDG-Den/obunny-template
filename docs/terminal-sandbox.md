# Terminal sandbox

The Terminal sandbox page does not expose a host terminal. When enabled it runs
a rootless Podman OCI container as the child account with a dedicated per
distribution home directory. The container has no host `/nix` mount, no host
home mount, no host sockets, no host binaries and all capabilities dropped.

The parent selects Debian, Ubuntu, Fedora or Arch. The desktop entry launches
`foot` with a fixed `podman exec` command into the container, so the child can
use a terminal inside the selected distribution without a host shell entry.
The container is declared through `virtualisation.oci-containers` and starts
automatically through the Podman user service.
