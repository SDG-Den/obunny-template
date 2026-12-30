{ self, ... }:
{
  flake.modules.nixos.desktop-audio-backend =
    { config, lib, pkgs, ... }:
    {
      config = lib.mkIf config.services.pipewire.enable {
        services.pulseaudio.enable = false;
        services.pipewire = {
          audio.enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
          wireplumber.enable = true;
          extraConfig.pipewire."10-obunny-clock" = {
            "context.properties" = {
              "default.clock.rate" = 48000;
              "default.clock.allowed-rates" = [ 48000 ];
              "default.clock.quantum" = 1024;
              "default.clock.min-quantum" = 32;
              "default.clock.max-quantum" = 2048;
            };
          };
        };

        security.rtkit.enable = true;
        programs.dconf.enable = true;
        environment.systemPackages =
          with pkgs;
          [ alsa-utils pavucontrol sound-theme-freedesktop ]
          ++ lib.optional config.services.pipewire.jack.enable pkgs.pipewire.jack;
      };
    };
}
