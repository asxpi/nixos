# another.im release AppImage beside the flake build (packages.nix), as
# `anotherim-appimage`. Same Tauri identifier, so the same data dir
# (~/.local/share/im.another.messenger) and profiles. Both share the
# single-instance name, so only one runs at a time.
{ pkgs, ... }:

let
  pname = "anotherim-appimage";
  # Local build (WebKitGTK 2.54.2), not a release asset: if it was
  # garbage-collected, `nix-store --add-fixed sha256 <file>` it again.
  version = "0.9.0-beta10-wk2542";
  src = pkgs.requireFile {
    name = "another-im-tauri-${version}-x86_64.AppImage";
    hash = "sha256-YXjC08lfkjbYTKeyG8zZH+rf27dnArJgBXxdFTdLbxs=";
    message = "nix-store --add-fixed sha256 another-im-tauri-${version}-x86_64.AppImage";
  };
  contents = pkgs.appimageTools.extract { inherit pname version src; };
  desktopItem = pkgs.makeDesktopItem {
    name = pname;
    desktopName = "another.im (AppImage)";
    exec = "${pname} %u";
    icon = pname;
    categories = [ "Network" "InstantMessaging" "Chat" ];
    mimeTypes = [ ];
  };
  anotherim-appimage = pkgs.appimageTools.wrapType2 {
    inherit pname version src;
    # The host's dconf/gvfs GIO modules need a newer GLib than the bundled one.
    # $APPIMAGE is what the app reads as "appimage" (else /nix/store = "nix"),
    # and what its autostart entry starts.
    profile = ''
      unset GIO_EXTRA_MODULES
      export APPIMAGE=/run/current-system/sw/bin/${pname}
    '';
    extraInstallCommands = ''
      install -Dm644 ${contents}/im.another.messenger.png \
        $out/share/icons/hicolor/128x128/apps/${pname}.png
      install -Dm644 ${desktopItem}/share/applications/*.desktop -t $out/share/applications
    '';
  };
in
{
  environment.systemPackages = [ anotherim-appimage ];
}
