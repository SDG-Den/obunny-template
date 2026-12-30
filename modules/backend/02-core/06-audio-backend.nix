{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-audio-backend =
    { config, lib, ... }:
    {
      config = lib.mkIf config.ojuny.audio.enable {
        services.pipewire = {
          enable = true;
          alsa.enable = true;
          pulse.enable = true;
          jack.enable = config.ojuny.audio.jack;
          extraConfig.pipewire."context.properties" = {
            "default.clock.rate" = config.ojuny.audio.sampleRate;
            "default.clock.quantum" = config.ojuny.audio.quantum;
          };
        };
      };
    };
}
