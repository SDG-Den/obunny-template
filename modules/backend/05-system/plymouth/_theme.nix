{
  lib,
  stdenvNoCC,
  pkgs,
  background,
  raised,
  surface,
  ink,
  accent,
  fontPackage ? pkgs.nunito,
  ...
}:
let
  strip = value: lib.removePrefix "#" value;
  bg = strip background;
  raisedHex = strip raised;
  surfaceHex = strip surface;
  inkHex = strip ink;
  accentHex = strip accent;
in
stdenvNoCC.mkDerivation {
  pname = "obunny-plymouth";
  version = "0.1.0";

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  nativeBuildInputs = [
    pkgs.imagemagick
    pkgs.findutils
  ];

  installPhase = ''
    bg_hex=${bg}
    bg_r=$((16#''${bg_hex:0:2}))
    bg_g=$((16#''${bg_hex:2:2}))
    bg_b=$((16#''${bg_hex:4:2}))

    raised_hex=${raisedHex}
    raised_r=$((16#''${raised_hex:0:2}))
    raised_g=$((16#''${raised_hex:2:2}))
    raised_b=$((16#''${raised_hex:4:2}))

    surface_hex=${surfaceHex}
    surface_r=$((16#''${surface_hex:0:2}))
    surface_g=$((16#''${surface_hex:2:2}))
    surface_b=$((16#''${surface_hex:4:2}))

    ink_hex=${inkHex}
    ink_r=$((16#''${ink_hex:0:2}))
    ink_g=$((16#''${ink_hex:2:2}))
    ink_b=$((16#''${ink_hex:4:2}))

    accent_hex=${accentHex}
    accent_r=$((16#''${accent_hex:0:2}))
    accent_g=$((16#''${accent_hex:2:2}))
    accent_b=$((16#''${accent_hex:4:2}))

    bg="#''${bg_hex}"
    raised="#''${raised_hex}"
    surface="#''${surface_hex}"
    ink="#''${ink_hex}"
    accent="#''${accent_hex}"

    theme_dir=$out/share/plymouth/themes/obunny
    mkdir -p "$theme_dir"

    sed -e "s|@themeDir@|$theme_dir|g" \
      ${./obunny.plymouth} > "$theme_dir/obunny.plymouth"
    sed \
      -e "s/@bgR@/$bg_r/g" \
      -e "s/@bgG@/$bg_g/g" \
      -e "s/@bgB@/$bg_b/g" \
      -e "s/@raisedR@/$raised_r/g" \
      -e "s/@raisedG@/$raised_g/g" \
      -e "s/@raisedB@/$raised_b/g" \
      -e "s/@surfaceR@/$surface_r/g" \
      -e "s/@surfaceG@/$surface_g/g" \
      -e "s/@surfaceB@/$surface_b/g" \
      -e "s/@inkR@/$ink_r/g" \
      -e "s/@inkG@/$ink_g/g" \
      -e "s/@inkB@/$ink_b/g" \
      -e "s/@accentR@/$accent_r/g" \
      -e "s/@accentG@/$accent_g/g" \
      -e "s/@accentB@/$accent_b/g" \
      ${./obunny.script.in} > "$theme_dir/obunny.script"

    magick -size 760x380 xc:none \
      -fill "$ink" -stroke none \
      -draw "roundrectangle 16,20 759,379 56,56" \
      -fill "$raised" -stroke "$ink" -strokewidth 4 \
      -draw "roundrectangle 8,8 751,367 56,56" \
      "$theme_dir/card.png"

    magick -size 600x32 xc:none \
      -fill "$surface" -stroke "$ink" -strokewidth 4 \
      -draw "roundrectangle 2,2 597,29 14,14" \
      "$theme_dir/progress-track.png"

    magick -size 580x16 xc:none \
      -fill "$accent" -stroke none \
      -draw "roundrectangle 0,0 579,15 8,8" \
      "$theme_dir/progress-fill.png"

    magick -size 600x72 xc:none \
      -fill "$surface" -stroke "$ink" -strokewidth 4 \
      -draw "roundrectangle 2,2 597,69 18,18" \
      "$theme_dir/prompt-field.png"

    font="$(find ${fontPackage}/share/fonts -type f -iname '*Bold*.ttf' | sort | head -n 1)"
    if [ -z "$font" ]; then
      font="$(find ${fontPackage}/share/fonts -type f \( -iname '*.ttf' -o -iname '*.otf' \) | sort | head -n 1)"
    fi
    magick -background none -fill "$ink" -font "$font" -pointsize 140 label:"Obunny" \
      "$theme_dir/logo.png"
  '';
}
