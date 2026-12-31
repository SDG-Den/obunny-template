{ inputs, ... }:
{
  perSystem = { pkgs, ... }: {
    packages = {
      generate-hw = pkgs.writeShellApplication {
        name = "generate-hw";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
          pkgs.nixos-facter
          pkgs.nixos-install-tools
          pkgs.python3
          pkgs.sudo
          pkgs.util-linux
        ];
        text = builtins.readFile ../../scripts/generate-hw.sh;
      };

      generate-user = pkgs.writeShellApplication {
        name = "generate-user";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.mkpasswd
          pkgs.python3
        ];
        text = builtins.readFile ../../scripts/generate-user.sh;
      };

      create-new-system = pkgs.writeShellApplication {
        name = "create-new-system";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.python3
        ];
        text = builtins.readFile ../../scripts/create-new-system.sh;
      };

      prepare-repo = pkgs.writeShellApplication {
        name = "prepare-repo";
        runtimeInputs = [ pkgs.python3 ];
        text = ''
          export PYTHONPATH=${../../scripts}''${PYTHONPATH:+:$PYTHONPATH}
          exec python3 ${../../scripts}/prepare-repo.py "$@"
        '';
      };

      seed-home = pkgs.writeShellApplication {
        name = "seed-home";
        runtimeInputs = [
          pkgs.python3
          pkgs.coreutils
        ];
        text = ''
          exec python3 ${../../scripts}/seed-home.py "$@"
        '';
      };

      regenerate-hardware = pkgs.writeShellApplication {
        name = "regenerate-hardware";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.gnused
          pkgs.nixos-facter
          pkgs.nixos-install-tools
          pkgs.python3
          pkgs.sudo
          pkgs.util-linux
        ];
        text = ''
          export PYTHONPATH=${../../scripts}''${PYTHONPATH:+:$PYTHONPATH}
          exec python3 ${../../scripts}/regenerate-hardware.py "$@"
        '';
      };

      ojuny-bootorder = pkgs.writeShellApplication {
        name = "ojuny-bootorder";
        runtimeInputs = with pkgs; [
          coreutils
          efibootmgr
          findutils
          gawk
          gnugrep
          gnused
          util-linux
        ];
        text = builtins.readFile ../../modules/backend/05-system/bootorder.sh;
      };
    };
  };
}
