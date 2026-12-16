# User accounts configuration
{ config, pkgs, lib, ... }:

let
  # Pin discord-ptb to 1.0.225 (1.0.226 removed the legacy module loader,
  # breaking nixpkgs' discord-stage-modules with Cannot find module 'discord_desktop_core').
  pkgsDiscord = import (builtins.fetchTree {
    type = "github";
    owner = "NixOS";
    repo = "nixpkgs";
    rev = "0bb2eedc20e4739f29e8045034f2828ad7054f8f";
    narHash = "sha256-fiPJ88izTVucjeo2EQ3jk4aWmLg03I1D4vxnX2QjEgE=";
  }) {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
      "discord-ptb"
      "discord-ptb-unwrapped"
    ];
  };
in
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
      pkgsDiscord.discord-ptb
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
