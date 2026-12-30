/*
  @menu
  displayname = "Audio";
  icon = "audio-card-symbolic";
  order = 60;
  description = "PipeWire audio and JACK compatibility";
  category = "02-Core";
*/

{ self, inputs, ... }:
{
  flake.modules.nixos.desktop-audio =
    { ... }:
    {
      imports = [ self.modules.nixos.desktop-audio-backend ];

      config = {
        # @option widget = "switch"; label = "PipeWire audio"; group = "Audio"; description = "Use PipeWire for audio with ALSA and PulseAudio compatibility.";
        services.pipewire.enable = true;

        # @option widget = "switch"; label = "JACK compatibility"; group = "Audio"; advanced = true; visibleWhen.path = "services.pipewire.enable"; visibleWhen.equals = true; description = "Provide the PipeWire JACK layer. Do not enable a separate jackd service.";
        services.pipewire.jack.enable = false;
      };
    };
}
