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
        # @option widget = "switch"; label = "PipeWire audio"; group = "Audio";
        ojuny.audio.enable = true;

        # @option widget = "dropdown"; label = "Sample rate"; group = "Audio"; choices = [ "44100" "48000" "88200" "96000" ]; visibleWhen.path = "ojuny.audio.enable"; visibleWhen.equals = true;
        ojuny.audio.sampleRate = 48000;

        # @option widget = "spin"; label = "Quantum"; group = "Audio"; min = 32; max = 2048; step = 32; visibleWhen.path = "ojuny.audio.enable"; visibleWhen.equals = true;
        ojuny.audio.quantum = 1024;

        # @option widget = "switch"; label = "JACK compatibility"; group = "Audio"; visibleWhen.path = "ojuny.audio.enable"; visibleWhen.equals = true;
        ojuny.audio.jack = false;
      };
    };
}
