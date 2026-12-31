{ inputs, self, ... }:
{
  perSystem = { pkgs, ... }: {
    checks.template =
      let
        checkSrc = pkgs.runCommand "obunny-check-src" { } ''
          mkdir -p $out
          cp ${../../scripts/check-template.py} $out/check-template.py
          cp ${../../scripts/flake_structure.py} $out/flake_structure.py
        '';
      in
      pkgs.runCommand "check-template-static"
        {
          nativeBuildInputs = [ pkgs.python3 ];
        }
        ''
          python3 ${checkSrc}/check-template.py --root ${../..} --static
          touch $out
        '';

    checks.module-tree-current =
      pkgs.runCommand "check-module-tree"
        {
          nativeBuildInputs = [ pkgs.diffutils ];
        }
        ''
          cp -r ${../..} work
          chmod -R u+w work
          cd work
          sh scripts/gen-module-tree.sh
          diff -u ${../..}/docs/module-tree.md docs/module-tree.md
          touch $out
        '';

    checks.patch-shape =
      let
        source = pkgs.lib.cleanSource ../..;
      in
      pkgs.runCommand "check-patch-shape"
        {
          nativeBuildInputs = [ pkgs.python3 ];
        }
        ''
          python3 ${source}/tests/check-patch-shape.py --root ${source} --registry ${inputs.ojuny-patches}
          touch $out
        '';

    checks.obunny-core =
      let
        host = self.nixosConfigurations.ojuny.config;
        assertions = [
          {
            check = host.desktop.obunny.enable;
            message = "obunny-desktop is not enabled";
          }
          {
            check = host.services.nix-connect.enable;
            message = "nix-connect is not enabled by default";
          }
          {
            check = host.services.nix-connect.gui.enable;
            message = "nix-connect GUI must be enabled by default for the parent account";
          }
          {
            check = builtins.elem "parent-nix-connect" host.ojuny.obunny.drawer.allow;
            message = "nix-connect GUI must be allowed in the drawer";
          }
          {
            check = builtins.any (
              app: app.desktop == "org.ojuny.NixConnect.desktop" && app.users == [ host.ojuny.primaryUser ]
            ) host.desktop.obunny.apps;
            message = "nix-connect GUI must be restricted to the parent account";
          }
          {
            check = !host.services.nix-web-gui.enable;
            message = "nix-web-gui must be disabled by default";
          }
          {
            check = host.services.nix-settings-gui.enable;
            message = "nix-settings-gui must be enabled by default for the parent account";
          }
          {
            check = !host.ojuny.obunny.adminDesktop.enable;
            message = "admin desktop XFCE session must be disabled by default";
          }
          {
            check = host.ojuny.obunny.browser.default == "chromium";
            message = "chromium must be the default child browser";
          }
          {
            check = !host.ojuny.obunny.drawer.apps.browser;
            message = "browser must be hidden from the drawer by default";
          }
          {
            check = host.services.nix-cache-discovery.enable;
            message = "LAN cache must be enabled by default";
          }
          {
            check = host.services.nix-cache-discovery.receive-only;
            message = "LAN cache must be in download-only mode by default";
          }
          {
            check = host.services.nix-cache-discovery.port == 5055;
            message = "LAN cache port must match the device mesh";
          }
          {
            check = pkgs.lib.hasInfix "directory = \"/home/${host.ojuny.primaryUser}/${host.ojuny.repoPath}\"" host.environment.etc."gitconfig".text;
            message = "auto-update flake repository must be a safe git directory for root";
          }
          {
            check = host.stylix.fonts.sansSerif.name == "Nunito";
            message = "the default styling font must be Nunito";
          }
          {
            check = host.boot.plymouth.enable && host.boot.plymouth.theme == "obunny";
            message = "the custom Obunny Plymouth theme must be the boot splash";
          }
          {
            check = builtins.any (p: (p.pname or "") == "obunny-plymouth") host.boot.plymouth.themePackages;
            message = "the Obunny Plymouth theme package is missing";
          }
          {
            check = !(builtins.any (app: app.desktop == "org.gnome.DiskUtility.desktop") host.desktop.obunny.apps);
            message = "Applications page apps must stay out of the drawer unless allowed";
          }
          {
            check = builtins.elem "wifi" host.ojuny.obunny.drawer.allow && builtins.elem "bluetooth" host.ojuny.obunny.drawer.allow;
            message = "wifi and bluetooth must be allowed in the drawer for every user";
          }
          {
            check = host.ojuny.obunny.educational.bundles.age6to8.enable || host.ojuny.obunny.educational.bundles.age9to11.enable || host.ojuny.obunny.educational.bundles.age12to14.enable;
            message = "no educational age bundle is enabled";
          }
        ];
        failed = builtins.filter (item: !item.check) assertions;
      in
      if failed != [ ] then
        throw (builtins.concatStringsSep "; " (map (item: item.message) failed))
      else
        pkgs.runCommand "check-obunny-core" { } ''
          touch $out
        '';

    checks.obunny-features =
      let
        host = self.nixosConfigurations.ojuny.config;
        required = [
          "ojuny-timelock"
          "nixos-upgrade"
        ];
        missing = builtins.filter (name: !(host.systemd.services ? ${name})) required;
      in
      if missing != [ ] then
        throw "missing services: ${builtins.concatStringsSep ", " missing}"
      else
        pkgs.runCommand "check-obunny-features" { } ''
          touch $out
        '';

    checks.features-static =
      let
        source = pkgs.lib.cleanSource ../..;
      in
      pkgs.runCommand "check-obunny-features-static"
        {
          nativeBuildInputs = [ pkgs.python3 ];
        }
        ''
          python3 ${source}/tests/check-features.py --root ${source}
          touch $out
        '';
  };
}
