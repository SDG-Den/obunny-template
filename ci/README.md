# CI targets

`ci/build` packages the generator helpers. `ci/checks` runs the static template
check. `ci/vmTests` is the placement point for the heavy behaviour tests. The
product flake declares `x86_64-linux` and `aarch64-linux`; these targets are
evaluation and check entrypoints for each system.
