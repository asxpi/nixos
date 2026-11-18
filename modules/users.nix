# User accounts configuration
{ config, pkgs, lib, ... }:

{
  # Enable passwordless sudo for wheel group
  security.sudo.wheelNeedsPassword = false;
  # Define a user account. Don't forget to set a password with 'passwd'.
  users.users.asxpi = {
    isNormalUser = true;
    description = "Sergei P";
    extraGroups = [ "networkmanager" "wheel" "dialout" "libvirtd" "podman" ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      # Internet
      thunderbird
      telegram-desktop
      # firefox-devedition  # managed via programs.firefox in xray.nix
      # Music
      tidal-hifi
      # Discord
      discord-ptb
      # Code
      zed-editor
      # Media
      qbittorrent
      # Prefer English audio and subtitles (subs shown even with English audio)
      (mpv.override {
        extraMakeWrapperArgs = [
          "--add-flags" "--alang=eng,en,english"
          "--add-flags" "--slang=eng,en,english"
          "--add-flags" "--subs-with-matching-audio=yes"
        ];
      })
      # Games
      runelite
      # bolt-launcher
      # Utils
      cameractrls
      # Notes
      obsidian
    ];
  };
}
