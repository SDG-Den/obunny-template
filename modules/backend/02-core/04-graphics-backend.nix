{ self, ... }:
{
  flake.modules.nixos.system-graphics-backend =
    { config, lib, pkgs, ... }:
    let
      gpu = config.ojuny.gpu;
      isNvidia = gpu == "nvidia";
      isIntel = gpu == "intel";
      isAmd = gpu == "amd";
    in
    {
      config = {
        hardware.graphics.enable = lib.mkDefault true;
        hardware.enableRedistributableFirmware = lib.mkDefault true;

        services.xserver.videoDrivers =
          if isNvidia then [ "nvidia" ]
          else if gpu == "generic" || gpu == "none" then [ "modesetting" ]
          else lib.mkDefault [ "modesetting" ];

        hardware.nvidia.modesetting.enable = lib.mkIf isNvidia true;

        hardware.graphics.extraPackages =
          lib.optionals isIntel [
            pkgs.intel-media-driver
            pkgs.libva
            pkgs.vpl-gpu-rt
          ]
          ++ lib.optionals isAmd [
            pkgs.libva
            pkgs.vulkan-loader
          ]
          ++ lib.optionals (gpu == "generic" || gpu == "none") [
            pkgs.mesa
            pkgs.vulkan-loader
          ];

        environment.variables = lib.mkIf (gpu == "none") {
          LIBGL_ALWAYS_SOFTWARE = "1";
          WLR_RENDERER = "pixman";
          WLR_NO_HARDWARE_CURSORS = "1";
        };
      };
    };
}
