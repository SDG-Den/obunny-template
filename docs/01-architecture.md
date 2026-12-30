# 01 - Architecture

The repository uses the same dendritic layout as the other Ojuny templates.

```text
obunny-template/
  flake.nix                 flake-parts and import-tree entrypoint
  flake.lock
  modules/
    01-users/               parent and child accounts, common settings
    02-core/                display, input, git, Nix, management, audio, timelock
    03-desktop/             styling, screensaver, app drawer, admin desktop
    04-apps/                applications, terminal sandbox, office, Flatpak,
                            educational bundles, web apps, browser policy
    05-system/              generated hardware and host, system pages, auto update
    backend/                option declarations and derived wiring
    flake/                  flake outputs, packages, apps and checks
    patches/                patch engine, no pre-included patch modules
  packages/                 helper package definitions
  scripts/                  setup, generators, template checks
  templates/                settings GUI scaffolds
  tests/                    static and behaviour checks
  docs/                     design and contract documents
```

Each page file has a `@menu` header and its annotated assignments live in a
plain attribute set. Backend modules declare options and own the gated logic
behind `lib.mkIf`. Option annotations are never placed inside `lib.mkMerge`,
lists, `map`, `forEach` or `lib.optionalAttrs`.

Category folders are numbered and page files are numbered within them. The GUI
orders pages by the `@menu` `category`, `order` and `displayname`.

Template-local options live under `ojuny.*`. The desktop layer options live
under `desktop.obunny.*` and come from `obunny-desktop`.
